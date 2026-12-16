/*
 * Reloj Digital+ — clasificación de condiciones meteorológicas.
 *
 * Traduce el código WMO que devuelve Open-Meteo a una de las condiciones que
 * entiende la interfaz. La obtención de datos y el dibujo de los iconos viven
 * en otros componentes: aquí solo está la lógica, sin red ni aspecto visual.
 */

.pragma library

/**
 * @param {number|string} codigo Código WMO de Open-Meteo.
 * @returns {string} clear, partly-cloudy, overcast, fog, light-rain,
 *                   heavy-rain, snow, thunderstorm o unavailable.
 */
function categoria(codigo) {
    const c = Number(codigo);
    if (isNaN(c) || c < 0)
        return "unavailable";

    if (c === 0)
        return "clear";
    if (c === 1 || c === 2)
        return "partly-cloudy";
    if (c === 3)
        return "overcast";
    if (c === 45 || c === 48)
        return "fog";

    // Llovizna, lluvia ligera/moderada y chubascos ligeros.
    if ([51, 53, 55, 56, 57, 61, 63, 66, 67, 80, 81].indexOf(c) !== -1)
        return "light-rain";
    // Lluvia fuerte y chubascos fuertes.
    if (c === 65 || c === 82)
        return "heavy-rain";

    // Nieve, nieve granular y chubascos de nieve.
    if ([71, 73, 75, 77, 85, 86].indexOf(c) !== -1)
        return "snow";

    if (c === 95 || c === 96 || c === 99)
        return "thunderstorm";

    return "unavailable";
}
