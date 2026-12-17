/*
 * Página de configuración: colores, contorno y fondo del reloj.
 */

import QtQuick
import QtQuick.Controls as QQC
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.kquickcontrols as KQControls

ConfigPageScroll {
    id: pagina

    property alias cfg_useThemeTextColor: useThemeColor.checked
    property string cfg_textColor: "#ffffff"
    property alias cfg_outlineEnabled: outlineEnabled.checked
    property string cfg_outlineColor: "#000000"
    property alias cfg_backgroundEnabled: backgroundEnabled.checked
    property string cfg_backgroundColor: "#000000"
    property double cfg_backgroundOpacity: 0.35
    property int cfg_backgroundRadius: 4

    ConfigPageIntro {
        description: i18n("Colores, contorno y fondo del reloj.")
    }

    ConfigPreviewCard {
        title: i18n("Vista previa")

        ConfigClockPreview {
            fuente: pagina
            fechaSiempreVisible: true
        }
    }

    Kirigami.FormLayout {
        Layout.fillWidth: true

        // ---------------------------------------------------------- colores ----

        ConfigSection {
            first: true
            text: i18n("Colores")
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
                opacity: 0.8
            }
        }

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
                opacity: 0.8
            }
        }

        // -------------------------------------------------------------- fondo ---

        ConfigSection {
            text: i18n("Fondo")
        }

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
                opacity: 0.8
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
                Accessible.name: i18n("Opacidad del fondo")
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
                Accessible.name: i18n("Redondeo del fondo en píxeles")
                onValueChanged: cfg_backgroundRadius = value
            }
            QQC.Label {
                text: i18n("px")
            }
        }
    }
}
