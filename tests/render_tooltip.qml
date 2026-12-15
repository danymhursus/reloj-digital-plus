/*
 * Herramienta: dibuja el contenido del tooltip en tooltip.png para revisar que
 * el texto queda centrado.
 *
 *   QT_QPA_PLATFORM=offscreen qml6 tests/render_tooltip.qml
 */

import QtQuick
import QtQuick.Window
import org.kde.kirigami as Kirigami
import "../contents/ui"

Window {
    width: 320
    height: 120
    visible: true
    color: Kirigami.Theme.backgroundColor

    Item {
        id: contenedor
        anchors.fill: parent

        TooltipBox {
            anchors.centerIn: parent
            principal: "5:20:40 p.m. hora estándar central"
            secundario: "jueves, 15 de octubre de 2026\nClic: calendario"
        }
    }

    // La ventana aún no tiene tamaño al completarse el componente.
    Timer {
        interval: 400
        running: true
        onTriggered: contenedor.grabToImage(function (resultado) {
            resultado.saveToFile("tooltip.png");
            console.warn("TOOLTIP guardado");
            Qt.quit();
        })
    }
}
