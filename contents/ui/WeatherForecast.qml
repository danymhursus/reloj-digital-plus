/*
 * Pronóstico meteorológico compacto de los próximos tres días.
 *
 * No consulta la red ni crea su propio proveedor: recibe la instancia única de
 * WeatherProvider que ya usa el reloj. La fecha seleccionada del calendario no
 * participa en este bloque.
 */

import QtQuick
import QtQuick.Controls as QQC
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import "lib"

Item {
    id: pronostico

    objectName: "pronosticoClima"

    property var weather: null
    property string localeName: ""

    readonly property var loc: Qt.locale(String(pronostico.localeName || "").trim().length > 0
                                          ? pronostico.localeName : Qt.locale().name)
    readonly property var dias: weather && weather.forecast
                                  ? weather.forecast.slice(0, 3) : []
    readonly property bool visibleBlock: weather !== null && weather.enabled
    readonly property bool conUbicacion: weather !== null && weather.hasLocation
    /** El proveedor guarda la etiqueta completa «ciudad, región, país». */
    readonly property string ciudad: {
        if (!weather)
            return "";
        const nombre = String(weather.locationName || "").trim();
        const coma = nombre.indexOf(",");
        return (coma >= 0 ? nombre.slice(0, coma) : nombre).trim();
    }
    readonly property bool cargando: weather !== null && weather.loading
    readonly property bool actualizado: weather !== null
                                         && weather.updatedAt instanceof Date
                                         && weather.updatedAt.getTime() > 0
    readonly property bool datosObsoletos: weather !== null
                                           && String(weather.errorCode || "").length > 0
    readonly property string horaActualizacion: actualizado
        ? loc.toString(weather.updatedAt, loc.timeFormat(Locale.ShortFormat)) : ""
    readonly property string estado: {
        if (!weather || !weather.enabled || !weather.hasLocation)
            return "";
        if (weather.hasForecast)
            return "";
        if (weather.loading)
            return i18n("Cargando…");
        return i18n("Pronóstico no disponible");
    }
    readonly property bool mostrarAviso: datosObsoletos && actualizado
        && (weather.hasData || weather.hasForecast)

    visible: visibleBlock
    implicitHeight: contenido.implicitHeight + 2 * m3.space8
    Layout.fillWidth: true

    Material3 {
        id: m3
    }

    ColumnLayout {
        id: contenido

        anchors.fill: parent
        anchors.leftMargin: m3.space16
        anchors.rightMargin: m3.space16
        anchors.bottomMargin: m3.space16
        anchors.topMargin: 0
        spacing: m3.space4

        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 1
            Layout.bottomMargin: m3.space4
            color: m3.surfaceVariantText
            opacity: 0.3
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: m3.space8

            QQC.Label {
                objectName: "ubicacionPronostico"
                Layout.fillWidth: true
                visible: weather !== null
                textFormat: Text.PlainText
                text: conUbicacion && ciudad.length > 0
                      ? ciudad
                      : i18n("Sin ubicación configurada")
                color: m3.surfaceVariantText
                font: m3.label
                elide: Text.ElideRight
                maximumLineCount: 1
            }

            QQC.Label {
                objectName: "unidadPronostico"
                visible: weather !== null && String(weather.unitSuffix || "").length > 0
                textFormat: Text.PlainText
                text: weather ? String(weather.unitSuffix) : ""
                color: m3.surfaceVariantText
                font: m3.label
            }
        }

        QQC.Label {
            objectName: "estadoPronostico"
            Layout.fillWidth: true
            visible: estado.length > 0
            textFormat: Text.PlainText
            text: estado
            color: m3.surfaceVariantText
            font: m3.body
            wrapMode: Text.WordWrap
        }

        ColumnLayout {
            Layout.fillWidth: true
            visible: dias.length > 0
            spacing: m3.space4

            Repeater {
                model: pronostico.dias

                delegate: RowLayout {
                    required property var modelData

                    Layout.fillWidth: true
                    Layout.preferredHeight: m3.space32
                    spacing: m3.space8

                    QQC.Label {
                        objectName: "diaPronostico"
                        Layout.preferredWidth: Kirigami.Units.gridUnit * 3
                        textFormat: Text.PlainText
                        text: pronostico.loc.toString(modelData.date, "ddd d")
                        color: m3.surfaceText
                        font: m3.label
                        elide: Text.ElideRight
                    }

                    WeatherView {
                        condition: String(modelData.condition || "unavailable")
                        isDay: true
                        showIcon: true
                        showTemperature: false
                        showDescription: false
                        hasData: true
                        loading: false
                        compact: true
                        iconSizeMode: 4
                        customIconSize: 26
                        Layout.preferredWidth: 26
                        Layout.preferredHeight: 26
                        Layout.alignment: Qt.AlignVCenter
                        Accessible.ignored: true
                    }

                    Item {
                        Layout.fillWidth: true
                    }

                    QQC.Label {
                        objectName: "maxPronostico"
                        Layout.preferredWidth: m3.space32
                        horizontalAlignment: Text.AlignRight
                        textFormat: Text.PlainText
                        text: Math.round(Number(modelData.maxTemperature)) + "°"
                        color: m3.surfaceText
                        font: m3.labelLarge
                    }

                    QQC.Label {
                        objectName: "minPronostico"
                        Layout.preferredWidth: m3.space32
                        horizontalAlignment: Text.AlignRight
                        textFormat: Text.PlainText
                        text: Math.round(Number(modelData.minTemperature)) + "°"
                        color: m3.surfaceVariantText
                        font: m3.label
                    }
                }
            }
        }

        QQC.Label {
            objectName: "actualizacionPronostico"
            Layout.fillWidth: true
            visible: mostrarAviso
            textFormat: Text.PlainText
            text: mostrarAviso
                  ? i18n("Sin actualizar · %1", horaActualizacion)
                  : ""
            color: m3.surfaceVariantText
            font: m3.label
            opacity: 0.7
        }
    }
}
