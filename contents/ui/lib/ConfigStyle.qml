/*
 * Métricas compartidas de las páginas de configuración.
 *
 * Los valores salen de Kirigami.Units y de Kirigami.Theme; las páginas y los
 * componentes de vista previa no deben introducir colores ni medidas rígidas.
 */

import QtQuick
import org.kde.kirigami as Kirigami

QtObject {
    readonly property real pageMargin: Kirigami.Units.largeSpacing * 2
    readonly property real pageSpacing: Kirigami.Units.largeSpacing * 3
    readonly property real sectionSpacing: Kirigami.Units.largeSpacing * 2
                   + Kirigami.Units.smallSpacing
    readonly property real cardPadding: Kirigami.Units.largeSpacing * 2
    readonly property real cardSpacing: Kirigami.Units.smallSpacing
    readonly property real introMaxWidth: Kirigami.Units.gridUnit * 36
    readonly property int previewRadius: Kirigami.Units.cornerRadius
    readonly property real previewMinHeight: Kirigami.Units.gridUnit * 3
    readonly property int headingLevel: 3
}
