/*
 * Página de configuración: tipografía de la hora y de la fecha.
 */

import QtQuick
import QtQuick.Controls as QQC
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import "../lib"

ConfigPageScroll {
    id: pagina

    property alias cfg_useCustomFont: useCustomFont.checked
    property string cfg_customFontFamily: "Noto Sans"
    property int cfg_fontSize: 14

    property alias cfg_autoFit: autoFit.checked

    property int cfg_dateFontSizeMode: 0
    property int cfg_dateFontScalePercent: 80
    property int cfg_dateFontSize: 12
    property alias cfg_dateOwnFont: dateOwnFont.checked
    property string cfg_dateFontFamily: "Noto Sans"
    property int cfg_dateFontStyle: 0
    property alias cfg_bold: bold.checked
    property alias cfg_italic: italic.checked
    property double cfg_letterSpacing: 0

    ConfigPageIntro {
        description: i18n("Tipografía de la hora y de la fecha.")
    }

    ConfigPreviewCard {
        title: i18n("Vista previa")

        ConfigClockPreview {
            fuente: pagina
            fechaSiempreVisible: true
            usarAutoAjuste: true
        }
    }

    Kirigami.FormLayout {
        Layout.fillWidth: true

        // ------------------------------------------------ tipografía de la hora --

        ConfigSection {
            first: true
            text: i18n("Tipografía de la hora")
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

        QQC.CheckBox {
            id: autoFit
            text: i18n("Ajustar el tamaño automáticamente al grosor del panel")
            Accessible.description: i18n("Calcula el tamaño de la letra según el alto disponible del panel.")
            QQC.ToolTip.visible: hovered
            QQC.ToolTip.text: Accessible.description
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
            text: i18n("El tamaño de la hora se ajusta automáticamente al panel; el tamaño manual queda deshabilitado.")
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

        ConfigSection {
            text: i18n("Tipografía de la fecha")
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
    }
}
