/*
 * Comprueba la presentación estructurada que usa el tooltip de Plasma.
 * Los datos son fijos y no se realizan peticiones de red.
 */
import QtQuick
import QtQuick.Window
import QtTest
import org.kde.kirigami as Kirigami
import "../contents/ui"

TestCase {
    id: caso
    name: "TooltipCompacto"
    when: windowShown
    width: 400
    height: 400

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
        property bool hasData: true
        property bool loading: false
        property bool esDia: true
        property string locationName: "Ciudad de México, México"
        property string condition: "clear"
        property string temperatureText: "21 °C"
    }

    Window {
        width: superficie.width
        height: superficie.height
        visible: true
        Rectangle {
            id: superficie
            width: caja.implicitWidth
            height: caja.implicitHeight
            color: Kirigami.Theme.backgroundColor
            TooltipBox {
                id: caja
                width: implicitWidth
                height: implicitHeight
                localeName: "es_MX"
                horaPrincipal: "13:45"
                segundos: "32"
                fechaCompleta: "Jueves, 17 de diciembre"
                zonaHorariaCompacta: "2026 · CST (UTC−6)"
                weatherProvider: climaFalso
                eventosHoy: [{titulo: "Ejemplo de acontecimiento", categoria: "eventos_personales"}]
                siguienteEvento: ({titulo: "Reunión de ejemplo", inicio: new Date(2026, 11, 18)})
                pistaCalendario: "Clic: calendario"
            }
        }
    }

    function test_01_datos_estructurados() {
        compare(findChild(caja, "tooltipPrincipal").text, "13:45");
        compare(findChild(caja, "tooltipFecha").text, "Jueves, 17 de diciembre");
        compare(findChild(caja, "tooltipFechaSecundaria").text, "2026 · CST (UTC−6)");
        compare(findChild(caja, "tooltipClimaTemperatura").text, "21 °C");
        compare(findChild(caja, "tooltipClimaCiudad").text, "Ciudad de México");
        compare(findChild(caja, "tooltipProximoEvento").text, "Reunión de ejemplo");
        verify(caja.implicitHeight > 0);
        verify(caja.implicitWidth > 0);
    }

    function test_02_clima_opcional() {
        climaFalso.enabled = false;
        tryCompare(caja, "hayClima", false);
        climaFalso.enabled = true;
        tryCompare(caja, "hayClima", true);
    }
}
