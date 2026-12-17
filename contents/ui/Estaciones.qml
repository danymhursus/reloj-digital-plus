/*
 * Inicios de las estaciones: equinoccios y solsticios.
 *
 * El plugin `astronomicalevents` de KDE publica justo «fases lunares, solsticios
 * y equinoccios». Las fases lunares ya llegan por el calendario externo, pero las
 * estaciones no las daba nadie: por eso el calendario marcaba días que después no
 * aparecían en los detalles del día.
 *
 * Algoritmo de Meeus (Astronomical Algorithms, capítulo 27): los polinomios de
 * partida, los 24 términos periódicos y la corrección ΔT. Precisión de alrededor
 * de un minuto, de sobra para marcar el día. Se devuelven códigos; el texto lo
 * pone la interfaz con i18n.
 *
 * Referencia usada para comprobarlo: el API de estaciones del Observatorio Naval
 * de Estados Unidos (aa.usno.navy.mil/api/seasons), que da los instantes en UTC.
 */

import QtQuick

QtObject {
    /** Términos periódicos de Meeus (tabla 27.C): [A, B, C]. */
    readonly property var terminos: [
        [485, 324.96, 1934.136],
        [203, 337.23, 32964.467],
        [199, 342.08, 20.186],
        [182, 27.85, 445267.112],
        [156, 73.14, 45036.886],
        [136, 171.52, 22518.443],
        [77, 222.54, 65928.934],
        [74, 296.72, 3034.906],
        [70, 243.58, 9037.513],
        [58, 119.81, 33718.147],
        [52, 297.17, 150.678],
        [50, 21.02, 2281.226],
        [45, 247.54, 29929.562],
        [44, 325.15, 31555.956],
        [29, 60.93, 4443.417],
        [18, 155.12, 67555.328],
        [17, 288.79, 4562.452],
        [16, 198.04, 62894.029],
        [14, 199.76, 31436.921],
        [12, 95.39, 14577.848],
        [12, 287.11, 31931.756],
        [12, 320.81, 34777.259],
        [9, 227.73, 1222.114],
        [8, 15.45, 16859.074]
    ]

    readonly property real radian: Math.PI / 180
    readonly property real diaJulianoUnix: 2440587.5

    /** Polinomio de partida del instante, en día juliano. */
    function diaJuliano0(anio, cual) {
        const y = (anio - 2000) / 1000;
        switch (cual) {
        case "primavera":
            return 2451623.80984 + 365242.37404 * y + 0.05169 * y * y
                   - 0.00411 * y * y * y - 0.00057 * y * y * y * y;
        case "verano":
            return 2451716.56767 + 365241.62603 * y + 0.00325 * y * y
                   + 0.00888 * y * y * y - 0.00030 * y * y * y * y;
        case "otono":
            return 2451810.21715 + 365242.01767 * y - 0.11575 * y * y
                   + 0.00337 * y * y * y + 0.00078 * y * y * y * y;
        default: // invierno
            return 2451900.05952 + 365242.74049 * y - 0.06223 * y * y
                   - 0.00823 * y * y * y + 0.00032 * y * y * y * y;
        }
    }

    /** Corrección ΔT aproximada (Espenak y Meeus), en segundos. */
    function deltaT(anio) {
        const t = anio - 2000;
        return 62.92 + 0.32217 * t + 0.005589 * t * t;
    }

    /** Instante del inicio de esa estación, en hora local. */
    function instante(anio, cual) {
        const jde0 = diaJuliano0(anio, cual);
        const t = (jde0 - 2451545.0) / 36525;
        const w = (35999.373 * t - 2.47) * radian;
        const dl = 1 + 0.0334 * Math.cos(w) + 0.0007 * Math.cos(2 * w);

        let s = 0;
        for (let i = 0; i < terminos.length; ++i) {
            const fila = terminos[i];
            s += fila[0] * Math.cos((fila[1] + fila[2] * t) * radian);
        }

        const jde = jde0 + (0.00001 * s) / dl;
        const segundos = (jde - diaJulianoUnix) * 86400 - deltaT(anio);
        return new Date(Math.round(segundos * 1000));
    }

    /** Las cuatro estaciones de ese año, en orden. */
    function estacionesDelAnio(anio) {
        return [
            { codigo: "primavera", fecha: instante(anio, "primavera") },
            { codigo: "verano", fecha: instante(anio, "verano") },
            { codigo: "otono", fecha: instante(anio, "otono") },
            { codigo: "invierno", fecha: instante(anio, "invierno") }
        ];
    }

    /** Código de la estación que empieza ese día (vacío si no empieza ninguna). */
    function estacionDe(fecha) {
        if (!fecha || isNaN(fecha.getTime()))
            return "";

        const estaciones = estacionesDelAnio(fecha.getFullYear());
        for (let i = 0; i < estaciones.length; ++i) {
            const inicio = estaciones[i].fecha;
            if (inicio.getFullYear() === fecha.getFullYear()
                    && inicio.getMonth() === fecha.getMonth()
                    && inicio.getDate() === fecha.getDate())
                return estaciones[i].codigo;
        }
        return "";
    }

    /**
     * Estación vigente ese día (código del inicio que la abrió), en el
     * hemisferio norte. Para el sur la interfaz invierte los nombres.
     */
    function estacionActual(fecha) {
        if (!fecha || isNaN(fecha.getTime()))
            return "";

        const anio = fecha.getFullYear();
        const instantes = [];
        for (let y = anio - 1; y <= anio; ++y) {
            const estaciones = estacionesDelAnio(y);
            for (let i = 0; i < estaciones.length; ++i)
                instantes.push(estaciones[i]);
        }
        instantes.sort(function (a, b) {
            return a.fecha.getTime() - b.fecha.getTime();
        });

        let actual = "";
        for (let i = 0; i < instantes.length; ++i) {
            if (instantes[i].fecha.getTime() <= fecha.getTime())
                actual = instantes[i].codigo;
            else
                break;
        }
        return actual;
    }
}
