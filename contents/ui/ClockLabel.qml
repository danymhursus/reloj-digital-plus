/*
 * Etiqueta del reloj: un Text con todo el estilo aplicado.
 *
 * Es un componente puramente presentacional: no conoce Plasma. ClockView le pasa
 * la configuración del applet y todos los valores de tipografía y color ya
 * resueltos, así que sirve lo mismo para la hora que para la fecha (que pueden
 * tener tipografía distinta) y se puede probar de forma aislada.
 */

import QtQuick
import QtQuick.Layouts

Text {
    id: label

    /** Configuración del applet (la inyecta ClockView). */
    property var cfg

    // Tipografía, ya resuelta por quien la usa.
    property real pointSize: 14
    property string fontFamily: ""
    property bool bold: false
    property bool italic: false
    property real letterSpacing: 0
    property color textColor: "white"

    // Sin configuración los bindings no se rompen: quedan valores neutros.
    readonly property var c: label.cfg || ({})

    color: label.textColor
    font.family: label.fontFamily
    font.pointSize: label.pointSize
    font.bold: label.bold
    font.italic: label.italic
    font.letterSpacing: label.letterSpacing

    style: label.c.outlineEnabled ? Text.Outline : Text.Normal
    styleColor: label.c.outlineColor

    textFormat: Text.PlainText
    renderType: Text.QtRendering

    horizontalAlignment: label.c.textAlignment === 0 ? Text.AlignLeft
                       : label.c.textAlignment === 2 ? Text.AlignRight
                                                       : Text.AlignHCenter

    Layout.alignment: Qt.AlignHCenter
}
