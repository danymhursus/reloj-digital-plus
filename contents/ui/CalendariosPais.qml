/*
 * Calendarios de festivos según el país del sistema.
 *
 * El widget no está hecho para ningún país: mira el idioma y el país de la
 * configuración regional (por ejemplo `es_MX`) y de ahí saca los calendarios de
 * festivos que correspondan. Así, quien lo instale en Alemania ve los festivos
 * alemanes sin tocar nada.
 *
 * Se usan dos fuentes, las dos públicas y en formato ICS:
 *
 * 1. Los calendarios de festivos de Google, que son los más completos (incluyen
 *    días que no son festivos oficiales). Sus identificadores no siguen ningún
 *    patrón, así que van en una tabla con los comprobados uno a uno.
 * 2. Los de Apple, que sí siguen un patrón: `pais_idioma` con el mismo código de
 *    región que usa KDE (`mx_es`). Se usan como respaldo cuando el país no está
 *    en la tabla de Google, y también junto a ella: si un calendario no existe,
 *    simplemente no aporta eventos.
 *
 * El de fases lunares no depende del país y se puede añadir aparte.
 */

import QtQuick

QtObject {
    /** Identificadores de Google comprobados (país → identificador). */
    readonly property var google: ({
        MX: "es.mexican%23holiday%40group.v.calendar.google.com",
        US: "en.usa%23holiday%40group.v.calendar.google.com",
        ES: "es.spain%23holiday%40group.v.calendar.google.com",
        DE: "de.german%23holiday%40group.v.calendar.google.com",
        FR: "fr.french%23holiday%40group.v.calendar.google.com",
        IT: "it.italian%23holiday%40group.v.calendar.google.com",
        PT: "pt.portuguese%23holiday%40group.v.calendar.google.com",
        BR: "pt.brazilian%23holiday%40group.v.calendar.google.com",
        GB: "en.uk%23holiday%40group.v.calendar.google.com",
        NL: "nl.dutch%23holiday%40group.v.calendar.google.com",
        PL: "pl.polish%23holiday%40group.v.calendar.google.com",
        RU: "ru.russian%23holiday%40group.v.calendar.google.com",
        JP: "ja.japanese%23holiday%40group.v.calendar.google.com",
        IN: "en.indian%23holiday%40group.v.calendar.google.com",
        CA: "en.canadian%23holiday%40group.v.calendar.google.com"
    })

    /** Calendario público de fases lunares (no depende del país). */
    readonly property string urlFasesLunares: "https://calendar.google.com/calendar/ical/ht3jlfaac5lfd6263ulfh4tql8%40group.calendar.google.com/public/basic.ics"

    /** Código de país de la configuración regional, en mayúsculas (MX, DE…). */
    function codigoPais(nombreLocale) {
        const partes = String(nombreLocale || "").split("_");
        return partes.length > 1 ? partes[1].toUpperCase() : "";
    }

    /** Código de región al estilo de KDE y Apple: pais_idioma (mx_es). */
    function codigoRegion(nombreLocale) {
        const partes = String(nombreLocale || "").split("_");
        if (partes.length < 2)
            return "";
        return partes[1].toLowerCase() + "_" + partes[0].toLowerCase();
    }

    /** URL del calendario de festivos de Google de ese país, o vacío. */
    function urlGoogle(codigo) {
        const id = google[String(codigo || "").toUpperCase()];
        return id ? "https://calendar.google.com/calendar/ical/" + id + "/public/basic.ics" : "";
    }

    /** URL del calendario de festivos de Apple de esa región, o vacío. */
    function urlApple(region) {
        if (!region || String(region).length === 0)
            return "";
        return "https://calendars.icloud.com/holidays/" + String(region).toLowerCase() + ".ics";
    }

    /**
     * Calendarios de festivos de un país concreto (código ISO). El idioma se usa
     * para el calendario de Apple, que va por región (mx_es, de_de…).
     */
    function urlsDeCodigo(codigo, idioma) {
        const lista = [];
        const pais = String(codigo || "").toUpperCase();

        const deGoogle = urlGoogle(pais);
        if (deGoogle.length > 0)
            lista.push(deGoogle);

        const lengua = (idioma && String(idioma).length > 0)
                       ? String(idioma) : String(Qt.locale().name).split("_")[0];
        if (pais.length > 0)
            lista.push(urlApple(pais.toLowerCase() + "_" + lengua.toLowerCase()));

        return lista;
    }

    /**
     * Calendarios de festivos que corresponden a esa configuración regional.
     * Devuelve los dos (Google y Apple) porque se descartan solos si no existen
     * o no traen nada; el panel deduplica lo que venga repetido.
     */
    /**
     * Lista final de calendarios que usa el widget. Es una función pura para
     * poder probarla: el error que nos mordió fue mezclar el calendario de fases
     * lunares dentro de la casilla del país, de modo que al desmarcarla
     * desaparecían también las fases (y con ellas todo, si no había ningún
     * calendario añadido a mano).
     */
    function listaDeCalendarios(nombreLocale, automaticos, fasesLunares, urlsConfiguradas) {
        const lista = [];

        if (automaticos) {
            const delPais = urlsDePais(nombreLocale);
            for (let i = 0; i < delPais.length; ++i)
                lista.push(delPais[i]);
        }

        // Las fases lunares no dependen del país: su casilla manda.
        if (fasesLunares && lista.indexOf(urlFasesLunares) < 0)
            lista.push(urlFasesLunares);

        const partes = String(urlsConfiguradas || "").split("\n");
        for (let i = 0; i < partes.length; ++i) {
            const url = partes[i].trim();
            if (url.length > 0 && lista.indexOf(url) < 0)
                lista.push(url);
        }

        return lista;
    }

    function urlsDePais(nombreLocale) {
        const nombre = String(nombreLocale || "");
        return urlsDeCodigo(codigoPais(nombre), nombre.split("_")[0]);
    }
}
