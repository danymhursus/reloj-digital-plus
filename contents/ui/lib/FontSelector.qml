/*
 * Selector de tipografía: botón + FontDialog nativo de Qt.
 * Emite la familia y el tamaño elegidos; no escribe la configuración él mismo.
 */

import QtQuick
import QtQuick.Controls as QQC
import QtQuick.Dialogs

QQC.Button {
    id: selector

    property string currentFamily: ""
    property int currentPointSize: 0

    signal fontChosen(string family, int pointSize)

    text: selector.currentFamily.length > 0
          ? i18n("Cambiar tipografía (%1)", selector.currentFamily)
          : i18n("Elegir tipografía…")

    onClicked: fontDialog.open()

    FontDialog {
        id: fontDialog
        title: i18n("Seleccionar tipografía")
        onAccepted: {
            const f = selectedFont;
            selector.fontChosen(f.family, f.pointSize);
        }
    }
}
