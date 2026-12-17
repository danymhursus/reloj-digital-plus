/*
 * Tarjeta seleccionable de una cantidad sugerida.
 *
 * La página decide qué tarjeta está activa y qué ocurre al pulsarla. Este
 * componente solo aporta la presentación accesible y coherente con el tema;
 * no construye URLs ni abre el navegador.
 */

import QtQuick
import QtQuick.Controls as QQC
import QtQuick.Layouts
import org.kde.kirigami as Kirigami

QQC.Button {
    id: tarjeta

    /** Clave que entiende la página: "50", "100", "200" o "libre". */
    property string nivel: ""

    /** Cantidad sin moneda; vacío para la cantidad libre. */
    property string importe: ""

    /** Texto breve que acompaña a la cantidad. */
    property string titulo: ""

    checkable: true
    hoverEnabled: true
    focusPolicy: Qt.StrongFocus
    padding: Kirigami.Units.largeSpacing

    text: (importe.length > 0
           ? i18n("$%1 MXN", importe)
           : i18n("Cantidad libre")) + " — " + titulo
    Accessible.role: Accessible.RadioButton
    Accessible.name: text
    Accessible.checked: checked

    background: Rectangle {
        radius: Kirigami.Units.cornerRadius
        color: tarjeta.checked
               ? Kirigami.Theme.highlightColor
               : Kirigami.Theme.alternateBackgroundColor
        border.width: tarjeta.activeFocus || tarjeta.checked ? 2 : 1
        border.color: tarjeta.checked || tarjeta.activeFocus || tarjeta.hovered
                      ? Kirigami.Theme.highlightColor
                      : Kirigami.Theme.disabledTextColor
    }

    contentItem: ColumnLayout {
        spacing: Kirigami.Units.smallSpacing * 2

        Kirigami.Icon {
            source: tarjeta.checked ? "favorite-favorited" : "favorite"
            implicitWidth: Kirigami.Units.iconSizes.medium
            implicitHeight: Kirigami.Units.iconSizes.medium
            Layout.alignment: Qt.AlignHCenter
            color: tarjeta.checked
                   ? Kirigami.Theme.highlightedTextColor
                   : Kirigami.Theme.textColor
            Accessible.ignored: true
        }

        QQC.Label {
            Layout.fillWidth: true
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.WordWrap
            textFormat: Text.PlainText
            text: tarjeta.importe.length > 0
                  ? i18n("$%1 MXN", tarjeta.importe)
                  : i18n("Cantidad libre")
            font.bold: true
            color: tarjeta.checked
                   ? Kirigami.Theme.highlightedTextColor
                   : Kirigami.Theme.textColor
        }

        QQC.Label {
            Layout.fillWidth: true
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.WordWrap
            textFormat: Text.PlainText
            text: tarjeta.titulo
            font: Kirigami.Theme.smallFont
            opacity: 0.85
            color: tarjeta.checked
                   ? Kirigami.Theme.highlightedTextColor
                   : Kirigami.Theme.textColor
        }
    }
}
