/*
 * Pruebas del calendario externo (análisis de iCalendar).
 *
 *   QT_QPA_PLATFORM=offscreen /usr/lib/qt6/bin/qmltestrunner -input tests/tst_calendario_externo.qml
 *
 * El análisis está separado de la descarga, así que se prueba sin red.
 */

import QtQuick
import QtTest
import "../contents/ui"

TestCase {
    id: caso
    name: "CalendarioExterno"
    when: windowShown

    CalendarioExterno {
        id: externo
    }

    // ICS de ejemplo con lo que traen los feeds reales: líneas plegadas, texto
    // escapado, eventos de todo el día y con hora, y una alarma dentro.
    readonly property string ics: [
        "BEGIN:VCALENDAR",
        "VERSION:2.0",
        "PRODID:-//Ejemplo//ES",
        "BEGIN:VEVENT",
        "DTSTART;VALUE=DATE:20260916",
        "DTEND;VALUE=DATE:20260917",
        "SUMMARY:Día de la Independencia",
        "END:VEVENT",
        "BEGIN:VEVENT",
        "DTSTART;VALUE=DATE:20261012",
        "SUMMARY:Día de la Raza",
        "  y de la Hispanidad\\, en México",
        "END:VEVENT",
        "BEGIN:VEVENT",
        "DTSTART:20261120T090000",
        "DTEND:20261120T110000",
        "SUMMARY:Desfile conmemorativo",
        "DESCRIPTION:Con la banda sinfónica",
        "BEGIN:VALARM",
        "TRIGGER:-PT30M",
        "SUMMARY:No debe contar como evento",
        "END:VALARM",
        "END:VEVENT",
        "END:VCALENDAR"
    ].join("\r\n")

    function test_01_se_analizan_los_eventos() {
        const eventos = externo.analizar(ics);
        compare(eventos.length, 3, "tres eventos, la alarma no cuenta");
        compare(eventos[0].titulo, "Día de la Independencia", "primer título");
        compare(eventos[1].titulo, "Día de la Raza y de la Hispanidad, en México",
                "las líneas plegadas se despliegan y los escapes se deshacen");
        compare(eventos[2].titulo, "Desfile conmemorativo", "tercer título");
    }

    function test_02_todo_el_dia_y_con_hora() {
        const eventos = externo.analizar(ics);
        verify(eventos[0].todoElDia, "el primero es de todo el día");
        compare(eventos[0].inicio.getFullYear(), 2026, "año");
        compare(eventos[0].inicio.getMonth(), 8, "mes (septiembre)");
        compare(eventos[0].inicio.getDate(), 16, "día");

        verify(!eventos[2].todoElDia, "el tercero tiene hora");
        compare(eventos[2].inicio.getHours(), 9, "hora de inicio");
        compare(eventos[2].inicio.getMinutes(), 0, "minutos");
    }

    function test_03_que_eventos_caen_en_una_fecha() {
        const guardados = externo.eventos;
        externo.eventos = externo.analizar(ics);

        const independencia = externo.eventosDelDia(new Date(2026, 8, 16));
        compare(independencia.length, 1, "un evento el 16 de septiembre");
        compare(independencia[0].titulo, "Día de la Independencia", "y es el correcto");

        const raza = externo.eventosDelDia(new Date(2026, 9, 12));
        compare(raza.length, 1, "un evento el 12 de octubre");

        compare(externo.eventosDelDia(new Date(2026, 8, 15)).length, 0,
                "el 15 de septiembre no tiene nada");
        compare(externo.eventosDelDia(null).length, 0, "sin fecha no hay nada");

        compare(externo.textoDe(externo.eventosDelDia(new Date(2026, 10, 20))[0])
                .indexOf("09:00"), 0, "los de hora llevan la hora delante");

        externo.eventos = guardados;
    }

    function test_04_entradas_invalidas() {
        compare(externo.analizar("").length, 0, "vacío");
        compare(externo.analizar(null).length, 0, "nulo");
        compare(externo.analizar("BEGIN:VCALENDAR\r\nEND:VCALENDAR").length, 0,
                "sin eventos");
        compare(externo.analizar("BEGIN:VEVENT\r\nDTSTART;VALUE=DATE:20260101\r\nEND:VEVENT").length,
                0, "un evento sin título no se lista");
    }

    function test_05_varios_calendarios_se_combinan() {
        // Segundo calendario: un festivo propio y uno que repite el primero.
        const otro = [
            "BEGIN:VCALENDAR",
            "BEGIN:VEVENT",
            "DTSTART;VALUE=DATE:20260916",
            "SUMMARY:Día de la Independencia",
            "END:VEVENT",
            "BEGIN:VEVENT",
            "DTSTART;VALUE=DATE:20261002",
            "SUMMARY:Los Fieles Difuntos",
            "END:VEVENT",
            "END:VCALENDAR"
        ].join("\r\n");

        const combinados = externo.analizarVarios([ics, otro]);
        compare(combinados.length, 4, "tres del primero y uno nuevo del segundo");

        // eventosDelDia consulta la lista combinada, así que hay que dejarla puesta.
        const guardados = externo.eventos;
        externo.eventos = combinados;

        const repetidos = externo.eventosDelDia(new Date(2026, 8, 16));
        compare(repetidos.length, 1, "el festivo que está en los dos sale una sola vez");

        const difuntos = externo.eventosDelDia(new Date(2026, 9, 2));
        compare(difuntos.length, 1, "el del segundo calendario sí aparece");
        compare(difuntos[0].titulo, "Los Fieles Difuntos", "con su título");

        externo.eventos = guardados;

        compare(externo.analizarVarios([]).length, 0, "sin calendarios no hay nada");
        compare(externo.analizarVarios(null).length, 0, "ni con nulo");
    }

    function test_06_las_fases_lunares_del_calendario_real() {
        // Fragmento del feed «Phases of the Moon» de Google: son eventos de todo
        // el día y la hora va en el título.
        const luna = [
            "BEGIN:VCALENDAR",
            "X-WR-CALNAME:Phases of the Moon",
            "BEGIN:VEVENT",
            "DTSTART;VALUE=DATE:20261003",
            "DTEND;VALUE=DATE:20261004",
            "SUMMARY:Last quarter 8:31pm",
            "END:VEVENT",
            "BEGIN:VEVENT",
            "DTSTART;VALUE=DATE:20261010",
            "SUMMARY:New moon 12:36pm",
            "END:VEVENT",
            "END:VCALENDAR"
        ].join("\r\n");

        const eventos = externo.analizar(luna);
        compare(eventos.length, 2, "dos fases");
        verify(eventos[0].todoElDia, "son de todo el día");
        compare(externo.textoDe(eventos[1]), "New moon 12:36pm",
                "sin hora delante: la hora ya está en el título");
    }

    readonly property int cuantosEventos: externo.cuantosEventos

    function test_07_al_cambiar_de_calendario_se_vuelve_a_descargar() {
        // Dos ficheros ICS locales, servidos con curl y file://: así se prueba la
        // descarga entera sin depender de la red.
        externo.urls = [Qt.resolvedUrl("datos/calendario_a.ics")];
        tryCompare(caso, "cuantosEventos", 1, 10000, "carga el calendario A");

        // Y al cambiar de calendario se vuelve a descargar, sin reiniciar nada.
        // Esto es lo que fallaba: solo se pedían al crear el popup.
        externo.urls = [Qt.resolvedUrl("datos/calendario_b.ics")];
        tryCompare(caso, "cuantosEventos", 2, 10000, "recarga con el calendario B");

        const fiesta = externo.eventosDelDia(new Date(2026, 10, 2));
        compare(fiesta.length, 1, "el evento del calendario nuevo está");
        compare(fiesta[0].titulo, "Otra fiesta del calendario B", "con su título");

        // Y los calendarios se combinan sin repetir.
        externo.urls = [Qt.resolvedUrl("datos/calendario_a.ics"),
                        Qt.resolvedUrl("datos/calendario_b.ics")];
        tryCompare(caso, "cuantosEventos", 3, 10000, "los dos calendarios a la vez");
    }

    function test_08_las_lineas_vacias_no_desalinean_los_origenes() {
        // Una línea vacía en la configuración se omite al crear los comandos; si
        // el origen se buscara por el índice de `urls`, quedaría desplazado.
        const urlA = Qt.resolvedUrl("datos/calendario_a.ics");
        externo.urls = ["", "   ", urlA];
        tryCompare(caso, "cuantosEventos", 1, 10000, "carga el único calendario real");

        compare(externo.urlsValidas.length, 1, "se descartan las líneas vacías");
        compare(externo.urlsValidas[0], urlA, "y queda la URL real");
        compare(externo.ordenes.length, 1, "hay un solo comando");
        compare(externo.eventos[0].origen, urlA,
                "el origen del evento es la URL real, no una línea vacía");
    }

}
