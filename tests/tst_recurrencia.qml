/*
 * Pruebas de la expansión de reglas RRULE.
 *
 *   QT_QPA_PLATFORM=offscreen /usr/lib/qt6/bin/qmltestrunner -input tests/tst_recurrencia.qml
 */

import QtQuick
import QtTest
import "../contents/ui"
import "../contents/js/recurrencia.js" as Recurrencia

TestCase {
    name: "Recurrencia"
    when: windowShown

    CalendarioExterno {
        id: externo
    }

    function allDay(titulo, fecha, regla, extra) {
        const evento = {
            uid: "uid-" + titulo,
            titulo: titulo,
            inicio: fecha,
            todoElDia: true,
            rrule: regla
        };
        const opciones = extra || {};
        for (const campo in opciones) {
            if (Object.prototype.hasOwnProperty.call(opciones, campo))
                evento[campo] = opciones[campo];
        }
        return evento;
    }

    function titulos(lista) {
        return lista.map(function (e) { return e.titulo; });
    }

    function test_01_anual_con_bymonth_y_byday_ordinal() {
        // Apple exporta así los festivos móviles.
        const maestro = allDay("Primer lunes de febrero", new Date(2025, 1, 3),
                               "FREQ=YEARLY;COUNT=5;BYDAY=1MO;BYMONTH=2");
        const en2026 = Recurrencia.expandir([maestro], new Date(2026, 0, 1),
                                             new Date(2027, 0, 1));
        compare(en2026.length, 1, "una ocurrencia en 2026");
        compare(en2026[0].inicio.getFullYear(), 2026, "año");
        compare(en2026[0].inicio.getMonth(), 1, "febrero");
        compare(en2026[0].inicio.getDate(), 2, "primer lunes");
        compare(en2026[0].recurrenceId,
                new Date(2026, 1, 2).toISOString(), "RECURRENCE-ID estable");
    }

    function test_02_count_limita_las_ocurrencias() {
        const maestro = allDay("Anual", new Date(2025, 0, 1),
                               "FREQ=YEARLY;COUNT=3");
        const todas = Recurrencia.expandir([maestro], new Date(2025, 0, 1),
                                           new Date(2030, 0, 1));
        compare(todas.length, 3, "solo tres");
        const en2028 = Recurrencia.expandir([maestro], new Date(2028, 0, 1),
                                            new Date(2029, 0, 1));
        compare(en2028.length, 0, "ya no hay ocurrencias en 2028");
        const en2027 = Recurrencia.expandir([maestro], new Date(2027, 0, 1),
                                            new Date(2028, 0, 1));
        compare(en2027.length, 1, "sí en 2027");
    }

    function test_03_weekly_byday() {
        const maestro = allDay("Semanal", new Date(2026, 0, 5),
                               "FREQ=WEEKLY;BYDAY=MO,WE;COUNT=4");
        const eventos = Recurrencia.expandir([maestro], new Date(2026, 0, 1),
                                             new Date(2026, 1, 1));
        compare(eventos.length, 4, "cuatro ocurrencias");
        const dias = eventos.map(function (e) { return e.inicio.getDate(); });
        compare(dias, [5, 7, 12, 14], "lunes y miércoles");
    }

    function test_04_exdate_y_sobrescritura() {
        const maestro = allDay("Diario", new Date(2026, 0, 1),
                               "FREQ=DAILY;COUNT=4",
                               { exdates: [new Date(2026, 0, 2)] });
        const sinExdate = Recurrencia.expandir([maestro], new Date(2026, 0, 1),
                                               new Date(2026, 0, 6));
        compare(sinExdate.length, 3, "se excluye el día 2");
        const dias = sinExdate.map(function (e) { return e.inicio.getDate(); });
        compare(dias, [1, 3, 4], "quedan 1, 3 y 4");

        const anual = allDay("Anual", new Date(2025, 8, 16), "FREQ=YEARLY;COUNT=3");
        const sobrescritura = allDay("Anual (trasladado)", new Date(2026, 8, 17),
                                     "");
        sobrescritura.uid = anual.uid;
        sobrescritura.recurrenceId = new Date(2026, 8, 16).toISOString();
        const conSobrescritura = Recurrencia.expandir(
            [anual, sobrescritura], new Date(2026, 0, 1), new Date(2027, 0, 1));
        compare(conSobrescritura.length, 1,
                "la sobrescritura sustituye a la ocurrencia");
        compare(conSobrescritura[0].titulo, "Anual (trasladado)",
                "se conserva el título de la sobrescritura");
    }

    function test_05_regla_invalida_no_inventa_ocurrencias() {
        const malo = allDay("Malo", new Date(2026, 0, 1), "FREQ=CADA_DOS_LUNAS");
        compare(Recurrencia.expandir([malo], new Date(2026, 0, 1),
                                     new Date(2027, 0, 1)).length, 0,
                "una regla que no se entiende no genera nada");
    }

    function test_06_recurrence_id_del_parser_coincide_con_el_generado() {
        const ics = [
            "BEGIN:VCALENDAR",
            "VERSION:2.0",
            "BEGIN:VEVENT",
            "UID:anual-1",
            "DTSTART;VALUE=DATE:20250916",
            "SUMMARY:Anual",
            "RRULE:FREQ=YEARLY;COUNT=3",
            "END:VEVENT",
            "BEGIN:VEVENT",
            "UID:anual-1",
            "RECURRENCE-ID;VALUE=DATE:20260916",
            "DTSTART;VALUE=DATE:20260917",
            "SUMMARY:Anual trasladado",
            "END:VEVENT",
            "END:VCALENDAR"
        ].join("\r\n");
        const eventos = externo.analizar(ics);
        compare(eventos.length, 2, "maestro y sobrescritura");
        const expandidos = Recurrencia.expandir(eventos, new Date(2026, 0, 1),
                                                new Date(2027, 0, 1));
        compare(expandidos.length, 1, "solo queda la sobrescritura de 2026");
        compare(expandidos[0].titulo, "Anual trasladado",
                "el RECURRENCE-ID del parser se cruza con la ocurrencia generada");
    }

    function test_07_recurrencia_en_utc() {
        const maestro = {
            uid: "utc-1",
            titulo: "Diario UTC",
            inicio: new Date(Date.UTC(2026, 0, 1, 9, 0, 0)),
            todoElDia: false,
            zonaHoraria: "UTC",
            rrule: "FREQ=DAILY;COUNT=3"
        };
        const eventos = Recurrencia.expandir([maestro], new Date(2026, 0, 1),
                                             new Date(2026, 0, 5));
        compare(eventos.length, 3, "tres ocurrencias");
        compare(eventos[0].inicio.getUTCHours(), 9, "se conserva la hora UTC");
        compare(eventos[1].inicio.getUTCDate(), 2, "segundo día");
        compare(eventos[2].inicio.getUTCDate(), 3, "tercer día");
    }

    function test_08_rdate_anade_instancias() {
        const maestro = allDay("Con RDATE", new Date(2026, 0, 1), "",
                               { rdates: [new Date(2026, 0, 10),
                                          new Date(2026, 0, 15)] });
        const eventos = Recurrencia.expandir([maestro], new Date(2026, 0, 1),
                                             new Date(2026, 1, 1));
        const dias = eventos.map(function (e) { return e.inicio.getDate(); });
        compare(dias, [1, 10, 15], "DTSTART y los dos RDATE");
    }

    function test_09_eventos_cancelados_se_omiten() {
        const cancelado = allDay("Cancelado", new Date(2026, 0, 1), "",
                                 { estado: "CANCELLED" });
        compare(Recurrencia.expandir([cancelado], new Date(2026, 0, 1),
                                     new Date(2026, 1, 1)).length, 0,
                "un evento cancelado no se publica");

        const maestro = allDay("Serie", new Date(2026, 0, 1),
                               "FREQ=DAILY;COUNT=3");
        const cancelada = allDay("Ocurrencia cancelada", new Date(2026, 0, 2), "",
                                 { estado: "CANCELLED" });
        cancelada.uid = maestro.uid;
        cancelada.recurrenceId = new Date(2026, 0, 2).toISOString();
        const activos = Recurrencia.expandir([maestro, cancelada],
                                              new Date(2026, 0, 1),
                                              new Date(2026, 0, 6));
        const dias = activos.map(function (e) { return e.inicio.getDate(); });
        compare(dias, [1, 3], "la sobrescritura cancelada elimina el día 2");
    }
}
