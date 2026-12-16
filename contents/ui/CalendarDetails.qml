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

    // Elevación tonal: la tarjeta se separa de la superficie del popup sin
    // divisores ni sombras.
    radius: m3.space16
    color: m3.surfaceContainerHigh
    clip: true

    Column {
        id: contenido

        anchors.fill: parent
        anchors.margins: m3.space16
        spacing: m3.space8

        Text {
            objectName: "tituloDetalles"

            width: contenido.width
            text: tarjeta.titulo
            color: m3.surfaceText
            font: m3.headline
            wrapMode: Text.WordWrap
        }

        Repeater {
            model: tarjeta.hechos

            delegate: RowLayout {
                required property string modelData

                width: contenido.width
                spacing: m3.space8

                Rectangle {
                    Layout.alignment: Qt.AlignTop
                    Layout.topMargin: m3.space4
                    implicitWidth: m3.space4
                    implicitHeight: implicitWidth
                    radius: implicitWidth / 2
                    color: m3.accentText
                }

                Text {
                    Layout.fillWidth: true
                    text: modelData
                    color: m3.surfaceVariantText
                    font: m3.body
                    wrapMode: Text.WordWrap
                }
            }
        }
    }
}
