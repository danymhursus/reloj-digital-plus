/*
 * Pruebas de las fases lunares del calendario de Google.
 *
 *   QT_QPA_PLATFORM=offscreen /usr/lib/qt6/bin/qmltestrunner -input tests/tst_luna.qml
 *
 * Los títulos son los que trae el calendario de verdad, con su hora en UTC.
 */

import QtQuick
import QtTest
import "../contents/ui"

TestCase {
    name: "Luna"
    when: windowShown

    Luna {
        id: luna
    }

    function test_01_reconoce_las_cuatro_fases() {
        compare(luna.claveDe("New moon 12:36pm"), "nueva", "luna nueva");
        compare(luna.claveDe("First quarter 4:13pm"), "creciente", "cuarto creciente");
        compare(luna.claveDe("Full moon 10:27pm"), "llena", "luna llena");
        compare(luna.claveDe("Last quarter 8:31pm"), "menguante", "cuarto menguante");

        compare(luna.claveDe("Día de Muertos"), "", "un festivo no es una fase");
        compare(luna.claveDe(""), "", "sin título no hay fase");
        compare(luna.claveDe(null), "", "ni con nulo");
    }

    function test_02_la_hora_es_utc_y_se_convierte() {
        // «First quarter 4:13pm» del 18 de octubre de 2026: el calendario da las
        // horas en UTC, así que el instante es 2026-10-18T16:13Z.
        const momento = luna.momentoDe("First quarter 4:13pm", new Date(2026, 9, 18));
        verify(momento !== null, "hay momento");
        compare(momento.getTime(), Date.UTC(2026, 9, 18, 16, 13),
                "16:13 UTC, que en México son las 10:13");

        compare(luna.momentoDe("Full moon 12:05am", new Date(2026, 9, 18)).getTime(),
                Date.UTC(2026, 9, 18, 0, 5), "las 12:05am son las 00:05");
        compare(luna.momentoDe("New moon 12:30pm", new Date(2026, 9, 18)).getTime(),
                Date.UTC(2026, 9, 18, 12, 30), "las 12:30pm son las 12:30");
    }

    function test_03_sin_hora_o_sin_fecha() {
        compare(luna.momentoDe("First quarter", new Date(2026, 9, 18)), null,
                "sin hora no hay momento");
        compare(luna.momentoDe("First quarter 4:13pm", null), null,
                "sin fecha tampoco");
    }

    function test_04_el_desglose() {
        const desglose = luna.desglosar("Last quarter 8:31pm", new Date(2026, 9, 3));
        compare(desglose.clave, "menguante", "la clave");
        compare(desglose.momento.getTime(), Date.UTC(2026, 9, 3, 20, 31),
                "y el momento en UTC");
    }

    function test_05_el_icono_de_cada_fase() {
        compare(luna.iconoDe("nueva"), "\u{1F311}", "luna nueva");
        compare(luna.iconoDe("creciente"), "\u{1F313}", "cuarto creciente");
        compare(luna.iconoDe("llena"), "\u{1F315}", "luna llena");
        compare(luna.iconoDe("menguante"), "\u{1F317}", "cuarto menguante");
        compare(luna.iconoDe("otra"), "", "sin fase no hay icono");
        compare(luna.iconoDe(""), "", "ni sin clave");
    }
}
