/*
 * Fases lunares calculadas localmente.
 *
 * El cálculo es el mismo que usa MonthGrid para la fase del día: luna nueva de
 * referencia del 6 de enero de 2000 a las 18:14 UTC y mes sinódico medio. No
 * pretende sustituir a un calendario astronómico exacto; sirve como fuente
 * local de los cuatro cuartos para quien no quiera depender de un ICS.
 */

.pragma library

var REFERENCIA = Date.UTC(2000, 0, 6, 18, 14);
var SINODICO_DIAS = 29.530588853;
var SINODICO_MS = SINODICO_DIAS * 86400000;

var CODIGOS = ["nueva", "creciente", "llena", "menguante"];

/** Fracción del ciclo: 0 = luna nueva, 0.5 = llena. */
function fraccion(fecha) {
    if (!fecha || isNaN(fecha.getTime()))
        return 0;
    const dias = (fecha.getTime() - REFERENCIA) / 86400000;
    let valor = (dias % SINODICO_DIAS) / SINODICO_DIAS;
    if (valor < 0)
        valor += 1;
    return valor;
}

function codigoCuarto(indice) {
    return CODIGOS[indice] || "";
}

/**
 * Cuartos cuyo instante aproximado cae en [desde, hasta). Devuelve
 * [{ momento, codigo }] ordenado por momento.
 */
function cuartosEnRango(desde, hasta) {
    const salida = [];
    if (!desde || !hasta || isNaN(desde.getTime()) || isNaN(hasta.getTime())
            || hasta.getTime() <= desde.getTime())
        return salida;

    const kDesde = Math.floor((desde.getTime() - REFERENCIA) / SINODICO_MS) - 2;
    const kHasta = Math.ceil((hasta.getTime() - REFERENCIA) / SINODICO_MS) + 2;

    for (let k = kDesde; k <= kHasta; ++k) {
        for (let cuarto = 0; cuarto < 4; ++cuarto) {
            const instante = REFERENCIA + (k * SINODICO_MS) + (cuarto * SINODICO_MS / 4);
            if (instante < desde.getTime() || instante >= hasta.getTime())
                continue;
            salida.push({ momento: new Date(instante), codigo: CODIGOS[cuarto] });
        }
    }
    salida.sort(function (a, b) { return a.momento.getTime() - b.momento.getTime(); });
    return salida;
}
