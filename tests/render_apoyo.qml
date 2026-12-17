/*
 * Herramienta: dibuja la página «Apoyar el proyecto» con el tema actual para
 * revisar la disposición sin abrir el diálogo de Plasma.
 *
 *   QT_QUICK_CONTROLS_STYLE=org.kde.desktop QT_QPA_PLATFORM=offscreen \
 *     qml6 tests/render_apoyo.qml
 *
 * En una sesión sin tema iconográfico instalado puede usarse un XDG_CONFIG_HOME
 * temporal con [Icons] Theme=breeze; si no, los iconos no aparecerán.
 */

import QtQuick
import QtQuick.Window
import org.kde.kirigami as Kirigami

Window {
    id: ventana

    width: 860
    height: 1020
    visible: true
    color: Kirigami.Theme.backgroundColor

    function i18n(texto) {
        let resultado = String(texto);
        for (let i = 1; i < arguments.length; ++i)
            resultado = resultado.replace("%" + i, arguments[i]);
        return resultado;
    }

    Rectangle {
        id: fondo
        anchors.fill: parent
        color: Kirigami.Theme.backgroundColor

        Loader {
            id: carga
            anchors.fill: parent
            source: "../contents/ui/config/Apoyo.qml"
        }
    }

    Timer {
        interval: 1500
        running: true
        onTriggered: {
            fondo.grabToImage(function (resultado) {
                resultado.saveToFile("dist/apoyo.png");
                console.warn("render_apoyo: guardado dist/apoyo.png");
                Qt.quit();
            });
        }
    }
}
