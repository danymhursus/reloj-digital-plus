/*
 * Pruebas de los calendarios por país.
 *
 *   QT_QPA_PLATFORM=offscreen /usr/lib/qt6/bin/qmltestrunner -input tests/tst_calendarios_pais.qml
 *
 * No se prueba la red: se prueba que de la configuración regional salgan los
 * calendarios correctos de cada país.
 */

import QtQuick
import QtTest
import "../contents/ui"

TestCase {
    name: "CalendariosPais"
    when: windowShown

    CalendariosPais {
        id: paises
    }

    function test_01_el_pais_sale_del_idioma() {
        compare(paises.codigoPais("es_MX"), "MX", "México");
        compare(paises.codigoPais("de_DE"), "DE", "Alemania");
        compare(paises.codigoPais("en_US"), "US", "Estados Unidos");
        compare(paises.codigoPais("ja_JP"), "JP", "Japón");
        compare(paises.codigoPais("es"), "", "sin país no hay código");
        compare(paises.codigoPais(""), "", "vacío tampoco");
    }

    function test_02_la_region_usa_el_formato_de_kde() {
        compare(paises.codigoRegion("es_MX"), "mx_es", "México");
        compare(paises.codigoRegion("de_DE"), "de_de", "Alemania");
        compare(paises.codigoRegion("en_US"), "us_en", "Estados Unidos");
        compare(paises.codigoRegion("es"), "", "sin país no hay región");
    }

    function test_03_las_urls() {
        verify(paises.urlGoogle("MX").indexOf("es.mexican") > 0, "Google México");
        verify(paises.urlGoogle("DE").indexOf("de.german") > 0, "Google Alemania");
        verify(paises.urlGoogle("MX").indexOf("basic.ics") > 0, "formato ICS");
        compare(paises.urlGoogle("XX"), "", "un país sin calendario no da URL");

        compare(paises.urlApple("mx_es"), "https://calendars.icloud.com/holidays/mx_es.ics",
                "Apple México");
        compare(paises.urlApple("DE_DE"), "https://calendars.icloud.com/holidays/de_de.ics",
                "la región se pasa a minúsculas");
        compare(paises.urlApple(""), "", "sin región no hay URL");
    }

    function test_04_los_calendarios_de_cada_pais() {
        const mexico = paises.urlsDePais("es_MX");
        compare(mexico.length, 2, "México tiene dos calendarios: Google y Apple");
        verify(mexico[0].indexOf("es.mexican") > 0, "el de Google va primero");
        verify(mexico[1].indexOf("mx_es.ics") > 0, "y después el de Apple");

        const alemania = paises.urlsDePais("de_DE");
        verify(alemania[0].indexOf("de.german") > 0, "Alemania usa su calendario de Google");

        // Un país sin tabla de Google se queda con Apple, que sigue un patrón.
        const colombia = paises.urlsDePais("es_CO");
        compare(colombia.length, 1, "Colombia solo tiene el de Apple");
        verify(colombia[0].indexOf("co_es.ics") > 0, "con su región");

        compare(paises.urlsDePais("es").length, 0, "sin país no hay calendarios");
        verify(paises.urlFasesLunares.indexOf("basic.ics") > 0, "el de fases lunares es fijo");
    }

    function test_05_la_lista_final_de_calendarios() {
        // Todo activado: los del país y el de fases lunares.
        let lista = paises.listaDeCalendarios("es_MX", true, true, "");
        compare(lista.length, 3, "Google + Apple + fases lunares");
        verify(lista[2].indexOf("ht3jlfaac5lfd6263ulfh4tql8") > 0,
               "el de fases lunares va al final");

        // Sin los calendarios del sistema, las fases lunares siguen: este era el
        // fallo, porque estaban metidas en la misma casilla.
        lista = paises.listaDeCalendarios("es_MX", false, true, "");
        compare(lista.length, 1, "solo las fases lunares");
        verify(lista[0].indexOf("ht3jlfaac5lfd6263ulfh4tql8") > 0, "y son las fases");

        // Y un calendario añadido a mano sobrevive a que se desmarque lo demás.
        lista = paises.listaDeCalendarios("es_MX", false, false, "https://ejemplo.test/mio.ics");
        compare(lista.length, 1, "solo el añadido a mano");
        verify(lista[0].indexOf("mio.ics") > 0, "con su URL");

        // Se combinan sin repetir.
        lista = paises.listaDeCalendarios("es_MX", true, true, "https://ejemplo.test/mio.ics");
        compare(lista.length, 4, "los tres anteriores más el propio");
        compare(lista[3], "https://ejemplo.test/mio.ics", "el propio, al final");

        // Una lista vacía o con espacios no aporta calendarios.
        compare(paises.listaDeCalendarios("es_MX", false, false, "  \n  \n").length, 0,
                "sin nada configurado no hay calendarios");
    }
}
