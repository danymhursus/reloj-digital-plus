/*
 * Herramienta: analiza varios ICS reales y muestra qué efemérides salen cada día.
 *
 *   QT_QPA_PLATFORM=offscreen QT_FORCE_STDERR_LOGGING=1 qml6 tests/check_calendario_externo.qml
 *
 * Lee los ficheros indicados en ARCHIVOS (por defecto, el feed de festivos de
 * México y el de fases de la luna descargados aparte) con el motor de datos
 * `executable` y los pasa por el mismo análisis que usa el widget. Sin red.
 *
 * Para tener los ficheros:
 *   curl -sSL -o _mx.ics   'https://calendar.google.com/calendar/ical/es.mexican%23holiday%40group.v.calendar.google.com/public/basic.ics'
 *   curl -sSL -o _luna.ics 'https://calendar.google.com/calendar/ical/ht3jlfaac5lfd6263ulfh4tql8%40group.calendar.google.com/public/basic.ics'
 */

import QtQuick
import QtQuick.Window
import org.kde.plasma.plasma5support as Plasma5Support
import "../contents/ui"

Window {
    width: 10
    height: 10
    visible: true

    readonly property string base: "/home/daniel/Documentos/deepseek-harness/default-workspace/"
    readonly property var archivos: [base + "_mx.ics", base + "_luna.ics"]
    readonly property var ordenes: ["cat " + archivos[0], "cat " + archivos[1]]

    CalendarioExterno {
        id: externo
    }

    Plasma5Support.DataSource {
        id: fuente

        engine: "executable"
        interval: 0
        connectedSources: ordenes
    }

    Timer {
        interval: 2500
        running: true
        onTriggered: {
            const textos = [];
            for (let i = 0; i < ordenes.length; ++i) {
                const datos = fuente.data[ordenes[i]];
                const salida = datos ? String(datos["stdout"] || "") : "";
                console.warn("ICS calendario " + (i + 1) + ": "
                             + (salida.indexOf("BEGIN:VCALENDAR") >= 0 ? "cargado" : "no disponible"));
                if (salida.indexOf("BEGIN:VCALENDAR") >= 0)
                    textos.push(salida);
            }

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
                console.warn("DIA " + fecha.toDateString() + " → " + (texto.length > 0 ? texto : "(sin efemérides)"));
            }
            Qt.quit();
        }
    }
}
