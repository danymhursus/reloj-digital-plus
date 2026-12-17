/*
 * Herramienta: instancia el popup real y mide la geometría de sus partes.
 *
 *   qml6 tests/check_popup.qml
 *
 * Sirve para detectar el fallo que ya nos mordió una vez: el MonthView de KDE no
 * tiene tamaño implícito, así que si se anida dentro de un Layout se queda sin
 * espacio y no pinta nada (y como su motor sí arranca, tampoco aparece la
 * rejilla de respaldo: no se ve ningún calendario).
 *
 * IMPORTANTE: necesita una **sesión gráfica real**. Fuera de ella (offscreen o
 * sin pantalla) el MonthView deja el proceso colgado y no imprime nada.
 *
 * Nota: fuera del widget no existe `i18n`, así que las líneas de texto del panel
 * de detalles pueden quedarse sin traducir; la geometría se mide igual.
 */

import QtQuick
import QtQuick.Window
import "../contents/ui"

Window {
    width: 700
    height: 460
    visible: true

    // Fuera de Plasma no hay i18n; el popup carga detalles y estaciones.
    function i18n(texto) {
        let resultado = String(texto);
        for (let i = 1; i < arguments.length; ++i)
            resultado = resultado.replace("%" + i, arguments[i]);
        return resultado;
    }

    CalendarPopup {
        id: popupPrueba

        anchors.centerIn: parent
        width: 680
        height: 440
        // Sin plugins: cargarlos fuera del panel cuelga el proceso y aquí solo
        // interesa la geometría.
        habilitarPlugins: false
    }

    Timer {
        interval: 2000
        running: true
        onTriggered: {
            console.warn("POPUP decisionTomada=" + popupPrueba.decisionTomada
                         + " kdeFunciona=" + popupPrueba.kdeFunciona
                         + " usaKde=" + popupPrueba.usaKde
                         + " hayDetalles=" + popupPrueba.hayDetalles);
            console.warn("POPUP margenIzquierdo=" + popupPrueba.margenIzquierdo
                         + " implícito=" + Math.round(popupPrueba.implicitWidth)
                         + "x" + Math.round(popupPrueba.implicitHeight));

            const hijos = popupPrueba.children;
            for (let i = 0; i < hijos.length; ++i) {
                const hijo = hijos[i];
                if (hijo.objectName === "vistaKde"
                        || hijo.objectName === "monthGrid"
                        || hijo.objectName === "panelDetalles") {
                    console.warn("POPUP " + hijo.objectName
                                 + " visible=" + hijo.visible
                                 + " tamaño=" + Math.round(hijo.width) + "x" + Math.round(hijo.height)
                                 + (hijo.width >= 1 && hijo.height >= 1 ? "  ✓ pinta" : "  ✗ SIN ESPACIO"));
                }
            }
            Qt.quit();
        }
    }
}
