/*
 * Pruebas de la página de fuentes: migración de URLs antiguas, lista de
 * fuentes externas y sincronización con externalCalendarUrls.
 */

import QtQuick
import QtTest

TestCase {
    name: "FuentesConfig"
    when: windowShown

    Loader {
        id: cargador
        source: "../contents/ui/config/Fuentes.qml"
    }

    // qmltestrunner no define i18n fuera de Plasma.
    function i18n(texto) {
        let resultado = String(texto);
        for (let i = 1; i < arguments.length; ++i)
            resultado = resultado.replace("%" + i, arguments[i]);
        return resultado;
    }

    function pagina() {
        tryVerify(function () { return cargador.item !== null; }, 2000);
        return cargador.item;
    }

    function test_01_migra_urls_antiguas_sin_duplicar() {
        const p = pagina();
        p.cfg_fuentesCalendario = "";
        p.cfg_externalCalendarUrls =
                "https://a.example/uno.ics\nhttps://b.example/dos.ics\n"
                + "https://a.example/uno.ics";
        p._migrarSiHaceFalta();

        compare(p.fuentesExternas.length, 2, "dos fuentes únicas");
        verify(p.cfg_fuentesCalendario.length > 0, "el registro nuevo se guarda");
        compare(p.cfg_externalCalendarUrls,
                "https://a.example/uno.ics\nhttps://b.example/dos.ics",
                "la lista antigua queda sincronizada");

        p._migrarSiHaceFalta();
        compare(p.fuentesExternas.length, 2, "la migración es idempotente");
    }

    function test_02_activar_prioridad_y_eliminar() {
        const p = pagina();
        p.cfg_fuentesCalendario = "";
        p.cfg_externalCalendarUrls = "https://a.example/uno.ics";
        p._migrarSiHaceFalta();
        const id = p.fuentesExternas[0].id;

        p.alternarExterna(id, false);
        verify(!p.fuentesExternas[0].habilitada, "se deshabilita");
        compare(p.cfg_externalCalendarUrls, "", "la URL deja de estar activa");

        p.cambiarPrioridadExterna(id, 75);
        compare(p.fuentesExternas[0].prioridad, 75, "se cambia la prioridad");

        p.eliminarExterna(id);
        compare(p.fuentesExternas.length, 0, "se elimina la fuente");
    }

    function test_03_anadir_pais_crea_fuentes_con_nombre() {
        const p = pagina();
        p.cfg_fuentesCalendario = "";
        p.cfg_externalCalendarUrls = "";
        p.anadirPais("MX");
        compare(p.fuentesExternas.length, 2, "Google y Apple de México");
        verify(p.fuentesExternas[0].nombre.indexOf("México") >= 0, "nombre de país");
        verify(p.fuentesExternas[1].nombre.indexOf("México") >= 0, "nombre de país");
        verify(p.fuentesExternas[0].url.indexOf("google.com") >= 0, "Google");
        verify(p.fuentesExternas[1].url.indexOf("icloud.com") >= 0, "Apple");
    }
}
