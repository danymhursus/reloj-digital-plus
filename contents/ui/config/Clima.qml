/*
 * Página de configuración: información meteorológica.
 *
 * Los datos se obtienen de Open-Meteo, un servicio público sin clave. La
 * ubicación se busca con el geocodificador de Open-Meteo y se guarda como
 * nombre + coordenadas. La vista previa usa los valores temporales de la página:
 * no escribe en la configuración hasta pulsar Aplicar.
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
    readonly property bool previewError: cfg_weatherEnabled && hasLocation && anyElementVisible
                                          && proveedorVista.errorCode.length > 0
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

        if (proveedorVista.errorCode.length > 0 && !proveedorVista.hasData)
            return textoErrorMeteo(proveedorVista.errorCode, proveedorVista.httpStatus);
        if (!proveedorVista.hasData)
            return i18n("Cargando información del clima…");
        if (proveedorVista.errorCode.length > 0) {
            const base = textoErrorMeteo(proveedorVista.errorCode, proveedorVista.httpStatus);
            return i18n("%1 Se muestran los últimos datos.", base);
        }
        return "";
    }

    WeatherProvider {
        id: proveedorVista
        enabled: cfg_weatherEnabled
        locationName: cfg_weatherLocationName
        latitude: cfg_weatherLatitude
        longitude: cfg_weatherLongitude
        unit: cfg_weatherUnit
        refreshMinutes: cfg_weatherRefreshMinutes
        autoRefresh: false
    }

    WeatherGeocoder {
        id: geocodificador
    }

    function textoErrorMeteo(codigo, estado) {
        switch (codigo) {
        case "network":
            return i18n("No se pudo conectar con el servicio meteorológico. Revisa la conexión a internet.");
        case "timeout":
            return i18n("El servicio meteorológico tardó demasiado en responder.");
        case "http":
            return i18n("El servicio meteorológico respondió con un error (HTTP %1).", estado);
        case "parse":
            return i18n("La respuesta del servicio meteorológico no es válida.");
        case "incomplete":
            return i18n("El servicio meteorológico devolvió datos incompletos.");
        default:
            return i18n("No se pudo obtener la información del clima.");
        }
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

    Kirigami.ShadowedRectangle {
        id: tarjetaVistaPrevia
        Layout.fillWidth: true
        Layout.preferredHeight: contenidoVistaPrevia.implicitHeight
                                 + 2 * Kirigami.Units.largeSpacing * 2
        radius: Kirigami.Units.cornerRadius
        color: Kirigami.Theme.alternateBackgroundColor
        border.width: 0
        shadow.size: 0

        ColumnLayout {
            id: contenidoVistaPrevia
            anchors {
                left: parent.left
                right: parent.right
                top: parent.top
                margins: Kirigami.Units.largeSpacing * 2
            }
            spacing: Kirigami.Units.smallSpacing

            RowLayout {
                Layout.fillWidth: true
                spacing: Kirigami.Units.largeSpacing

                Kirigami.Heading {
                    level: 3
                    text: i18n("Vista previa")
                }

                QQC.Label {
                    Layout.fillWidth: true
                    horizontalAlignment: Text.AlignRight
                    elide: Text.ElideRight
                    opacity: 0.8
                    text: pagina.hasLocation ? pagina.cfg_weatherLocationName : ""
                    visible: text.length > 0
                }
            }

            WeatherView {
                Layout.alignment: Qt.AlignHCenter
                visible: pagina.cfg_weatherEnabled && pagina.hasLocation
                         && pagina.anyElementVisible
                condition: proveedorVista.condition
                isDay: proveedorVista.esDia
                temperatureText: proveedorVista.temperatureText
                loading: proveedorVista.loading
                hasData: proveedorVista.hasData

                showIcon: pagina.cfg_weatherShowIcon
                showTemperature: pagina.cfg_weatherShowTemperature
                showDescription: pagina.cfg_weatherShowDescription
                compact: false

                iconSizeMode: pagina.cfg_weatherIconSize
                customIconSize: pagina.cfg_weatherIconSizeCustom
                iconStyle: pagina.cfg_weatherIconStyle
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: Kirigami.Units.largeSpacing

                QQC.Label {
                    Layout.fillWidth: true
                    wrapMode: Text.WordWrap
                    text: pagina.previewStatus
                    visible: text.length > 0
                    color: pagina.previewError ? Kirigami.Theme.negativeTextColor
                                               : Kirigami.Theme.textColor
                }

                QQC.Button {
                    visible: pagina.previewError
                    text: i18n("Reintentar")
                    icon.name: "view-refresh"
                    onClicked: proveedorVista.actualizar()
                }
            }
        }
    }

    Kirigami.FormLayout {
        Layout.fillWidth: true

        // ------------------------------------------------------- activación ----

        Kirigami.Heading {
            Layout.fillWidth: true
            level: 3
            text: i18n("Activación")
            Kirigami.FormData.isSection: true
        }

        QQC.CheckBox {
            id: weatherEnabled
            text: i18n("Activar información meteorológica")
            Accessible.description: i18n("Muestra el icono y los datos del tiempo junto al reloj.")
        }

        // ---------------------------------------------------------- ubicación ---

        Kirigami.Heading {
            Layout.fillWidth: true
            Layout.topMargin: Kirigami.Units.largeSpacing * 2 + Kirigami.Units.smallSpacing
            level: 3
            text: i18n("Ubicación")
            Kirigami.FormData.isSection: true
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

        Kirigami.Heading {
            Layout.fillWidth: true
            Layout.topMargin: Kirigami.Units.largeSpacing * 2 + Kirigami.Units.smallSpacing
            level: 3
            text: i18n("Unidades y actualización")
            Kirigami.FormData.isSection: true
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

        Kirigami.Heading {
            Layout.fillWidth: true
            Layout.topMargin: Kirigami.Units.largeSpacing * 2 + Kirigami.Units.smallSpacing
            level: 3
            text: i18n("Visualización")
            Kirigami.FormData.isSection: true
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
