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

    function test_01_agrupa_sin_encabezados_vacios() {
        tryVerify(function () { return detalles.grupos.length >= 2; }, 2000);
        compare(detalles.grupos.map(function (g) { return g.clave; }),
                ["festivos", "astronomia", "otras"],
                "solo los grupos con contenido");
        verify(buscar(detalles, "grupo-festivos") !== null, "encabezado de festivos");
        verify(buscar(detalles, "grupo-astronomia") !== null, "encabezado de astronomía");
        verify(buscar(detalles, "grupo-historicas") === null, "sin encabezado vacío");
        verify(buscar(detalles, "seccionInformacion") !== null, "información del día");
    }
}
