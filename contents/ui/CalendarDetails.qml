/*
 * Tarjeta con los detalles del día elegido en el calendario.
 *
 * Sigue la estética de Material 3: superficie tonal, esquinas redondeadas,
 * título con más énfasis y una lista con puntos de color primario. Los textos
 * y las efemérides se los pasa CalendarPopup ya resueltos.
 */

import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import "lib"

Rectangle {
    id: tarjeta

    property string titulo: ""
    property var hechos: []

    Material3 {
        id: m3
    }

    radius: Kirigami.Units.gridUnit * 0.9
    color: m3.surfaceContainerLow
    border.width: 1
    border.color: m3.outlineVariant
    clip: true

    Column {
        id: contenido

        anchors.fill: parent
        anchors.margins: Math.round(Kirigami.Units.gridUnit * 0.75)
        spacing: Math.round(Kirigami.Units.gridUnit * 0.55)

        Text {
            objectName: "tituloDetalles"

            width: contenido.width
            text: tarjeta.titulo
            color: m3.surfaceText
            font.family: Kirigami.Theme.defaultFont.family
            font.pixelSize: Math.round(Kirigami.Theme.defaultFont.pixelSize * 1.15)
            font.weight: Font.Medium
            wrapMode: Text.WordWrap
        }

        Repeater {
            model: tarjeta.hechos

            delegate: RowLayout {
                required property string modelData

                width: contenido.width
                spacing: Kirigami.Units.smallSpacing

                Rectangle {
                    Layout.alignment: Qt.AlignTop
                    Layout.topMargin: Math.round(Kirigami.Theme.defaultFont.pixelSize * 0.35)
                    implicitWidth: Math.max(4, Math.round(Kirigami.Units.gridUnit * 0.22))
                    implicitHeight: implicitWidth
                    radius: implicitWidth / 2
                    color: m3.accentText
                }

                Text {
                    Layout.fillWidth: true
                    text: modelData
                    color: m3.surfaceVariantText
                    font: Kirigami.Theme.defaultFont
                    wrapMode: Text.WordWrap
                }
            }
        }
    }
}
