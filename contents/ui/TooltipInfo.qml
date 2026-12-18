/*
 * Textos del tooltip del reloj, al estilo del reloj digital de KDE:
 *
 *   - línea principal : la hora con la zona horaria (y con segundos)
 *   - línea secundaria: la fecha completa y las pistas de lo que hace cada botón
 *   - resumen opcional: festivo, acontecimientos de hoy y próximo evento
 *
 * Tiene su propio temporizador de un segundo porque el tooltip muestra los
 * segundos en vivo aunque el reloj del panel no los muestre.
 *
 * La integración con la aplicación de calendario/correo de KDE
 * (org.kde.plasma.private.digitalclock) es API privada, así que se carga de
 * forma tolerante a fallos: si algún día desaparece, el reloj sigue funcionando
 * sin la acción de clic central.
 */

import QtQuick
import "../js/eventos.js" as Eventos

QtObject {
    id: info

    property var cfg
    property var gestor: null

    /** Permite omitir la integración privada en pruebas o entornos sin KIO. */
    property bool cargarIntegracion: true

    property date ahora: new Date()

    /** Minuto actual: evita recalcular los eventos cada segundo en el tooltip. */
    readonly property double minutoEpoch: Math.floor(info.ahora.getTime() / 60000)

    /** El tooltip cuenta segundos siempre, independientemente del reloj. */
    property Timer actualizador: Timer {
        interval: 1000
        running: true
        repeat: true
        onTriggered: info.ahora = new Date()
    }

    readonly property string nombreLocale: {
        const usarSistema = !info.cfg || info.cfg.useSystemLocale !== false;
        const configurado = info.cfg ? String(info.cfg.localeName || "").trim() : "";
        return (!usarSistema && configurado.length > 0) ? configurado : Qt.locale().name;
    }

    readonly property var loc: Qt.locale(info.nombreLocale)

    property EventoTexto formateador: EventoTexto {
        localeName: info.nombreLocale
        hemisferioSur: info.cfg && info.cfg.hemisferioSur === true
    }

    /** Objeto con la integración del calendario, o null si no está disponible. */
    property var integracion: null

    Component.onCompleted: {
        if (!info.cargarIntegracion)
            return;
        try {
            info.integracion = Qt.createQmlObject(
                'import QtQml\n'
                + 'import org.kde.plasma.private.digitalclock as DC\n'
                + 'QtObject {\n'
                + '    readonly property bool instalado: DC.ApplicationIntegration.calendarInstalled\n'
                + '    readonly property string nombre: DC.ApplicationIntegration.calendarApplicationName\n'
                + '    function abrir() { DC.ApplicationIntegration.launchCalendar(); }\n'
                + '}\n', info, "integracionCalendario");
        } catch (e) {
            console.warn("Reloj Digital+: sin integración con el calendario de KDE (" + e + ")");
        }
    }

    readonly property bool calendarioInstalado: info.integracion !== null && info.integracion.instalado
    readonly property string nombreCalendario: info.integracion !== null ? info.integracion.nombre : ""
    readonly property string pistaCalendario: i18n("Clic: abrir calendario")
    readonly property string pistaCalendarioCentral: info.calendarioInstalado
        ? i18n("Clic central: abrir %1", info.nombreCalendario) : ""

    /** Clic central: abrir la aplicación de calendario, si la hay. */
    function abrirCalendario() {
        if (info.integracion !== null)
            info.integracion.abrir();
    }

    /** Hora con zona horaria, como el tooltip del reloj de KDE. */
    readonly property string textoPrincipal: info.loc.toString(info.ahora, info.loc.timeFormat(Locale.LongFormat))

    /**
     * Fecha completa más las pistas de los botones.
     * Ojo: en texto plano. Con RichText el tooltip de Plasma mostraba las
     * etiquetas <div> tal cual, así que aquí no se usa HTML.
     */
    readonly property string textoSecundario: {
        const fecha = info.loc.toString(info.ahora, info.loc.dateFormat(Locale.LongFormat));
        const pistas = [];
        if (info.pistaCalendario.length > 0)
            pistas.push(info.pistaCalendario);
        if (info.pistaCalendarioCentral.length > 0)
            pistas.push(info.pistaCalendarioCentral);
        return fecha + "\n" + pistas.join(" · ");
    }

    function _tieneCategoria(evento, categoria) {
        return !!evento && Array.isArray(evento.categorias)
                && evento.categorias.indexOf(categoria) >= 0;
    }

    function _eventosDeHoy() {
        if (!info.gestor)
            return [];
        const momento = new Date(info.minutoEpoch * 60000);
        const hoy = new Date(momento.getFullYear(), momento.getMonth(), momento.getDate());
        return info.gestor.eventosDelDia(hoy);
    }

    function _siguienteEvento() {
        if (!info.gestor)
            return null;
        const momento = new Date(info.minutoEpoch * 60000);
        const manana = new Date(momento.getFullYear(), momento.getMonth(),
                                momento.getDate() + 1);
        const fin = new Date(manana.getFullYear(), manana.getMonth(), manana.getDate() + 14);
        const eventos = info.gestor.eventosEnRango(manana, fin);
        let mejor = null;
        for (let i = 0; eventos && i < eventos.length; ++i) {
            const evento = eventos[i];
            if (!evento || !evento.inicio || evento.inicio.getTime() < manana.getTime())
                continue;
            if (!mejor || evento.inicio.getTime() < mejor.inicio.getTime())
                mejor = evento;
        }
        return mejor;
    }

    /**
     * Misma selección que el resumen de texto: festivo oficial, hasta dos
     * acontecimientos destacados (la información astronómica tiene prioridad)
     * y el próximo evento posterior a hoy.
     */
    function _seleccionEventos() {
        const eventos = info._eventosDeHoy();
        let oficial = null;
        let astronomico = null;
        for (let i = 0; i < eventos.length; ++i) {
            const evento = eventos[i];
            if (!oficial && info._tieneCategoria(evento, Eventos.FESTIVOS_OFICIALES)) {
                oficial = evento;
                continue;
            }
            if (!astronomico && (info._tieneCategoria(evento, Eventos.FASES_LUNARES)
                                 || info._tieneCategoria(evento, Eventos.ESTACIONES)
                                 || info._tieneCategoria(evento, Eventos.EVENTOS_ASTRONOMICOS)))
                astronomico = evento;
        }

        const destacados = [];
        if (astronomico)
            destacados.push(astronomico);
        for (let i = 0; i < eventos.length && destacados.length < 2; ++i) {
            const evento = eventos[i];
            if (evento === oficial || evento === astronomico)
                continue;
            destacados.push(evento);
        }

        return {
            oficial: oficial,
            astronomico: astronomico,
            destacados: destacados,
            proximo: info._siguienteEvento()
        };
    }

    readonly property var seleccionEventos: {
        // La lectura explícita mantiene la dependencia con el minuto actual.
        const minuto = info.minutoEpoch;
        return info._seleccionEventos();
    }
    readonly property var eventosHoy: {
        const seleccion = info.seleccionEventos;
        const lista = [];
        if (!seleccion)
            return lista;
        if (seleccion.oficial)
            lista.push(seleccion.oficial);
        for (let i = 0; i < seleccion.destacados.length; ++i)
            lista.push(seleccion.destacados[i]);
        return lista;
    }
    readonly property var siguienteEvento: info.seleccionEventos
        ? info.seleccionEventos.proximo : null

    function _limpiarFormato(texto) {
        return String(texto || "")
                .replace(/\s+/g, " ")
                .trim()
                .replace(/^[\s:.,;\/-]+/, "")
                .replace(/[\s:.,;\/-]+$/, "");
    }

    function _analizarFormatoHora(formato) {
        const texto = String(formato || "");
        let salida = "";
        let periodo = "";
        let i = 0;
        while (i < texto.length) {
            const c = texto.charAt(i);
            if (c === "'") {
                salida += c;
                ++i;
                while (i < texto.length) {
                    const d = texto.charAt(i);
                    salida += d;
                    ++i;
                    if (d === "'")
                        break;
                }
                continue;
            }
            if (c === "s" || c === "z" || c === "t") {
                while (i < texto.length && texto.charAt(i) === c)
                    ++i;
                continue;
            }
            if (c === "A" || c === "a") {
                let token = c;
                ++i;
                if (i < texto.length) {
                    const siguiente = texto.charAt(i);
                    if (siguiente === "P" || siguiente === "p") {
                        token += siguiente;
                        ++i;
                    }
                }
                if (periodo.length === 0)
                    periodo = token;
                continue;
            }
            salida += c;
            ++i;
        }
        return { formato: info._limpiarFormato(salida), periodo: periodo };
    }

    function _analizarFormatoFecha(formato) {
        const texto = String(formato || "");
        let salida = "";
        let i = 0;
        while (i < texto.length) {
            const c = texto.charAt(i);
            if (c === "'") {
                salida += c;
                ++i;
                while (i < texto.length) {
                    const d = texto.charAt(i);
                    salida += d;
                    ++i;
                    if (d === "'")
                        break;
                }
                continue;
            }
            if (c === "y" || c === "Y") {
                while (i < texto.length && texto.charAt(i) === c)
                    ++i;
                continue;
            }
            salida += c;
            ++i;
        }
        salida = info._limpiarFormato(salida);
        let anterior;
        do {
            anterior = salida;
            salida = salida.replace(/\s+'[^']*'\s*$/, "").trim();
            salida = info._limpiarFormato(salida);
        } while (salida !== anterior);
        return salida;
    }

    function _quitarPeriodo(texto, periodo) {
        const valor = String(texto || "");
        const sufijo = String(periodo || "");
        if (sufijo.length === 0)
            return valor.trim();
        if (valor.slice(-sufijo.length) === sufijo)
            return valor.slice(0, valor.length - sufijo.length).trim();
        const indice = valor.lastIndexOf(sufijo);
        if (indice < 0)
            return valor.trim();
        return (valor.slice(0, indice) + valor.slice(indice + sufijo.length)).trim();
    }

    readonly property string formatoHoraBase: {
        const cfg = info.cfg;
        const personalizado = cfg ? String(cfg.timeFormat || "").trim() : "";
        return personalizado.length > 0
                ? personalizado
                : info.loc.timeFormat(Locale.LongFormat);
    }
    readonly property var formatoHora: info._analizarFormatoHora(info.formatoHoraBase)
    readonly property string horaPrincipal: {
        const formato = info.formatoHora.formato;
        if (formato.length === 0)
            return info.loc.toString(info.ahora, "HH:mm");
        const periodo = info.formatoHora.periodo;
        if (periodo.length === 0)
            return info.loc.toString(info.ahora, formato);
        const textoPeriodo = info.loc.toString(info.ahora, periodo);
        const completo = info.loc.toString(info.ahora, formato + " " + periodo);
        return info._quitarPeriodo(completo, textoPeriodo);
    }
    readonly property string segundos: info.loc.toString(info.ahora, "ss")
    readonly property string sufijoHora: {
        const periodo = info.formatoHora.periodo;
        return periodo.length > 0
                ? info.loc.toString(info.ahora, periodo) : "";
    }

    readonly property string formatoFechaBase: {
        const cfg = info.cfg;
        const personalizado = cfg ? String(cfg.dateFormat || "").trim() : "";
        return personalizado.length > 0
                ? personalizado
                : info.loc.dateFormat(Locale.LongFormat);
    }
    readonly property string fecha: {
        const formato = info._analizarFormatoFecha(info.formatoFechaBase);
        return formato.length > 0
                ? info.loc.toString(info.ahora, formato)
                : info.loc.toString(info.ahora, "dddd, d MMMM");
    }
    readonly property string fechaCompleta: {
        const formato = info.formatoFechaBase;
        const texto = formato.length > 0
                ? info.loc.toString(info.ahora, formato) : "";
        return texto.length > 0
                ? texto.charAt(0).toUpperCase() + texto.slice(1) : "";
    }
    readonly property string anio: info.loc.toString(info.ahora, "yyyy")
    readonly property string zonaHoraria: info.loc.toString(info.ahora, "tttt")
    readonly property string zonaHorariaCompacta: {
        const abreviatura = Qt.formatDateTime(info.ahora, "t");
        const minutos = -info.ahora.getTimezoneOffset();
        const absoluto = Math.abs(minutos);
        const horas = Math.floor(absoluto / 60);
        const resto = absoluto % 60;
        let offset = "UTC";
        if (absoluto > 0) {
            offset += (minutos < 0 ? "−" : "+") + horas;
            if (resto > 0)
                offset += ":" + (resto < 10 ? "0" : "") + resto;
        }
        return abreviatura.length > 0 ? abreviatura + " · " + offset : offset;
    }

    /**
     * Resumen breve para el tooltip: festivo oficial, hasta dos acontecimientos
     * de hoy (con prioridad para la información astronómica) y el próximo evento
     * posterior al día actual. No sustituye al panel de detalles.
    */
    readonly property string textoEventos: {
        const seleccion = info.seleccionEventos;
        if (!seleccion)
            return "";
        const lineas = [];

        if (seleccion.oficial)
            lineas.push(i18n("Festivo: %1",
                             info.formateador.nombreEvento(seleccion.oficial)));

        if (seleccion.destacados.length > 0) {
            const nombres = [];
            for (let i = 0; i < seleccion.destacados.length; ++i)
                nombres.push(info.formateador.nombreEvento(seleccion.destacados[i]));
            lineas.push(i18n("Hoy: %1", nombres.join(" · ")));
        }

        if (seleccion.proximo) {
            const fecha = info.loc.toString(seleccion.proximo.inicio,
                                            info.loc.dateFormat(Locale.ShortFormat));
            const texto = info.formateador.textoEvento(seleccion.proximo, false);
            lineas.push(i18n("Próximo: %1", fecha + " · " + texto));
        }

        return lineas.join("\n");
    }
}
