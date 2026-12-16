/*
 * Reloj Digital+ — representación visual del clima.
 *
 * Este componente no hace peticiones: recibe los datos ya resueltos por
 * WeatherProvider y decide icono, tamaño, color y textos. La misma vista se usa
 * en el panel, en el escritorio y en la vista previa de la configuración.
 */

import QtQuick
import QtQuick.Controls as QQC
import QtQuick.Layouts
import org.kde.kirigami as Kirigami

Item {
    id: vista

    /** Condición normalizada por el proveedor. */
    property string condition: "unavailable"
    property bool isDay: true
    property string temperatureText: "--"

    /** Opciones visuales de la configuración. */
    property bool showIcon: true
    property bool showTemperature: true
    property bool showDescription: false
    property int iconSizeMode: 0
    property int customIconSize: 24
    property int iconStyle: 0

    /** En paneles se oculta la descripción para no recortar el bloque. */
    property bool compact: false

    /** Estado de la petición. */
    property bool loading: false
    property bool hasData: false

    // 0 = predeterminado, 1 = a color, 2 = monocromático.
    readonly property bool monochrome: iconStyle === 2

    readonly property bool descriptionVisible: showDescription && !compact

    readonly property string conditionLabel: {
        if (!hasData) {
            if (loading)
                return i18n("Cargando…");
            return i18n("Información no disponible");
        }

        switch (condition) {
        case "clear":
            return i18n("Despejado");
        case "partly-cloudy":
            return i18n("Parcialmente nublado");
        case "overcast":
            return i18n("Nublado");
        case "fog":
            return i18n("Niebla");
        case "light-rain":
            return i18n("Lluvia ligera");
        case "heavy-rain":
            return i18n("Lluvia intensa");
        case "snow":
            return i18n("Nieve");
        case "thunderstorm":
            return i18n("Tormenta eléctrica");
        default:
            return i18n("Información no disponible");
        }
    }

    /** Nombre principal y alternativa del icono según la condición. */
    readonly property var iconPair: {
        switch (condition) {
        case "clear":
            return isDay ? ["weather-clear", "weather-none-available"]
                         : ["weather-clear-night", "weather-clear"];
        case "partly-cloudy":
            return isDay ? ["weather-few-clouds", "weather-clouds"]
                         : ["weather-few-clouds-night", "weather-few-clouds"];
        case "overcast":
            return ["weather-overcast", "weather-clouds"];
        case "fog":
            return ["weather-fog", "weather-none-available"];
        case "light-rain":
            return ["weather-showers-scattered", "weather-showers"];
        case "heavy-rain":
            return ["weather-showers", "weather-showers-scattered"];
        case "snow":
            return ["weather-snow", "weather-none-available"];
        case "thunderstorm":
            return ["weather-storm", "weather-showers"];
        default:
            return ["weather-none-available", "dialog-information"];
        }
    }

    readonly property string iconSource: monochrome
                                          ? iconPair[0] + "-symbolic"
                                          : iconPair[0]
    readonly property string iconFallback: monochrome ? iconPair[0] : iconPair[1]

    /** Tamaño efectivo del icono; «automático» depende de si es panel o escritorio. */
    readonly property int iconPixels: {
        switch (iconSizeMode) {
        case 1:
            return Kirigami.Units.iconSizes.small;
        case 2:
            return Kirigami.Units.iconSizes.medium;
        case 3:
            return Kirigami.Units.iconSizes.large;
        case 4:
            return Math.max(8, Math.min(256, Math.round(customIconSize)));
        default:
            return compact ? Kirigami.Units.iconSizes.smallMedium
                           : Kirigami.Units.iconSizes.medium;
        }
    }

    readonly property bool _iconLoading: showIcon && loading && !hasData
    readonly property bool _iconVisible: showIcon && !(loading && !hasData)
    readonly property bool _textVisible: showTemperature || descriptionVisible

    implicitWidth: contenido.implicitWidth
    implicitHeight: contenido.implicitHeight

    Accessible.role: Accessible.StaticText
    Accessible.name: {
        if (loading && !hasData)
            return i18n("Cargando información del clima");
        if (!hasData)
            return i18n("Información meteorológica no disponible");
        return i18n("Clima: %1, %2", temperatureText, conditionLabel);
    }

    RowLayout {
        id: contenido
        anchors.centerIn: parent
        spacing: Kirigami.Units.largeSpacing

        QQC.BusyIndicator {
            visible: vista._iconLoading
            running: visible
            Layout.preferredWidth: vista.iconPixels
            Layout.preferredHeight: vista.iconPixels
            Layout.alignment: Qt.AlignVCenter
        }

        Kirigami.Icon {
            id: icono
            objectName: "iconoClima"
            visible: vista._iconVisible
            source: vista.iconSource
            fallback: vista.iconFallback
            isMask: vista.monochrome
            color: vista.monochrome ? Kirigami.Theme.textColor : "transparent"
            Layout.preferredWidth: vista.iconPixels
            Layout.preferredHeight: vista.iconPixels
            Layout.alignment: Qt.AlignVCenter
        }

        ColumnLayout {
            visible: vista._textVisible
            spacing: 0
            Layout.alignment: Qt.AlignVCenter

            QQC.Label {
                visible: vista.showTemperature
                text: vista.temperatureText
                color: Kirigami.Theme.textColor
                font.family: Kirigami.Theme.defaultFont.family
                font.pointSize: Kirigami.Theme.defaultFont.pointSize
                font.weight: Font.Medium
            }

            QQC.Label {
                visible: vista.descriptionVisible
                text: vista.conditionLabel
                color: Kirigami.Theme.textColor
                font: Kirigami.Theme.smallFont
            }
        }
    }
}
