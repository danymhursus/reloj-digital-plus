/*
 * Herramienta: analiza varios ICS reales y muestra qué efemérides salen cada día.
 *
 *   QML_XHR_ALLOW_FILE_READ=1 QT_QPA_PLATFORM=offscreen QT_FORCE_STDERR_LOGGING=1 \
 *       qml6 tests/check_calendario_externo.qml
 *
 * Lee los ficheros indicados en ARCHIVOS (por defecto, el feed de festivos de
 * México y el de fases de la luna descargados aparte) con XMLHttpRequest y los
 * pasa por el mismo análisis que usa el widget. Es una herramienta de
 * desarrollo: el widget no permite leer archivos locales por seguridad.
 *
 * Para tener los ficheros:
 *   curl -sSL -o _mx.ics   'https://calendar.google.com/calendar/ical/es.mexican%23holiday%40group.v.calendar.google.com/public/basic.ics'
 *   curl -sSL -o _luna.ics 'https://calendar.google.com/calendar/ical/ht3jlfaac5lfd6263ulfh4tql8%40group.calendar.google.com/public/basic.ics'
 */

import QtQuick
import QtQuick.Window
import "../contents/ui"

Window {
    width: 10
    height: 10
    visible: true

    readonly property string base: "/home/daniel/Documentos/deepseek-harness/default-workspace/"
    readonly property var archivos: [base + "_mx.ics", base + "_luna.ics"]
    property var textos: []
    property int pendientes: archivos.length
    property bool terminado: false

    CalendarioExterno {
        id: externo
    }

    function analizar() {
        if (terminado)
            return;
        terminado = true;

        for (let i = 0; i < textos.length; ++i)
            console.warn("ICS calendario " + (i + 1) + ": "
                         + (textos[i].indexOf("BEGIN:VCALENDAR") >= 0
                            ? "cargado" : "no disponible"));

        externo.eventos = externo.analizarVarios(textos);
        console.warn("ICS eventos combinados: " + externo.eventos.length);

        const dias = [[2026, 8, 16], [2026, 9, 3], [2026, 9, 10], [2026, 9, 12],
                      [2026, 10, 2], [2026, 10, 16]];
        for (let i = 0; i < dias.length; ++i) {
            const fecha = new Date(dias[i][0], dias[i][1], dias[i][2]);
            const lista = externo.eventosDelDia(fecha);
            let texto = "";
            for (let j = 0; j < lista.length; ++j)
                texto += (j > 0 ? " | " : "") + externo.textoDe(lista[j]);
            console.warn("DIA " + fecha.toDateString() + " → "
                         + (texto.length > 0 ? texto : "(sin efemérides)"));
        }
        Qt.quit();
    }

    Component.onCompleted: {
        for (let i = 0; i < archivos.length; ++i) {
            textos.push("");
            const xhr = new XMLHttpRequest();
            xhr.open("GET", "file://" + archivos[i], true);
            xhr.onreadystatechange = (function (indice, peticion) {
                return function () {
                    if (peticion.readyState !== XMLHttpRequest.DONE)
                        return;
                    textos[indice] = String(peticion.responseText || "");
                    pendientes -= 1;
                    if (pendientes <= 0)
                        analizar();
                };
            })(i, xhr);
            xhr.send();
        }
    }
}
