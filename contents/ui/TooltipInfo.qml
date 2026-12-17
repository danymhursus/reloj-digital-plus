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
        const pistas = [i18n("Clic: calendario")];
        if (info.calendarioInstalado)
            pistas.push(i18n("Clic central: abrir %1", info.nombreCalendario));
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
     * Resumen breve para el tooltip: festivo oficial, hasta dos acontecimientos
     * de hoy (con prioridad para la información astronómica) y el próximo evento
     * posterior al día actual. No sustituye al panel de detalles.
     */
    readonly property string textoEventos: {
        const eventos = info._eventosDeHoy();
        const lineas = [];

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

        if (oficial)
            lineas.push(i18n("Festivo: %1", info.formateador.nombreEvento(oficial)));

        const destacados = [];
        if (astronomico)
            destacados.push(astronomico);
        for (let i = 0; i < eventos.length && destacados.length < 2; ++i) {
            const evento = eventos[i];
            if (evento === oficial || evento === astronomico)
                continue;
            destacados.push(evento);
        }
        if (destacados.length > 0) {
            const nombres = [];
            for (let i = 0; i < destacados.length; ++i)
                nombres.push(info.formateador.nombreEvento(destacados[i]));
            lineas.push(i18n("Hoy: %1", nombres.join(" · ")));
        }

        const proximo = info._siguienteEvento();
        if (proximo) {
            const fecha = info.loc.toString(proximo.inicio,
                                            info.loc.dateFormat(Locale.ShortFormat));
            const texto = info.formateador.textoEvento(proximo, false);
            lineas.push(i18n("Próximo: %1", fecha + " · " + texto));
        }

        return lineas.join("\n");
    }
}
