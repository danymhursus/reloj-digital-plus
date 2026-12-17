/*
 * Vista previa del reloj para las páginas de configuración.
 *
 * Reutiliza ClockView, la misma representación que se usa en el panel. Lee los
 * valores temporales de la página que se le pasa en `fuente` (propiedades
 * cfg_*) y no escribe ninguna preferencia ni hace consultas de red.
 *
 * En las páginas de formato, tipografía y apariencia se fuerza la fecha visible
 * para poder comparar ambas líneas. En Hora y fecha se respeta el modo compacto.
 */

import QtQuick
import QtQuick.Layouts
import "../lib"
import ".."

Item {
    id: vista

    /** Página de configuración con propiedades cfg_*. */
    property var fuente: null

    /** true muestra siempre hora y fecha, aunque el modo compacto esté activo. */
    property bool fechaSiempreVisible: true

    /** true deja que ClockView calcule el tamaño como en el panel. */
    property bool usarAutoAjuste: false

    /** Acceso de solo lectura al reloj de la vista (útil para pruebas). */
    readonly property alias relojVista: reloj

    Layout.fillWidth: true
    implicitWidth: reloj.implicitWidth
    implicitHeight: Math.max(reloj.implicitHeight, estilo.previewMinHeight)

    ConfigStyle {
        id: estilo
    }

    QtObject {
        id: cfgVista

        property bool useCustomFont: vista.fuente && vista.fuente.cfg_useCustomFont === true
        property string customFontFamily: vista.fuente && vista.fuente.cfg_customFontFamily !== undefined
                                          ? String(vista.fuente.cfg_customFontFamily) : ""
        property int fontSize: vista.fuente && vista.fuente.cfg_fontSize !== undefined
                               ? Number(vista.fuente.cfg_fontSize) : 14
        property bool autoFit: vista.usarAutoAjuste && vista.fuente
                              && vista.fuente.cfg_autoFit === true
        property bool bold: vista.fuente && vista.fuente.cfg_bold === true
        property bool italic: vista.fuente && vista.fuente.cfg_italic === true
        property real letterSpacing: vista.fuente && vista.fuente.cfg_letterSpacing !== undefined
                                     ? Number(vista.fuente.cfg_letterSpacing) : 0

        property bool showSeconds: !vista.fuente || vista.fuente.cfg_showSeconds === undefined
                                   ? true : vista.fuente.cfg_showSeconds !== false
        property string timeFormat: vista.fuente && vista.fuente.cfg_timeFormat !== undefined
                                    ? String(vista.fuente.cfg_timeFormat) : ""
        property bool showDate: vista.fechaSiempreVisible
                                || (!vista.fuente || vista.fuente.cfg_showDate === undefined
                                    ? true : vista.fuente.cfg_showDate !== false)
        property bool hoverShowsDate: !vista.fechaSiempreVisible
                                      && vista.fuente && vista.fuente.cfg_hoverShowsDate === true
        property int dateFitMode: vista.fuente && vista.fuente.cfg_dateFitMode !== undefined
                                  ? Number(vista.fuente.cfg_dateFitMode) : 0
        property int dateFontSizeMode: vista.fuente && vista.fuente.cfg_dateFontSizeMode !== undefined
                                       ? Number(vista.fuente.cfg_dateFontSizeMode) : 0
        property int dateFontScalePercent: vista.fuente
                                           && vista.fuente.cfg_dateFontScalePercent !== undefined
                                           ? Number(vista.fuente.cfg_dateFontScalePercent) : 80
        property int dateFontSize: vista.fuente && vista.fuente.cfg_dateFontSize !== undefined
                                   ? Number(vista.fuente.cfg_dateFontSize) : 12
        property bool dateOwnFont: vista.fuente && vista.fuente.cfg_dateOwnFont === true
        property string dateFontFamily: vista.fuente && vista.fuente.cfg_dateFontFamily !== undefined
                                        ? String(vista.fuente.cfg_dateFontFamily) : ""
        property int dateFontStyle: vista.fuente && vista.fuente.cfg_dateFontStyle !== undefined
                                    ? Number(vista.fuente.cfg_dateFontStyle) : 0
        property string dateFormat: vista.fuente && vista.fuente.cfg_dateFormat !== undefined
                                    ? String(vista.fuente.cfg_dateFormat) : ""
        property bool useSystemLocale: !vista.fuente || vista.fuente.cfg_useSystemLocale === undefined
                                       ? true : vista.fuente.cfg_useSystemLocale !== false
        property string localeName: vista.fuente && vista.fuente.cfg_localeName !== undefined
                                    ? String(vista.fuente.cfg_localeName) : ""

        property bool useThemeTextColor: !vista.fuente
                                         || vista.fuente.cfg_useThemeTextColor === undefined
                                         ? true : vista.fuente.cfg_useThemeTextColor !== false
        property color textColor: vista.fuente && vista.fuente.cfg_textColor !== undefined
                                  ? vista.fuente.cfg_textColor : "#ffffff"
        property bool outlineEnabled: vista.fuente && vista.fuente.cfg_outlineEnabled === true
        property color outlineColor: vista.fuente && vista.fuente.cfg_outlineColor !== undefined
                                     ? vista.fuente.cfg_outlineColor : "#000000"
        property bool backgroundEnabled: vista.fuente && vista.fuente.cfg_backgroundEnabled === true
        property color backgroundColor: vista.fuente && vista.fuente.cfg_backgroundColor !== undefined
                                        ? vista.fuente.cfg_backgroundColor : "#000000"
        property real backgroundOpacity: vista.fuente && vista.fuente.cfg_backgroundOpacity !== undefined
                                         ? Number(vista.fuente.cfg_backgroundOpacity) : 0.35
        property int backgroundRadius: vista.fuente && vista.fuente.cfg_backgroundRadius !== undefined
                                       ? Number(vista.fuente.cfg_backgroundRadius) : 4
        property int textAlignment: vista.fuente && vista.fuente.cfg_textAlignment !== undefined
                                    ? Number(vista.fuente.cfg_textAlignment) : 1
    }

    ClockView {
        id: reloj

        anchors.centerIn: parent
        width: Math.min(implicitWidth, vista.width > 0 ? vista.width : implicitWidth)
        height: implicitHeight
        cfg: cfgVista
        autoFitEnabled: vista.usarAutoAjuste
    }
}
