/*
 * Pruebas del calendario externo (análisis de iCalendar).
 *
 *   QT_QPA_PLATFORM=offscreen /usr/lib/qt6/bin/qmltestrunner -input tests/tst_calendario_externo.qml
 *
 * El análisis está separado de la descarga, así que se prueba sin red.
 */

import QtQuick
import QtTest
import "../contents/ui"
import "../contents/js/urlCalendario.js" as UrlCal

TestCase {
    id: caso
    name: "CalendarioExterno"
    when: windowShown

    CalendarioExterno {
        id: externo
    }

    property var transporteFalso: transporte
    property var cacheFalso: cache

    QtObject {
        id: transporte

        property var respuestas: ({})
        property int llamadas: 0
        property var historial: []

        function descargar(url, opciones, callback) {
            llamadas += 1;
            historial.push(url);
            if (!Object.prototype.hasOwnProperty.call(respuestas, url)) {
                callback({ ok: false, error: "network", estadoHttp: 0 });
                return;
            }
            const respuesta = respuestas[url];
            if (respuesta.error) {
                callback({
                    ok: false,
                    error: respuesta.error,
                    estadoHttp: respuesta.estadoHttp || 0
                });
                return;
            }
            callback({
                ok: true,
                texto: respuesta.texto,
                estadoHttp: respuesta.estadoHttp || 200,
                urlFinal: respuesta.urlFinal || url
            });
        }
    }

    QtObject {
        id: cache

        property var datos: ({})

        function leer(url) {
            return datos[url] || null;
        }

        function guardar(url, texto, actualizado) {
            const copia = Object.assign({}, datos);
            copia[url] = { texto: texto, actualizado: actualizado };
            datos = copia;
            return true;
        }
    }

    function init() {
        externo.urls = [];
        externo.descargador = transporte;
        externo.cache = cache;
        externo.maxBytes = 2 * 1024 * 1024;
        transporte.respuestas = {};
        transporte.llamadas = 0;
        transporte.historial = [];
        cache.datos = {};
        wait(0);
    }

    readonly property string icsA: [
        "BEGIN:VCALENDAR",
        "VERSION:2.0",
        "BEGIN:VEVENT",
        "DTSTART;VALUE=DATE:20261101",
        "SUMMARY:Fiesta del calendario A",
        "END:VEVENT",
        "END:VCALENDAR"
    ].join("\r\n")

    readonly property string icsB: [
        "BEGIN:VCALENDAR",
        "VERSION:2.0",
        "BEGIN:VEVENT",
        "DTSTART;VALUE=DATE:20261101",
        "SUMMARY:Fiesta del calendario B",
        "END:VEVENT",
        "BEGIN:VEVENT",
        "DTSTART;VALUE=DATE:20261102",
        "SUMMARY:Otra fiesta del calendario B",
        "END:VEVENT",
        "END:VCALENDAR"
    ].join("\r\n")

    // ICS de ejemplo con lo que traen los feeds reales: líneas plegadas, texto
    // escapado, eventos de todo el día y con hora, y una alarma dentro.
    readonly property string ics: [
        "BEGIN:VCALENDAR",
        "VERSION:2.0",
        "PRODID:-//Ejemplo//ES",
        "BEGIN:VEVENT",
        "DTSTART;VALUE=DATE:20260916",
        "DTEND;VALUE=DATE:20260917",
        "SUMMARY:Día de la Independencia",
        "END:VEVENT",
        "BEGIN:VEVENT",
        "DTSTART;VALUE=DATE:20261012",
        "SUMMARY:Día de la Raza",
        "  y de la Hispanidad\\, en México",
        "END:VEVENT",
        "BEGIN:VEVENT",
        "DTSTART:20261120T090000",
        "DTEND:20261120T110000",
        "SUMMARY:Desfile conmemorativo",
        "DESCRIPTION:Con la banda sinfónica",
        "BEGIN:VALARM",
        "TRIGGER:-PT30M",
        "SUMMARY:No debe contar como evento",
        "END:VALARM",
        "END:VEVENT",
        "END:VCALENDAR"
    ].join("\r\n")

    function test_01_se_analizan_los_eventos() {
        const eventos = externo.analizar(ics);
        compare(eventos.length, 3, "tres eventos, la alarma no cuenta");
        compare(eventos[0].titulo, "Día de la Independencia", "primer título");
        compare(eventos[1].titulo, "Día de la Raza y de la Hispanidad, en México",
                "las líneas plegadas se despliegan y los escapes se deshacen");
        compare(eventos[2].titulo, "Desfile conmemorativo", "tercer título");
    }

    function test_02_todo_el_dia_y_con_hora() {
        const eventos = externo.analizar(ics);
        verify(eventos[0].todoElDia, "el primero es de todo el día");
        compare(eventos[0].inicio.getFullYear(), 2026, "año");
        compare(eventos[0].inicio.getMonth(), 8, "mes (septiembre)");
        compare(eventos[0].inicio.getDate(), 16, "día");

        verify(!eventos[2].todoElDia, "el tercero tiene hora");
        compare(eventos[2].inicio.getHours(), 9, "hora de inicio");
        compare(eventos[2].inicio.getMinutes(), 0, "minutos");
    }

    function test_03_que_eventos_caen_en_una_fecha() {
        const guardados = externo.eventos;
        externo.eventos = externo.analizar(ics);

        const independencia = externo.eventosDelDia(new Date(2026, 8, 16));
        compare(independencia.length, 1, "un evento el 16 de septiembre");
        compare(independencia[0].titulo, "Día de la Independencia", "y es el correcto");

        const raza = externo.eventosDelDia(new Date(2026, 9, 12));
        compare(raza.length, 1, "un evento el 12 de octubre");

        compare(externo.eventosDelDia(new Date(2026, 8, 15)).length, 0,
                "el 15 de septiembre no tiene nada");
        compare(externo.eventosDelDia(null).length, 0, "sin fecha no hay nada");

        compare(externo.textoDe(externo.eventosDelDia(new Date(2026, 10, 20))[0])
                .indexOf("09:00"), 0, "los de hora llevan la hora delante");

        externo.eventos = guardados;
    }

    function test_04_entradas_invalidas() {
        compare(externo.analizar("").length, 0, "vacío");
        compare(externo.analizar(null).length, 0, "nulo");
        compare(externo.analizar("BEGIN:VCALENDAR\r\nEND:VCALENDAR").length, 0,
                "sin eventos");
        compare(externo.analizar("BEGIN:VEVENT\r\nDTSTART;VALUE=DATE:20260101\r\nEND:VEVENT").length,
                0, "un evento sin título no se lista");
        const sinFecha = [
            "BEGIN:VCALENDAR",
            "BEGIN:VEVENT",
            "SUMMARY:Malformado sin fecha",
            "END:VEVENT",
            "END:VCALENDAR"
        ].join("\r\n");
        compare(externo.analizar(sinFecha).length, 0,
                "un evento sin DTSTART no se lista");
        const fechaMala = [
            "BEGIN:VCALENDAR",
            "BEGIN:VEVENT",
            "DTSTART:no-es-una-fecha",
            "SUMMARY:Malformado con fecha inválida",
            "END:VEVENT",
            "END:VCALENDAR"
        ].join("\r\n");
        compare(externo.analizar(fechaMala).length, 0,
                "una fecha inválida no crea un evento");
        const sinFin = [
            "BEGIN:VCALENDAR",
            "BEGIN:VEVENT",
            "DTSTART;VALUE=DATE:20261120",
            "SUMMARY:Evento cortado",
            "END:VCALENDAR"
        ].join("\r\n");
        compare(externo.analizar(sinFin).length, 0,
                "un VEVENT sin END no se publica");
    }

    function test_05_varios_calendarios_se_combinan_sin_perder_procedencia() {
        // Segundo calendario: un festivo propio y uno que repite el primero.
        const otro = [
            "BEGIN:VCALENDAR",
            "BEGIN:VEVENT",
            "DTSTART;VALUE=DATE:20260916",
            "SUMMARY:Día de la Independencia",
            "END:VEVENT",
            "BEGIN:VEVENT",
            "DTSTART;VALUE=DATE:20261002",
            "SUMMARY:Los Fieles Difuntos",
            "END:VEVENT",
            "END:VCALENDAR"
        ].join("\r\n");

        const combinados = externo.analizarVarios(
            [ics, otro], ["https://example.test/primero.ics",
                          "https://example.test/segundo.ics"]);
        compare(combinados.length, 5,
                "se conservan los tres del primero y los dos del segundo");

        // eventosDelDia consulta la lista combinada, así que hay que dejarla puesta.
        const guardados = externo.eventos;
        externo.eventos = combinados;

        const repetidos = externo.eventosDelDia(new Date(2026, 8, 16));
        compare(repetidos.length, 2,
                "el parser conserva las dos fuentes; la fusión es del gestor central");
        compare(repetidos[0].fuentes[0].origen,
                "https://example.test/primero.ics", "origen de la primera");
        compare(repetidos[1].fuentes[0].origen,
                "https://example.test/segundo.ics", "origen de la segunda");

        const difuntos = externo.eventosDelDia(new Date(2026, 9, 2));
        compare(difuntos.length, 1, "el del segundo calendario sí aparece");
        compare(difuntos[0].titulo, "Los Fieles Difuntos", "con su título");

        externo.eventos = guardados;

        compare(externo.analizarVarios([]).length, 0, "sin calendarios no hay nada");
        compare(externo.analizarVarios(null).length, 0, "ni con nulo");
    }

    function test_06_las_fases_lunares_del_calendario_real() {
        // Fragmento del feed «Phases of the Moon» de Google: son eventos de todo
        // el día y la hora va en el título.
        const luna = [
            "BEGIN:VCALENDAR",
            "X-WR-CALNAME:Phases of the Moon",
            "BEGIN:VEVENT",
            "DTSTART;VALUE=DATE:20261003",
            "DTEND;VALUE=DATE:20261004",
            "SUMMARY:Last quarter 8:31pm",
            "END:VEVENT",
            "BEGIN:VEVENT",
            "DTSTART;VALUE=DATE:20261010",
            "SUMMARY:New moon 12:36pm",
            "END:VEVENT",
            "END:VCALENDAR"
        ].join("\r\n");

        const eventos = externo.analizar(luna);
        compare(eventos.length, 2, "dos fases");
        verify(eventos[0].todoElDia, "son de todo el día");
        compare(externo.textoDe(eventos[1]), "New moon 12:36pm",
                "sin hora delante: la hora ya está en el título");
    }

    readonly property int cuantosEventos: externo.cuantosEventos

    function test_07_al_cambiar_de_calendario_se_vuelve_a_descargar() {
        const urlA = UrlCal.validar("https://example.test/calendario_a.ics").url;
        const urlB = UrlCal.validar("https://example.test/calendario_b.ics").url;
        const respuestas = {};
        respuestas[urlA] = { texto: icsA };
        transporte.respuestas = respuestas;

        externo.urls = [urlA];
        tryCompare(caso, "cuantosEventos", 1, 5000, "carga el calendario A");

        // Al cambiar de calendario se descarga el que no está en caché.
        const respuestasB = {};
        respuestasB[urlB] = { texto: icsB };
        transporte.respuestas = respuestasB;
        externo.urls = [urlB];
        tryCompare(caso, "cuantosEventos", 2, 5000, "recarga con el calendario B");
        compare(transporte.llamadas, 2, "se pidió el calendario nuevo");

        const fiesta = externo.eventosDelDia(new Date(2026, 10, 2));
        compare(fiesta.length, 1, "el evento del calendario nuevo está");
        compare(fiesta[0].titulo, "Otra fiesta del calendario B", "con su título");

        // Y los calendarios se combinan sin repetir.
        transporte.respuestas = {};
        externo.urls = [urlA, urlB];
        tryCompare(caso, "cuantosEventos", 3, 5000, "los dos calendarios a la vez");
        compare(transporte.llamadas, 2, "los dos ya estaban en la caché");
    }

    function test_08_las_lineas_vacias_no_desalinean_los_origenes() {
        const urlA = UrlCal.validar("https://example.test/calendario_a.ics").url;
        const respuestas = {};
        respuestas[urlA] = { texto: icsA };
        transporte.respuestas = respuestas;

        externo.urls = ["", "   ", urlA];
        tryCompare(caso, "cuantosEventos", 1, 5000, "carga el único calendario real");

        compare(externo.urlsValidas.length, 1, "se descartan las líneas vacías");
        compare(externo.urlsValidas[0], urlA, "y queda la URL real");
        compare(externo.fuentes.length, 1, "hay una sola fuente");
        compare(externo.eventos[0].origen, urlA,
                "el origen del evento es la URL real, no una línea vacía");
    }

    function test_09_urls_permisos_y_duplicados() {
        compare(UrlCal.validar("").ok, false, "vacía");
        compare(UrlCal.validar("file:///etc/passwd").ok, false, "file no permitido");
        compare(UrlCal.validar("ftp://example.test/x.ics").ok, false, "ftp no permitido");
        compare(UrlCal.validar("javascript:alert(1)").ok, false, "javascript no permitido");
        compare(UrlCal.validar("https://user:pass@example.test/x.ics").ok, false,
                "sin credenciales embebidas");
        compare(UrlCal.validar("https://example.test/x.ics").ok, true, "HTTPS válido");
        compare(UrlCal.validar("http://example.test/x.ics").ok, true, "HTTP válido");

        const repetida = "https://example.test/calendario_a.ics";
        externo.urls = [repetida, repetida, ""];
        tryVerify(function () {
            return externo.fuentes.length === 1
                   && externo.fuentes[0].estado === "error"
                   && externo.fuentes[0].codigoError === "network";
        }, 3000, "una sola fuente para la URL repetida");
        compare(externo.urlsValidas.length, 1, "se eliminan duplicados");
        compare(transporte.llamadas, 1, "solo se intenta una descarga");
        compare(externo.cuantosEventos, 0, "sin respuesta no hay eventos");
    }

    function test_10_errores_conservan_el_ultimo_ics_valido() {
        const url = "https://example.test/calendario_a.ics";
        externo.urls = [url];
        tryVerify(function () {
            return externo.fuentes.length === 1
                   && externo.fuentes[0].estado === "error";
        }, 3000, "el fallo de red queda registrado");

        const fuente = externo.fuentes[0];
        compare(fuente.codigoError, "network", "código de error");
        compare(fuente.estadoConexion, "offline", "sin conexión");
        compare(fuente.estadoSincronizacion, "error", "sincronización fallida");
        verify(!fuente.tieneDatos, "no hay datos todavía");

        transporte.respuestas = {};
        transporte.respuestas[url] = { texto: icsA };
        fuente.forzarActualizacion();
        tryCompare(caso, "cuantosEventos", 1, 5000, "la actualización forzada recupera");
        compare(fuente.estado, "ok", "estado correcto");
        compare(fuente.estadoConexion, "online", "conexión correcta");
        compare(fuente.estadoSincronizacion, "synced", "datos sincronizados");

        // Una descarga fallida posterior no borra el último texto válido.
        transporte.respuestas = {};
        fuente.forzarActualizacion();
        tryVerify(function () {
            return fuente.estado === "error";
        }, 3000, "el segundo fallo queda registrado");
        compare(fuente.tieneDatos, true, "se conservan los últimos datos");
        verify(caso.cuantosEventos > 0, "el calendario sigue mostrando el ICS anterior");
        compare(fuente.codigoError, "network", "código del segundo fallo");
    }

    function test_11_cache_vigente_no_vuelve_a_descargar() {
        const url = "https://example.test/calendario_a.ics";
        cache.datos = {};
        cache.datos[url] = { texto: icsA, actualizado: Date.now() };
        transporte.respuestas = {};

        externo.urls = [url];
        tryCompare(caso, "cuantosEventos", 1, 5000, "se usan los datos de la caché");
        verify(externo.fuentes[0].datosDesdeCache, "los datos vienen de la caché");
        compare(externo.fuentes[0].estadoSincronizacion, "synced", "caché vigente");
        compare(transporte.llamadas, 0, "no se hace una consulta de red");
    }

    function test_12_cache_caducada_y_fallo_conservan_datos() {
        const url = "https://example.test/calendario_a.ics";
        cache.datos = {};
        cache.datos[url] = {
            texto: icsA,
            actualizado: Date.now() - 7 * 60 * 60 * 1000
        };
        transporte.respuestas = {};

        externo.urls = [url];
        tryVerify(function () {
            return externo.fuentes.length === 1
                   && externo.fuentes[0].estado === "error"
                   && transporte.llamadas === 1;
        }, 3000, "se intenta actualizar la caché caducada");
        compare(externo.fuentes[0].tieneDatos, true, "se conserva el texto de la caché");
        tryCompare(caso, "cuantosEventos", 1, 5000,
                   "el modelo sigue usando los datos anteriores");
    }

    function test_13_contenido_invalido_y_tamano() {
        const url = "https://example.test/malo.ics";
        transporte.respuestas = {};
        transporte.respuestas[url] = { texto: "<html>No es un calendario</html>" };
        externo.urls = [url];
        tryVerify(function () {
            return externo.fuentes.length === 1
                   && externo.fuentes[0].estado === "error";
        }, 3000, "el contenido no ICS se rechaza");
        compare(externo.fuentes[0].codigoError, "invalid", "código de contenido inválido");
        compare(caso.cuantosEventos, 0, "no se publican eventos");

        const urlGrande = "https://example.test/grande.ics";
        externo.maxBytes = 20;
        transporte.respuestas = {};
        transporte.respuestas[urlGrande] = { texto: icsA };
        externo.urls = [urlGrande];
        tryVerify(function () {
            return externo.fuentes.length === 1
                   && externo.fuentes[0].estado === "error"
                   && externo.fuentes[0].codigoError === "size";
        }, 3000, "el documento demasiado grande se rechaza");
    }

    function test_14_http_y_redireccion_insegura() {
        const url = "https://example.test/calendario_a.ics";
        transporte.respuestas = {};
        transporte.respuestas[url] = {
            error: "http",
            estadoHttp: 404
        };
        externo.urls = [url];
        tryVerify(function () {
            return externo.fuentes.length === 1
                   && externo.fuentes[0].estado === "error";
        }, 3000, "el error HTTP se registra");
        compare(externo.fuentes[0].codigoError, "http", "código HTTP");
        compare(externo.fuentes[0].estadoHttp, 404, "estado HTTP conservado");
        compare(externo.fuentes[0].estadoConexion, "online", "el servidor respondió");

        transporte.respuestas[url] = {
            texto: icsA,
            estadoHttp: 200,
            urlFinal: "http://example.test/calendario_a.ics"
        };
        externo.fuentes[0].forzarActualizacion();
        tryVerify(function () {
            return externo.fuentes[0].estado === "error"
                   && externo.fuentes[0].codigoError === "redirect";
        }, 3000, "se rechaza la caída de HTTPS a HTTP");
    }

    function test_15_metadatos_de_recurrencia_y_zona_horaria() {
        const conMetadatos = [
            "BEGIN:VCALENDAR",
            "BEGIN:VEVENT",
            "UID:evento-1@example.test",
            "RECURRENCE-ID;TZID=America/Mexico_City:20261120T090000",
            "DTSTART;TZID=America/Mexico_City:20261120T093000",
            "DTEND;TZID=America/Mexico_City:20261120T110000",
            "RRULE:FREQ=WEEKLY;BYDAY=FR;COUNT=3",
            "EXDATE;TZID=America/Mexico_City:20261127T093000,20261204T093000",
            "RDATE;TZID=America/Mexico_City:20261211T093000",
            "SUMMARY;LANGUAGE=es:Prueba de metadatos",
            "DESCRIPTION:Línea uno\\nLínea dos",
            "CATEGORIES:Reunión,Personal",
            "LOCATION:Sala 1",
            "URL:https://example.test/evento",
            "END:VEVENT",
            "END:VCALENDAR"
        ].join("\r\n");
        const eventos = externo.analizar(conMetadatos);
        compare(eventos.length, 1, "un evento");
        compare(eventos[0].uid, "evento-1@example.test", "UID");
        compare(eventos[0].recurrenceId, new Date(2026, 10, 20, 9, 0).toISOString(),
                "RECURRENCE-ID normalizado a ISO");
        compare(eventos[0].zonaHoraria, "America/Mexico_City", "TZID de inicio");
        compare(eventos[0].zonaHorariaFin, "America/Mexico_City", "TZID de fin");
        compare(eventos[0].rrule, "FREQ=WEEKLY;BYDAY=FR;COUNT=3", "RRULE");
        compare(eventos[0].exdates.length, 2, "dos EXDATE");
        compare(eventos[0].rdates.length, 1, "un RDATE");
        compare(eventos[0].categoriasIcs, ["Reunión", "Personal"], "categorías");
        compare(eventos[0].ubicacion, "Sala 1", "ubicación");
        compare(eventos[0].url, "https://example.test/evento", "URL");

        const enUtc = [
            "BEGIN:VCALENDAR",
            "BEGIN:VEVENT",
            "DTSTART:20261120T090000Z",
            "SUMMARY:En UTC",
            "END:VEVENT",
            "END:VCALENDAR"
        ].join("\r\n");
        const utc = externo.analizar(enUtc);
        compare(utc[0].zonaHoraria, "UTC", "la Z se marca como UTC");
        compare(utc[0].inicio.getUTCHours(), 9, "hora UTC");
    }

    function test_16_duracion_estado_y_propiedades_relojplus() {
        const ics2 = [
            "BEGIN:VCALENDAR",
            "BEGIN:VEVENT",
            "UID:evento-2@example.test",
            "DTSTART:20261120T090000",
            "DURATION:PT1H30M",
            "STATUS:CANCELLED",
            "SEQUENCE:4",
            "LAST-MODIFIED:20261101T120000Z",
            "SUMMARY:Evento con metadatos propios",
            "X-RELOJPLUS-CATEGORY:efemerides_historicas",
            "X-RELOJPLUS-COUNTRY:MX",
            "X-RELOJPLUS-REGION:MX-CMX",
            "X-RELOJPLUS-EVENT-ID:ev-1",
            "X-RELOJPLUS-HISTORICAL-YEAR:1810",
            "X-RELOJPLUS-SUBCATEGORY:independencia",
            "END:VEVENT",
            "END:VCALENDAR"
        ].join("\r\n");
        const eventos = externo.analizar(ics2);
        compare(eventos.length, 1, "un evento");
        const evento = eventos[0];
        compare(evento.fin.getTime() - evento.inicio.getTime(), 90 * 60 * 1000,
                "DURATION se convierte en fin");
        compare(evento.estado, "CANCELLED", "STATUS");
        compare(evento.secuencia, 4, "SEQUENCE");
        compare(evento.ultimaModificacion.getUTCFullYear(), 2026, "LAST-MODIFIED");
        compare(evento.categoria, "efemerides_historicas", "X-RELOJPLUS-CATEGORY");
        compare(evento.pais, "MX", "X-RELOJPLUS-COUNTRY");
        compare(evento.region, "MX-CMX", "X-RELOJPLUS-REGION");
        compare(evento.idExterno, "ev-1", "X-RELOJPLUS-EVENT-ID");
        compare(evento.historicalYear, 1810, "X-RELOJPLUS-HISTORICAL-YEAR");
        compare(evento.subcategoria, "independencia", "X-RELOJPLUS-SUBCATEGORY");
        compare(evento.metadatos["X-RELOJPLUS-CATEGORY"],
                "efemerides_historicas", "propiedades conservadas");
    }

    function test_17_caducidad_por_fuente() {
        const urlA = "https://example.test/cal_a.ics";
        const urlB = "https://example.test/cal_b.ics";
        transporte.respuestas[urlA] = { texto: icsA };
        transporte.respuestas[urlB] = { texto: icsB };
        externo.urls = [urlA, urlB];
        externo.caducidades = ({ "https://example.test/cal_a.ics": 1 });
        tryVerify(function () { return externo.fuentes.length === 2; }, 2000);
        wait(50);
        for (let i = 0; i < externo.fuentes.length; ++i) {
            const fuente = externo.fuentes[i];
            compare(fuente.caducidadMs,
                    String(fuente.url).indexOf("cal_a") >= 0
                    ? 3600000 : 6 * 3600000,
                    "cada fuente usa su intervalo");
        }
    }

}
