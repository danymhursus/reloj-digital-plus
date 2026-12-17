/*
 * Reloj Digital+ — representación principal del widget.
 *
 * Compone el reloj y, si está activado, el bloque de clima. Mantiene la lógica
 * de interacción (clic izquierdo/central y hover) en un único punto para que
 * funcione igual sobre el reloj que sobre el clima.
 *
 * En paneles verticales el contenido gira 90° y las dimensiones se intercambian:
 * así el reloj conserva el ajuste automático respecto al grosor del panel.
 */

import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami

Item {
    id: root

    /** Configuración del applet; inyectable en pruebas. */
    property var cfg: ({})

    /** true cuando el panel es vertical; `compact` es true en cualquier panel. */
    property bool verticalPanel: false
    property bool compact: true

    /** false en el popup; aquí no se usa, pero mantiene el contrato de ClockView. */
    property bool autoFitEnabled: true

    signal activated()
    signal calendarRequested()

    readonly property bool vertical: verticalPanel

    function numero(valor, porDefecto) {
        const n = Number(valor);
        return isNaN(n) ? porDefecto : n;
    }

    readonly property bool weatherEnabled: cfg.weatherEnabled === true
    readonly property bool weatherShowIcon: cfg.weatherShowIcon !== false
    readonly property bool weatherShowTemperature: cfg.weatherShowTemperature !== false
    readonly property bool weatherShowDescription: cfg.weatherShowDescription === true
    readonly property bool weatherConfigured: weatherEnabled
                                                && String(cfg.weatherLocationName || "").trim().length > 0
    readonly property bool weatherVisible: weatherConfigured
                                           && (weatherShowIcon || weatherShowTemperature
                                               || (weatherShowDescription && !compact))
    readonly property bool weatherFirst: numero(cfg.weatherIconPosition, 0) !== 1

    /** Instancia única del clima, compartida con el calendario emergente. */
    readonly property var weatherProvider: clima

    /**
     * Resumen para el tooltip del applet. El tooltip es una superficie
     * secundaria: aquí sí se puede mostrar la condición aunque en el panel se
     * haya ocultado la descripción por falta de espacio.
     */
    readonly property string weatherTooltip: {
        if (!weatherEnabled || !weatherConfigured)
            return "";
        if (clima.loading && !clima.hasData)
            return i18n("Clima: cargando…");
        if (clima.errorCode.length > 0 && !clima.hasData)
            return i18n("Clima: información no disponible");
        if (clima.hasData) {
            const resumen = i18n("Clima: %1, %2", clima.temperatureText, climaView.conditionLabel);
            return clima.errorCode.length > 0 ? i18n("%1 (sin actualizar)", resumen) : resumen;
        }
        return "";
    }

    implicitWidth: root.vertical ? contenido.implicitHeight : contenido.implicitWidth
    implicitHeight: root.vertical ? contenido.implicitWidth : contenido.implicitHeight

    Layout.preferredWidth: root.vertical ? -1 : root.implicitWidth
    Layout.minimumWidth: root.vertical ? -1 : root.implicitWidth
    Layout.preferredHeight: root.vertical
                            ? root.implicitHeight
                            : (root.compact ? -1 : root.implicitHeight)
    Layout.minimumHeight: root.vertical ? root.implicitHeight : -1
    Layout.fillWidth: root.vertical
    Layout.fillHeight: root.compact && !root.vertical

    WeatherProvider {
        id: clima
        enabled: root.weatherEnabled
        locationName: String(root.cfg.weatherLocationName || "")
        latitude: root.numero(root.cfg.weatherLatitude, 0)
        longitude: root.numero(root.cfg.weatherLongitude, 0)
        unit: Math.round(root.numero(root.cfg.weatherUnit, 0))
        refreshMinutes: Math.max(5, Math.round(root.numero(root.cfg.weatherRefreshMinutes, 30)))
    }

    CacheClima {
        id: cacheClima
    }

    Connections {
        target: clima

        function onFechaActualizacionChanged() {
            if (!clima.hasData)
                return;
            const celsius = clima.unit === 1
                            ? (clima.temperatura - 32) * 5 / 9
                            : clima.temperatura;
            cacheClima.guardar({
                locationName: clima.locationName,
                latitude: clima.latitude,
                longitude: clima.longitude,
                temperaturaC: celsius,
                condition: clima.condition,
                isDay: clima.esDia,
                actualizado: Date.now()
            });
        }
    }

    /*
     * El contenido se coloca centrado. En horizontal mide lo que necesita de
     * ancho y ocupa el grosor del panel de alto; en vertical gira 90° y usa el
     * ancho del panel como alto no girado.
     */
    GridLayout {
        id: contenido
        objectName: "contenidoPrincipal"

        width: implicitWidth
        height: root.vertical ? root.width : root.height
        x: Math.round((root.width - width) / 2)
        y: Math.round((root.height - height) / 2)
        rotation: root.vertical ? 90 : 0
        transformOrigin: Item.Center

        columns: root.weatherVisible ? 2 : 1
        columnSpacing: Kirigami.Units.largeSpacing
        rowSpacing: 0

        WeatherView {
            id: climaView
            objectName: "vistaClima"

            visible: root.weatherVisible
            Layout.alignment: Qt.AlignVCenter
            Layout.row: 0
            Layout.column: root.weatherFirst ? 0 : 1

            condition: clima.condition
            isDay: clima.esDia
            temperatureText: clima.temperatureText
            loading: clima.loading
            hasData: clima.hasData

            showIcon: root.weatherShowIcon
            showTemperature: root.weatherShowTemperature
            showDescription: root.weatherShowDescription
            compact: root.compact

            iconSizeMode: Math.round(root.numero(root.cfg.weatherIconSize, 0))
            customIconSize: Math.round(root.numero(root.cfg.weatherIconSizeCustom, 24))
            iconStyle: Math.round(root.numero(root.cfg.weatherIconStyle, 0))
        }

        ClockView {
            id: reloj
            objectName: "relojInterno"

            cfg: root.cfg
            autoFitEnabled: root.autoFitEnabled
            externalHovered: raton.containsMouse

            Layout.fillHeight: true
            Layout.fillWidth: false
            Layout.row: 0
            Layout.column: root.weatherVisible ? (root.weatherFirst ? 1 : 0) : 0
        }
    }

    /*
     * Un único área de interacción para todo el widget. Se coloca encima para
     * que un clic en el clima también abra el calendario; el hover se pasa al
     * reloj mediante `externalHovered`.
     */
    MouseArea {
        id: raton
        objectName: "areaPrincipal"
        anchors.fill: parent
        z: 10
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.MiddleButton
        onClicked: mouse => mouse.button === Qt.MiddleButton
                           ? root.calendarRequested()
                           : root.activated()
    }
}
