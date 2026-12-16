/*
 * Reloj Digital+ — proveedor de datos meteorológicos.
 *
 * Obtiene el tiempo actual de Open-Meteo (API pública, sin clave) y expone los
 * datos en propiedades. No dibuja nada ni conoce los iconos: la representación
 * vive en WeatherView.qml. Las coordenadas se guardan en la configuración del
 * applet y se obtienen con el buscador de ubicaciones de la página Clima.
 */

import QtQuick
import "../js/clima.js" as Clima

QtObject {
    id: proveedor

    /** Activar/desactivar el clima en el widget. */
    property bool enabled: false

    /** Ciudad ya resuelta (nombre visible en la configuración). */
    property string locationName: ""
    property real latitude: 0
    property real longitude: 0

    /** 0 = Celsius, 1 = Fahrenheit. */
    property int unit: 0

    /** Intervalo de actualización en minutos. */
    property int refreshMinutes: 30

    /** false en la vista previa: evita temporizadores en segundo plano. */
    property bool autoRefresh: true

    /** Datos actuales. */
    readonly property bool hasLocation: String(locationName).trim().length > 0
    readonly property bool configured: enabled && hasLocation
    readonly property bool hasData: !isNaN(temperatura) && codigoClima >= 0
    readonly property string unitSuffix: unit === 1 ? "°F" : "°C"
    readonly property string temperatureText: hasData
                                               ? Math.round(temperatura) + " " + unitSuffix
                                               : "--"
    readonly property string condition: hasData
                                         ? Clima.categoria(codigoClima)
                                         : "unavailable"

    readonly property bool loading: cargando
    readonly property string errorCode: codigoError
    readonly property int httpStatus: estadoHttp
    readonly property date updatedAt: fechaActualizacion

    /** Estado interno; el exterior solo lo lee. */
    property real temperatura: NaN
    property int codigoClima: -1
    property bool esDia: true
    property date fechaActualizacion: new Date(0)
    property bool cargando: false
    property string codigoError: ""
    property int estadoHttp: 0

    property var peticion: null

    /** Evita que una respuesta antigua pise una petición más reciente. */
    readonly property bool _activo: enabled && hasLocation

    function limpiarDatos() {
        temperatura = NaN;
        codigoClima = -1;
        esDia = true;
        fechaActualizacion = new Date(0);
    }

    function abortarPeticion() {
        if (peticion) {
            peticion.abort();
            peticion = null;
        }
        cargando = false;
    }

    /**
     * Programa una actualización inmediata tras un cambio de configuración.
     * El retardo agrupa varios cambios (latitud y longitud llegan a la vez
     * cuando se elige una ubicación) en una sola petición.
     */
    function reiniciar() {
        abortarPeticion();
        codigoError = "";
        estadoHttp = 0;
        limpiarDatos();

        if (_activo) {
            retraso.restart();
        }
    }

    function actualizar() {
        retraso.stop();

        if (!_activo) {
            abortarPeticion();
            return;
        }

        abortarPeticion();
        cargando = true;
        codigoError = "";
        estadoHttp = 0;

        const unidad = unit === 1 ? "fahrenheit" : "celsius";
        const url = "https://api.open-meteo.com/v1/forecast"
                  + "?latitude=" + encodeURIComponent(String(latitude))
                  + "&longitude=" + encodeURIComponent(String(longitude))
                  + "&current=temperature_2m,weather_code,is_day"
                  + "&temperature_unit=" + unidad
                  + "&timezone=auto"
                  + "&forecast_days=1";

        const xhr = new XMLHttpRequest();
        peticion = xhr;
        xhr.open("GET", url, true);
        xhr.timeout = 20000;

        xhr.onreadystatechange = function () {
            if (xhr.readyState !== XMLHttpRequest.DONE)
                return;
            if (proveedor.peticion !== xhr)
                return;

            proveedor.peticion = null;
            proveedor.cargando = false;
            proveedor.estadoHttp = xhr.status;

            if (xhr.status !== 200) {
                proveedor.codigoError = "http";
                return;
            }

            let datos;
            try {
                datos = JSON.parse(xhr.responseText);
            } catch (e) {
                proveedor.codigoError = "parse";
                return;
            }

            const actual = datos && datos.current;
            const temperatura = actual ? Number(actual.temperature_2m) : NaN;
            const codigo = actual ? Number(actual.weather_code) : NaN;
            if (!actual || isNaN(temperatura) || isNaN(codigo)) {
                proveedor.codigoError = "incomplete";
                return;
            }

            proveedor.temperatura = temperatura;
            proveedor.codigoClima = codigo;
            proveedor.esDia = Number(actual.is_day) !== 0;
            proveedor.fechaActualizacion = new Date();
            proveedor.codigoError = "";
        };

        xhr.onerror = function () {
            if (proveedor.peticion !== xhr)
                return;
            proveedor.peticion = null;
            proveedor.cargando = false;
            proveedor.estadoHttp = 0;
            proveedor.codigoError = "network";
        };

        xhr.ontimeout = function () {
            if (proveedor.peticion !== xhr)
                return;
            proveedor.peticion = null;
            proveedor.cargando = false;
            proveedor.estadoHttp = 0;
            proveedor.codigoError = "timeout";
        };

        xhr.send();
    }

    onEnabledChanged: reiniciar()
    onLocationNameChanged: reiniciar()
    onLatitudeChanged: reiniciar()
    onLongitudeChanged: reiniciar()
    onUnitChanged: reiniciar()

    Component.onCompleted: {
        if (_activo)
            reiniciar();
    }

    Component.onDestruction: abortarPeticion()

    /** Retardo de agrupación de cambios. */
    property Timer retraso: Timer {
        interval: 250
        repeat: false
        onTriggered: proveedor.actualizar()
    }

    /** Actualización periódica cuando el clima está activo. */
    property Timer temporizador: Timer {
        interval: Math.max(5, proveedor.refreshMinutes) * 60000
        repeat: true
        running: proveedor.enabled && proveedor.hasLocation && proveedor.autoRefresh
        onTriggered: proveedor.actualizar()
    }
}
