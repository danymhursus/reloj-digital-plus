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
        verify(pagina.tipoActivo("eventos_personales"),
               "la categoría personal está activa por defecto");
        pagina.cfg_tiposEfemerides
                = "festivos,celebraciones,lunares,estaciones,otras";

        verify(pagina.tipoActivo("festivos_oficiales"), "festivos → oficiales");
        verify(pagina.tipoActivo("conmemoraciones"), "celebraciones → conmemoraciones");
        verify(pagina.tipoActivo("celebraciones_culturales"), "celebraciones → culturales");
        verify(pagina.tipoActivo("celebraciones_religiosas"), "celebraciones → religiosas");
        verify(pagina.tipoActivo("fechas_internacionales"), "celebraciones → internacionales");
        verify(pagina.tipoActivo("efemerides_historicas"), "celebraciones → históricas");
        verify(pagina.tipoActivo("fases_lunares"), "lunares → fases lunares");
        verify(pagina.tipoActivo("estaciones"), "estaciones → estaciones");
        verify(pagina.tipoActivo("otros"), "otras → otros");
        verify(!pagina.tipoActivo("eventos_astronomicos"),
               "el token antiguo no inventa eventos astronómicos");

        pagina.alternarTipo("fechas_internacionales", false);
        compare(pagina.cfg_tiposEfemerides,
                "festivos_oficiales,conmemoraciones,celebraciones_culturales,"
                + "celebraciones_religiosas,efemerides_historicas,fases_lunares,"
                + "estaciones,otros",
                "al tocar una casilla se guarda la taxonomía canónica");
        verify(!pagina.tipoActivo("fechas_internacionales"), "se desactivó");
        verify(pagina.tipoActivo("celebraciones_religiosas"), "religiosas permanecen");
    }

    function test_02_acepta_los_tokens_intermedios() {
        tryVerify(function () { return cargador.item !== null; }, 2000);
        const pagina = cargador.item;

        pagina.cfg_tiposEfemerides = "civil";
        verify(pagina.tipoActivo("festivos_oficiales"), "civil incluye oficiales");
        verify(pagina.tipoActivo("fechas_internacionales"), "civil incluye internacionales");

        pagina.cfg_tiposEfemerides = "celebracion";
        verify(pagina.tipoActivo("celebraciones_culturales"), "incluye culturales");
        verify(pagina.tipoActivo("celebraciones_religiosas"), "incluye religiosas");

        pagina.cfg_tiposEfemerides = "astronomico";
        verify(pagina.tipoActivo("fases_lunares"), "incluye fases");
        verify(pagina.tipoActivo("estaciones"), "incluye estaciones");
        verify(pagina.tipoActivo("eventos_astronomicos"), "incluye eventos astronómicos");

        pagina.cfg_tiposEfemerides = "historico";
        verify(pagina.tipoActivo("efemerides_historicas"), "histórico");
        pagina.cfg_tiposEfemerides = "personal";
        verify(pagina.tipoActivo("eventos_personales"), "personal");
        pagina.cfg_tiposEfemerides = "otro";
        verify(pagina.tipoActivo("otros"), "otro");
    }
}
