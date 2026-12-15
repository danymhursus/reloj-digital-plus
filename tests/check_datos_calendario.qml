/*
 * Herramienta: muestra lo que los plugins de calendario de KDE aportan para el
 * mes actual, sin abrir el panel ni el popup.
 *
 *   QT_FORCE_STDERR_LOGGING=1 qml6 tests/check_datos_calendario.qml
 *
 * Sirve para saber si hay fechas lunares (plugin de calendario alternativo) o
 * festivos (plugin de festivos, que viene en kdepim-addons) que pintar bajo los
 * días. Si no aparece ninguna etiqueta, es que esos plugins no están instalados
 * o no están configurados: es una limitación de los datos de KDE, no del reloj.
 */

import QtQuick
import QtQuick.Window
import org.kde.plasma.workspace.calendar as PC

Window {
    width: 300
    height: 200
    visible: true

    PC.EventPluginsManager {
        id: gestorEventos
    }

    PC.Calendar {
        id: calendario

        days: 7
        weeks: 6
        firstDayOfWeek: Qt.locale().firstDayOfWeek
        today: new Date()
        displayedDate: new Date()

        Component.onCompleted: daysModel.setPluginsManager(gestorEventos)
    }

    Repeater {
        model: calendario.daysModel

        Item {
            required property int index

            readonly property string etiqueta: (model.subLabel === undefined || model.subLabel === null)
                                               ? "" : String(model.subLabel)

            onEtiquetaChanged: {
                if (etiqueta.length > 0)
                    console.warn("DIA " + index + " número=" + model.dayNumber
                                 + " delMes=" + model.isCurrent
                                 + " etiqueta='" + etiqueta + "'");
            }
        }
    }

    Timer {
        interval: 1800
        running: true
        onTriggered: {
            console.warn("RESUMEN mes='" + calendario.monthName + "' año=" + calendario.year
                         + " pluginsHabilitados=" + JSON.stringify(gestorEventos.enabledPlugins));
            Qt.quit();
        }
    }
}
