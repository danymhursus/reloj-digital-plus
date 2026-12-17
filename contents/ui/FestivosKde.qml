/*
 * Festivos y conmemoraciones de la región de KDE.
 *
 * Interpreta las reglas del fichero que genera tools/kde_festivos.py en
 * contents/js/festivosKde.js, que son las mismas que usa el calendario de KDE:
 * es la fuente más completa (festivos, conmemoraciones civiles, culturales,
 * religiosas y escolares), pero su API QML no permite consultarla y el modelo de
 * eventos de su plugin no se puede recorrer desde QML.
 *
 * Cada equipo genera los suyos: la región sale de la configuración de KDE, así
 * que esto no está hecho para ningún país.
 *
 * No usa i18n: los nombres vienen del fichero original, en el idioma de la
 * región, y las reglas se devuelven como datos. Así se puede probar.
 */

import QtQuick
import "../js/festivosKde.js" as DatosKde
import "../js/eventos.js" as Eventos

QtObject {
    /** Entradas: [{ nombre, tipo, regla }]. Por defecto, las de la región. */
    property var entradas: DatosKde.entradas

    /** Región de la que salen los datos (informativo). */
    readonly property string region: DatosKde.region

    readonly property var meses: ["january", "february", "march", "april", "may", "june",
                                  "july", "august", "september", "october", "november", "december"]
    readonly property var diasSemana: ["sunday", "monday", "tuesday", "wednesday",
                                       "thursday", "friday", "saturday"]

    /** Pascua gregoriana (algoritmo de Gauss/Meeus). */
    function pascua(anio) {
        const a = anio % 19;
        const b = Math.floor(anio / 100);
        const c = anio % 100;
        const d = Math.floor(b / 4);
        const e = b % 4;
        const f = Math.floor((b + 8) / 25);
        const g = Math.floor((b - f + 1) / 3);
        const h = (19 * a + b - d - g + 15) % 30;
        const i = Math.floor(c / 4);
        const k = c % 4;
        const l = (32 + 2 * e + 2 * i - h - k) % 7;
        const m = Math.floor((a + 11 * h + 22 * l) / 451);
        const mes = Math.floor((h + l - 7 * m + 114) / 31);
        const dia = ((h + l - 7 * m + 114) % 31) + 1;
        return new Date(anio, mes - 1, dia);
    }

    /** Enésimo día de la semana de ese mes (first…fourth, last). */
    function enesimoDia(anio, mes, diaSemana, posicion) {
        if (posicion === "last") {
            const ultimo = new Date(anio, mes + 1, 0).getDate();
            const final = new Date(anio, mes, ultimo);
            const atras = (final.getDay() - diaSemana + 7) % 7;
            return new Date(anio, mes, ultimo - atras);
        }

        const orden = { first: 0, second: 1, third: 2, fourth: 3 }[posicion];
        if (orden === undefined)
            return null;

        const primero = new Date(anio, mes, 1);
        const desfase = (diaSemana - primero.getDay() + 7) % 7;
        return new Date(anio, mes, 1 + desfase + orden * 7);
    }

    /** Fecha que cumple esa regla en ese año, o null si no se entiende. */
    function fechaDeRegla(regla, anio) {
        const texto = String(regla || "").toLowerCase().trim();
        if (texto.length === 0)
            return null;

        if (texto === "easter")
            return pascua(anio);

        let m = texto.match(/^easter\s+(minus|plus)\s+(\d+)\s*(days?)?$/);
        if (m) {
            const base = pascua(anio);
            const salto = (m[1] === "minus" ? -1 : 1) * parseInt(m[2], 10);
            return new Date(anio, base.getMonth(), base.getDate() + salto);
        }

        m = texto.match(/^(first|second|third|fourth|last)\s+([a-z]+)\s+in\s+([a-z]+)$/);
        if (m) {
            const diaSemana = diasSemana.indexOf(m[2]);
            const mes = meses.indexOf(m[3]);
            if (diaSemana < 0 || mes < 0)
                return null;
            return enesimoDia(anio, mes, diaSemana, m[1]);
        }

        m = texto.match(/^([a-z]+)\s+after\s+([a-z]+)\s+(\d+)$/);
        if (m) {
            const diaSemana = diasSemana.indexOf(m[1]);
            const mes = meses.indexOf(m[2]);
            const dia = parseInt(m[3], 10);
            if (diaSemana < 0 || mes < 0)
                return null;
            const base = new Date(anio, mes, dia);
            const salto = (diaSemana - base.getDay() + 7) % 7;
            return new Date(anio, mes, dia + (salto === 0 ? 7 : salto));
        }

        m = texto.match(/^([a-z]+)\s+(\d+)$/);
        if (m) {
            const mes = meses.indexOf(m[1]);
            if (mes < 0)
                return null;
            return new Date(anio, mes, parseInt(m[2], 10));
        }

        return null;
    }

    /** Categoría canónica de una entrada; acepta también datos antiguos con `tipo`. */
    function categoriaDeEntrada(entrada) {
        if (entrada.categoria && Eventos.esCategoria(entrada.categoria))
            return entrada.categoria;

        const texto = entrada.categoria || entrada.tipo || "";
        return Eventos.categoriaKde(texto, entrada.nombre) || Eventos.OTROS;
    }

    /** Tipo legado que se conserva para consumidores antiguos. */
    function tipoLegado(entrada, categoria) {
        if (entrada.tipo)
            return String(entrada.tipo);
        switch (categoria) {
        case Eventos.FESTIVOS_OFICIALES:
            return "festivos";
        case Eventos.CONMEMORACIONES:
        case Eventos.CELEBRACIONES_CULTURALES:
        case Eventos.CELEBRACIONES_RELIGIOSAS:
        case Eventos.FECHAS_INTERNACIONALES:
        case Eventos.EFEMERIDES_HISTORICAS:
            return "celebraciones";
        default:
            return "otras";
        }
    }

    /** Festivos de ese día: [{ nombre, tipo, categoria }]. */
    function festivosDe(fecha) {
        if (!fecha || isNaN(fecha.getTime()))
            return [];

        const anio = fecha.getFullYear();
        const lista = [];

        for (let i = 0; i < entradas.length; ++i) {
            const entrada = entradas[i];
            const cuando = fechaDeRegla(entrada.regla, anio);
            if (!cuando)
                continue;
            if (cuando.getFullYear() === fecha.getFullYear()
                    && cuando.getMonth() === fecha.getMonth()
                    && cuando.getDate() === fecha.getDate()) {
                const categoria = categoriaDeEntrada(entrada);
                lista.push({
                    nombre: entrada.nombre,
                    tipo: tipoLegado(entrada, categoria),
                    categoria: categoria
                });
            }
        }

        return lista;
    }
}
