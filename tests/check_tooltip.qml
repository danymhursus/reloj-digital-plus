/*
 * Herramienta: muestra los textos exactos del tooltip, sin abrir el panel.
 *
 *   QT_FORCE_STDERR_LOGGING=1 qml6 tests/check_tooltip.qml
 *
 * Sirve para revisar que la primera línea lleva la hora con su zona horaria, la
 * segunda la fecha completa y las pistas de los botones, y que la integración
 * con la aplicación de calendario de KDE se carga (o se degrada con elegancia).
 */

import QtQuick
import QtQuick.Window
import "../contents/ui"

Window {
    width: 10
    height: 10

    // Fuera de Plasma no hay i18n.
    function i18n(texto, argumento) {
        return argumento === undefined ? texto : texto.replace("%1", argumento);
    }

    readonly property var cfgPrueba: ({
        localeName: "",
        useSystemLocale: true,
        showSeconds: true,
        timeFormat: "",
        dateFormat: ""
    })

    TooltipInfo {
        id: info
        cfg: cfgPrueba
    }

    Component.onCompleted: {
        console.warn("tooltip principal : " + info.textoPrincipal);
        console.warn("tooltip secundario: " + info.textoSecundario);
        console.warn("calendario KDE    : instalado=" + info.calendarioInstalado
                     + " app='" + info.nombreCalendario + "'");
        Qt.quit();
    }
}
