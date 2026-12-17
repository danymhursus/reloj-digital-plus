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
import "../contents/js/eventos.js" as Eventos

TestCase {
    id: caso
    name: "GestorEventos"
    when: windowShown

    /** Unión de prueba: debe actualizarse cuando cambia la versión del gestor. */
    property int conteoDia: gestor.eventosDelDia(new Date(2026, 8, 16)).length

    GestorEventos {
        id: gestor
    }

    QtObject {
        id: transporte

        property var respuestas: ({})

        function descargar(url, opciones, callback) {
            if (!Object.prototype.hasOwnProperty.call(respuestas, url)) {
                callback({ ok: false, error: "network", estadoHttp: 0 });
                return;
            }
            callback({
                ok: true,
                texto: respuestas[url].texto,
                estadoHttp: 200,
                urlFinal: url
            });
        }
    }

    QtObject {
        id: cacheFalso

        property var datos: ({})

        function leer(url) {
            return datos[url] || null;
        }

        function guardar(url, texto, actualizado) {
            const copia = Object.assign({}, datos);
            copia[url] = { texto: texto, actualizado: actualizado };
            datos = copia;
            return true;
        }
    }

    function init() {
        gestor.urls = [];
        gestor.fuentesPropias = [];
        gestor.fuentesExternas = [];
        gestor.fuenteExterna.descargador = transporte;
        gestor.fuenteExterna.cache = cacheFalso;
        transporte.respuestas = {};
        cacheFalso.datos = {};
        gestor.origenesFestivos = [];
        gestor.categoriasActivas = ["festivos_oficiales", "conmemoraciones",
                                     "celebraciones_culturales",
                                     "celebraciones_religiosas",
                                     "fechas_internacionales",
                                     "efemerides_historicas", "fases_lunares",
                                     "estaciones", "eventos_astronomicos", "otros"];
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
        compare(eventos[0].categoria, "festivos_oficiales",
                "la descripción oficial manda sobre la fuente");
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
            { nombre: "Conmemoración histórica", categoria: "efemerides_historicas",
              tipo: "celebraciones", regla: "january 15" },
            { nombre: "Fiesta oficial", categoria: "festivos_oficiales",
              tipo: "festivos",
              regla: "february 5" }
        ];

        const historicos = gestor.eventosDelDia(new Date(2026, 0, 15));
        compare(historicos.length, 1, "la entrada conmemorativa aparece");
        compare(historicos[0].categoria, "efemerides_historicas",
                "se clasifica como histórica");

        gestor.categoriasActivas = ["efemerides_historicas"];
        compare(gestor.eventosDelDia(new Date(2026, 0, 15)).length, 1,
                "el filtro histórico la incluye");
        compare(gestor.eventosDelDia(new Date(2026, 1, 5)).length, 0,
                "el filtro histórico excluye la oficial");

        gestor.categoriasActivas = "festivos";
        compare(gestor.eventosDelDia(new Date(2026, 1, 5)).length, 1,
                "el token antiguo «festivos» se entiende como festivo oficial");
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
        gestor.categoriasActivas = ["celebraciones_culturales"];
        compare(gestor.eventosDelDia(new Date(2026, 8, 16)).length, 0,
                "no se muestra una oficial si solo está activa celebraciones culturales");
        gestor.categoriasActivas = ["festivos_oficiales"];
        compare(gestor.eventosDelDia(new Date(2026, 8, 16)).length, 1,
                "sí con festivos oficiales");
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
        compare(eventos[0].categoria, "otros",
                "un ICS personal sin descripción no se clasifica como festivo");

        gestor.categoriasActivas = ["festivos_oficiales"];
        compare(gestor.eventosDelDia(new Date(2026, 8, 17)).length, 0,
                "y no aparece si solo se muestran festivos oficiales");
        gestor.categoriasActivas = ["otros"];
        compare(gestor.eventosDelDia(new Date(2026, 8, 17)).length, 1,
                "sí aparece en «otras»");
    }

    function test_11_la_fuente_de_festivos_no_convierte_todo_en_oficial() {
        const casos = [
            ["Día de la Independencia", "conmemoraciones"],
            ["Día Internacional de Prueba", "fechas_internacionales"],
            ["Día de la Virgen de Prueba", "celebraciones_religiosas"],
            ["Día de la Cultura de Prueba", "celebraciones_culturales"],
            ["Eclipse solar de Prueba", "eventos_astronomicos"],
            ["Equinoccio de prueba", "estaciones"]
        ];
        for (let i = 0; i < casos.length; ++i) {
            const fecha = new Date(2026, 9, 10 + i);
            gestor.fuenteExterna.eventos = [
                eventoExterno(casos[i][0], fecha, {
                    origen: urlGoogle,
                    uid: "caso-" + i,
                    descripcion: i === 3 ? "Celebración" : ""
                })
            ];
            const eventos = gestor.eventosDelDia(fecha);
            compare(eventos.length, 1, "caso " + i + " visible");
            compare(eventos[0].categoria, casos[i][1], casos[i][0]);
        }
    }

    function test_12_dos_citas_personales_a_la_misma_hora_se_conservan() {
        gestor.categoriasActivas = ["eventos_personales"];
        gestor.fuenteExterna.eventos = [
            eventoExterno("Cita", new Date(2026, 10, 2, 10), {
                todoElDia: false, origen: urlPersonal, uid: "cita-1",
                categoria: "eventos_personales"
            }),
            eventoExterno("Cita", new Date(2026, 10, 2, 10), {
                todoElDia: false, origen: urlPersonal, uid: "cita-2",
                categoria: "eventos_personales"
            })
        ];
        compare(gestor.eventosDelDia(new Date(2026, 10, 2)).length, 2,
                "las dos citas personales se conservan pese a coincidir");
    }

    function test_13_modelo_conserva_metadatos_y_procedencia() {
        const fecha = new Date(2026, 10, 5);
        const fuentePropia = {
            id: "propia:mx-historia",
            nombre: "Efemérides históricas de México",
            origen: "propio",
            tipo: "propia",
            categoria: "efemerides_historicas",
            pais: "MX",
            idioma: "es-MX",
            prioridad: 80,
            version: "1.0.0",
            licencia: "CC-BY",
            actualizacionHoras: 168
        };
        gestor.fuenteExterna.eventos = [
            eventoExterno("Inicio de la Independencia", fecha, {
                origen: "propio",
                uid: "mx-historia-1810-09-16",
                categoria: "efemerides_historicas",
                pais: "MX",
                region: "MX-CMX",
                idioma: "es-MX",
                idExterno: "mx-historia-1810-09-16",
                historicalYear: 1810,
                subcategoria: "independencia",
                metadatos: { "X-RELOJPLUS-HISTORICAL-YEAR": "1810" },
                secuencia: 2,
                fuente: fuentePropia
            })
        ];
        const eventos = gestor.eventosDelDia(fecha);
        compare(eventos.length, 1, "evento visible");
        const ev = eventos[0];
        compare(ev.categoria, "efemerides_historicas", "categoría propia");
        compare(ev.historicalYear, 1810, "año histórico");
        compare(ev.pais, "MX", "país");
        compare(ev.region, "MX-CMX", "región");
        compare(ev.idioma, "es-MX", "idioma");
        compare(ev.idExterno, "mx-historia-1810-09-16", "EVENT-ID");
        compare(ev.subcategoria, "independencia", "subcategoría");
        compare(ev.metadatos["X-RELOJPLUS-HISTORICAL-YEAR"], "1810",
                "metadatos propios");
        compare(ev.fuenteId, "propia:mx-historia", "fuente");
        compare(ev.tipoFuente, "propia", "tipo de fuente");
        compare(ev.prioridad, 80, "prioridad de la fuente");
        verify(ev.fuentesOriginales.length === 1, "fuentes originales");
    }

    function test_14_los_eventos_cancelados_no_se_publican() {
        gestor.fuenteExterna.eventos = [
            eventoExterno("Cancelado", new Date(2026, 10, 6), {
                origen: urlPersonal, uid: "cancelado",
                estado: "CANCELLED"
            })
        ];
        compare(gestor.eventosDelDia(new Date(2026, 10, 6)).length, 0,
                "STATUS:CANCELLED no se publica");
    }

    function test_15_calendario_propio_local_se_incrusta_y_clasifica() {
        const ics = [
            "BEGIN:VCALENDAR",
            "VERSION:2.0",
            "BEGIN:VEVENT",
            "UID:mx-historia-1810-09-16",
            "DTSTART;VALUE=DATE:20260916",
            "SUMMARY:Inicio de la Independencia",
            "X-RELOJPLUS-CATEGORY:efemerides_historicas",
            "X-RELOJPLUS-HISTORICAL-YEAR:1810",
            "END:VEVENT",
            "END:VCALENDAR"
        ].join("\r\n");
        gestor.fuentesPropias = [{
            id: "mx-historia",
            nombre: "Efemérides históricas de México",
            categoria: "efemerides_historicas",
            pais: "MX",
            idioma: "es-MX",
            url: "https://example.test/no-se-descarga.ics",
            texto: ics,
            prioridad: 80,
            habilitada: true
        }];
        compare(gestor.urlsEfectivas.length, 0,
                "un ICS local incrustado no descarga también su URL");
        const eventos = gestor.eventosDelDia(new Date(2026, 8, 16));
        compare(eventos.length, 1, "evento del calendario propio");
        compare(eventos[0].titulo, "Inicio de la Independencia", "título");
        compare(eventos[0].categoria, "efemerides_historicas", "categoría del manifiesto");
        compare(eventos[0].historicalYear, 1810, "año histórico");
        compare(eventos[0].fuenteId, "propia:mx-historia", "fuente propia");
        compare(eventos[0].prioridad, 80, "prioridad del manifiesto");
    }

    function test_16_calendario_propio_remoto_usa_su_metadato_de_fuente() {
        const url = "https://example.test/propio.ics";
        transporte.respuestas[url] = {
            texto: [
                "BEGIN:VCALENDAR",
                "VERSION:2.0",
                "BEGIN:VEVENT",
                "UID:remoto-1",
                "DTSTART;VALUE=DATE:20260916",
                "SUMMARY:Full moon 8:31pm",
                "END:VEVENT",
                "END:VCALENDAR"
            ].join("\r\n")
        };
        gestor.fuentesPropias = [{
            id: "remoto",
            nombre: "Calendario remoto propio",
            categoria: "fases_lunares",
            url: url,
            habilitada: true,
            prioridad: 60,
            actualizacionHoras: 12
        }];
        verify(gestor.urlsEfectivas.indexOf(url) >= 0,
               "la URL remota propia se añade a las fuentes");
        compare(gestor.caducidades[url], 12, "se aplica el intervalo del manifiesto");
        tryVerify(function () { return gestor.fuenteExterna.eventos.length > 0; }, 2000);
        wait(0);
        const eventos = gestor.eventosDelDia(new Date(2026, 8, 16));
        compare(eventos.length, 1, "evento remoto visible");
        compare(eventos[0].categoria, "fases_lunares", "categoría del manifiesto");
        compare(eventos[0].fuenteId, "propia:remoto", "fuente propia remota");
        compare(eventos[0].prioridad, 60, "prioridad del manifiesto");
    }

    function test_17_calendario_propio_deshabilitado_no_aporta_datos() {
        gestor.fuentesPropias = [{
            id: "apagado",
            nombre: "Apagado",
            categoria: "efemerides_historicas",
            url: "https://example.test/apagado.ics",
            texto: "BEGIN:VCALENDAR\r\nEND:VCALENDAR",
            habilitada: false
        }];
        compare(gestor.urlsEfectivas.length, 0, "no se descarga");
        compare(gestor.eventosDelDia(new Date(2026, 8, 16)).length, 0,
                "no aporta eventos");
    }

    function test_18_fuente_externa_registrada_aplica_categoria_y_prioridad() {
        const url = "https://example.test/registrada.ics";
        transporte.respuestas[url] = {
            texto: [
                "BEGIN:VCALENDAR",
                "VERSION:2.0",
                "BEGIN:VEVENT",
                "UID:registrada-1",
                "DTSTART;VALUE=DATE:20260917",
                "SUMMARY:Evento sin categoría en el ICS",
                "END:VEVENT",
                "END:VCALENDAR"
            ].join("\r\n")
        };
        gestor.fuentesExternas = [{
            id: "ext-1",
            nombre: "Fuente registrada",
            url: url,
            categoria: "fechas_internacionales",
            habilitada: true,
            prioridad: 70,
            actualizacionHoras: 18
        }];
        verify(gestor.urlsEfectivas.indexOf(url) >= 0,
               "la fuente registrada se descarga");
        compare(gestor.caducidades[url], 18, "se aplica el intervalo del registro");
        tryVerify(function () { return gestor.fuenteExterna.eventos.length > 0; }, 2000);
        wait(0);
        const eventos = gestor.eventosDelDia(new Date(2026, 8, 17));
        compare(eventos.length, 1, "evento de la fuente registrada");
        compare(eventos[0].categoria, "fechas_internacionales",
                "la categoría del registro se aplica");
        compare(eventos[0].fuenteId, "externa:ext-1", "identidad de la fuente");
        compare(eventos[0].prioridad, 70, "prioridad del registro");
    }

    function test_19_prioridad_por_categoria_prefiere_la_fuente_regional() {
        gestor.fuenteKde.entradas = [
            { nombre: "Fiesta oficial", categoria: "festivos_oficiales",
              tipo: "festivos", regla: "september 19" }
        ];
        gestor.fuenteExterna.eventos = [
            eventoExterno("Fiesta oficial", new Date(2026, 8, 19), {
                origen: urlPersonal, uid: "externa-oficial"
            })
        ];
        const eventos = gestor.eventosDelDia(new Date(2026, 8, 19));
        compare(eventos.length, 1, "las dos fuentes se fusionan");
        compare(eventos[0].categoria, "festivos_oficiales", "categoría final");
        verify(String(eventos[0].fuenteId).indexOf("kde:") === 0,
               "la fuente regional de festivos tiene prioridad");
        compare(eventos[0].fuentes.length, 2, "procedencia conservada");
    }

    function test_20_prioridad_manual_entre_dos_fuentes_externas() {
        const fecha = new Date(2026, 8, 20);
        gestor.fuenteExterna.eventos = [
            eventoExterno("Evento duplicado", fecha, {
                origen: "https://baja.example/cal.ics", uid: "baja",
                fuente: { id: "baja", nombre: "Baja", origen: "https://baja.example/cal.ics",
                          tipo: "ics", prioridad: 30 }
            }),
            eventoExterno("Evento duplicado", fecha, {
                origen: "https://alta.example/cal.ics", uid: "alta",
                fuente: { id: "alta", nombre: "Alta", origen: "https://alta.example/cal.ics",
                          tipo: "ics", prioridad: 80 }
            })
        ];
        const eventos = gestor.eventosDelDia(fecha);
        compare(eventos.length, 1, "mismo evento fusionado");
        compare(eventos[0].fuenteId, "alta", "gana la prioridad manual mayor");
        compare(eventos[0].prioridad, 80, "se conserva la prioridad ganadora");
    }

    function test_21_marcadores_del_mes_derivados_del_modelo() {
        gestor.fuenteExterna.eventos = [
            eventoExterno("Fiesta oficial", new Date(2026, 8, 16), {
                origen: urlGoogle, uid: "oficial", categoria: "festivos_oficiales"
            }),
            eventoExterno("Eclipse de prueba", new Date(2026, 8, 16), {
                origen: urlGoogle, uid: "eclipse",
                categoria: "eventos_astronomicos"
            }),
            eventoExterno("Efeméride de prueba", new Date(2026, 8, 17), {
                origen: urlGoogle, uid: "historica",
                categoria: "efemerides_historicas"
            })
        ];
        const mapa = gestor.marcadoresDelMes(2026, 8);
        compare(mapa["2026-9-16"].length, 2, "dos categorías el mismo día");
        compare(mapa["2026-9-16"][0], "festivos_oficiales", "orden canónico");
        verify(mapa["2026-9-17"].indexOf("efemerides_historicas") >= 0,
               "la efeméride del día siguiente");
        compare(Object.keys(mapa).sort(), gestor.diasConEventos(2026, 8).sort(),
                "marcadores y días con eventos usan el mismo modelo");
    }

    function test_22_agrupacion_para_el_panel_de_detalles() {
        const grupos = Eventos.gruposDeEventos([
            { categoria: "festivos_oficiales", categorias: ["festivos_oficiales"] },
            { categoria: "celebraciones_culturales",
              categorias: ["celebraciones_culturales"] },
            { categoria: "fases_lunares", categorias: ["fases_lunares"] },
            { categoria: "eventos_personales", categorias: ["eventos_personales"] }
        ]);
        compare(grupos.map(function (g) { return g.clave; }),
                ["festivos", "celebraciones", "astronomia", "personales"],
                "solo grupos con contenido y en orden de presentación");
        compare(Eventos.grupoDeCategoria("fechas_internacionales"), "celebraciones",
                "las fechas internacionales van con las celebraciones");
        compare(Eventos.grupoDeCategoria("otros"), "otras", "resto");
    }

    function test_23_cache_y_actualizacion_de_las_uniones() {
        gestor.fuenteExterna.eventos = [
            eventoExterno("Evento en caché", new Date(2026, 8, 16), {
                origen: urlPersonal, uid: "cache-1"
            })
        ];
        tryCompare(caso, "conteoDia", 1, 2000);

        gestor.eventosDelDia(new Date(2026, 8, 16));
        gestor.marcadoresDelMes(2026, 8);
        const version = gestor.versionDatos;
        gestor.eventosDelDia(new Date(2026, 8, 16));
        compare(gestor.versionDatos, version, "consultar no invalida la caché");

        gestor.fuenteExterna.eventos = [];
        tryCompare(caso, "conteoDia", 0, 2000);
        verify(gestor.versionDatos > version,
               "cambiar los datos invalida la caché y la unión");
    }

    function test_24_el_filtro_invalida_marcadores_y_uniones() {
        gestor.fuenteExterna.eventos = [
            eventoExterno("Evento filtrado", new Date(2026, 8, 16), {
                origen: urlPersonal, uid: "filtro-1"
            })
        ];
        tryCompare(caso, "conteoDia", 1, 2000);
        const marcas = gestor.marcadoresDelMes(2026, 8);
        verify(marcas["2026-9-16"].indexOf("otros") >= 0, "el día está marcado");

        gestor.categoriasActivas = ["fases_lunares"];
        tryCompare(caso, "conteoDia", 0, 2000);
        compare(Object.keys(gestor.marcadoresDelMes(2026, 8)).length, 0,
                "los marcadores también se recalculan");
        compare(gestor.eventosDelDia(new Date(2026, 8, 16)).length, 0,
                "el filtro se aplica sin leer la caché antigua");
    }

    function test_25_equinoccio_externo_y_calculado_se_fusionan() {
        const instante = gestor.fuenteEstaciones.instante(2026, "primavera");
        const dia = new Date(instante.getFullYear(), instante.getMonth(), instante.getDate());
        gestor.fuenteExterna.eventos = [
            eventoExterno("Equinoccio de primavera", dia, {
                origen: urlPersonal, uid: "equinoccio-externo"
            })
        ];
        const estaciones = gestor.eventosDelDia(dia).filter(function (e) {
            return e.subtipo === "estacion";
        });
        compare(estaciones.length, 1, "el equinoccio no se repite");
        compare(estaciones[0].codigo, "primavera", "conserva el código de estación");
        compare(estaciones[0].fuentes.length, 2,
                "se conservan la fuente externa y el cálculo local");
        compare(estaciones[0].fuenteId, "calculo:estaciones",
                "la ficha principal conserva el instante calculado");
    }

    function test_26_un_festivo_de_tres_proveedores() {
        const fecha = new Date(2026, 8, 16);
        gestor.fuenteKde.entradas = [
            { nombre: "Día de la Independencia", categoria: "festivos_oficiales",
              tipo: "festivos", regla: "september 16" }
        ];
        gestor.fuenteExterna.eventos = [
            eventoExterno("Día de la Independencia", fecha, {
                origen: urlGoogle, uid: "g-independencia", descripcion: "Día festivo"
            }),
            eventoExterno("Día de la Independencia", fecha, {
                origen: urlApple, uid: "a-independencia"
            })
        ];
        const eventos = gestor.eventosDelDia(fecha);
        compare(eventos.length, 1, "los tres proveedores producen una sola ficha");
        compare(eventos[0].fuentes.length, 3, "se conservan las tres procedencias");
        compare(eventos[0].categoria, "festivos_oficiales", "categoría final");
    }

    function test_27_la_misma_fuente_registrada_dos_veces_no_se_duplica() {
        const url = "https://example.test/repetida.ics";
        gestor.fuentesExternas = [
            { id: "repetida-1", nombre: "Repetida 1", url: url,
              categoria: "otros", habilitada: true, prioridad: 50 },
            { id: "repetida-2", nombre: "Repetida 2", url: url,
              categoria: "otros", habilitada: true, prioridad: 50 }
        ];
        const activas = gestor.urlsEfectivas.filter(function (u) { return u === url; });
        compare(activas.length, 1, "solo una URL efectiva");
        tryVerify(function () { return gestor.fuenteExterna.fuentes.length <= 1; }, 2000,
                   "el coordinador tampoco crea dos fuentes");
    }

    function test_28_una_fase_lunar_con_varias_fuentes() {
        const cuartos = Fases.cuartosEnRango(new Date(2026, 9, 1), new Date(2026, 10, 1));
        const cuarto = cuartos[0];
        const dia = new Date(cuarto.momento.getFullYear(), cuarto.momento.getMonth(),
                             cuarto.momento.getDate());
        gestor.fuenteExterna.eventos = [
            eventoExterno(tituloDeFase(cuarto.codigo), dia, {
                origen: urlLunar, uid: "fase-a"
            }),
            eventoExterno(tituloDeFase(cuarto.codigo), dia, {
                origen: urlPersonal, uid: "fase-b"
            })
        ];
        const fases = gestor.eventosDelDia(dia).filter(function (e) {
            return e.subtipo === "fase_lunar";
        });
        compare(fases.length, 1, "una sola fase llena");
        compare(fases[0].fuentes.length, 2, "con las dos fuentes");
    }

    function test_29_una_fuente_remota_deshabilitada_no_se_descarga() {
        const url = "https://example.test/apagada.ics";
        gestor.fuentesExternas = [
            { id: "apagada", nombre: "Apagada", url: url, categoria: "otros",
              habilitada: false, prioridad: 50, actualizacionHoras: 24 }
        ];
        compare(gestor.urlsEfectivas.indexOf(url), -1, "no entra en las URLs efectivas");
        compare(gestor.eventosDelDia(new Date(2026, 8, 16)).length, 0,
                "no aporta eventos");
    }

    function test_30_los_marcadores_corresponden_a_los_eventos_del_dia() {
        gestor.fuenteExterna.eventos = [
            eventoExterno("Fiesta oficial", new Date(2026, 8, 16), {
                origen: urlGoogle, uid: "m-oficial", categoria: "festivos_oficiales"
            }),
            eventoExterno("Efeméride", new Date(2026, 8, 17), {
                origen: urlGoogle, uid: "m-historica",
                categoria: "efemerides_historicas"
            }),
            eventoExterno("Semana de prueba", new Date(2026, 8, 18), {
                fin: new Date(2026, 8, 21), origen: urlGoogle,
                uid: "m-semana", categoria: "conmemoraciones"
            })
        ];
        const mapa = gestor.marcadoresDelMes(2026, 8);
        for (const clave in mapa) {
            if (!Object.prototype.hasOwnProperty.call(mapa, clave))
                continue;
            const partes = clave.split("-");
            const fecha = new Date(parseInt(partes[0], 10),
                                   parseInt(partes[1], 10) - 1,
                                   parseInt(partes[2], 10));
            const eventos = gestor.eventosDelDia(fecha);
            verify(eventos.length > 0, "el día marcado tiene eventos: " + clave);
            for (let i = 0; i < mapa[clave].length; ++i) {
                const categoria = mapa[clave][i];
                verify(eventos.some(function (e) {
                    return e.categorias.indexOf(categoria) >= 0;
                }), "la categoría marcada está en los detalles: " + categoria);
            }
        }
    }
}
