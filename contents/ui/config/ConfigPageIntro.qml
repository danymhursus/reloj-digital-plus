/*
 * Descripción breve de una página de configuración.
 *
 * El encabezado con el nombre de la categoría lo aporta la página nativa de
 * Kirigami; aquí solo se muestra la descripción bajo él.
 */

import QtQuick
import QtQuick.Controls as QQC
import QtQuick.Layouts
import org.kde.kirigami as Kirigami

ColumnLayout {
    id: intro

    property string description: ""

    Layout.fillWidth: true
    spacing: Kirigami.Units.smallSpacing

    QQC.Label {
        Layout.fillWidth: true
        Layout.maximumWidth: Kirigami.Units.gridUnit * 36
        wrapMode: Text.WordWrap
        font: Kirigami.Theme.smallFont
        text: intro.description
        textFormat: Text.PlainText
    }
}
