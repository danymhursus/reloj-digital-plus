/*
 * Render del tooltip estructurado con datos de ejemplo, sin red.
 * QT_QPA_PLATFORM=offscreen qml6 tests/render_tooltip.qml
 */
import QtQuick
import QtQuick.Window
import org.kde.kirigami as Kirigami
import "../contents/ui"

Window {
    width: caja.implicitWidth
    height: caja.implicitHeight
    visible: true
    color: Kirigami.Theme.backgroundColor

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

    Rectangle {
        id: superficie
        anchors.fill: parent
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

    Timer {
        interval: 400
        running: true
        onTriggered: superficie.grabToImage(function (resultado) {
            const ok = resultado.saveToFile("tooltip.png");
            console.warn("render_tooltip: guardado=" + ok);
            Qt.exit(ok ? 0 : 1);
        })
    }
}
