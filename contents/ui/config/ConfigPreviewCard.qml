/*
 * Tarjeta de vista previa de una página de configuración.
 *
 * El contenido que se declare dentro de la tarjeta se coloca debajo de la
 * cabecera en el ColumnLayout interior. Usa los colores y el radio del tema.
 */

import QtQuick
import QtQuick.Controls as QQC
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import "../lib"

Kirigami.ShadowedRectangle {
    id: tarjeta

    property string title: ""
    property string subtitle: ""
    default property alias contentData: contenido.data

    Layout.fillWidth: true
    radius: estilo.previewRadius
    color: Kirigami.Theme.alternateBackgroundColor
    border.width: 0
    shadow.size: 0
    implicitHeight: contenido.implicitHeight + 2 * estilo.cardPadding

    ColumnLayout {
        id: contenido

        anchors.fill: parent
        anchors.margins: estilo.cardPadding
        spacing: estilo.cardSpacing

        RowLayout {
            Layout.fillWidth: true
            spacing: Kirigami.Units.largeSpacing
            visible: tarjeta.title.length > 0 || tarjeta.subtitle.length > 0

            Kirigami.Heading {
                visible: text.length > 0
                level: estilo.headingLevel
                text: tarjeta.title
                wrapMode: Text.WordWrap
            }

            QQC.Label {
                Layout.fillWidth: true
                horizontalAlignment: Text.AlignRight
                elide: Text.ElideRight
                opacity: 0.8
                text: tarjeta.subtitle
                visible: text.length > 0
            }
        }
    }

    ConfigStyle {
        id: estilo
    }
}
