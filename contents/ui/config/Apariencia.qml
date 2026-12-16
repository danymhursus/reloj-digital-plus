/*
 * Página de configuración: tipografía, colores, contorno, alineación y fondo.
 */

import QtQuick
import QtQuick.Controls as QQC
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.kquickcontrols as KQControls
import "../lib"

ConfigPageScroll {
    id: pagina

    property alias cfg_useCustomFont: useCustomFont.checked
    property string cfg_customFontFamily: "Noto Sans"
    property int cfg_fontSize: 14

    // El ajuste automático está en Distribución; aquí solo se lee para
    // deshabilitar el tamaño manual.
    property bool cfg_autoFit: false

    property int cfg_dateFontSizeMode: 0
    property int cfg_dateFontScalePercent: 80
    property int cfg_dateFontSize: 12
    property alias cfg_dateOwnFont: dateOwnFont.checked
    property string cfg_dateFontFamily: "Noto Sans"
    property int cfg_dateFontStyle: 0
    property alias cfg_bold: bold.checked
    property alias cfg_italic: italic.checked
    property double cfg_letterSpacing: 0

    property alias cfg_useThemeTextColor: useThemeColor.checked
    property string cfg_textColor: "#ffffff"
    property alias cfg_outlineEnabled: outlineEnabled.checked
    property string cfg_outlineColor: "#000000"
    property alias cfg_backgroundEnabled: backgroundEnabled.checked
    property string cfg_backgroundColor: "#000000"
    property double cfg_backgroundOpacity: 0.35
    property int cfg_backgroundRadius: 4
    property int cfg_textAlignment: 1

    ConfigPageIntro {
        description: i18n("Tipografía, colores, contorno y fondo del reloj.")
    }

    Kirigami.FormLayout {
        Layout.fillWidth: true

        // ------------------------------------------------ tipografía de la hora --

        Kirigami.Heading {
            Layout.fillWidth: true
            level: 3
            text: i18n("Tipografía de la hora")
            Kirigami.FormData.isSection: true
        }

        QQC.CheckBox {
            id: useCustomFont
            text: i18n("Usar una tipografía distinta a la del tema")
        }

        RowLayout {
            Kirigami.FormData.label: i18n("Tipografía:")
            enabled: cfg_useCustomFont

            FontSelector {
                currentFamily: cfg_customFontFamily
                currentPointSize: cfg_fontSize
                onFontChosen: function (family, pointSize) {
                    if (family.length > 0)
                        cfg_customFontFamily = family;
                    if (pointSize > 0)
                        cfg_fontSize = pointSize;
                }
            }
        }

        RowLayout {
            Kirigami.FormData.label: i18n("Tamaño:")

            QQC.SpinBox {
                id: fontSize
                enabled: !cfg_autoFit
                from: 4
                to: 200
                stepSize: 1
                value: cfg_fontSize
                Accessible.name: i18n("Tamaño de la hora en puntos")
                onValueChanged: cfg_fontSize = value
            }
            QQC.Label {
                text: i18n("pt")
            }
        }

        QQC.Label {
            visible: cfg_autoFit
            Layout.fillWidth: true
            Layout.maximumWidth: Kirigami.Units.gridUnit * 24
            wrapMode: Text.WordWrap
            opacity: 0.8
            font: Kirigami.Theme.smallFont
            text: i18n("El tamaño de la hora se está ajustando automáticamente al panel. Puedes cambiar esa opción en Distribución.")
        }

        RowLayout {
            Kirigami.FormData.label: i18n("Énfasis:")

            QQC.CheckBox {
                id: bold
                text: i18n("Negrita")
            }
            QQC.CheckBox {
                id: italic
                text: i18n("Cursiva")
            }
        }

        // Slider y no SpinBox: en Qt 6.12 el SpinBox solo admite valores enteros.
        RowLayout {
            Kirigami.FormData.label: i18n("Espaciado entre letras:")

            QQC.Slider {
                id: letterSpacing
                Layout.preferredWidth: Kirigami.Units.gridUnit * 12
                from: -5.0
                to: 20.0
                stepSize: 0.5
                value: cfg_letterSpacing
                Accessible.name: i18n("Espaciado entre letras")
                onMoved: cfg_letterSpacing = value
            }
            QQC.Label {
                Layout.minimumWidth: Kirigami.Units.gridUnit * 2
                text: letterSpacing.value.toFixed(1)
            }
        }

        QQC.Label {
            Layout.fillWidth: true
            Layout.maximumWidth: Kirigami.Units.gridUnit * 24
            wrapMode: Text.WordWrap
            opacity: 0.8
            font: Kirigami.Theme.smallFont
            text: i18n("0 = espaciado normal.")
        }

        // ------------------------------------------------ tipografía de la fecha --

        Kirigami.Heading {
            Layout.fillWidth: true
            Layout.topMargin: Kirigami.Units.largeSpacing * 2 + Kirigami.Units.smallSpacing
            level: 3
            text: i18n("Tipografía de la fecha")
            Kirigami.FormData.isSection: true
        }

        QQC.CheckBox {
            id: dateOwnFont
            text: i18n("Tipografía propia para la fecha (distinta a la de la hora)")
        }

        RowLayout {
            Kirigami.FormData.label: i18n("Tipografía de la fecha:")
            enabled: cfg_dateOwnFont

            FontSelector {
                currentFamily: cfg_dateFontFamily
                currentPointSize: cfg_dateFontSize
                onFontChosen: function (family) {
                    if (family.length > 0)
                        cfg_dateFontFamily = family;
                }
            }
        }

        QQC.ComboBox {
            id: dateFontStyle

            Kirigami.FormData.label: i18n("Estilo de la fecha:")
            Layout.preferredWidth: Kirigami.Units.gridUnit * 14
            model: [i18n("Igual que la hora"),
                    i18n("Normal"),
                    i18n("Negrita"),
                    i18n("Cursiva"),
                    i18n("Negrita y cursiva")]
            currentIndex: cfg_dateFontStyle
            Accessible.name: i18n("Estilo de la fecha")
            onActivated: cfg_dateFontStyle = currentIndex
        }

        QQC.ComboBox {
            id: dateFontSizeMode

            Kirigami.FormData.label: i18n("Tamaño de la fecha:")
            Layout.preferredWidth: Kirigami.Units.gridUnit * 13
            model: [i18n("Igual que la hora"),
                    i18n("Proporción de la hora"),
                    i18n("Tamaño fijo")]
            currentIndex: cfg_dateFontSizeMode
            Accessible.name: i18n("Tamaño de la fecha")
            onActivated: cfg_dateFontSizeMode = currentIndex
        }

        RowLayout {
            Kirigami.FormData.label: i18n("Valor:")
            enabled: cfg_dateFontSizeMode !== 0

            QQC.SpinBox {
                id: dateFontScalePercent
                visible: cfg_dateFontSizeMode === 1
                from: 30
                to: 200
                stepSize: 5
                value: cfg_dateFontScalePercent
                Accessible.name: i18n("Proporción de la fecha")
                onValueChanged: cfg_dateFontScalePercent = value
            }
            QQC.SpinBox {
                id: dateFontSize
                visible: cfg_dateFontSizeMode === 2
                from: 4
                to: 200
                stepSize: 1
                value: cfg_dateFontSize
                Accessible.name: i18n("Tamaño fijo de la fecha en puntos")
                onValueChanged: cfg_dateFontSize = value
            }
            QQC.Label {
                text: cfg_dateFontSizeMode === 1 ? i18n("% de la hora") : i18n("pt")
                opacity: 0.8
            }
        }

        QQC.Label {
            Layout.fillWidth: true
            Layout.maximumWidth: Kirigami.Units.gridUnit * 24
            wrapMode: Text.WordWrap
            opacity: 0.8
            font: Kirigami.Theme.smallFont
            text: i18n("Con «Igual que la hora», la fecha usa el mismo tamaño. La proporción escala con la hora (útil con el ajuste automático al panel); el tamaño fijo la deja al margen de ese ajuste.")
        }

        // ---------------------------------------------------------- colores ----

        Kirigami.Heading {
            Layout.fillWidth: true
            Layout.topMargin: Kirigami.Units.largeSpacing * 2 + Kirigami.Units.smallSpacing
            level: 3
            text: i18n("Colores")
            Kirigami.FormData.isSection: true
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

        // -------------------------------------------------------- alineación ----

        Kirigami.Heading {
            Layout.fillWidth: true
            Layout.topMargin: Kirigami.Units.largeSpacing * 2 + Kirigami.Units.smallSpacing
            level: 3
            text: i18n("Alineación")
            Kirigami.FormData.isSection: true
        }

        QQC.ComboBox {
            Kirigami.FormData.label: i18n("Alineación del texto:")
            Layout.preferredWidth: Kirigami.Units.gridUnit * 10
            model: [i18n("Izquierda"), i18n("Centro"), i18n("Derecha")]
            currentIndex: cfg_textAlignment
            Accessible.name: i18n("Alineación del texto")
            onActivated: cfg_textAlignment = currentIndex
        }

        // -------------------------------------------------------------- fondo ---

        Kirigami.Heading {
            Layout.fillWidth: true
            Layout.topMargin: Kirigami.Units.largeSpacing * 2 + Kirigami.Units.smallSpacing
            level: 3
            text: i18n("Fondo")
            Kirigami.FormData.isSection: true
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
