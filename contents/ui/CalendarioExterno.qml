/*
 * Calendarios externos de efemérides en formato iCalendar (ICS).
 *
 * Los festivos que KDE marca en el calendario viven en el modelo de eventos de
 * sus plugins, y ese modelo NO se puede recorrer desde QML (devuelve filas, pero
 * ningún delegado de QML llega a crearse, y el API QML de kholidays solo expone
 * regiones, fases lunares y amanecer/atardecer). Por eso el reloj lee calendarios
 * externos: así se tienen TODAS las efemérides de un día, sean festivos o no.
 *
 * Cada fuente se descarga de forma asíncrona con XMLHttpRequest, sin shell y sin
 * curl, en FuenteCalendario.qml. Este componente las coordina, guarda una caché
 * local por fuente y vuelve a analizar los ICS cuando cambia su contenido.
 *
 * El análisis del ICS está en funciones puras (analizar y analizarVarios) para
 * poder probarlas sin red.
 */

import QtQuick
import "../js/urlCalendario.js" as UrlCal

// Item y no QtObject: las fuentes son objetos hijos y las pruebas pueden
// sustituirlas con un Component.
Item {
    id: externo

    visible: false
    width: 0
    height: 0

    /** URLs de los calendarios ICS. Lista vacía = desactivado. */
    property var urls: []

    /** Eventos combinados: [{ inicio, fin, titulo, todoElDia }]. */
    property var eventos: []

    /** Cuántos eventos hay (cómodo para las pruebas y para el panel). */
    readonly property int cuantosEventos: externo.eventos.length

    /** Momento (epoch ms) de la última descarga correcta. */
    property double ultimaCarga: 0

    /** Seis horas de caché: el popup se abre muchas veces. */
    readonly property double caducidad: 6 * 60 * 60 * 1000

    /** Límites comunes que se pasan a cada fuente. */
    property int maxBytes: 2 * 1024 * 1024
    property int timeoutMs: 20000
    property double reintentoMs: 10 * 60 * 1000

    /** Caducidad por URL en horas; las no indicadas usan las seis de siempre. */
    property var caducidades: ({})

    /**
     * Caché persistente. Por defecto es CacheCalendarios; las pruebas pueden
     * sustituirla por un objeto con leer()/guardar().
     */
    property var cache: cacheInterno

    /**
     * Transporte opcional para pruebas. Si es null, cada fuente usa XHR.
     * Debe implementar descargar(url, opciones, callback).
     */
    property var descargador: null

    /** Fuentes activas, cada una con su propio estado y su propio XHR. */
    property var fuentes: []

    /**
     * URLs trimmeadas, sin duplicados exactos ni equivalentes según la
     * normalización de URL. Las líneas vacías se descartan.
     */
    readonly property var urlsValidas: {
        const lista = [];
        const vistos = {};
        for (let i = 0; i < externo.urls.length; ++i) {
            const original = String(externo.urls[i]).trim();
            if (original.length === 0)
                continue;

            const validada = UrlCal.validar(original);
            const clave = validada.ok ? validada.url : original;
            if (vistos[clave])
                continue;
            vistos[clave] = true;
            lista.push(original);
        }
        return lista;
    }

    property bool _listo: false

    CacheCalendarios {
        id: cacheInterno
        nombre: "relojplus-calendarios"
    }

    Component {
        id: componenteFuente
        FuenteCalendario {}
    }

    Timer {
        id: reconstruccion
        interval: 0
        repeat: false
        onTriggered: externo._reconstruirFuentes()
    }

    Timer {
        id: temporizadorAnalisis
        interval: 0
        repeat: false
        onTriggered: externo._analizarFuentes()
    }

    Component.onCompleted: {
        externo._listo = true;
        externo._reconstruirFuentes();
    }

    onUrlsChanged: {
        if (externo._listo)
            reconstruccion.restart();
    }

    onDescargadorChanged: {
        if (externo._listo)
            reconstruccion.restart();
    }

    onCacheChanged: {
        if (externo._listo)
            reconstruccion.restart();
    }

    onMaxBytesChanged: {
        if (externo._listo)
            reconstruccion.restart();
    }

    onTimeoutMsChanged: {
        if (externo._listo)
            reconstruccion.restart();
    }

    onCaducidadesChanged: {
        if (externo._listo)
            reconstruccion.restart();
    }

    /** Reconstruye las fuentes cuando cambia la lista de URLs. */
    function _reconstruirFuentes() {
        for (let i = 0; i < externo.fuentes.length; ++i) {
            const fuente = externo.fuentes[i];
            fuente.abortar();
            fuente.destroy();
        }
        externo.fuentes = [];
        externo.eventos = [];
        externo.ultimaCarga = 0;

        const lista = [];
        for (let i = 0; i < externo.urlsValidas.length; ++i) {
            const url = externo.urlsValidas[i];
            const horas = Number(externo.caducidades[url]) || 0;
            const fuente = componenteFuente.createObject(externo, {
                url: url,
                origen: url,
                cache: externo.cache,
                descargador: externo.descargador,
                maxBytes: externo.maxBytes,
                timeoutMs: externo.timeoutMs,
                reintentoMs: externo.reintentoMs,
                caducidadMs: horas > 0 ? horas * 60 * 60 * 1000
                                       : 6 * 60 * 60 * 1000,
                alCambiarTexto: externo._programarAnalisis
            });
            if (!fuente)
                continue;
            lista.push(fuente);
        }
        externo.fuentes = lista;

        for (let i = 0; i < externo.fuentes.length; ++i)
            externo.fuentes[i].iniciar();
    }

    function _programarAnalisis() {
        if (externo._listo)
            temporizadorAnalisis.restart();
    }

    /** Vuelve a construir el modelo combinado a partir de todas las fuentes. */
    function _analizarFuentes() {
        const textos = [];
        const origenes = [];
        let ultima = 0;
        for (let i = 0; i < externo.fuentes.length; ++i) {
            const fuente = externo.fuentes[i];
            if (!fuente || fuente.texto.length === 0)
                continue;
            textos.push(fuente.texto);
            origenes.push(fuente.origen);
            ultima = Math.max(ultima, Number(fuente.ultimaActualizacionCorrecta || 0));
        }

        externo.eventos = textos.length > 0
                          ? externo.analizarVarios(textos, origenes)
                          : [];
        externo.ultimaCarga = ultima;
    }

    /** Comprueba si alguna fuente necesita actualizarse. */
    function cargarSiHaceFalta() {
        if (!externo._listo)
            return;
        for (let i = 0; i < externo.fuentes.length; ++i)
            externo.fuentes[i].cargarSiHaceFalta();
    }

    /** Fuerza la actualización de todas las fuentes (acción manual futura). */
    function forzarActualizacion() {
        if (!externo._listo)
            return;
        for (let i = 0; i < externo.fuentes.length; ++i)
            externo.fuentes[i].forzarActualizacion();
    }

    /** Devuelve una instantánea del estado de cada fuente. */
    function estadoFuentes() {
        const lista = [];
        for (let i = 0; i < externo.fuentes.length; ++i) {
            const fuente = externo.fuentes[i];
            lista.push({
                url: fuente.url,
                origen: fuente.origen,
                estado: fuente.estado,
                estadoConexion: fuente.estadoConexion,
                estadoSincronizacion: fuente.estadoSincronizacion,
                codigoError: fuente.codigoError,
                ultimoError: fuente.ultimoError,
                estadoHttp: fuente.estadoHttp,
                ultimaActualizacion: fuente.ultimaActualizacion,
                ultimaActualizacionCorrecta: fuente.ultimaActualizacionCorrecta,
                proximaActualizacion: fuente.proximaActualizacion,
                tieneDatos: fuente.tieneDatos,
                datosDesdeCache: fuente.datosDesdeCache
            });
        }
        return lista;
    }

    // ------------------------------------------------ análisis del ICS -------

    /** Fecha a partir de 20260916 o 20260916T143000Z. */
    function aFecha(valor, todoElDia) {
        const texto = String(valor).trim();
        const anio = parseInt(texto.substring(0, 4), 10);
        const mes = parseInt(texto.substring(4, 6), 10) - 1;
        const dia = parseInt(texto.substring(6, 8), 10);
        if (todoElDia || texto.length === 8)
            return new Date(anio, mes, dia);

        const hora = parseInt(texto.substring(9, 11), 10);
        const minuto = parseInt(texto.substring(11, 13), 10);
        const segundo = parseInt(texto.substring(13, 15), 10);
        if (texto.charAt(texto.length - 1) === "Z")
            return new Date(Date.UTC(anio, mes, dia, hora, minuto, segundo));
        return new Date(anio, mes, dia, hora, minuto, segundo);
    }

    /** Deshace los escapes de texto de iCalendar (\, \; \n \\). */
    function aTexto(valor) {
        return String(valor)
            .replace(/\\[nN]/g, "\n")
            .replace(/\\,/g, ",")
            .replace(/\\;/g, ";")
            .replace(/\\\\/g, "\\");
    }

    /** Duración ISO 8601 de iCalendar (P1D, PT1H30M, P2W…). */
    function parsearDuracion(valor) {
        const m = String(valor || "").trim().match(
            /^([+-])?P(?:(\d+)W)?(?:(\d+)D)?(?:T(?:(\d+)H)?(?:(\d+)M)?(?:(\d+)S)?)?$/i);
        if (!m)
            return null;
        const signo = m[1] === "-" ? -1 : 1;
        const dias = (parseInt(m[2] || "0", 10) * 7 + parseInt(m[3] || "0", 10)) * signo;
        const ms = (parseInt(m[4] || "0", 10) * 3600000
                    + parseInt(m[5] || "0", 10) * 60000
                    + parseInt(m[6] || "0", 10) * 1000) * signo;
        return { dias: dias, ms: ms };
    }

    function aplicarDuracion(evento) {
        if (evento.fin || !evento.duracion)
            return;
        const duracion = externo.parsearDuracion(evento.duracion);
        if (!duracion)
            return;
        if (evento.todoElDia) {
            evento.fin = new Date(evento.inicio.getFullYear(),
                                  evento.inicio.getMonth(),
                                  evento.inicio.getDate()
                                  + duracion.dias
                                  + Math.round(duracion.ms / 86400000));
        } else {
            evento.fin = new Date(evento.inicio.getTime()
                                  + duracion.dias * 86400000 + duracion.ms);
        }
    }

    /** Analiza un ICS completo y devuelve la lista de eventos. */
    function analizar(texto) {
        if (!texto || String(texto).length === 0)
            return [];

        // 1) Desplegar las líneas plegadas: la continuación empieza por espacio
        //    o tabulador (los feeds de Google traen un centenar).
        const crudas = String(texto).replace(/\r\n/g, "\n").replace(/\r/g, "\n").split("\n");
        const lineas = [];
        for (let i = 0; i < crudas.length; ++i) {
            const linea = crudas[i];
            if ((linea.charAt(0) === " " || linea.charAt(0) === "\t") && lineas.length > 0)
                lineas[lineas.length - 1] += linea.substring(1);
            else
                lineas.push(linea);
        }

        const lista = [];
        let actual = null;
        let enAlarma = false;

        for (let i = 0; i < lineas.length; ++i) {
            const linea = lineas[i];

            if (linea === "BEGIN:VEVENT") {
                actual = { inicio: undefined, fin: undefined, titulo: "", descripcion: "",
                           todoElDia: false, origen: "", uid: "", recurrenceId: "",
                           rrule: "", exdates: [], rdates: [], zonaHoraria: "",
                           zonaHorariaFin: "", categoriasIcs: [], ubicacion: "",
                           url: "", estado: "", secuencia: 0, ultimaModificacion: null,
                           duracion: "", pais: "", region: "", idioma: "",
                           idExterno: "", historicalYear: 0, subcategoria: "",
                           categoria: "", metadatos: ({}) };
                enAlarma = false;
                continue;
            }
            if (linea === "END:VEVENT") {
                if (actual && actual.inicio instanceof Date
                        && !isNaN(actual.inicio.getTime())
                        && actual.titulo.length > 0) {
                    externo.aplicarDuracion(actual);
                    lista.push(actual);
                }
                actual = null;
                continue;
            }
            if (!actual)
                continue;
            if (linea === "BEGIN:VALARM") {
                enAlarma = true;
                continue;
            }
            if (linea === "END:VALARM") {
                enAlarma = false;
                continue;
            }
            if (enAlarma)
                continue;

            const corte = linea.indexOf(":");
            if (corte < 0)
                continue;

            const izquierda = linea.substring(0, corte);
            const nombre = izquierda.split(";")[0].toUpperCase();
            const valor = linea.substring(corte + 1);

            if (nombre === "DTSTART") {
                actual.todoElDia = linea.toUpperCase().indexOf("VALUE=DATE") >= 0;
                actual.zonaHoraria = externo.parametroDeLinea(izquierda, "TZID");
                if (/^utc$/i.test(actual.zonaHoraria))
                    actual.zonaHoraria = "UTC";
                else if (actual.zonaHoraria.length === 0
                         && String(valor).trim().charAt(String(valor).trim().length - 1) === "Z")
                    actual.zonaHoraria = "UTC";
                actual.inicio = externo.aFecha(valor, actual.todoElDia);
            } else if (nombre === "DTEND") {
                actual.zonaHorariaFin = externo.parametroDeLinea(izquierda, "TZID");
                actual.fin = externo.aFecha(valor, String(valor).trim().length === 8);
            } else if (nombre === "SUMMARY") {
                actual.titulo = externo.aTexto(valor);
            } else if (nombre === "DESCRIPTION") {
                actual.descripcion = externo.aTexto(valor);
            } else if (nombre === "UID") {
                actual.uid = String(valor).trim();
            } else if (nombre === "RECURRENCE-ID") {
                const todoRecurrencia = linea.toUpperCase().indexOf("VALUE=DATE") >= 0
                                         || String(valor).trim().length === 8;
                const fechaRecurrencia = externo.aFecha(valor, todoRecurrencia);
                actual.recurrenceId = !isNaN(fechaRecurrencia.getTime())
                        ? fechaRecurrencia.toISOString()
                        : String(valor).trim();
            } else if (nombre === "RRULE") {
                actual.rrule = String(valor).trim();
            } else if (nombre === "EXDATE") {
                actual.exdates = actual.exdates.concat(
                    externo.fechasDeLista(valor, actual.todoElDia));
            } else if (nombre === "RDATE") {
                actual.rdates = actual.rdates.concat(
                    externo.fechasDeLista(valor, actual.todoElDia));
            } else if (nombre === "CATEGORIES") {
                actual.categoriasIcs = String(valor).split(",");
            } else if (nombre === "LOCATION") {
                actual.ubicacion = externo.aTexto(valor);
            } else if (nombre === "URL") {
                actual.url = String(valor).trim();
            } else if (nombre === "STATUS") {
                actual.estado = String(valor).trim().toUpperCase();
            } else if (nombre === "SEQUENCE") {
                actual.secuencia = parseInt(String(valor).trim(), 10) || 0;
            } else if (nombre === "LAST-MODIFIED") {
                const fecha = externo.aFecha(valor, false);
                if (!isNaN(fecha.getTime()))
                    actual.ultimaModificacion = fecha;
            } else if (nombre === "DURATION") {
                actual.duracion = String(valor).trim();
            } else if (nombre === "X-RELOJPLUS-CATEGORY") {
                actual.categoria = externo.aTexto(valor).trim();
                actual.metadatos[nombre] = actual.categoria;
            } else if (nombre.indexOf("X-RELOJPLUS-") === 0) {
                const limpio = externo.aTexto(valor).trim();
                actual.metadatos[nombre] = limpio;
                if (nombre === "X-RELOJPLUS-COUNTRY")
                    actual.pais = limpio;
                else if (nombre === "X-RELOJPLUS-REGION")
                    actual.region = limpio;
                else if (nombre === "X-RELOJPLUS-EVENT-ID")
                    actual.idExterno = limpio;
                else if (nombre === "X-RELOJPLUS-HISTORICAL-YEAR") {
                    const anio = parseInt(limpio, 10);
                    if (isFinite(anio))
                        actual.historicalYear = anio;
                } else if (nombre === "X-RELOJPLUS-SUBCATEGORY") {
                    actual.subcategoria = limpio;
                } else if (nombre === "X-RELOJPLUS-LANGUAGE") {
                    actual.idioma = limpio;
                }
            }
        }

        return lista;
    }

    /** Extrae un parámetro (TZID, VALUE…) de la parte anterior a los dos puntos. */
    function parametroDeLinea(izquierda, buscado) {
        const partes = String(izquierda || "").split(";");
        const prefijo = String(buscado || "").toUpperCase() + "=";
        for (let i = 1; i < partes.length; ++i) {
            if (partes[i].toUpperCase().indexOf(prefijo) === 0)
                return partes[i].substring(prefijo.length);
        }
        return "";
    }

    /** Fechas de un EXDATE/RDATE; pueden venir varias separadas por comas. */
    function fechasDeLista(valor, todoElDia) {
        const salida = [];
        const partes = String(valor || "").split(",");
        for (let i = 0; i < partes.length; ++i) {
            const texto = partes[i].trim();
            if (texto.length === 0)
                continue;
            salida.push(externo.aFecha(texto, todoElDia || texto.length === 8));
        }
        return salida;
    }

    /**
     * Analiza varios ICS y los concatena. No deduplica: cada evento conserva su
     * origen y la deduplicación central se hace en GestorEventos con
     * contents/js/eventos.js. Así se puede distinguir una fuente de otra y no
     * se pierden acontecimientos distintos que compartan título y fecha.
     */
    function analizarVarios(textos, origenes) {
        const combinados = [];

        for (let i = 0; textos && i < textos.length; ++i) {
            const lista = externo.analizar(textos[i]);
            const origen = (origenes && i < origenes.length) ? String(origenes[i]) : "";
            for (let j = 0; j < lista.length; ++j) {
                const ev = lista[j];
                ev.origen = origen;
                if (origen.length > 0) {
                    ev.fuente = {
                        id: "ics:" + origen,
                        nombre: origen,
                        origen: origen,
                        tipo: "ics",
                        // Prioridad manual por defecto de una fuente genérica;
                        // el registro y los calendarios propios pueden cambiarla.
                        prioridad: 50
                    };
                    ev.fuentes = [ev.fuente];
                }
                combinados.push(ev);
            }
        }

        return combinados;
    }

    /** Eventos que empiezan ese día. */
    function eventosDelDia(fecha) {
        if (!fecha || isNaN(fecha.getTime()))
            return [];

        const lista = [];
        for (let i = 0; i < externo.eventos.length; ++i) {
            const ev = externo.eventos[i];
            if (!ev || !ev.inicio)
                continue;
            if (ev.inicio.getFullYear() === fecha.getFullYear()
                    && ev.inicio.getMonth() === fecha.getMonth()
                    && ev.inicio.getDate() === fecha.getDate())
                lista.push(ev);
        }
        return lista;
    }

    /** Texto de un evento para el panel: la hora delante si no es de todo el día. */
    function textoDe(ev) {
        if (!ev)
            return "";
        if (ev.todoElDia || !ev.inicio)
            return ev.titulo;
        return Qt.locale().toString(ev.inicio, "HH:mm") + "  " + ev.titulo;
    }
}
