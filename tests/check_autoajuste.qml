/*
 * Comprobación de que no hay ciclos de bindings con el ajuste automático.
 *
 *   QT_FORCE_STDERR_LOGGING=1 qml6 tests/check_autoajuste.qml 2>&1 | grep -i "binding loop"
 *
 * No debe imprimir nada: si aparece «Binding loop detected», es que la altura
 * del applet ha vuelto a realimentar el cálculo del tamaño de fuente.
 *
 * El arnés imita lo que hace el panel: la altura del elemento se toma de su
 * propia altura implícita (que es justo el caso que cerraba el ciclo).
 */

import QtQuick
import QtQuick.Window
import "../contents/ui"

Window {
    width: 400
    height: 200
    visible: true
    color: "#1b1e20"

    // Fuera de Plasma no hay i18n ni configuración del applet.
    function i18n(texto) {
        return texto;
    }

    readonly property var cfgPrueba: ({
        useCustomFont: false,
        customFontFamily: "Noto Sans",
        fontSize: 14,
        autoFit: true,          // <- el ajuste que provocaba el ciclo
        bold: true,
        italic: false,
        letterSpacing: 0,
        showSeconds: true,
        timeFormat: "",
        showDate: false,
        hoverShowsDate: true,
        dateFormat: "dddd d 'de' MMMM 'de' yyyy",
        localeName: "",
        useSystemLocale: true,
        useThemeTextColor: true,
        textColor: "#ffffff",
        outlineEnabled: false,
        outlineColor: "#000000",
        backgroundEnabled: false,
        backgroundColor: "#000000",
        backgroundOpacity: 0.35,
        backgroundRadius: 4,
        textAlignment: 1
    })

    ClockView {
        id: reloj
        anchors.left: parent.left
        anchors.top: parent.top
        cfg: cfgPrueba

        // Como en el panel: la altura del elemento sale de su altura implícita.
        height: implicitHeight + 40
    }

    Timer {
        interval: 2000
        running: true
        onTriggered: {
            console.warn("check_autoajuste: fuente=" + reloj.effectivePointSize
                         + "pt ancho=" + Math.round(reloj.implicitWidth)
                         + " alto=" + Math.round(reloj.implicitHeight));
            Qt.quit();
        }
    }
}
