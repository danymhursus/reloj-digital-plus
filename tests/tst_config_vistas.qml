/*
 * Pruebas de la vista previa del reloj de la configuración.
 *
 * Usan una fuente falsa con propiedades cfg_* para comprobar que el componente
 * reutiliza ClockView y refleja los valores temporales sin tocar el applet.
 */

import QtQuick
import QtQuick.Window
import QtTest
import "../contents/ui/config"

TestCase {
    id: caso
    name: "ConfigVistas"
    when: windowShown

    QtObject {
        id: fuente

        property bool cfg_useCustomFont: false
        property string cfg_customFontFamily: ""
        property int cfg_fontSize: 14
        property bool cfg_autoFit: false
        property bool cfg_bold: false
        property bool cfg_italic: false
        property real cfg_letterSpacing: 0
        property bool cfg_showSeconds: true
        property string cfg_timeFormat: ""
        property bool cfg_showDate: true
        property bool cfg_hoverShowsDate: false
        property int cfg_dateFitMode: 0
        property int cfg_dateFontSizeMode: 0
        property int cfg_dateFontScalePercent: 80
        property int cfg_dateFontSize: 12
        property bool cfg_dateOwnFont: false
        property string cfg_dateFontFamily: ""
        property int cfg_dateFontStyle: 0
        property string cfg_dateFormat: ""
        property bool cfg_useSystemLocale: true
        property string cfg_localeName: ""
        property bool cfg_useThemeTextColor: true
        property color cfg_textColor: "#ffffff"
        property bool cfg_outlineEnabled: false
        property color cfg_outlineColor: "#000000"
        property bool cfg_backgroundEnabled: false
        property color cfg_backgroundColor: "#000000"
        property real cfg_backgroundOpacity: 0.35
        property int cfg_backgroundRadius: 4
        property int cfg_textAlignment: 1
    }

    Window {
        id: ventana
        width: 620
        height: 320
        visible: true

        ConfigClockPreview {
            id: vista
            anchors.horizontalCenter: parent.horizontalCenter
            width: 520
            fuente: fuente
        }
    }

    function test_01_usa_tipografia_y_colores() {
        fuente.cfg_useCustomFont = true;
        fuente.cfg_customFontFamily = "DejaVu Serif";
        fuente.cfg_fontSize = 22;
        fuente.cfg_bold = true;
        fuente.cfg_letterSpacing = 1.5;
        fuente.cfg_useThemeTextColor = false;
        fuente.cfg_textColor = "#123456";
        fuente.cfg_outlineEnabled = true;
        fuente.cfg_outlineColor = "#abcdef";

        tryCompare(vista.relojVista, "fontFamily", "DejaVu Serif");
        compare(vista.relojVista.effectivePointSize, 22, "tamaño temporal");
        compare(String(vista.relojVista.textColor), "#123456", "color temporal");
        compare(vista.relojVista.cfg.bold, true, "negrita");
        compare(vista.relojVista.cfg.letterSpacing, 1.5, "espaciado");
        compare(vista.relojVista.cfg.outlineEnabled, true, "contorno");
        compare(String(vista.relojVista.cfg.outlineColor), "#abcdef", "color del contorno");
    }

    function test_02_fecha_visible_o_compacta() {
        fuente.cfg_showDate = false;
        fuente.cfg_hoverShowsDate = true;
        vista.fechaSiempreVisible = false;

        tryCompare(vista.relojVista, "hoverShowsDate", true);
        compare(vista.relojVista.showDate, false, "compacto respeta la fecha oculta");

        vista.fechaSiempreVisible = true;
        tryCompare(vista.relojVista, "hoverShowsDate", false);
        compare(vista.relojVista.showDate, true, "la vista de formato fuerza la fecha");

        vista.fechaSiempreVisible = false;
        fuente.cfg_showDate = true;
        fuente.cfg_hoverShowsDate = false;
        tryCompare(vista.relojVista, "showDate", true);
        compare(vista.relojVista.hoverShowsDate, false, "sin modo compacto");
    }

    function test_03_usa_formato_y_locale_temporales() {
        fuente.cfg_useSystemLocale = false;
        fuente.cfg_localeName = "es_MX";
        fuente.cfg_timeFormat = "HH:mm";
        fuente.cfg_dateFormat = "yyyy-MM-dd";
        fuente.cfg_showDate = true;
        fuente.cfg_hoverShowsDate = false;
        fuente.cfg_showSeconds = false;
        vista.fechaSiempreVisible = true;

        vista.relojVista.now = new Date(2026, 9, 15, 14, 5, 9);
        compare(vista.relojVista.timeText, "14:05", "hora con formato temporal");
        compare(vista.relojVista.dateText, "2026-10-15", "fecha con formato temporal");
        compare(vista.relojVista.effectiveLocaleName, "es_MX", "locale temporal");
    }

    function test_04_autoajuste_solo_cuando_se_pide() {
        fuente.cfg_autoFit = true;
        vista.usarAutoAjuste = false;
        compare(vista.relojVista.autoFitEnabled, false, "sin autoajuste en formato");
        compare(vista.relojVista.cfg.autoFit, false, "el proxy anula el autoajuste");

        vista.usarAutoAjuste = true;
        compare(vista.relojVista.autoFitEnabled, true, "con autoajuste en distribución");
        compare(vista.relojVista.cfg.autoFit, true, "el proxy respeta el autoajuste");
    }
}
