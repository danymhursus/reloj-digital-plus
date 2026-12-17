/*
 * Pruebas del bloque de pronóstico. Usa un proveedor simulado para no hacer
 * peticiones de red y comprueba los estados críticos.
 */

import QtQuick
import QtTest
import "../contents/ui"

TestCase {
    id: caso
    name: "PronosticoClima"
    when: windowShown

    function i18n(texto) {
        let resultado = String(texto);
        for (let i = 1; i < arguments.length; ++i)
            resultado = resultado.replace("%" + i, arguments[i]);
        return resultado;
    }

    QtObject {
        id: climaFalso

        property bool enabled: true
        property bool hasLocation: true
        property string locationName: "Ciudad de México, Ciudad de México, México"
        property bool loading: false
        property bool hasData: true
        property bool hasForecast: true
        property string errorCode: ""
        property string unitSuffix: "°C"
        property date updatedAt: new Date(2026, 11, 17, 11, 30)
        property var forecast: [
            { date: new Date(2026, 11, 18), condition: "clear",
              maxTemperature: 23, minTemperature: 9 },
            { date: new Date(2026, 11, 19), condition: "overcast",
              maxTemperature: 22, minTemperature: 10 },
            { date: new Date(2026, 11, 20), condition: "light-rain",
              maxTemperature: 19, minTemperature: 11 }
        ]
    }

    WeatherForecast {
        id: pronostico
        width: 230
        localeName: "es_MX"
        weather: climaFalso
    }

    function test_01_dias_ubicacion_y_unidad() {
        compare(pronostico.dias.length, 3);
        verify(findChild(pronostico, "tituloPronostico") === null, "sin encabezado");
        compare(findChild(pronostico, "ubicacionPronostico").text, "Ciudad de México");
        compare(findChild(pronostico, "unidadPronostico").text, "°C");
        verify(findChild(pronostico, "diaPronostico").text.indexOf("18") >= 0);
        compare(findChild(pronostico, "maxPronostico").text, "23°");
        compare(findChild(pronostico, "minPronostico").text, "9°");
        compare(findChild(pronostico, "actualizacionPronostico").text, "");
        compare(findChild(pronostico, "estadoPronostico").text, "");

        climaFalso.forecast = climaFalso.forecast.slice(0, 2);
        climaFalso.unitSuffix = "°F";
        tryVerify(function () { return pronostico.dias.length === 2; }, 1000);
        compare(findChild(pronostico, "unidadPronostico").text, "°F");
    }

    function test_02_estados_y_desactivacion() {
        climaFalso.errorCode = "network";
        tryVerify(function () {
            return findChild(pronostico, "actualizacionPronostico")
                    .text.indexOf("Sin actualizar") === 0;
        }, 1000);
        verify(findChild(pronostico, "actualizacionPronostico")
               .text.indexOf("11:30") >= 0);

        climaFalso.hasForecast = false;
        climaFalso.forecast = [];
        tryVerify(function () {
            return findChild(pronostico, "estadoPronostico").text
                    === "Pronóstico no disponible";
        }, 1000);

        climaFalso.loading = true;
        tryVerify(function () {
            return findChild(pronostico, "estadoPronostico").text === "Cargando…";
        }, 1000);

        climaFalso.enabled = false;
        tryVerify(function () { return !pronostico.visibleBlock; }, 1000);

        climaFalso.enabled = true;
        climaFalso.loading = false;
        climaFalso.hasLocation = false;
        tryVerify(function () {
            return findChild(pronostico, "ubicacionPronostico").text
                    === "Sin ubicación configurada";
        }, 1000);
    }
}
