/*
 * Pruebas de la página de categorías: los tokens antiguos se siguen mostrando
 * bien y, al tocar una casilla, la configuración se guarda ya en la taxonomía
 * canónica.
 */

import QtQuick
import QtTest

TestCase {
    name: "EventosConfig"
    when: windowShown

    Loader {
        id: cargador
        source: "../contents/ui/config/Eventos.qml"
    }

    function test_01_migra_los_tokens_antiguos_al_mostrar() {
        tryVerify(function () { return cargador.item !== null; }, 2000);
        const pagina = cargador.item;
        pagina.cfg_tiposEfemerides
                = "festivos,celebraciones,lunares,estaciones,otras";

        verify(pagina.tipoActivo("civil"), "festivos antiguo → civil");
        verify(pagina.tipoActivo("celebracion"), "celebraciones → celebración");
        verify(pagina.tipoActivo("historico"), "celebraciones antiguo incluye histórico");
        verify(pagina.tipoActivo("astronomico"), "lunares/estaciones → astronómico");
        verify(pagina.tipoActivo("otro"), "otras → otro");

        pagina.alternarTipo("celebracion", false);
        compare(pagina.cfg_tiposEfemerides, "civil,historico,astronomico,otro",
                "al tocar una casilla se guarda la taxonomía canónica");
        verify(!pagina.tipoActivo("celebracion"), "se desactivó");
        verify(pagina.tipoActivo("historico"), "histórico permanece");
    }
}
