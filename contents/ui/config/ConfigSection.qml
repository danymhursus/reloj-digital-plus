/*
 * Encabezado de sección de una página de configuración.
 *
 * Mantiene el mismo nivel, separación y comportamiento dentro de FormLayout.
 * La primera sección de cada página no lleva el margen superior extra.
 */

import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import "../lib"

Kirigami.Heading {
    id: seccion

    property bool first: false

    Layout.fillWidth: true
    Layout.topMargin: seccion.first ? 0 : estilo.sectionSpacing
    level: estilo.headingLevel
    wrapMode: Text.WordWrap
    Kirigami.FormData.isSection: true

    ConfigStyle {
        id: estilo
    }
}
