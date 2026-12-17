/*
 * Pruebas del formateador común de eventos, fases, estaciones y días.
 */

import QtQuick
import QtTest
import "../contents/ui"

TestCase {
    name: "EventoTexto"
    when: windowShown

    function i18n(texto) {
        let resultado = String(texto);
        for (let i = 1; i < arguments.length; ++i)
            resultado = resultado.replace("%" + i, arguments[i]);
        return resultado;
    }

    EventoTexto {
        id: norte
        localeName: "es_MX"
        hemisferioSur: false
    }

    EventoTexto {
        id: sur
        localeName: "es_MX"
        hemisferioSur: true
    }

    CategoriaEvento {
        id: categorias
    }

    function test_01_fases_y_estaciones() {
        compare(norte.nombreFase("llena"), "Luna llena");
        compare(norte.nombreEstacion("primavera"), "Inicio de la primavera (equinoccio)");
        compare(sur.nombreEstacion("primavera"), "Inicio del otoño (equinoccio)");
        compare(sur.nombreEstacion("invierno"), "Inicio del verano (solsticio)");
        compare(norte.textoEstacionActual(new Date(2026, 0, 15)),
                "Estación actual: invierno");
        compare(sur.textoEstacionActual(new Date(2026, 0, 15)),
                "Estación actual: verano");
    }

    function test_02_fase_diaria_y_eventos() {
        compare(norte.nombreFaseDiaria(new Date(2024, 0, 25)), "luna llena");
        compare(norte.textoEvento({
                    subtipo: "fase_lunar", codigo: "llena",
                    momento: new Date(2026, 9, 10, 12, 30),
                    inicio: new Date(2026, 9, 10), todoElDia: true,
                    titulo: "fase-llena"
                }).indexOf("Luna llena") >= 0, true,
                "el texto de una fase usa el nombre y el icono");
        compare(norte.textoEvento({
                    titulo: "Inicio de la Independencia", historicalYear: 1810,
                    todoElDia: true
                }), "En 1810: Inicio de la Independencia");
    }

    function test_03_detalles_historicos_y_fuentes() {
        const evento = {
            titulo: "Inicio de la Independencia",
            historicalYear: 1810,
            descripcion: "Inicio de la guerra de independencia.",
            fuentes: [{ nombre: "Fuente A" }, { nombre: "Fuente B" }],
            todoElDia: true
        };
        verify(norte.tieneDetalle(evento), "tiene información desplegable");
        const lineas = norte.detallesEvento(evento, new Date(2026, 8, 16)).join("\n");
        verify(lineas.indexOf("Inicio de la guerra") >= 0, "descripción");
        verify(lineas.indexOf("Año original: 1810") >= 0, "año original");
        verify(lineas.indexOf("Años transcurridos: 216") >= 0, "años transcurridos");
        verify(lineas.indexOf("Fuente A, Fuente B") >= 0, "fuentes");
    }

    function test_04_presentacion_de_categorias() {
        compare(categorias.etiqueta("festivos_oficiales"), "Festivos oficiales");
        compare(categorias.etiquetaGrupo("celebraciones"), "Conmemoraciones y celebraciones");
        compare(categorias.forma("festivos_oficiales"), "cuadrado");
        compare(categorias.forma("efemerides_historicas"), "rombo");
        compare(categorias.forma("eventos_personales"), "anillo");
    }

    function test_05_informacion_del_dia_y_etiquetas_nativas() {
        const fecha = new Date(2026, 0, 15);
        const sinFase = norte.informacionDia(fecha, [], false, true);
        compare(sinFase, ["Estación actual: invierno"],
                "sin fase calculada, solo la estación actual");

        const conFase = norte.informacionDia(fecha, [], true, true);
        compare(conFase.length, 2, "fase y estación");
        verify(conFase[0].indexOf("Fase de la luna:") === 0, "fase diaria");

        const fase = {
            titulo: "fase-llena", subtipo: "fase_lunar", codigo: "llena",
            momento: new Date(2026, 0, 15), inicio: fecha, todoElDia: true
        };
        const conEvento = norte.informacionDia(fecha, [fase], true, true);
        compare(conEvento.length, 1, "la fase puntual sustituye a la diaria");

        const etiquetas = norte.etiquetasPluginNativo(
                    "Luna llena\nEtiqueta nueva de KDE", [fase]);
        compare(etiquetas, ["Etiqueta nueva de KDE"],
                "no repite la fase que ya está en el gestor");
    }
}
