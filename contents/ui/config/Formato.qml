/*
 * Página de configuración: formato de hora, fecha e idioma.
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

Kirigami.FormLayout {
    Layout.fillWidth: true

    readonly property string customMarker: "__custom__"

    // Las listas viven aquí (y no dentro del ComboBox) porque en Qt 6.12 leer
    // "comboBox.model" devuelve undefined; así el índice se busca en la fuente.
    readonly property var timePresets: [
        { label: i18n("Automático (idioma del sistema)"), value: "" },
        { label: "HH:mm", value: "HH:mm" },
        { label: "HH:mm:ss", value: "HH:mm:ss" },
        { label: "hh:mm AP", value: "hh:mm AP" },
        { label: "hh:mm:ss AP", value: "hh:mm:ss AP" },
        { label: i18n("Personalizado…"), value: "__custom__" }
    ]

    readonly property var datePresets: [
        { label: i18n("Automático (idioma del sistema)"), value: "" },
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
    property alias cfg_hoverShowsDate: hoverShowsDate.checked
    property int cfg_dateFitMode: 0
    property string cfg_dateFormat: ""
    property string cfg_localeName: ""
    property alias cfg_useSystemLocale: useSystemLocale.checked

    // --------------------------------------------------------------- hora ----

    // Un poco de aire entre el borde de la ventana y el primer texto.
    Item {
        Layout.preferredHeight: Kirigami.Units.smallSpacing
    }

    QQC.CheckBox {
        id: showSeconds
        text: i18n("Mostrar segundos")
    }

    QQC.ComboBox {
        id: timePreset
        Kirigami.FormData.label: i18n("Formato de hora:")
        Layout.preferredWidth: Kirigami.Units.gridUnit * 14
        model: timePresets
        textRole: "label"
        onActivated: {
            const value = timePresets[currentIndex].value;
            if (value !== customMarker)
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
            onTextChanged: cfg_timeFormat = text
        }
    }

    // -------------------------------------------------------------- fecha ----

    QQC.CheckBox {
        id: hoverShowsDate
        text: i18n("Modo compacto: mostrar solo la hora y, al pasar el cursor, la fecha")
    }

    QQC.Label {
        visible: cfg_hoverShowsDate
        Layout.fillWidth: true
        Layout.maximumWidth: Kirigami.Units.gridUnit * 22
        wrapMode: Text.WordWrap
        opacity: 0.7
        font: Kirigami.Theme.smallFont
        text: i18n("El reloj ocupa una sola línea: se muestra la hora y, al pasar el cursor por encima, únicamente la fecha. La fecha usa el formato de abajo. La casilla «Mostrar la fecha» no se aplica en este modo.")
    }

    QQC.ComboBox {
        id: dateFitMode

        Kirigami.FormData.label: i18n("Si la fecha no cabe:")
        Layout.preferredWidth: Kirigami.Units.gridUnit * 15
        model: [i18n("Desplazarla en horizontal"),
                i18n("Encogerla para que quepa"),
                i18n("Repartirla en dos líneas")]
        currentIndex: cfg_dateFitMode
        onActivated: cfg_dateFitMode = currentIndex
    }

    QQC.Label {
        Layout.fillWidth: true
        Layout.maximumWidth: Kirigami.Units.gridUnit * 22
        wrapMode: Text.WordWrap
        opacity: 0.7
        font: Kirigami.Theme.smallFont
        text: i18n("Con «Mostrar la fecha» activado y el desplazamiento elegido, se reserva el ancho de la línea más larga, porque la fecha está siempre a la vista. Si eliges encoger o repartir, el ancho lo fija la hora y la fecha se adapta a él.")
    }

    QQC.CheckBox {
        id: showDate
        enabled: !cfg_hoverShowsDate
        text: i18n("Mostrar la fecha")
    }

    QQC.ComboBox {
        id: datePreset
        Kirigami.FormData.label: i18n("Formato de fecha:")
        Layout.preferredWidth: Kirigami.Units.gridUnit * 14
        model: datePresets
        textRole: "label"
        onActivated: {
            const value = datePresets[currentIndex].value;
            if (value !== customMarker)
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
            onTextChanged: cfg_dateFormat = text
        }
    }

    // ------------------------------------------------------------- idioma ----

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
            onTextChanged: cfg_localeName = text
        }
        QQC.Label {
            text: i18n("p. ej. es_MX, en_US")
            opacity: 0.7
        }
    }

    QQC.Label {
        visible: !cfg_useSystemLocale
        Layout.fillWidth: true
        Layout.maximumWidth: Kirigami.Units.gridUnit * 22
        wrapMode: Text.WordWrap
        opacity: 0.7
        font: Kirigami.Theme.smallFont
        text: i18n("El idioma personalizado se aplica a la hora, la fecha, el tooltip y la rejilla propia del calendario. Los festivos siguen dependiendo del país del sistema.")
    }

    QQC.Label {
        Layout.fillWidth: true
        Layout.maximumWidth: Kirigami.Units.gridUnit * 22
        wrapMode: Text.WordWrap
        opacity: 0.7
        font: Kirigami.Theme.smallFont
        text: i18n("Códigos de formato: HH/hh hora, mm minuto, ss segundo, AP AM-PM, dddd día, MMMM mes, yyyy año. El texto entre comillas simples se escribe literal.")
    }

    Component.onCompleted: {
        timePreset.currentIndex = indexOfValue(timePresets, cfg_timeFormat);
        datePreset.currentIndex = indexOfValue(datePresets, cfg_dateFormat);
    }
}
