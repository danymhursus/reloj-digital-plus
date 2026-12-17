/*
 * Pruebas del resumen de acontecimientos del tooltip.
 */

import QtQuick
import QtQuick.Window
import QtTest
import "../contents/ui"

TestCase {
    name: "TooltipEventos"
    when: windowShown

    function i18n(texto) {
        let resultado = String(texto);
        for (let i = 1; i < arguments.length; ++i)
            resultado = resultado.replace("%" + i, arguments[i]);
        return resultado;
    }

    QtObject {
        id: gestorFalso

        property var deHoy: []
        property var futuros: []

        function eventosDelDia(fecha) {
            return deHoy;
        }

        function eventosEnRango(desde, hasta) {
            return futuros;
        }
    }

    TooltipInfo {
        id: info

        cfg: ({ hemisferioSur: false })
        cargarIntegracion: false
        gestor: gestorFalso
    }

    Window {
        width: 300
        height: 160
        visible: true

        TooltipBox {
            id: caja
            anchors.centerIn: parent
            principal: "10:42"
            secundario: "jueves, 17 de diciembre de 2026"
            eventos: "Hoy: Luna llena\nPróximo: 18 dic · Otro"
            clima: "17 °C"
        }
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

    function test_01_resumen_de_festivo_astronomia_y_proximo() {
        const manana = new Date();
        manana.setDate(manana.getDate() + 1);
        gestorFalso.deHoy = [
            {
                titulo: "Fiesta oficial", categoria: "festivos_oficiales",
                categorias: ["festivos_oficiales"], todoElDia: true
            },
            {
                titulo: "fase-llena", subtipo: "fase_lunar", codigo: "llena",
                categoria: "fases_lunares", categorias: ["fases_lunares"],
                momento: new Date(), inicio: new Date(), todoElDia: true
            },
            {
                titulo: "Conmemoración de prueba", categoria: "conmemoraciones",
                categorias: ["conmemoraciones"], todoElDia: true
            }
        ];
        gestorFalso.futuros = [
            {
                titulo: "Próximo evento de prueba", categoria: "otros",
                categorias: ["otros"], todoElDia: true, inicio: manana
            }
        ];
        wait(50);

        const texto = info.textoEventos;
        verify(texto.indexOf("Festivo: Fiesta oficial") >= 0,
               "muestra el festivo oficial: " + texto);
        verify(texto.indexOf("Hoy: Luna llena · Conmemoración de prueba") >= 0,
               "muestra los eventos destacados: " + texto);
        verify(texto.indexOf("Próximo:") >= 0 && texto.indexOf("Próximo evento de prueba") >= 0,
               "muestra el próximo evento: " + texto);
    }

    function test_02_el_tooltip_pinta_el_resumen_de_eventos() {
        wait(50);
        const linea = buscar(caja, "tooltipEventos");
        verify(linea !== null, "el tooltip tiene línea de eventos");
        verify(linea.visible, "la línea se muestra cuando hay contenido");
        compare(linea.text, "Hoy: Luna llena\nPróximo: 18 dic · Otro");
    }
}
