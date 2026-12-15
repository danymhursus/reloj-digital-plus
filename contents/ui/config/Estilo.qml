/*
 * Página de configuración: colores, contorno, fondo y alineación.
 */

import QtQuick
import QtQuick.Controls as QQC
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.kquickcontrols as KQControls

Kirigami.FormLayout {
    Layout.fillWidth: true

    property alias cfg_useThemeTextColor: useThemeColor.checked
    property string cfg_textColor: "#ffffff"
    property alias cfg_outlineEnabled: outlineEnabled.checked
    property string cfg_outlineColor: "#000000"
    property alias cfg_backgroundEnabled: backgroundEnabled.checked
    property string cfg_backgroundColor: "#000000"
    property double cfg_backgroundOpacity: 0.35
    property int cfg_backgroundRadius: 4
    property int cfg_textAlignment: 1

    // -------------------------------------------------------- color de texto ----

    // Un poco de aire entre el borde de la ventana y el primer texto.
    Item {
        Layout.preferredHeight: Kirigami.Units.smallSpacing
    }

    QQC.CheckBox {
        id: useThemeColor
        text: i18n("Usar el color de texto del tema")
    }

    RowLayout {
        Kirigami.FormData.label: i18n("Color de texto:")
        enabled: !cfg_useThemeTextColor

        KQControls.ColorButton {
            id: textColorButton
            color: cfg_textColor
            showAlphaChannel: false
            dialogTitle: i18n("Color del texto")
            onColorChanged: cfg_textColor = color.toString()
        }
        QQC.Label {
            text: textColorButton.color.toString()
            opacity: 0.7
        }
    }

    // ------------------------------------------------------------- contorno ----

    QQC.CheckBox {
        id: outlineEnabled
        text: i18n("Contorno alrededor del texto (mejora la lectura sobre fondos claros u oscuros)")
    }

    RowLayout {
        Kirigami.FormData.label: i18n("Color del contorno:")
        enabled: cfg_outlineEnabled

        KQControls.ColorButton {
            id: outlineColorButton
            color: cfg_outlineColor
            showAlphaChannel: false
            dialogTitle: i18n("Color del contorno")
            onColorChanged: cfg_outlineColor = color.toString()
        }
        QQC.Label {
            text: outlineColorButton.color.toString()
            opacity: 0.7
        }
    }

    // ------------------------------------------------------------ alineación ----

    QQC.ComboBox {
        Kirigami.FormData.label: i18n("Alineación del texto:")
        Layout.preferredWidth: Kirigami.Units.gridUnit * 10
        model: [i18n("Izquierda"), i18n("Centro"), i18n("Derecha")]
        currentIndex: cfg_textAlignment
        onActivated: cfg_textAlignment = currentIndex
    }

    // ----------------------------------------------------------------- fondo ----

    QQC.CheckBox {
        id: backgroundEnabled
        text: i18n("Dibujar un fondo detrás del reloj")
    }

    RowLayout {
        Kirigami.FormData.label: i18n("Color del fondo:")
        enabled: cfg_backgroundEnabled

        KQControls.ColorButton {
            id: backgroundColorButton
            color: cfg_backgroundColor
            showAlphaChannel: false
            dialogTitle: i18n("Color del fondo")
            onColorChanged: cfg_backgroundColor = color.toString()
        }
        QQC.Label {
            text: backgroundColorButton.color.toString()
            opacity: 0.7
        }
    }

    RowLayout {
        Kirigami.FormData.label: i18n("Opacidad del fondo:")
        enabled: cfg_backgroundEnabled

        QQC.Slider {
            id: backgroundOpacity
            Layout.preferredWidth: Kirigami.Units.gridUnit * 12
            from: 0.0
            to: 1.0
            stepSize: 0.05
            value: cfg_backgroundOpacity
            onMoved: cfg_backgroundOpacity = value
        }
        QQC.Label {
            text: Math.round(backgroundOpacity.value * 100) + " %"
        }
    }

    RowLayout {
        Kirigami.FormData.label: i18n("Redondeo del fondo:")
        enabled: cfg_backgroundEnabled

        QQC.SpinBox {
            id: backgroundRadius
            from: 0
            to: 40
            stepSize: 1
            value: cfg_backgroundRadius
            onValueChanged: cfg_backgroundRadius = value
        }
        QQC.Label {
            text: i18n("px")
        }
    }
}
