/*
 * Donaciones.
 *
 * El «Acerca de» del widget lo pone Plasma solo, a partir del metadata.json
 * (nombre, versión, autor, copyright y licencia). Esta pestaña existe solo para
 * la donación, y así no se duplica la información.
 */

import QtQuick
import QtQuick.Controls as QQC
import QtQuick.Layouts
import org.kde.kirigami as Kirigami

ColumnLayout {
    id: pagina

    readonly property string autor: "Daniel Miranda"
    readonly property string anio: "2026"

    // TODO: poner aquí la página de donaciones propia antes de publicar.
    readonly property string urlDonacion: "https://www.buymeacoffee.com/TUUSUARIO"

    spacing: Kirigami.Units.largeSpacing

    // Un poco de aire entre el borde de la ventana y el primer texto.
    Item {
        Layout.preferredHeight: Kirigami.Units.smallSpacing
    }

    QQC.Label {
        Layout.fillWidth: true
        Layout.maximumWidth: Kirigami.Units.gridUnit * 26
        wrapMode: Text.WordWrap
        // Dos puntos más que la fuente normal: se veía pequeño.
        font.pointSize: Kirigami.Theme.defaultFont.pointSize + 2
        text: i18n("Si este reloj te resulta útil, puedes invitarme un café. Es opcional: el programa es libre y gratuito, y seguirá siéndolo.")
    }

    QQC.Button {
        Layout.topMargin: Kirigami.Units.smallSpacing
        Layout.bottomMargin: Kirigami.Units.smallSpacing
        text: i18n("Invítame a un café")
        icon.name: "emblem-favorite"
        onClicked: Qt.openUrlExternally(pagina.urlDonacion)
    }

    QQC.Label {
        Layout.fillWidth: true
        Layout.maximumWidth: Kirigami.Units.gridUnit * 26
        wrapMode: Text.WordWrap
        // Un punto más que la letra pequeña, y sin apretar.
        font.pointSize: Kirigami.Theme.defaultFont.pointSize
        opacity: 0.8
        text: i18n("También ayuda una valoración o un comentario en la página del widget. La autoría y la licencia están en «Acerca de».")
    }

    Item {
        Layout.fillHeight: true
    }
}
