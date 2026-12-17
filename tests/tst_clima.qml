/*
 * Pruebas del clima: clasificación WMO, iconos, vista, tooltip y la interacción
 * del contenedor principal. No se hace ninguna petición de red: para las
 * pruebas de MainView se usa una configuración sin ubicación o con el clima
 * desactivado.
 */

import QtQuick
import QtQuick.Window
import QtTest
import org.kde.kirigami as Kirigami
import "../contents/ui"
import "../contents/js/clima.js" as Clima

TestCase {
    id: caso
    name: "Clima"
    when: windowShown

    function i18n(texto) {
        let resultado = String(texto);
        for (let i = 1; i < arguments.length; ++i)
            resultado = resultado.replace("%" + i, arguments[i]);
        return resultado;
    }

    readonly property var cfgBase: ({
        useCustomFont: false,
        customFontFamily: "Noto Sans",
        fontSize: 14,
        autoFit: false,
        bold: false,
        italic: false,
        letterSpacing: 0,
        showSeconds: false,
        timeFormat: "",
        showDate: true,
        hoverShowsDate: true,
        dateFitMode: 0,
        dateFontSizeMode: 0,
        dateFontScalePercent: 80,
        dateFontSize: 12,
        dateOwnFont: false,
        dateFontFamily: "Noto Sans",
        dateFontStyle: 0,
        dateFormat: "",
        localeName: "",
        useSystemLocale: true,
        useThemeTextColor: true,
        textColor: "#ffffff",
        outlineEnabled: false,
        outlineColor: "#000000",
        backgroundEnabled: false,
        backgroundColor: "#000000",
        backgroundOpacity: 0.35,
        backgroundRadius: 4,
        textAlignment: 1,
        weatherEnabled: false,
        weatherShowIcon: true,
        weatherShowTemperature: true,
        weatherShowDescription: false,
        weatherLocationName: "",
        weatherLatitude: 0,
        weatherLongitude: 0,
        weatherUnit: 0,
        weatherRefreshMinutes: 30,
        weatherIconSize: 0,
        weatherIconSizeCustom: 24,
        weatherIconPosition: 0,
        weatherIconStyle: 0
    })

    property var cfgMain: cfgBase

    Window {
        id: ventanaClima
        width: 360
        height: 100
        visible: true

        WeatherView {
            id: vistaClima
            anchors.centerIn: parent
            condition: "clear"
            isDay: true
            temperatureText: "22 °C"
            showIcon: true
            showTemperature: true
            showDescription: true
            compact: false
            hasData: true
        }
    }

    Window {
        id: ventanaMain
        width: 560
        height: 64
        visible: true

        MainView {
            id: vistaMain
            anchors.fill: parent
            cfg: caso.cfgMain
            verticalPanel: false
            compact: true
        }
    }

    Window {
        id: ventanaTooltip
        width: 300
        height: 180
        visible: true

        TooltipBox {
            id: cajaTooltip
            anchors.centerIn: parent
            principal: "12:00"
            secundario: "Fecha"
            clima: "Clima: 22 °C, Despejado"
        }
    }

    SignalSpy { id: spyActivado; target: vistaMain; signalName: "activated" }
    SignalSpy { id: spyCalendario; target: vistaMain; signalName: "calendarRequested" }

    WeatherProvider {
        id: proveedor
        enabled: false
        locationName: ""
        autoRefresh: false
    }

    WeatherGeocoder {
        id: geocodificador
    }

    function test_01_clasificacion_wmo() {
        const casos = [
            [0, "clear"],
            [1, "partly-cloudy"],
            [2, "partly-cloudy"],
            [3, "overcast"],
            [45, "fog"],
            [48, "fog"],
            [51, "light-rain"],
            [61, "light-rain"],
            [63, "light-rain"],
            [80, "light-rain"],
            [65, "heavy-rain"],
            [82, "heavy-rain"],
            [71, "snow"],
            [73, "snow"],
            [85, "snow"],
            [95, "thunderstorm"],
            [99, "thunderstorm"],
            [100, "unavailable"],
            [-1, "unavailable"],
            [NaN, "unavailable"]
        ];
        for (let i = 0; i < casos.length; ++i) {
            compare(Clima.categoria(casos[i][0]), casos[i][1],
                    "código WMO " + casos[i][0]);
        }
    }

    function test_02_iconos_por_condicion() {
        const casos = [
            ["clear", true, "weather-clear", "weather-none-available"],
            ["clear", false, "weather-clear-night", "weather-clear"],
            ["partly-cloudy", true, "weather-few-clouds", "weather-clouds"],
            ["partly-cloudy", false, "weather-few-clouds-night", "weather-few-clouds"],
            ["overcast", true, "weather-overcast", "weather-clouds"],
            ["fog", true, "weather-fog", "weather-none-available"],
            ["light-rain", true, "weather-showers-scattered", "weather-showers"],
            ["heavy-rain", true, "weather-showers", "weather-showers-scattered"],
            ["snow", true, "weather-snow", "weather-none-available"],
            ["thunderstorm", true, "weather-storm", "weather-showers"],
            ["unavailable", true, "weather-none-available", "dialog-information"]
        ];

        for (let i = 0; i < casos.length; ++i) {
            vistaClima.condition = casos[i][0];
            vistaClima.isDay = casos[i][1];
            compare(vistaClima.iconSource, casos[i][2], "icono " + casos[i][0]);
            compare(vistaClima.iconFallback, casos[i][3], "alternativa " + casos[i][0]);
        }
    }

    function test_03_estilo_monocromatico() {
        vistaClima.iconStyle = 2;
        vistaClima.condition = "partly-cloudy";
        vistaClima.isDay = true;
        compare(vistaClima.iconSource, "weather-few-clouds-symbolic");
        compare(vistaClima.iconFallback, "weather-few-clouds");
        vistaClima.iconStyle = 0;
    }

    function test_04_tamanos_de_icono() {
        vistaClima.compact = true;
        vistaClima.iconSizeMode = 0;
        compare(vistaClima.iconPixels, Kirigami.Units.iconSizes.smallMedium);

        vistaClima.compact = false;
        compare(vistaClima.iconPixels, Kirigami.Units.iconSizes.medium);

        vistaClima.iconSizeMode = 1;
        compare(vistaClima.iconPixels, Kirigami.Units.iconSizes.small);
        vistaClima.iconSizeMode = 2;
        compare(vistaClima.iconPixels, Kirigami.Units.iconSizes.medium);
        vistaClima.iconSizeMode = 3;
        compare(vistaClima.iconPixels, Kirigami.Units.iconSizes.large);
        vistaClima.iconSizeMode = 4;
        vistaClima.customIconSize = 48;
        compare(vistaClima.iconPixels, 48);
        vistaClima.iconSizeMode = 0;
        vistaClima.compact = false;
    }

    function test_05_textos_y_descripcion() {
        vistaClima.hasData = true;
        vistaClima.loading = false;
        vistaClima.condition = "clear";
        compare(vistaClima.conditionLabel, "Despejado");
        vistaClima.condition = "partly-cloudy";
        compare(vistaClima.conditionLabel, "Parcialmente nublado");
        vistaClima.condition = "overcast";
        compare(vistaClima.conditionLabel, "Nublado");
        vistaClima.condition = "thunderstorm";
        compare(vistaClima.conditionLabel, "Tormenta eléctrica");

        vistaClima.hasData = false;
        vistaClima.loading = false;
        compare(vistaClima.conditionLabel, "Información no disponible");
        vistaClima.loading = true;
        compare(vistaClima.conditionLabel, "Cargando…");
        vistaClima.loading = false;
        vistaClima.hasData = true;

        vistaClima.showDescription = true;
        vistaClima.compact = true;
        compare(vistaClima.descriptionVisible, false);
        vistaClima.compact = false;
        compare(vistaClima.descriptionVisible, true);
        vistaClima.compact = false;
    }

    function test_06_proveedor_sin_ubicacion() {
        compare(proveedor.hasData, false);
        compare(proveedor.configured, false);
        compare(proveedor.temperatureText, "--");
        compare(proveedor.loading, false);
        compare(proveedor.errorCode, "");

        geocodificador.buscar("");
        compare(geocodificador.searching, false);
        compare(geocodificador.results.length, 0);
    }

    function test_06b_pronostico_diario_parcial() {
        const dias = proveedor.pronosticoDesdeDiario({
            time: ["2026-12-17", "2026-12-18", "2026-12-19", "2026-12-20"],
            weather_code: [3, 51, null, 0],
            temperature_2m_max: [24, 22, 21, 23],
            temperature_2m_min: [10, 11, 9, 12]
        });
        compare(dias.length, 2, "se omite hoy y también el día inválido");
        compare(dias[0].date.getDate(), 18);
        compare(dias[0].condition, "light-rain");
        compare(dias[0].maxTemperature, 22);
        compare(dias[0].minTemperature, 11);
        compare(dias[1].date.getDate(), 20);
        compare(dias[1].condition, "clear");

        compare(proveedor.pronosticoDesdeDiario(null).length, 0);
        compare(proveedor.pronosticoDesdeDiario({
            time: ["2026-12-18"], weather_code: [0],
            temperature_2m_max: [20], temperature_2m_min: [10]
        }).length, 0, "sin hoy no se inventa un pronóstico");
    }

    function test_07_interaccion_del_contenedor() {
        cfgMain = cfgBase;
        const reloj = findChild(vistaMain, "relojInterno");
        verify(reloj !== null, "el contenedor crea el reloj");
        compare(vistaMain.weatherVisible, false);
        compare(vistaMain.weatherTooltip, "");

        mouseMove(vistaMain, 100, 20);
        wait(100);
        verify(reloj.hovered, "el hover llega al reloj interno");

        mouseClick(vistaMain, 100, 20, Qt.LeftButton);
        compare(spyActivado.count, 1);
        mouseClick(vistaMain, 100, 20, Qt.MiddleButton);
        compare(spyCalendario.count, 1);
        mouseClick(vistaMain, 100, 20, Qt.RightButton);
        compare(spyActivado.count, 1);
        compare(spyCalendario.count, 1);
    }

    function test_08_tooltip_con_clima() {
        const linea = findChild(cajaTooltip, "tooltipClima");
        verify(linea !== null, "el tooltip tiene línea de clima");
        verify(linea.visible, "la línea de clima se ve");
        compare(linea.text, "Clima: 22 °C, Despejado");
        cajaTooltip.clima = "";
        verify(!linea.visible, "sin clima la línea se oculta");
    }

    function test_09_rotacion_para_panel_vertical() {
        const contenido = findChild(vistaMain, "contenidoPrincipal");
        verify(contenido !== null, "el contenido principal existe");
        compare(contenido.rotation, 0);
        vistaMain.verticalPanel = true;
        wait(50);
        compare(contenido.rotation, 90);
        vistaMain.verticalPanel = false;
        wait(50);
        compare(contenido.rotation, 0);
    }
}
