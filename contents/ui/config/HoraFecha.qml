/*
 * Página de configuración: hora, fecha e idioma (contenido del reloj).
 *
 * Los formatos usan la sintaxis de Qt (QDateTime):
 *   HH hora 24h   hh hora 12h   mm minuto   ss segundo   AP AM/PM
 *   d día        dddd día completo   MMM mes corto   MMMM mes completo   yyyy año
 * El texto literal va entre comillas simples: d 'de' MMMM
 */

import QtQuick
import QtQuick.Controls as QQC
import QtQuick.Layouts
import org.kde.kirigami as Kirigami

ConfigPageScroll {
    id: pagina

    readonly property string customMarker: "__custom__"

    // Las listas viven aquí (y no dentro del ComboBox) porque en Qt 6.12 leer
    // "comboBox.model" devuelve undefined; así el índice se busca en la fuente.
    readonly property var timePresets: [
        { label: i18n("Automático (según el idioma)"), value: "" },
        { label: "HH:mm", value: "HH:mm" },
        { label: "HH:mm:ss", value: "HH:mm:ss" },
        { label: "hh:mm AP", value: "hh:mm AP" },
        { label: "hh:mm:ss AP", value: "hh:mm:ss AP" },
        { label: i18n("Personalizado…"), value: "__custom__" }
    ]

    readonly property var datePresets: [
        { label: i18n("Automático (según el idioma)"), value: "" },
        { label: "d MMM yyyy", value: "d MMM yyyy" },
        { label: "ddd d MMM", value: "ddd d MMM" },
        { label: "dddd d 'de' MMMM", value: "dddd d 'de' MMMM" },
        { label: "dddd d 'de' MMMM 'de' yyyy", value: "dddd d 'de' MMMM 'de' yyyy" },
        { label: "yyyy-MM-dd", value: "yyyy-MM-dd" },
        { label: i18n("Personalizado…"), value: "__custom__" }
    ]

    function indexOfValue(presets, value) {
        for (let i = 0; i < presets.length; ++i) {
            if (presets[i].value === value)
                return i;
        }
        return presets.length - 1; // "Personalizado…"
    }

    property alias cfg_showSeconds: showSeconds.checked
    property string cfg_timeFormat: ""
    property alias cfg_showDate: showDate.checked
    property string cfg_dateFormat: ""
    property string cfg_localeName: ""
    property alias cfg_useSystemLocale: useSystemLocale.checked

    property alias cfg_hoverShowsDate: hoverShowsDate.checked

    ConfigPageIntro {
        description: i18n("Configura la hora, la fecha y el idioma que muestra el reloj.")
    }

    ConfigPreviewCard {
        title: i18n("Vista previa")
        subtitle: pagina.cfg_hoverShowsDate
                  ? i18n("Pasa el cursor por la vista previa para ver la fecha") : ""

        ConfigClockPreview {
            fuente: pagina
            fechaSiempreVisible: false
        }
    }

    Kirigami.FormLayout {
        Layout.fillWidth: true

        // ------------------------------------------------------------- hora ----

        ConfigSection {
            first: true
            text: i18n("Hora")
        }

        QQC.CheckBox {
            id: showSeconds
            text: i18n("Mostrar segundos")
            Accessible.description: i18n("Incluye los segundos en la hora del panel.")
        }

        QQC.ComboBox {
            id: timePreset
            Kirigami.FormData.label: i18n("Formato de hora:")
            Layout.preferredWidth: Kirigami.Units.gridUnit * 14
            model: pagina.timePresets
            textRole: "label"
            Accessible.name: i18n("Formato de hora")
            onActivated: {
                const value = pagina.timePresets[currentIndex].value;
                if (value !== pagina.customMarker)
                    cfg_timeFormat = value;
                else
                    customTime.forceActiveFocus();
            }
        }

        RowLayout {
            Kirigami.FormData.label: i18n("Hora personalizada:")

            QQC.TextField {
                id: customTime
                Layout.preferredWidth: Kirigami.Units.gridUnit * 14
                placeholderText: "HH:mm:ss"
                text: cfg_timeFormat
                Accessible.name: i18n("Hora personalizada")
                onTextChanged: cfg_timeFormat = text
            }
        }

        QQC.Label {
            Layout.fillWidth: true
            Layout.maximumWidth: Kirigami.Units.gridUnit * 24
            wrapMode: Text.WordWrap
            opacity: 0.8
            font: Kirigami.Theme.smallFont
            text: i18n("Códigos de formato: HH/hh hora, mm minuto, ss segundo, AP AM-PM, dddd día, MMMM mes, yyyy año. El texto entre comillas simples se escribe literal.")
        }

        // ------------------------------------------------------------ fecha ----

        ConfigSection {
            text: i18n("Fecha")
        }

        QQC.CheckBox {
            id: showDate
            enabled: !cfg_hoverShowsDate
            text: i18n("Mostrar la fecha")
            Accessible.description: i18n("Muestra la fecha debajo de la hora. En modo compacto solo aparece al pasar el cursor.")
        }

        QQC.CheckBox {
            id: hoverShowsDate
            text: i18n("Mostrar solo la hora y, al pasar el cursor, la fecha")
            Accessible.description: i18n("El reloj ocupa una sola línea y la fecha sustituye a la hora mientras el cursor está encima.")
            QQC.ToolTip.visible: hovered
            QQC.ToolTip.text: Accessible.description
        }

        QQC.Label {
            visible: cfg_hoverShowsDate
            Layout.fillWidth: true
            Layout.maximumWidth: Kirigami.Units.gridUnit * 24
            wrapMode: Text.WordWrap
            opacity: 0.8
            font: Kirigami.Theme.smallFont
            text: i18n("El modo compacto está activo: el reloj ocupa una sola línea y la fecha solo se ve al pasar el cursor.")
        }

        QQC.ComboBox {
            id: datePreset
            Kirigami.FormData.label: i18n("Formato de fecha:")
            Layout.preferredWidth: Kirigami.Units.gridUnit * 14
            model: pagina.datePresets
            textRole: "label"
            Accessible.name: i18n("Formato de fecha")
            onActivated: {
                const value = pagina.datePresets[currentIndex].value;
                if (value !== pagina.customMarker)
                    cfg_dateFormat = value;
                else
                    customDate.forceActiveFocus();
            }
        }

        RowLayout {
            Kirigami.FormData.label: i18n("Fecha personalizada:")

            QQC.TextField {
                id: customDate
                Layout.preferredWidth: Kirigami.Units.gridUnit * 14
                placeholderText: i18n("dddd d 'de' MMMM")
                text: cfg_dateFormat
                Accessible.name: i18n("Fecha personalizada")
                onTextChanged: cfg_dateFormat = text
            }
        }

        // ----------------------------------------------------------- idioma ----

        ConfigSection {
            text: i18n("Idioma")
        }

        QQC.CheckBox {
            id: useSystemLocale
            text: i18n("Usar el idioma del sistema")
        }

        RowLayout {
            Kirigami.FormData.label: i18n("Idioma personalizado:")
            enabled: !cfg_useSystemLocale

            QQC.TextField {
                id: localeName
                Layout.preferredWidth: Kirigami.Units.gridUnit * 8
                placeholderText: i18n("(automático)")
                text: cfg_localeName
                Accessible.name: i18n("Código de idioma personalizado")
                onTextChanged: cfg_localeName = text
            }
            QQC.Label {
                text: i18n("p. ej. es_MX, en_US")
                opacity: 0.8
            }
        }

        QQC.Label {
            visible: !cfg_useSystemLocale
            Layout.fillWidth: true
            Layout.maximumWidth: Kirigami.Units.gridUnit * 24
            wrapMode: Text.WordWrap
            opacity: 0.8
            font: Kirigami.Theme.smallFont
            text: i18n("El idioma personalizado se aplica a la hora, la fecha, el tooltip y la rejilla propia del calendario. Los festivos siguen dependiendo del país del sistema.")
        }
    }

    Component.onCompleted: {
        timePreset.currentIndex = indexOfValue(timePresets, cfg_timeFormat);
        datePreset.currentIndex = indexOfValue(datePresets, cfg_dateFormat);
    }
}
