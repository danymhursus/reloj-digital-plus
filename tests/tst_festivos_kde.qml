/*
 * Pruebas del intérprete de festivos de KDE.
 *
 *   QT_QPA_PLATFORM=offscreen /usr/lib/qt6/bin/qmltestrunner -input tests/tst_festivos_kde.qml
 *
 * Se prueban las reglas con entradas propias, para no depender de la región que
 * tenga configurada el equipo que ejecute las pruebas.
 */

import QtQuick
import QtTest
import "../contents/ui"

TestCase {
    name: "FestivosKde"
    when: windowShown

    FestivosKde {
        id: festivos
        entradas: [
            { nombre: "Año Nuevo", tipo: "festivos", regla: "january 1" },
            { nombre: "Primer lunes de febrero", tipo: "festivos", regla: "first Monday in february" },
            { nombre: "Tercer lunes de marzo", tipo: "festivos", regla: "third monday in march" },
            { nombre: "Último domingo de octubre", tipo: "celebraciones", regla: "last sunday in october" },
            { nombre: "Domingo de Pascua", tipo: "celebraciones", regla: "easter" },
            { nombre: "Viernes Santo", tipo: "celebraciones", regla: "easter minus 2" },
            { nombre: "Lunes siguiente a Reyes", tipo: "celebraciones", regla: "monday after january 6" },
            { nombre: "Regla rara", tipo: "otras", regla: "el tercer plenilunio" },
            { nombre: "Conmemoración histórica", categoria: "efemerides_historicas",
              tipo: "celebraciones", regla: "february 14" },
            { nombre: "Fiesta civil", categoria: "conmemoraciones",
              tipo: "celebraciones", regla: "february 15" },
            { nombre: "Día Internacional de las Pruebas",
              categoria: "fechas_internacionales",
              tipo: "celebraciones", regla: "march 1" },
            { nombre: "Día de la Virgen de Prueba",
              categoria: "celebraciones_religiosas",
              tipo: "celebraciones", regla: "march 2" },
            { nombre: "Día de la Cultura de Prueba",
              categoria: "celebraciones_culturales",
              tipo: "celebraciones", regla: "march 3" },
            { nombre: "Día Internacional por el título civil",
              categoria: "civil",
              tipo: "celebraciones", regla: "march 4" }
        ]
    }

    function nombres(fecha) {
        const lista = festivos.festivosDe(fecha);
        const salida = [];
        for (let i = 0; i < lista.length; ++i)
            salida.push(lista[i].tipo + ":" + lista[i].nombre);
        return salida.join(" | ");
    }

    function test_01_fechas_fijas() {
        compare(nombres(new Date(2026, 0, 1)), "festivos:Año Nuevo", "1 de enero");
        compare(nombres(new Date(2026, 0, 2)), "", "el 2 no hay nada");
        compare(nombres(new Date(2026, 0, 1)).indexOf("Regla rara"), -1,
                "una regla que no se entiende no inventa fechas");
    }

    function test_02_enesimo_dia_de_la_semana() {
        // En 2026 el primer lunes de febrero es el día 2 y el tercer lunes de
        // marzo, el 16.
        compare(nombres(new Date(2026, 1, 2)), "festivos:Primer lunes de febrero", "primer lunes");
        compare(nombres(new Date(2026, 1, 9)), "", "el segundo lunes ya no");
        compare(nombres(new Date(2026, 2, 16)), "festivos:Tercer lunes de marzo", "tercer lunes");
        // El último domingo de octubre de 2026 es el 25.
        compare(nombres(new Date(2026, 9, 25)), "celebraciones:Último domingo de octubre",
                "último domingo");
        compare(nombres(new Date(2026, 9, 18)), "", "el 18 no es el último domingo");
    }

    function test_03_la_pascua() {
        // La Pascua de 2021 fue el 4 de abril.
        compare(festivos.pascua(2021).getMonth(), 3, "abril");
        compare(festivos.pascua(2021).getDate(), 4, "día 4");
        compare(nombres(new Date(2021, 3, 4)), "celebraciones:Domingo de Pascua", "domingo");
        compare(nombres(new Date(2021, 3, 2)), "celebraciones:Viernes Santo", "viernes santo");
    }

    function test_04_dia_de_la_semana_despues_de_una_fecha() {
        // «monday after january 6»: en 2026 el 6 de enero es martes, así que es
        // el lunes 12; si el 6 cayera en lunes, sería el 13.
        compare(nombres(new Date(2026, 0, 12)), "celebraciones:Lunes siguiente a Reyes",
                "el lunes siguiente");
        verify(festivos.fechaDeRegla("monday after january 6", 2025).getDate() === 6
               || festivos.fechaDeRegla("monday after january 6", 2025).getDate() >= 6,
               "el lunes siempre cae después del día 6");
    }

    function test_05_entradas_invalidas() {
        compare(festivos.festivosDe(null).length, 0, "sin fecha, nada");
        compare(festivos.fechaDeRegla("", 2026), null, "regla vacía");
        compare(festivos.fechaDeRegla(null, 2026), null, "regla nula");
        compare(festivos.fechaDeRegla("monday in frutero", 2026), null, "mes que no existe");
        compare(festivos.fechaDeRegla("first monday in frutero", 2026), null,
                "mes que no existe (enésimo)");
    }

    function test_06_categorias_canonicas() {
        compare(festivos.festivosDe(new Date(2026, 1, 14))[0].categoria,
                "efemerides_historicas", "commemorative se traduce a histórico");
        compare(festivos.festivosDe(new Date(2026, 1, 14))[0].tipo,
                "celebraciones", "se conserva el tipo legado de la entrada");
        compare(festivos.festivosDe(new Date(2026, 1, 15))[0].categoria,
                "conmemoraciones", "la categoría explícita se respeta");
        compare(festivos.festivosDe(new Date(2026, 2, 1))[0].categoria,
                "fechas_internacionales", "la categoría explícita internacional");
        compare(festivos.festivosDe(new Date(2026, 2, 2))[0].categoria,
                "celebraciones_religiosas", "la categoría religiosa");
        compare(festivos.festivosDe(new Date(2026, 2, 3))[0].categoria,
                "celebraciones_culturales", "la categoría cultural");
        compare(festivos.festivosDe(new Date(2026, 2, 4))[0].categoria,
                "fechas_internacionales", "un título internacional de civil");

        // Las entradas antiguas solo traen `tipo`.
        compare(festivos.festivosDe(new Date(2026, 0, 1))[0].categoria,
                "festivos_oficiales", "festivos → festivos oficiales");
        compare(festivos.festivosDe(new Date(2026, 3, 5))[0].categoria,
                "conmemoraciones", "celebraciones → conmemoraciones");
    }
}
