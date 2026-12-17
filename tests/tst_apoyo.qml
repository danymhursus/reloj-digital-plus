/*
 * Pruebas de la página «Apoyar el proyecto» y de la construcción de enlaces
 * de PayPal. No se abre ningún navegador real: se inyecta un abridor falso.
 *
 *   QT_QPA_PLATFORM=offscreen /usr/lib/qt6/bin/qmltestrunner -input tests/tst_apoyo.qml
 */

import QtQuick
import QtTest
import org.kde.kirigami as Kirigami
import "../contents/js/paypal.js" as PayPal

TestCase {
    id: caso
    name: "Apoyo"
    when: windowShown

    property string ultimaUrl: ""
    property bool abridorResultado: true

    function i18n(texto) {
        let resultado = String(texto);
        for (let i = 1; i < arguments.length; ++i)
            resultado = resultado.replace("%" + i, arguments[i]);
        return resultado;
    }

    Item {
        id: caja
        width: 1000
        height: 1200

        Loader {
            id: cargador
            anchors.fill: parent
            source: "../contents/ui/config/Apoyo.qml"
        }
    }

    function pagina() {
        return cargador.item;
    }

    function init() {
        caja.width = 1000;
        caja.height = 1200;
        caja.Kirigami.Theme.inherit = true;
        ultimaUrl = "";
        abridorResultado = true;
        tryCompare(cargador, "status", Loader.Ready, 5000);
        const p = pagina();
        p.abridor = function (url) {
            caso.ultimaUrl = url;
            return caso.abridorResultado;
        };
        p.seleccionarNivel("libre");
        wait(20);
    }

    function test_01_construye_las_urls_oficiales() {
        compare(PayPal.PAYPAL_BASE_URL, "https://paypal.me/danursus");
        compare(PayPal.urlAporte(50, "MXN"), "https://paypal.me/danursus/50MXN");
        compare(PayPal.urlAporte(100, "MXN"), "https://paypal.me/danursus/100MXN");
        compare(PayPal.urlAporte(200, "MXN"), "https://paypal.me/danursus/200MXN");
        compare(PayPal.urlAporte(null, "MXN"), PayPal.PAYPAL_BASE_URL);
        compare(PayPal.urlAporte(3, "USD"), "https://paypal.me/danursus/3USD");
        compare(PayPal.urlAporte(5, "EUR"), "https://paypal.me/danursus/5EUR");
        compare(PayPal.urlAporte(50, "mxn"), "https://paypal.me/danursus/50MXN");
        compare(PayPal.urlAporte(50), "https://paypal.me/danursus/50MXN");
        compare(PayPal.urlAporte(50.5, "MXN"), "https://paypal.me/danursus/50.5MXN");
        compare(JSON.stringify(PayPal.importesSugeridos("MXN")),
                JSON.stringify([50, 100, 200]));
        compare(JSON.stringify(PayPal.importesSugeridos("USD")),
                JSON.stringify([3, 5, 10]));
        compare(JSON.stringify(PayPal.importesSugeridos("EUR")),
                JSON.stringify([3, 5, 10]));
    }

    function test_02_rechaza_cantidades_y_monedas_invalidas() {
        compare(PayPal.urlAporte(-50, "MXN"), "");
        compare(PayPal.urlAporte(0, "MXN"), "");
        compare(PayPal.urlAporte(0.001, "MXN"), "");
        compare(PayPal.urlAporte("abc", "MXN"), "");
        compare(PayPal.urlAporte(NaN, "MXN"), "");
        compare(PayPal.urlAporte(Infinity, "MXN"), "");
        compare(PayPal.urlAporte(true, "MXN"), "");
        compare(PayPal.urlAporte(50, "GBP"), "");
        compare(PayPal.urlAporte(null, "GBP"), "");
        compare(PayPal.urlAporte(50, ""), "");
    }

    function test_03_la_pagina_carga_con_el_texto_oficial() {
        const p = pagina();
        verify(p.flickable !== null && p.flickable !== undefined,
               "la página tiene su área de desplazamiento");
        compare(findChild(p, "tituloApoyo").text, "Apoya Reloj Digital+");
        compare(findChild(p, "subtituloApoyo").text,
                "Software libre creado para la comunidad KDE.");
        compare(findChild(p, "avisoSeguridad").text,
                "Los pagos se procesan externamente mediante PayPal. Reloj Digital+ no recopila ni almacena información financiera.");
        compare(findChild(p, "botonApoyar").text, "Apoyar mediante PayPal");
        compare(findChild(p, "tarjeta50").text, "$50 MXN — Invítame un café");
        compare(findChild(p, "tarjetaLibre").text,
                "Cantidad libre — El importe se indica en PayPal");
        verify(findChild(p, "tarjetaLibre").checked,
               "la cantidad libre es la opción inicial");
    }

    function test_04_selecciona_las_cantidades_sugeridas() {
        const p = pagina();
        const tarjeta50 = findChild(p, "tarjeta50");
        const tarjeta100 = findChild(p, "tarjeta100");
        const tarjeta200 = findChild(p, "tarjeta200");
        const tarjetaLibre = findChild(p, "tarjetaLibre");

        tarjeta100.click();
        tryCompare(p, "nivelSeleccionado", "100", 1000);
        verify(tarjeta100.checked);
        verify(!tarjeta50.checked && !tarjeta200.checked && !tarjetaLibre.checked);

        tarjeta200.click();
        tryCompare(p, "nivelSeleccionado", "200", 1000);
        tarjeta50.click();
        tryCompare(p, "nivelSeleccionado", "50", 1000);
        verify(!p.seleccionarNivel("invalida"),
               "un nivel desconocido no cambia la selección");
        compare(p.nivelSeleccionado, "50");
    }

    function test_05_abre_paypal_con_la_cantidad_elegida() {
        const p = pagina();
        p.seleccionarNivel("100");
        verify(p.apoyar(), "el abridor simulado acepta la apertura");
        compare(ultimaUrl, "https://paypal.me/danursus/100MXN");
        verify(!p.errorApertura);

        p.seleccionarNivel("libre");
        verify(p.apoyar());
        compare(ultimaUrl, "https://paypal.me/danursus");
        verify(!p.errorApertura);
    }

    function test_06_rechaza_aperturas_invalidas_sin_abrirlas() {
        const p = pagina();
        verify(!p.abrirAporte(-5, "MXN"));
        verify(!p.abrirAporte(0, "MXN"));
        verify(!p.abrirAporte(50, "GBP"));
        compare(ultimaUrl, "", "no se intenta abrir una URL inválida");
        verify(!p.errorApertura, "el rechazo de validación no se confunde con un error del navegador");
    }

    function test_07_un_fallo_del_navegador_ofrece_copiar_el_enlace() {
        const p = pagina();
        abridorResultado = false;
        p.seleccionarNivel("50");
        verify(!p.apoyar());
        verify(p.errorApertura);
        compare(p.enlacePendiente, "https://paypal.me/danursus/50MXN");
        verify(p.copiarEnlace());
        verify(p.enlaceCopiado);
    }

    function test_08_las_otras_formas_abren_el_repositorio_oficial() {
        const p = pagina();
        findChild(p, "accionRepositorio").click();
        compare(ultimaUrl, "https://github.com/danymhursus/reloj-digital-plus");
        findChild(p, "accionErrores").click();
        compare(ultimaUrl, "https://github.com/danymhursus/reloj-digital-plus/issues/new");
        findChild(p, "accionMejoras").click();
        compare(ultimaUrl, "https://github.com/danymhursus/reloj-digital-plus/issues/new");
        findChild(p, "accionContribuir").click();
        compare(ultimaUrl, "https://github.com/danymhursus/reloj-digital-plus/blob/main/README.md#desarrollo");
        findChild(p, "accionEstrella").click();
        compare(ultimaUrl, "https://github.com/danymhursus/reloj-digital-plus");
    }

    function test_09_la_rejilla_se_adapta_al_ancho() {
        const p = pagina();
        caja.width = 1000;
        wait(50);
        const tarjeta50 = findChild(p, "tarjeta50");
        const tarjeta200 = findChild(p, "tarjeta200");
        compare(tarjeta50.y, tarjeta200.y,
                "con espacio suficiente las cuatro tarjetas comparten fila");

        caja.width = 320;
        wait(50);
        verify(tarjeta50.width > 0 && tarjeta50.height > 0);
        verify(tarjeta50.width <= p.width, "la tarjeta no desborda la página");
        verify(tarjeta200.y > tarjeta50.y,
               "en una ventana estrecha las tarjetas se reparten en varias filas");
    }

    function test_10_es_focusable_y_usa_roles_accesibles() {
        const p = pagina();
        const tarjetas = ["tarjeta50", "tarjeta100", "tarjeta200", "tarjetaLibre"];
        for (let i = 0; i < tarjetas.length; ++i) {
            const tarjeta = findChild(p, tarjetas[i]);
            verify(tarjeta.focusPolicy !== Qt.NoFocus,
                   tarjetas[i] + " debe poder recibir foco por teclado");
        }
        verify(findChild(p, "botonApoyar").focusPolicy !== Qt.NoFocus);
        verify(findChild(p, "accionRepositorio").focusPolicy !== Qt.NoFocus);
        const boton = findChild(p, "botonApoyar");
        boton.forceActiveFocus();
        tryVerify(function () { return boton.activeFocus; }, 1000,
                  "el botón principal puede recibir foco");
        keyClick(Qt.Key_Space);
        tryCompare(caso, "ultimaUrl", PayPal.PAYPAL_BASE_URL, 1000,
                   "el botón principal responde al teclado");

        const tarjeta = findChild(p, "tarjeta100");
        tarjeta.forceActiveFocus();
        tryVerify(function () { return tarjeta.activeFocus; }, 1000);
        keyClick(Qt.Key_Space);
        tryCompare(p, "nivelSeleccionado", "100", 1000,
                   "las tarjetas se seleccionan con el teclado");
    }

    function test_11_las_tarjetas_siguen_el_tema() {
        const p = pagina();
        p.Kirigami.Theme.inherit = false;
        p.Kirigami.Theme.colorSet = Kirigami.Theme.Window;
        p.Kirigami.Theme.backgroundColor = "#202326";
        p.Kirigami.Theme.alternateBackgroundColor = "#2a2d30";
        p.Kirigami.Theme.textColor = "#fcfcfc";
        p.Kirigami.Theme.highlightColor = "#315bef";
        p.Kirigami.Theme.highlightedTextColor = "#fcfcfc";
        wait(50);
        const tarjeta = findChild(p, "tarjeta50");
        const oscuro = String(tarjeta.background.color);

        p.Kirigami.Theme.backgroundColor = "#fefefe";
        p.Kirigami.Theme.alternateBackgroundColor = "#eeeeee";
        p.Kirigami.Theme.textColor = "#111111";
        p.Kirigami.Theme.highlightColor = "#308cc6";
        wait(50);
        const claro = String(tarjeta.background.color);
        verify(oscuro !== claro, "la tarjeta cambia con el tema");
        p.Kirigami.Theme.inherit = true;
    }
}
