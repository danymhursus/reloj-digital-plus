/*
 * Pruebas de los inicios de estación (equinoccios y solsticios).
 *
 *   QT_QPA_PLATFORM=offscreen /usr/lib/qt6/bin/qmltestrunner -input tests/tst_estaciones.qml
 *
 * Los valores de referencia son del API de estaciones del Observatorio Naval de
 * Estados Unidos (aa.usno.navy.mil/api/seasons), en UTC. El algoritmo de Meeus
 * acierta dentro de un minuto, así que se comparan los instantes con dos minutos
 * de margen.
 */

import QtQuick
import QtTest
import "../contents/ui"

TestCase {
    name: "Estaciones"
    when: windowShown

    Estaciones {
        id: estaciones
    }

    /** Comprueba un instante contra la referencia del USNO (UTC). */
    function comprobar(anio, cual, mes, dia, hora, minuto, margen) {
        const mio = estaciones.instante(anio, cual);
        const referencia = new Date(Date.UTC(anio, mes - 1, dia, hora, minuto));
        const diferencia = Math.abs(mio.getTime() - referencia.getTime()) / 60000;
        verify(diferencia <= margen,
               cual + " de " + anio + ": calculado " + mio.toISOString()
               + " frente a " + referencia.toISOString()
               + " (" + diferencia.toFixed(1) + " min de diferencia)");
    }

    function test_01_los_de_2026() {
        comprobar(2026, "primavera", 3, 20, 14, 46, 2);
        comprobar(2026, "verano", 6, 21, 8, 24, 2);
        comprobar(2026, "otono", 9, 23, 0, 5, 2);
        comprobar(2026, "invierno", 12, 21, 20, 50, 2);
    }

    function test_02_los_de_2027() {
        comprobar(2027, "primavera", 3, 20, 20, 25, 2);
        comprobar(2027, "verano", 6, 21, 14, 11, 2);
        comprobar(2027, "otono", 9, 23, 6, 2, 2);
        comprobar(2027, "invierno", 12, 22, 2, 42, 2);
    }

    function test_03_que_dia_marcan() {
        // `estacionDe` trabaja con el día local. El equinoccio de septiembre de
        // 2026 es a las 00:05 UTC, así que en México (UTC-6) cae el día 22 y en
        // UTC el 23. Se usa el día local que corresponde a cada instante en la
        // zona horaria de la máquina, para que la prueba no dependa de una.
        const casos = [
            [2026, "primavera"],
            [2026, "verano"],
            [2026, "otono"],
            [2026, "invierno"]
        ];
        for (let i = 0; i < casos.length; ++i) {
            const anio = casos[i][0];
            const cual = casos[i][1];
            const instante = estaciones.instante(anio, cual);
            const dia = new Date(instante.getFullYear(), instante.getMonth(), instante.getDate());
            compare(estaciones.estacionDe(dia), cual,
                    "marca el día local del inicio de " + cual);
            const siguiente = new Date(dia.getFullYear(), dia.getMonth(), dia.getDate() + 1);
            compare(estaciones.estacionDe(siguiente), "",
                    "y no el día siguiente (" + cual + ")");
        }

        compare(estaciones.estacionDe(new Date(2026, 9, 15)), "", "un día normal");
        compare(estaciones.estacionDe(null), "", "sin fecha, nada");
    }

    function test_05_estacion_actual() {
        compare(estaciones.estacionActual(new Date(2026, 0, 15)), "invierno",
                "enero sigue en el invierno que empezó el año anterior");
        compare(estaciones.estacionActual(new Date(2026, 3, 15)), "primavera", "abril");
        compare(estaciones.estacionActual(new Date(2026, 6, 15)), "verano", "julio");
        compare(estaciones.estacionActual(new Date(2026, 9, 15)), "otono", "octubre");
        compare(estaciones.estacionActual(new Date(2026, 11, 25)), "invierno",
                "después del solsticio de diciembre");
        const equinoccio = estaciones.instante(2026, "primavera");
        compare(estaciones.estacionActual(new Date(equinoccio.getTime() + 3600000)),
                "primavera", "el equinoccio abre la estación en su instante");
        compare(estaciones.estacionActual(null), "", "sin fecha, nada");
    }

    function test_04_cada_ano_tiene_sus_cuatro() {
        for (let anio = 2024; anio <= 2030; ++anio) {
            const lista = estaciones.estacionesDelAnio(anio);
            compare(lista.length, 4, "cuatro estaciones en " + anio);

            // Van en orden y todas caen en su estación del año.
            compare(lista[0].fecha.getMonth(), 2, "primavera en marzo de " + anio);
            compare(lista[1].fecha.getMonth(), 5, "verano en junio de " + anio);
            compare(lista[2].fecha.getMonth(), 8, "otoño en septiembre de " + anio);
            compare(lista[3].fecha.getMonth(), 11, "invierno en diciembre de " + anio);
        }
    }
}
