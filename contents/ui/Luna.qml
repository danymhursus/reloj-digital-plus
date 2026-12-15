/*
 * Fases lunares del calendario de Google.
 *
 * Ese calendario titula sus eventos en inglés y con la hora en UTC:
 * «First quarter 4:13pm». Aquí se reconocen las cuatro fases y se convierte la
 * hora, para que la interfaz pueda decir «Cuarto creciente (10:13)» y explicar
 * en qué consiste.
 *
 * No usa i18n: devuelve claves y el texto lo pone la interfaz. Así se puede
 * probar sin depender de las traducciones.
 */

import QtQuick

QtObject {
    /** Las cuatro fases, con el nombre que usa el calendario y su icono. */
    readonly property var fases: [
        { clave: "nueva", ingles: "new moon", icono: "\u{1F311}" },
        { clave: "creciente", ingles: "first quarter", icono: "\u{1F313}" },
        { clave: "llena", ingles: "full moon", icono: "\u{1F315}" },
        { clave: "menguante", ingles: "last quarter", icono: "\u{1F317}" }
    ]

    /** Icono de la fase (los glifos de luna de Unicode). */
    function iconoDe(clave) {
        for (let i = 0; i < fases.length; ++i) {
            if (fases[i].clave === clave)
                return fases[i].icono;
        }
        return "";
    }

    /** Clave de la fase, o vacío si el título no es de una fase lunar. */
    function claveDe(titulo) {
        const texto = String(titulo || "").toLowerCase();
        for (let i = 0; i < fases.length; ++i) {
            if (texto.indexOf(fases[i].ingles) >= 0)
                return fases[i].clave;
        }
        return "";
    }

    /**
     * Momento de la fase, en hora local, a partir de la hora que trae el título
     * (que el calendario da en UTC). Devuelve null si no hay hora.
     */
    function momentoDe(titulo, dia) {
        if (!dia || isNaN(dia.getTime()))
            return null;

        const coincidencia = String(titulo || "").match(/(\d{1,2}):(\d{2})\s*(am|pm)?/i);
        if (!coincidencia)
            return null;

        let hora = parseInt(coincidencia[1], 10);
        const minuto = parseInt(coincidencia[2], 10);
        const sufijo = String(coincidencia[3] || "").toLowerCase();

        if (sufijo === "pm" && hora < 12)
            hora += 12;
        if (sufijo === "am" && hora === 12)
            hora = 0;

        return new Date(Date.UTC(dia.getFullYear(), dia.getMonth(), dia.getDate(), hora, minuto));
    }

    /** Desglose: { clave, momento }. */
    function desglosar(titulo, dia) {
        return { clave: claveDe(titulo), momento: momentoDe(titulo, dia) };
    }
}
