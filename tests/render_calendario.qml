/*
 * Herramienta: renderiza el calendario a un PNG, sin abrir nada en el panel ni
 * en el escritorio.
 *
 *   qml6 tests/render_calendario.qml      -> crea calendario.png
 *
 * Sirve para revisar de un vistazo el aspecto del calendario (por ejemplo,
 * después de tocar la disposición o los estilos Material 3). La fecha que
 * muestra es fija, para que el resultado sea reproducible en cualquier día:
 * el 15 de octubre de 2026 es hoy (anillo) y el 22 está elegido (relleno).
 */

import QtQuick
import QtQuick.Window
import org.kde.kirigami as Kirigami
import "../contents/ui"

Window {
    width: 420
    height: 420
    visible: true
    color: Kirigami.Theme.backgroundColor

    // Fuera de un applet de Plasma no hay i18n; aquí se imita.
    function i18n(texto) {
        return texto;
    }

    Rectangle {
        id: fondo

        anchors.fill: parent
        color: Kirigami.Theme.backgroundColor

        MonthGrid {
            id: cal

            anchors.fill: parent
            anchors.margins: 12

            // 15 de octubre de 2026 (jueves): hoy, y 22: día elegido.
            today: new Date(2026, 9, 15)
            fechaSeleccionada: new Date(2026, 9, 22)
            diasMarcados: ["2026-10-1", "2026-10-15", "2026-10-22", "2026-10-25"]
        }

        // En la plataforma offscreen el cursor puede quedar encima de un botón;
        // esta capa evita que la captura muestre un estado hover.
        MouseArea {
            anchors.fill: parent
            hoverEnabled: true
        }
    }

    Timer {
        interval: 1200
        running: true
        onTriggered: {
            fondo.grabToImage(function (resultado) {
                const ok = resultado.saveToFile("calendario.png");
                console.warn("render_calendario: guardado=" + ok
                             + " mes='" + cal.monthLabel()
                             + "' celdas=" + cal.monthCells.length);
                Qt.quit();
            });
        }
    }
}
