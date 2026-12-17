/*
 * Pruebas del gestor central de acontecimientos.
 *
 * Se inyectan las fuentes directamente (sin red) para probar normalización,
 * deduplicación, procedencia, taxonomía, filtros y eventos de varios días.
 */

import QtQuick
import QtTest
import "../contents/ui"
import "../contents/js/fasesLunares.js" as Fases

TestCase {
    id: caso
    name: "GestorEventos"
    when: windowShown

    GestorEventos {
        id: gestor
    }

    function init() {
        gestor.urls = [];
        gestor.origenesFestivos = [];
        gestor.categoriasActivas = ["civil", "celebracion", "astronomico",
                                     "historico", "otro"];
        gestor.mostrarFaseCalculada = false;
        gestor.fuenteExterna.eventos = [];
        gestor.fuenteKde.entradas = [];
    }

    function fuente(url) {
        return { id: "ics:" + url, nombre: url, origen: url, tipo: "ics" };
    }

    readonly property string urlGoogle: "https://calendar.google.com/calendar/ical/es.mexican%23holiday%40group.v.calendar.google.com/public/basic.ics"
    readonly property string urlApple: "https://calendars.icloud.com/holidays/mx_es.ics"
    readonly property string urlPersonal: "https://example.test/personal.ics"
    readonly property string urlLunar: "https://calendar.google.com/calendar/ical/ht3jlfaac5lfd6263ulfh4tql8%40group.calendar.google.com/public/basic.ics"

    function eventoExterno(titulo, fecha, opciones) {
        const extra = opciones || {};
        const evento = {
            titulo: titulo,
            inicio: fecha,
            todoElDia: extra.todoElDia !== false,
            descripcion: extra.descripcion || "",
            origen: extra.origen || "",
            uid: extra.uid || "",
            fuente: extra.origen ? fuente(extra.origen) : null,
            fin: extra.fin
        };
        for (const campo in extra) {
            if (Object.prototype.hasOwnProperty.call(extra, campo))
                evento[campo] = extra[campo];
        }
        return evento;
    }

    function tituloDeFase(codigo) {
        switch (codigo) {
        case "nueva":
            return "New moon 8:31pm";
        case "creciente":
            return "First quarter 8:31pm";
        case "llena":
            return "Full moon 8:31pm";
        default:
            return "Last quarter 8:31pm";
        }
    }

    function test_01_fusiona_el_mismo_festivo_de_dos_calendarios() {
        gestor.fuenteExterna.eventos = [
            eventoExterno("Día de la Independencia", new Date(2026, 8, 16), {
                descripcion: "Día festivo", origen: urlGoogle, uid: "google-1"
            }),
            eventoExterno("Día de la Independencia", new Date(2026, 8, 16), {
                origen: urlApple, uid: "apple-1"
            })
        ];

        const eventos = gestor.eventosDelDia(new Date(2026, 8, 16));
        compare(eventos.length, 1, "un solo evento para las dos fuentes");
        compare(eventos[0].fuentes.length, 2, "se conservan las dos procedencias");
        compare(eventos[0].categoria, "civil", "la fuente de festivos manda");
        const urls = eventos[0].fuentes.map(function (f) { return f.origen; });
        verify(urls.indexOf(urlGoogle) >= 0, "está Google");
        verify(urls.indexOf(urlApple) >= 0, "está Apple");
    }

    function test_02_no_fusiona_eventos_distintos() {
        gestor.fuenteExterna.eventos = [
            eventoExterno("Fiesta", new Date(2026, 8, 16), {
                descripcion: "uno", origen: urlGoogle, uid: "a"
            }),
            eventoExterno("Fiesta", new Date(2026, 8, 16), {
                descripcion: "dos", origen: urlApple, uid: "b"
            }),
            eventoExterno("Fiesta", new Date(2026, 8, 16, 10), {
                todoElDia: false, origen: urlGoogle, uid: "c"
            }),
            eventoExterno("Fiesta", new Date(2026, 8, 17), {
                origen: urlGoogle, uid: "d"
            })
        ];

        const eventos = gestor.eventosEnRango(new Date(2026, 8, 15),
                                              new Date(2026, 8, 18));
        compare(eventos.length, 4,
                "descripciones, horas y fechas distintas no se fusionan");
    }

    function test_03_evento_de_varios_dias_marca_todos_sus_dias() {
        gestor.fuenteExterna.eventos = [
            eventoExterno("Feria", new Date(2026, 10, 1), {
                fin: new Date(2026, 10, 4),
                origen: urlPersonal,
                uid: "feria"
            })
        ];

        verify(gestor.eventosDelDia(new Date(2026, 10, 1)).length === 1, "día 1");
        verify(gestor.eventosDelDia(new Date(2026, 10, 2)).length === 1, "día 2");
        verify(gestor.eventosDelDia(new Date(2026, 10, 3)).length === 1, "día 3");
        compare(gestor.eventosDelDia(new Date(2026, 10, 4)).length, 0,
                "el fin de todo el día es exclusivo");

        const dias = gestor.diasConEventos(2026, 10);
        verify(dias.indexOf("2026-11-1") >= 0, "marca el primer día");
        verify(dias.indexOf("2026-11-3") >= 0, "marca el último día");
        compare(dias.indexOf("2026-11-4"), -1, "no marca el día del fin");
    }

    function test_04_taxonomia_y_filtros() {
        gestor.fuenteKde.entradas = [
            { nombre: "Conmemoración histórica", categoria: "historico",
              tipo: "celebraciones", regla: "january 15" },
            { nombre: "Fiesta civil", categoria: "civil", tipo: "festivos",
              regla: "february 5" }
        ];

        const historicos = gestor.eventosDelDia(new Date(2026, 0, 15));
        compare(historicos.length, 1, "la entrada conmemorativa aparece");
        compare(historicos[0].categoria, "historico", "se clasifica como histórica");

        gestor.categoriasActivas = ["historico"];
        compare(gestor.eventosDelDia(new Date(2026, 0, 15)).length, 1,
                "el filtro histórico la incluye");
        compare(gestor.eventosDelDia(new Date(2026, 1, 5)).length, 0,
                "el filtro histórico excluye la civil");

        gestor.categoriasActivas = "festivos";
        compare(gestor.eventosDelDia(new Date(2026, 1, 5)).length, 1,
                "el token antiguo «festivos» se entiende como civil");
        compare(gestor.eventosDelDia(new Date(2026, 0, 15)).length, 0,
                "y no incluye las históricas");

        gestor.categoriasActivas = "";
        compare(gestor.eventosDelDia(new Date(2026, 1, 5)).length, 0,
                "un filtro vacío no muestra nada");
    }

    function test_05_fase_lunar_calculada_entra_en_marcadores_y_detalles() {
        const cuartos = Fases.cuartosEnRango(new Date(2026, 9, 1), new Date(2026, 10, 1));
        verify(cuartos.length >= 4, "hay cuatro cuartos en octubre");
        const cuarto = cuartos[0];
        const dia = new Date(cuarto.momento.getFullYear(), cuarto.momento.getMonth(),
                             cuarto.momento.getDate());

        gestor.mostrarFaseCalculada = true;
        const eventos = gestor.eventosDelDia(dia);
        verify(eventos.some(function (e) {
            return e.subtipo === "fase_lunar" && e.codigo === cuarto.codigo;
        }), "la fase calculada aparece en los detalles");

        const dias = gestor.diasConEventos(dia.getFullYear(), dia.getMonth());
        const clave = dia.getFullYear() + "-" + (dia.getMonth() + 1) + "-" + dia.getDate();
        verify(dias.indexOf(clave) >= 0, "y marca el día");
    }

    function test_06_la_fase_calculada_y_la_de_google_no_se_duplican() {
        const cuartos = Fases.cuartosEnRango(new Date(2026, 9, 1), new Date(2026, 10, 1));
        verify(cuartos.length >= 4, "hay cuatro cuartos en octubre");
        const cuarto = cuartos[0];
        const dia = new Date(cuarto.momento.getFullYear(), cuarto.momento.getMonth(),
                             cuarto.momento.getDate());

        gestor.mostrarFaseCalculada = true;
        gestor.fuenteExterna.eventos = [
            eventoExterno(tituloDeFase(cuarto.codigo), dia, {
                origen: urlLunar, uid: "moon-1"
            })
        ];

        const eventos = gestor.eventosDelDia(dia);
        const fases = eventos.filter(function (e) { return e.subtipo === "fase_lunar"; });
        compare(fases.length, 1, "la fase no se repite");
        compare(fases[0].fuentes.length, 1,
                "cuando Google ya la trae, el cálculo local no la duplica");
        compare(fases[0].fuentes[0].origen, urlLunar, "se queda la fuente externa");
    }

    function test_07_la_fase_externa_a_un_dia_de_distancia_no_deja_hueco_desigual() {
        const cuartos = Fases.cuartosEnRango(new Date(2026, 9, 1), new Date(2026, 10, 1));
        verify(cuartos.length >= 4, "hay cuatro cuartos en octubre");
        const cuarto = cuartos[0];
        const dia = new Date(cuarto.momento.getFullYear(), cuarto.momento.getMonth(),
                             cuarto.momento.getDate());
        const diaAnterior = new Date(dia.getFullYear(), dia.getMonth(), dia.getDate() - 1);

        gestor.mostrarFaseCalculada = true;
        gestor.fuenteExterna.eventos = [
            eventoExterno(tituloDeFase(cuarto.codigo), diaAnterior, {
                origen: urlLunar, uid: "moon-off-1"
            })
        ];

        const fasesDelDia = gestor.eventosDelDia(dia)
                .filter(function (e) { return e.subtipo === "fase_lunar"; });
        compare(fasesDelDia.length, 0,
                "el cálculo local no repite la fase que Google pone un día antes");
        const fasesDelAnterior = gestor.eventosDelDia(diaAnterior)
                .filter(function (e) { return e.subtipo === "fase_lunar"; });
        compare(fasesDelAnterior.length, 1, "Google conserva su fecha");

        const dias = gestor.diasConEventos(dia.getFullYear(), dia.getMonth());
        const claveAnterior = diaAnterior.getFullYear() + "-"
                + (diaAnterior.getMonth() + 1) + "-" + diaAnterior.getDate();
        const clave = dia.getFullYear() + "-" + (dia.getMonth() + 1) + "-" + dia.getDate();
        verify(dias.indexOf(claveAnterior) >= 0, "se marca el día de Google");
        compare(dias.indexOf(clave), -1, "y no el día que estimaba el cálculo");
    }

    function test_08_solo_entran_las_categorias_activas() {
        gestor.fuenteExterna.eventos = [
            eventoExterno("Día de la Independencia", new Date(2026, 8, 16), {
                descripcion: "Día festivo", origen: urlGoogle, uid: "g1"
            })
        ];
        gestor.categoriasActivas = ["celebracion"];
        compare(gestor.eventosDelDia(new Date(2026, 8, 16)).length, 0,
                "no se muestra una civil si solo está activa celebraciones");
        gestor.categoriasActivas = ["civil"];
        compare(gestor.eventosDelDia(new Date(2026, 8, 16)).length, 1,
                "sí con civil");
    }

    function test_09_el_gestor_expande_reglas_recurrentes() {
        // Un festivo anual de Apple que en 2026 solo existiría por RRULE.
        gestor.fuenteExterna.eventos = [
            eventoExterno("Día de la Independencia", new Date(2025, 8, 16), {
                origen: urlApple, uid: "apple-recurrente",
                rrule: "FREQ=YEARLY;COUNT=5"
            })
        ];
        const eventos = gestor.eventosDelDia(new Date(2026, 8, 16));
        compare(eventos.length, 1, "genera la ocurrencia de 2026");
        compare(eventos[0].titulo, "Día de la Independencia", "con su título");
        verify(eventos[0].recurrenceId.length > 0, "con RECURRENCE-ID");
    }

    function test_10_un_calendario_personal_sin_descripcion_no_es_festivo() {
        gestor.fuenteExterna.eventos = [
            eventoExterno("Reunión del equipo", new Date(2026, 8, 17), {
                origen: urlPersonal, uid: "reunion"
            })
        ];
        const eventos = gestor.eventosDelDia(new Date(2026, 8, 17));
        compare(eventos.length, 1, "el evento aparece");
        compare(eventos[0].categoria, "otro",
                "un ICS personal sin descripción no se clasifica como festivo");

        gestor.categoriasActivas = ["civil"];
        compare(gestor.eventosDelDia(new Date(2026, 8, 17)).length, 0,
                "y no aparece si solo se muestran eventos civiles");
        gestor.categoriasActivas = ["otro"];
        compare(gestor.eventosDelDia(new Date(2026, 8, 17)).length, 1,
                "sí aparece en «otras»");
    }
}
