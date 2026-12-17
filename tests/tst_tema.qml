/*
 * Pruebas de los roles de color de Material 3.
 *
 *   QT_QPA_PLATFORM=offscreen /usr/lib/qt6/bin/qmltestrunner -input tests/tst_tema.qml
 *
 * Regresión importante: los roles de texto deben cambiar cuando cambia el tema.
 * Con nombres como `onSurface`/`onPrimary`, QML los trataba como manejadores de
 * señal y se quedaban en negro aunque el tema fuera oscuro.
 */

import QtQuick
import QtTest
import org.kde.kirigami as Kirigami
import "../contents/ui"
import "../contents/ui/lib"

TestCase {
    name: "TemaMaterial3"
    when: windowShown

    Item {
        id: padre

        anchors.fill: parent
        Kirigami.Theme.inherit: false
        Kirigami.Theme.colorSet: Kirigami.Theme.Window
        Kirigami.Theme.backgroundColor: "#202326"
        Kirigami.Theme.textColor: "#fcfcfc"
        Kirigami.Theme.highlightColor: "#315bef"
        Kirigami.Theme.highlightedTextColor: "#fcfcfc"

        Material3 {
            id: m3
        }

        CategoriaEvento {
            id: categorias
        }
    }

    function hex(color) {
        return String(color).toLowerCase();
    }

    function test_01_los_roles_siguen_el_tema() {
        compare(hex(m3.surfaceText), "#fcfcfc", "texto normal");
        compare(hex(m3.primaryText), "#fcfcfc", "texto sobre primario");
        compare(hex(m3.surface), "#202326", "superficie");
        compare(hex(m3.primary), "#315bef", "primario");
        verify(hex(m3.accentText) !== "#315bef",
               "en tema oscuro el acento se aclara para mantener contraste");
        verify(m3.display.pixelSize > m3.headline.pixelSize
               && m3.headline.pixelSize > m3.title.pixelSize
               && m3.title.pixelSize > m3.body.pixelSize
               && m3.body.pixelSize >= m3.label.pixelSize,
               "la escala tipográfica mantiene la jerarquía M3");
        compare(m3.space4, 4, "ajuste fino");
        compare(m3.space8, 8, "múltiplo de 8");
        compare(m3.space16, 16, "múltiplo de 8");
        compare(m3.space24, 24, "múltiplo de 8");
        compare(m3.space32, 32, "múltiplo de 8");

        padre.Kirigami.Theme.textColor = "#ff0000";
        padre.Kirigami.Theme.highlightedTextColor = "#00ff00";
        padre.Kirigami.Theme.backgroundColor = "#fefefe";
        padre.Kirigami.Theme.highlightColor = "#308cc6";
        wait(10);

        compare(hex(m3.surfaceText), "#ff0000",
                "el texto normal sigue al tema");
        compare(hex(m3.primaryText), "#00ff00",
                "el texto del día elegido sigue al tema");
        compare(hex(m3.surface), "#fefefe",
                "la superficie sigue al tema");
        compare(hex(m3.primary), "#308cc6",
                "el color primario sigue al tema");
        compare(hex(m3.accentText), "#308cc6",
                "en tema claro se usa el acento tal cual");
    }

    function test_02_las_categorias_de_eventos_siguen_el_tema() {
        padre.Kirigami.Theme.textColor = "#fcfcfc";
        padre.Kirigami.Theme.highlightColor = "#315bef";
        padre.Kirigami.Theme.backgroundColor = "#202326";
        wait(10);
        const oscuro = hex(categorias.color("festivos_oficiales"));

        padre.Kirigami.Theme.textColor = "#111111";
        padre.Kirigami.Theme.highlightColor = "#308cc6";
        padre.Kirigami.Theme.backgroundColor = "#fefefe";
        wait(10);
        const claro = hex(categorias.color("festivos_oficiales"));
        verify(oscuro !== claro, "el color de la categoría cambia con el tema");
        compare(categorias.forma("festivos_oficiales"), "cuadrado",
                "la forma no depende del color");
    }
}
