/*
 * Herramienta: comprueba, en una ventana normal, cuál de los dos calendarios usa
 * el popup y deja una imagen del resultado.
 *
 *   QT_FORCE_STDERR_LOGGING=1 qml6 tests/check_calendario.qml
 *
 * En un proceso suelto (sin la infraestructura de calendario de Plasma) el
 * MonthView de KDE no arranca, así que lo esperable es ver «kdeFunciona=false» y
 * que se use la rejilla propia. Dentro de plasmashell, en cambio, debe arrancar
 * y mostrar el calendario nativo con las fechas lunares de los plugins.
 *
 * No se hace con qmltestrunner a propósito: el MonthView de KDE incluye un
 * PlasmaComponents.ToolButton, que cuelga dentro de un TestCase.
 */

import QtQuick
import QtQuick.Window
import "../contents/ui"

Window {
    width: 380
    height: 360
    visible: true
    color: "#1b1e20"

    function i18n(texto) {
        let resultado = String(texto);
        for (let i = 1; i < arguments.length; ++i)
            resultado = resultado.replace("%" + i, arguments[i]);
        return resultado;
    }

    CalendarPopup {
        id: popup
        anchors.fill: parent
        anchors.margins: 6
    }

    Timer {
        interval: 1600
        running: true
        onTriggered: {
            const vistaKde = findChildCalendario(popup, "vistaKde");
            const rejilla = findChildCalendario(popup, "monthGrid");
            console.warn("check_calendario: kdeFunciona=" + popup.kdeFunciona
                         + " decisionTomada=" + popup.decisionTomada
                         + " usaKde=" + popup.usaKde
                         + " | nativo visible=" + (vistaKde ? vistaKde.visible : "n/d")
                         + " | rejilla visible=" + (rejilla ? rejilla.visible : "n/d"));
            popup.grabToImage(function (r) {
                const ok = r.saveToFile("calendario_popup.png");
                console.warn("check_calendario: imagen guardada=" + ok);
                Qt.quit();
            });
        }
    }

    function findChildCalendario(padre, nombre) {
        for (let i = 0; i < padre.children.length; ++i) {
            const hijo = padre.children[i];
            if (hijo.objectName === nombre)
                return hijo;
            const encontrado = findChildCalendario(hijo, nombre);
            if (encontrado)
                return encontrado;
        }
        return null;
    }
}
