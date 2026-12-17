/*
 * Página de configuración: información meteorológica.
 *
 * Los datos se obtienen de Open-Meteo, un servicio público sin clave. La
 * ubicación se busca con el geocodificador de Open-Meteo y se guarda como
 * nombre + coordenadas. La vista previa usa los valores temporales de la página
 * y la última lectura guardada por el widget; no escribe en la configuración ni
 * consulta la red hasta que el propio widget actualice sus datos.
 */

import QtQuick
import QtQuick.Controls as QQC
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import ".."

ConfigPageScroll {
    id: pagina

    property alias cfg_weatherEnabled: weatherEnabled.checked
    property alias cfg_weatherShowIcon: showIcon.checked
    property alias cfg_weatherShowTemperature: showTemperature.checked
    property alias cfg_weatherShowDescription: showDescription.checked
    property string cfg_weatherLocationName: ""
    property real cfg_weatherLatitude: 0
    property real cfg_weatherLongitude: 0
    property int cfg_weatherUnit: 0
    property int cfg_weatherRefreshMinutes: 30
    property int cfg_weatherIconSize: 0
    property int cfg_weatherIconSizeCustom: 24
    property int cfg_weatherIconPosition: 0
    property int cfg_weatherIconStyle: 0

    readonly property bool hasLocation: String(cfg_weatherLocationName || "").trim().length > 0
    readonly property bool anyElementVisible: cfg_weatherShowIcon
                                               || cfg_weatherShowTemperature
                                               || cfg_weatherShowDescription
    property var climaGuardado: null
    readonly property bool cacheValida: {
        if (!pagina.climaGuardado || typeof pagina.climaGuardado !== "object")
            return false;
        if (isNaN(Number(pagina.climaGuardado.temperaturaC)))
            return false;
        return String(pagina.climaGuardado.condition || "").length > 0;
    }
    readonly property bool coincideUbicacion: {
        if (!pagina.cacheValida || !pagina.hasLocation)
            return false;
        const lat = Number(pagina.climaGuardado.latitude);
        const lon = Number(pagina.climaGuardado.longitude);
        if (isNaN(lat) || isNaN(lon))
            return false;
        return Math.abs(lat - pagina.cfg_weatherLatitude) < 0.0001
                && Math.abs(lon - pagina.cfg_weatherLongitude) < 0.0001;
    }
    readonly property bool hayDatosVista: cfg_weatherEnabled && hasLocation
                                          && anyElementVisible
                                          && pagina.cacheValida
                                          && pagina.coincideUbicacion
    readonly property string temperaturaVista: {
        if (!pagina.hayDatosVista)
            return "--";
        const celsius = Number(pagina.climaGuardado.temperaturaC);
        const temperatura = cfg_weatherUnit === 1 ? celsius * 9 / 5 + 32 : celsius;
        return Math.round(temperatura) + (cfg_weatherUnit === 1 ? " °F" : " °C");
    }
    readonly property string searchErrorText: {
        switch (geocodificador.errorCode) {
        case "network":
            return i18n("No se pudo conectar con el servicio de ubicaciones. Revisa la conexión a internet.");
        case "timeout":
            return i18n("El servicio de ubicaciones tardó demasiado en responder.");
        case "http":
            return i18n("El servicio de ubicaciones respondió con un error (HTTP %1).", geocodificador.httpStatus);
        case "parse":
            return i18n("La respuesta del servicio de ubicaciones no es válida.");
        case "notfound":
            return i18n("No se encontraron ubicaciones con ese nombre.");
        default:
            return "";
        }
    }
    readonly property string previewStatus: {
        if (!cfg_weatherEnabled)
            return i18n("Activa la información meteorológica para ver la vista previa.");
        if (!hasLocation)
            return i18n("Configura una ubicación para ver la vista previa.");
        if (!anyElementVisible)
            return i18n("Activa al menos un elemento (icono, temperatura o descripción).");

        if (!pagina.hayDatosVista)
            return i18n("No hay datos guardados para esta ubicación. La vista previa no consulta la red; el widget los actualizará al aplicar.");

        const actualizado = Number(pagina.climaGuardado.actualizado || 0);
        if (actualizado <= 0)
            return i18n("Datos guardados por el widget. La vista previa no consulta la red.");
        return i18n("Última lectura: %1. La vista previa no consulta la red.",
                    Qt.locale().toString(new Date(actualizado), Locale.ShortFormat));
    }

    WeatherGeocoder {
        id: geocodificador
    }

    CacheClima {
        id: cacheClima
    }

    function recargarClimaGuardado() {
        climaGuardado = cacheClima.leer();
    }

    Component.onCompleted: recargarClimaGuardado()
    onVisibleChanged: {
        if (visible)
            recargarClimaGuardado();
    }

    function buscarUbicacion() {
        geocodificador.buscar(locationQuery.text);
    }

    function usarResultado() {
        if (resultsBox.currentIndex < 0 || resultsBox.currentIndex >= geocodificador.results.length)
            return;
        const resultado = geocodificador.results[resultsBox.currentIndex];
        if (!resultado)
            return;

        cfg_weatherLocationName = resultado.label;
        cfg_weatherLatitude = resultado.latitude;
        cfg_weatherLongitude = resultado.longitude;
        locationQuery.text = "";
        geocodificador.limpiar();
    }

    ConfigPageIntro {
        description: i18n("Datos y aspecto del tiempo en el widget.")
    }

    // --------------------------------------------------------- vista previa ----

    ConfigPreviewCard {
        title: i18n("Vista previa")
        subtitle: pagina.hasLocation ? pagina.cfg_weatherLocationName : ""

        WeatherView {
            Layout.alignment: Qt.AlignHCenter
            visible: pagina.hayDatosVista
            condition: pagina.cacheValida
                       ? String(pagina.climaGuardado.condition) : "unavailable"
            isDay: pagina.cacheValida ? pagina.climaGuardado.isDay !== false : true
            temperatureText: pagina.temperaturaVista
            loading: false
            hasData: pagina.hayDatosVista

            showIcon: pagina.cfg_weatherShowIcon
            showTemperature: pagina.cfg_weatherShowTemperature
            showDescription: pagina.cfg_weatherShowDescription
            compact: false

            iconSizeMode: pagina.cfg_weatherIconSize
            customIconSize: pagina.cfg_weatherIconSizeCustom
            iconStyle: pagina.cfg_weatherIconStyle
        }

        QQC.Label {
            Layout.fillWidth: true
            wrapMode: Text.WordWrap
            text: pagina.previewStatus
            visible: text.length > 0
            color: Kirigami.Theme.textColor
            font: Kirigami.Theme.smallFont
        }
    }

    Kirigami.FormLayout {
        Layout.fillWidth: true

        // ------------------------------------------------------- activación ----

        ConfigSection {
            first: true
            text: i18n("Activación")
        }

        QQC.CheckBox {
            id: weatherEnabled
            text: i18n("Activar información meteorológica")
            Accessible.description: i18n("Muestra el icono y los datos del tiempo junto al reloj.")
        }

        // ---------------------------------------------------------- ubicación ---

        ConfigSection {
            text: i18n("Ubicación")
        }

        QQC.Label {
            Kirigami.FormData.label: i18n("Ubicación actual:")
            Layout.fillWidth: true
            Layout.maximumWidth: Kirigami.Units.gridUnit * 28
            wrapMode: Text.WordWrap
            text: pagina.hasLocation ? pagina.cfg_weatherLocationName
                                      : i18n("Sin ubicación configurada")
        }

        RowLayout {
            Kirigami.FormData.label: i18n("Buscar ubicación:")
            enabled: cfg_weatherEnabled

            QQC.TextField {
                id: locationQuery
                Layout.preferredWidth: Kirigami.Units.gridUnit * 18
                placeholderText: i18n("Ciudad, región o país")
                Accessible.name: i18n("Buscar una ubicación para el clima")
                onAccepted: pagina.buscarUbicacion()
            }

            QQC.Button {
                text: geocodificador.searching ? i18n("Buscando…") : i18n("Buscar")
                icon.name: "search"
                enabled: cfg_weatherEnabled && !geocodificador.searching
                         && locationQuery.text.trim().length > 0
                Accessible.name: i18n("Buscar ubicación")
                onClicked: pagina.buscarUbicacion()
            }

            QQC.BusyIndicator {
                visible: geocodificador.searching
                running: visible
                Layout.preferredWidth: Kirigami.Units.iconSizes.small
                Layout.preferredHeight: Kirigami.Units.iconSizes.small
            }
        }

        RowLayout {
            visible: geocodificador.results.length > 0
            Kirigami.FormData.label: i18n("Resultados:")
            enabled: cfg_weatherEnabled

            QQC.ComboBox {
                id: resultsBox
                Layout.preferredWidth: Kirigami.Units.gridUnit * 24
                model: geocodificador.results
                textRole: "label"
                Accessible.name: i18n("Resultados de la búsqueda de ubicación")
                onCountChanged: if (count > 0)
                                    currentIndex = 0
            }

            QQC.Button {
                text: i18n("Usar esta ubicación")
                icon.name: "checkmark"
                enabled: resultsBox.currentIndex >= 0
                Accessible.name: i18n("Usar la ubicación seleccionada")
                onClicked: pagina.usarResultado()
            }
        }

        QQC.Label {
            visible: pagina.searchErrorText.length > 0
            Layout.fillWidth: true
            Layout.maximumWidth: Kirigami.Units.gridUnit * 28
            wrapMode: Text.WordWrap
            color: Kirigami.Theme.negativeTextColor
            text: pagina.searchErrorText
        }

        // ------------------------------------------------- unidades y refresco ---

        ConfigSection {
            text: i18n("Unidades y actualización")
        }

        QQC.ComboBox {
            id: weatherUnitBox
            Kirigami.FormData.label: i18n("Unidades:")
            Layout.preferredWidth: Kirigami.Units.gridUnit * 14
            enabled: cfg_weatherEnabled
            model: [i18n("Celsius (°C)"), i18n("Fahrenheit (°F)")]
            currentIndex: cfg_weatherUnit
            Accessible.name: i18n("Unidades de temperatura")
            onActivated: cfg_weatherUnit = currentIndex
        }

        RowLayout {
            Kirigami.FormData.label: i18n("Actualizar cada:")
            enabled: cfg_weatherEnabled

            QQC.SpinBox {
                id: weatherRefresh
                from: 5
                to: 180
                stepSize: 5
                value: cfg_weatherRefreshMinutes
                Accessible.name: i18n("Intervalo de actualización del clima en minutos")
                onValueChanged: cfg_weatherRefreshMinutes = value
            }
            QQC.Label {
                text: i18n("min")
            }
        }

        QQC.Label {
            Layout.fillWidth: true
            Layout.maximumWidth: Kirigami.Units.gridUnit * 28
            wrapMode: Text.WordWrap
            opacity: 0.8
            font: Kirigami.Theme.smallFont
            text: i18n("Los datos se obtienen de Open-Meteo, un servicio público sin clave. Se necesita conexión a internet.")
        }

        // ------------------------------------------------------- visualización ---

        ConfigSection {
            text: i18n("Visualización")
        }

        RowLayout {
            Kirigami.FormData.label: i18n("Mostrar:")
            enabled: cfg_weatherEnabled

            QQC.CheckBox {
                id: showIcon
                text: i18n("Icono")
                Accessible.name: i18n("Mostrar icono del clima")
            }
            QQC.CheckBox {
                id: showTemperature
                text: i18n("Temperatura")
                Accessible.name: i18n("Mostrar temperatura")
            }
            QQC.CheckBox {
                id: showDescription
                text: i18n("Descripción")
                Accessible.name: i18n("Mostrar descripción del clima")
            }
        }

        QQC.Label {
            Layout.fillWidth: true
            Layout.maximumWidth: Kirigami.Units.gridUnit * 28
            wrapMode: Text.WordWrap
            opacity: 0.8
            font: Kirigami.Theme.smallFont
            text: i18n("En los paneles la descripción se oculta si no hay espacio; en el escritorio y en la vista previa se muestra.")
        }

        RowLayout {
            Kirigami.FormData.label: i18n("Tamaño del icono:")
            enabled: cfg_weatherEnabled && cfg_weatherShowIcon

            QQC.ComboBox {
                id: iconSizeBox
                Layout.preferredWidth: Kirigami.Units.gridUnit * 14
                model: [i18n("Automático"), i18n("Pequeño"), i18n("Mediano"),
                        i18n("Grande"), i18n("Personalizado")]
                currentIndex: cfg_weatherIconSize
                Accessible.name: i18n("Tamaño del icono del clima")
                onActivated: cfg_weatherIconSize = currentIndex
            }

            QQC.SpinBox {
                id: customIconSize
                visible: cfg_weatherIconSize === 4
                from: 8
                to: 256
                stepSize: 1
                value: cfg_weatherIconSizeCustom
                Accessible.name: i18n("Tamaño personalizado del icono en píxeles")
                onValueChanged: cfg_weatherIconSizeCustom = value
            }
            QQC.Label {
                visible: cfg_weatherIconSize === 4
                text: i18n("px")
            }
        }

        QQC.ComboBox {
            id: iconPositionBox
            Kirigami.FormData.label: i18n("Posición del icono:")
            Layout.preferredWidth: Kirigami.Units.gridUnit * 14
            enabled: cfg_weatherEnabled
            model: [i18n("Izquierda"), i18n("Derecha")]
            currentIndex: cfg_weatherIconPosition
            Accessible.name: i18n("Posición del bloque de clima respecto al reloj")
            Accessible.description: i18n("El bloque de clima se coloca a la izquierda o a la derecha del reloj.")
            QQC.ToolTip.visible: hovered
            QQC.ToolTip.text: Accessible.description
            onActivated: cfg_weatherIconPosition = currentIndex
        }

        QQC.ComboBox {
            id: iconStyleBox
            Kirigami.FormData.label: i18n("Estilo del icono:")
            Layout.preferredWidth: Kirigami.Units.gridUnit * 14
            enabled: cfg_weatherEnabled && cfg_weatherShowIcon
            model: [i18n("Predeterminado"), i18n("A color"), i18n("Monocromático")]
            currentIndex: cfg_weatherIconStyle
            Accessible.name: i18n("Estilo del icono del clima")
            Accessible.description: i18n("El tema de iconos decide si hay variante a color o monocromática; si no existe, se usa la disponible.")
            QQC.ToolTip.visible: hovered
            QQC.ToolTip.text: Accessible.description
            onActivated: cfg_weatherIconStyle = currentIndex
        }
    }
}
