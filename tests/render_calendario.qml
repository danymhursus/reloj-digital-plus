/*
 * Herramienta: renderiza el calendario del popup a un PNG, sin abrir nada en el
 * panel ni en el escritorio.
 *
 *   qml6 tests/render_calendario.qml      -> crea calendario.png
 *
 * Sirve para revisar de un vistazo el aspecto del calendario (por ejemplo,
 * después de tocar la disposición). La fecha que muestra es fija, para que el
 * resultado sea reproducible en cualquier día.
 */

import QtQuick
import QtQuick.Window
import "../contents/ui"

Window {
    width: 360
    height: 340
    visible: true
    color: "#1b1e20"

    // Fuera de un applet de Plasma no hay i18n; aquí se imita.
    function i18n(texto) {
        return texto;
    }

    MonthGrid {
        id: cal
        anchors.fill: parent
        anchors.margins: 8

        // 15 de octubre de 2026 (jueves): el 1 cae en jueves y el 15 se resalta.
        today: new Date(2026, 9, 15)
    }

    Timer {
        interval: 1500
        running: true
        onTriggered: {
            cal.grabToImage(function (resultado) {
                const ok = resultado.saveToFile("calendario.png");
                console.warn("render_calendario: guardado=" + ok
                             + " mes='" + cal.monthLabel()
                             + "' celdas=" + cal.monthCells.length);
                Qt.quit();
            });
        }
    }
}
