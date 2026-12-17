/*
 * Pruebas del panel de detalles con el modelo estructurado.
 */

import QtQuick
import QtTest
import "../contents/ui"

TestCase {
    name: "CalendarDetails"
    when: windowShown

    function i18n(texto) {
        let resultado = String(texto);
        for (let i = 1; i < arguments.length; ++i)
            resultado = resultado.replace("%" + i, arguments[i]);
        return resultado;
    }

    CalendarDetails {
        id: detalles
        width: 220
        height: 360
        titulo: "miércoles, 16 de septiembre de 2026"
        localeName: "es_MX"
        informacion: ["Estación actual: verano"]
        extras: ["Etiqueta del calendario nativo"]
        fecha: new Date(2026, 8, 16)
        eventos: [
            {
                titulo: "Fiesta oficial", categoria: "festivos_oficiales",
                categorias: ["festivos_oficiales"], todoElDia: true
            },
            {
                titulo: "fase-llena", subtipo: "fase_lunar", codigo: "llena",
                categoria: "fases_lunares", categorias: ["fases_lunares"],
                momento: new Date(2026, 8, 16, 18, 30), inicio: new Date(2026, 8, 16),
                todoElDia: true
            }
        ]
    }

    function buscar(item, nombre) {
        const hijos = item.children;
        for (let i = 0; i < hijos.length; ++i) {
            if (hijos[i].objectName === nombre)
                return hijos[i];
            const dentro = buscar(hijos[i], nombre);
            if (dentro)
                return dentro;
        }
        return null;
    }

    function test_01_agrupacion_y_tarjetas_individuales() {
        tryVerify(function () { return detalles.grupos.length >= 2; }, 2000);
        compare(detalles.grupos.map(function (g) { return g.clave; }),
                ["festivos", "astronomia", "otras"],
                "solo los grupos con contenido");
        verify(buscar(detalles, "textoEvento") !== null, "tarjeta individual");
        verify(buscar(detalles, "grupo-festivos") === null,
               "los grupos se conservan sin rótulos repetidos");
        verify(buscar(detalles, "tituloAcontecimientos") === null,
               "sin encabezado de acontecimientos");
        verify(buscar(detalles, "seccionInformacion") === null,
               "la información contextual ya no se muestra en el panel");
    }

    function test_02_tarjetas_compactas_y_compatibilidad() {
        detalles.eventos = [];
        detalles.informacion = [];
        detalles.extras = [];
        detalles.hechos = [
            "Un acontecimiento con un texto suficientemente largo para comprobar dos líneas y elipsis"
        ];
        tryVerify(function () { return !detalles.sinAcontecimientos; }, 1000);
        compare(detalles.grupos.length, 1);
        compare(detalles.grupos[0].clave, "otras");
        verify(detalles.grupos[0].eventos[0].esHechoLegacy);

        const texto = buscar(detalles, "textoEvento");
        verify(texto !== null);
        compare(texto.maximumLineCount, 2);
        compare(texto.elide, Text.ElideRight);
        verify(texto.text.indexOf("suficientemente largo") >= 0);

        detalles.hechos = [];
        tryVerify(function () { return detalles.sinAcontecimientos; }, 1000);
        const vacio = buscar(detalles, "sinAcontecimientos");
        verify(vacio !== null);
        compare(vacio.text, "Sin acontecimientos");
    }

    function test_03_fecha_y_barra() {
        const loc = Qt.locale("es_MX");

        detalles.fecha = new Date(2026, 8, 17);
        tryVerify(function () { return detalles.fechaValida; }, 1000);
        compare(detalles.diaSemana, "Jueves");
        compare(detalles.numeroDia, 17);
        compare(detalles.textoFecha, "Jueves 17");
        compare(buscar(detalles, "tituloDetalles").text, "Jueves 17");
        verify(detalles.textoFecha.indexOf("Hoy") < 0);
        verify(detalles.textoFecha.indexOf("2026") < 0);
        verify(detalles.textoFecha.indexOf("septiembre") < 0);

        detalles.fecha = new Date();
        tryVerify(function () { return detalles.fechaValida; }, 1000);
        compare(detalles.diaSemana,
                loc.dayName(new Date().getDay(), Locale.LongFormat).charAt(0).toUpperCase()
                + loc.dayName(new Date().getDay(), Locale.LongFormat).slice(1));
        verify(detalles.textoFecha.indexOf("Hoy") < 0);

        const lista = buscar(detalles, "listaAcontecimientos");
        const barra = buscar(detalles, "barraDesplazamiento");
        const contenido = buscar(detalles, "contenidoAcontecimientos");
        verify(lista !== null && barra !== null && contenido !== null);
        tryVerify(function () { return contenido.width > 0; }, 1000);
        compare(contenido.width, lista.width - barra.width - 16);
        verify(contenido.width + barra.width + 16 <= lista.width + 0.01);

        const anchoSinBarra = contenido.width;
        const muchos = [];
        for (let i = 0; i < 8; ++i) {
            muchos.push({
                titulo: "Acontecimiento " + i,
                categoria: "eventos_personales",
                categorias: ["eventos_personales"],
                todoElDia: true
            });
        }
        detalles.eventos = muchos;
        tryVerify(function () { return contenido.implicitHeight > lista.height; }, 1000);
        compare(contenido.width, anchoSinBarra, "el ancho no cambia con la barra");
    }
}
