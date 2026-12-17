/*
 * Expansión de eventos recurrentes iCalendar.
 *
 * Soporta las reglas que traen los calendarios reales del widget: festivos
 * anuales de Apple con BYMONTH/BYDAY ordinal y reglas diarias, semanales,
 * mensuales y anuales sencillas. No pretende implementar todo RFC 5545: se
 * ignoran BYSETPOS y las horas/minutos de repetición, y TZID se interpreta como
 * hora local (solo «Z» se trata como UTC), porque QML no expone QTimeZone.
 *
 * Las instancias generadas conservan UID y origen; RECURRENCE-ID usa el
 * instante de inicio en ISO para que una sobrescritura del mismo ICS sustituya
 * exactamente a su ocurrencia.
 */

.pragma library

var DIAS = { SU: 0, MO: 1, TU: 2, WE: 3, TH: 4, FR: 5, SA: 6 };

function esUtc(evento) {
    return evento && evento.todoElDia !== true
           && String(evento.zonaHoraria || "").toUpperCase() === "UTC";
}

function partes(fecha, utc) {
    if (utc) {
        return {
            y: fecha.getUTCFullYear(), m: fecha.getUTCMonth(), d: fecha.getUTCDate(),
            h: fecha.getUTCHours(), mi: fecha.getUTCMinutes(), s: fecha.getUTCSeconds(),
            dow: fecha.getUTCDay()
        };
    }
    return {
        y: fecha.getFullYear(), m: fecha.getMonth(), d: fecha.getDate(),
        h: fecha.getHours(), mi: fecha.getMinutes(), s: fecha.getSeconds(),
        dow: fecha.getDay()
    };
}

function crear(y, m, d, h, mi, s, utc) {
    return utc ? new Date(Date.UTC(y, m, d, h || 0, mi || 0, s || 0))
               : new Date(y, m, d, h || 0, mi || 0, s || 0);
}

function ultimoDiaMes(anio, mes) {
    return new Date(anio, mes + 1, 0).getDate();
}

function diferenciaDias(a, b) {
    return Math.round((Date.UTC(a.y, a.m, a.d) - Date.UTC(b.y, b.m, b.d)) / 86400000);
}

function inicioSemana(p, wkst) {
    const desplazamiento = (p.dow - wkst + 7) % 7;
    const fecha = new Date(Date.UTC(p.y, p.m, p.d - desplazamiento));
    return { y: fecha.getUTCFullYear(), m: fecha.getUTCMonth(), d: fecha.getUTCDate() };
}

function diaSemanaDe(anio, mes, dia) {
    return new Date(Date.UTC(anio, mes, dia)).getUTCDay();
}

function ordinalEnMes(p, diaSemana) {
    if (diaSemanaDe(p.y, p.m, p.d) !== diaSemana)
        return { adelante: 0, atras: 0, total: 0 };

    let adelante = 0;
    for (let d = 1; d <= p.d; ++d) {
        if (diaSemanaDe(p.y, p.m, d) === diaSemana)
            ++adelante;
    }
    let total = 0;
    const ultimo = ultimoDiaMes(p.y, p.m);
    for (let d = 1; d <= ultimo; ++d) {
        if (diaSemanaDe(p.y, p.m, d) === diaSemana)
            ++total;
    }
    return { adelante: adelante, atras: total - adelante + 1, total: total };
}

function ordinalEnAnio(p, diaSemana) {
    if (diaSemanaDe(p.y, p.m, p.d) !== diaSemana)
        return { adelante: 0, atras: 0 };

    let adelante = 0;
    const inicio = Date.UTC(p.y, 0, 1);
    const diaActual = Date.UTC(p.y, p.m, p.d);
    const totalDias = Math.round((diaActual - inicio) / 86400000) + 1;
    for (let d = 0; d < totalDias; ++d) {
        const fecha = new Date(inicio + d * 86400000);
        if (fecha.getUTCDay() === diaSemana)
            ++adelante;
    }
    let total = 0;
    for (let d = 0; d < 366; ++d) {
        const fecha = new Date(inicio + d * 86400000);
        if (fecha.getUTCFullYear() !== p.y)
            break;
        if (fecha.getUTCDay() === diaSemana)
            ++total;
    }
    return { adelante: adelante, atras: total - adelante + 1 };
}

function parsearFecha(texto) {
    const m = String(texto || "").trim().match(
        /^(\d{4})(\d{2})(\d{2})(?:T(\d{2})(\d{2})(\d{2})(Z)?)?$/);
    if (!m)
        return null;
    const anio = parseInt(m[1], 10);
    const mes = parseInt(m[2], 10) - 1;
    const dia = parseInt(m[3], 10);
    if (m[4] === undefined)
        return new Date(anio, mes, dia);
    const hora = parseInt(m[4], 10);
    const minuto = parseInt(m[5], 10);
    const segundo = parseInt(m[6], 10);
    return m[7] === "Z"
            ? new Date(Date.UTC(anio, mes, dia, hora, minuto, segundo))
            : new Date(anio, mes, dia, hora, minuto, segundo);
}

function parsearByDay(texto) {
    const salida = [];
    const partesByDay = String(texto || "").split(",");
    for (let i = 0; i < partesByDay.length; ++i) {
        const token = partesByDay[i].trim().toUpperCase();
        const m = token.match(/^([+-]?\d+)?(SU|MO|TU|WE|TH|FR|SA)$/);
        if (!m)
            continue;
        salida.push({
            orden: m[1] ? parseInt(m[1], 10) : 0,
            dia: DIAS[m[2]]
        });
    }
    return salida;
}

function parsearRegla(texto) {
    let reglaTexto = String(texto || "").trim();
    if (reglaTexto.toUpperCase().indexOf("RRULE:") === 0)
        reglaTexto = reglaTexto.substring(6);
    if (reglaTexto.length === 0)
        return null;

    const regla = {
        freq: "",
        interval: 1,
        count: 0,
        until: null,
        bymonth: [],
        bymonthday: [],
        byday: [],
        wkst: DIAS.MO
    };

    const partesRegla = reglaTexto.split(";");
    for (let i = 0; i < partesRegla.length; ++i) {
        const igual = partesRegla[i].indexOf("=");
        if (igual < 0)
            continue;
        const nombre = partesRegla[i].substring(0, igual).trim().toUpperCase();
        const valor = partesRegla[i].substring(igual + 1).trim();

        if (nombre === "FREQ") {
            regla.freq = valor.toUpperCase();
        } else if (nombre === "INTERVAL") {
            const numero = parseInt(valor, 10);
            if (isFinite(numero) && numero > 0)
                regla.interval = numero;
        } else if (nombre === "COUNT") {
            const numero = parseInt(valor, 10);
            if (isFinite(numero) && numero > 0)
                regla.count = numero;
        } else if (nombre === "UNTIL") {
            const fecha = parsearFecha(valor);
            if (fecha)
                regla.until = fecha;
        } else if (nombre === "BYMONTH") {
            const valores = valor.split(",");
            for (let j = 0; j < valores.length; ++j) {
                const numero = parseInt(valores[j], 10);
                if (isFinite(numero) && numero >= 1 && numero <= 12)
                    regla.bymonth.push(numero);
            }
        } else if (nombre === "BYMONTHDAY") {
            const valores = valor.split(",");
            for (let j = 0; j < valores.length; ++j) {
                const numero = parseInt(valores[j], 10);
                if (isFinite(numero) && numero !== 0)
                    regla.bymonthday.push(numero);
            }
        } else if (nombre === "BYDAY") {
            regla.byday = parsearByDay(valor);
        } else if (nombre === "WKST") {
            const dia = DIAS[valor.toUpperCase()];
            if (dia !== undefined)
                regla.wkst = dia;
        }
    }

    if (["DAILY", "WEEKLY", "MONTHLY", "YEARLY"].indexOf(regla.freq) < 0)
        return null;
    return regla;
}

function cumpleBymonth(regla, p) {
    return regla.bymonth.length === 0 || regla.bymonth.indexOf(p.m + 1) >= 0;
}

function cumpleBymonthday(regla, p) {
    if (regla.bymonthday.length === 0)
        return null;
    const ultimo = ultimoDiaMes(p.y, p.m);
    for (let i = 0; i < regla.bymonthday.length; ++i) {
        let dia = regla.bymonthday[i];
        if (dia < 0)
            dia = ultimo + dia + 1;
        if (dia === p.d)
            return true;
    }
    return false;
}

function cumpleByday(regla, p) {
    if (regla.byday.length === 0)
        return null;
    for (let i = 0; i < regla.byday.length; ++i) {
        const entrada = regla.byday[i];
        if (entrada.dia !== p.dow)
            continue;
        if (entrada.orden === 0)
            return true;

        let posicion;
        if (regla.freq === "YEARLY" && regla.bymonth.length === 0)
            posicion = ordinalEnAnio(p, entrada.dia);
        else
            posicion = ordinalEnMes(p, entrada.dia);

        if (entrada.orden > 0 && posicion.adelante === entrada.orden)
            return true;
        if (entrada.orden < 0 && posicion.atras === -entrada.orden)
            return true;
    }
    return false;
}

function coincide(regla, inicioMaestro, p, utc) {
    const m = partes(inicioMaestro, utc);
    let intervaloOk = false;

    switch (regla.freq) {
    case "DAILY":
        intervaloOk = diferenciaDias(p, m) % regla.interval === 0;
        break;
    case "WEEKLY":
        intervaloOk = (diferenciaDias(inicioSemana(p, regla.wkst),
                                       inicioSemana(m, regla.wkst))
                       / 7) % regla.interval === 0;
        break;
    case "MONTHLY":
        intervaloOk = ((p.y - m.y) * 12 + (p.m - m.m)) % regla.interval === 0;
        break;
    case "YEARLY":
        intervaloOk = (p.y - m.y) % regla.interval === 0;
        break;
    }
    if (!intervaloOk)
        return false;
    if (!cumpleBymonth(regla, p))
        return false;

    const porMes = cumpleBymonthday(regla, p);
    const porDia = cumpleByday(regla, p);
    if (porMes !== null && porDia !== null)
        return porMes || porDia;
    if (porMes !== null)
        return porMes;
    if (porDia !== null)
        return porDia;

    switch (regla.freq) {
    case "WEEKLY":
        return p.dow === m.dow;
    case "MONTHLY":
        return p.d === m.d;
    case "YEARLY":
        if (regla.bymonth.length > 0)
            return p.d === m.d;
        return p.m === m.m && p.d === m.d;
    default:
        return true;
    }
}

function duracionEvento(evento, utc) {
    if (evento.todoElDia) {
        if (!evento.fin)
            return { dias: 1, ms: 0 };
        const inicio = partes(evento.inicio, false);
        const fin = partes(evento.fin, false);
        return { dias: Math.max(1, diferenciaDias(fin, inicio)), ms: 0 };
    }
    if (evento.fin && evento.fin.getTime() > evento.inicio.getTime())
        return { dias: 0, ms: evento.fin.getTime() - evento.inicio.getTime() };
    return { dias: 0, ms: 0 };
}

function finDeInstancia(maestro, inicio, duracion) {
    if (maestro.todoElDia) {
        const p = partes(inicio, false);
        return new Date(p.y, p.m, p.d + duracion.dias);
    }
    if (duracion.ms > 0)
        return new Date(inicio.getTime() + duracion.ms);
    return null;
}

function tocaRango(inicio, fin, todoElDia, desde, hasta) {
    let final = fin ? fin.getTime() : inicio.getTime();
    if (!fin && todoElDia)
        final = new Date(inicio.getFullYear(), inicio.getMonth(),
                         inicio.getDate() + 1).getTime();
    if (final <= inicio.getTime())
        final = inicio.getTime() + 1;
    return inicio.getTime() < hasta.getTime() && final > desde.getTime();
}

function fechaExcluida(inicio, exdates, utc) {
    if (!Array.isArray(exdates))
        return false;
    for (let i = 0; i < exdates.length; ++i) {
        const exdate = exdates[i];
        if (!(exdate instanceof Date) || isNaN(exdate.getTime()))
            continue;
        if (exdate.getTime() === inicio.getTime())
            return true;
        if (!utc && exdate.getFullYear() === inicio.getFullYear()
                && exdate.getMonth() === inicio.getMonth()
                && exdate.getDate() === inicio.getDate()
                && inicio.getHours() === 0 && inicio.getMinutes() === 0)
            return true;
    }
    return false;
}

function copiarConInicio(evento, inicio, duracion) {
    const copia = {};
    for (const campo in evento) {
        if (Object.prototype.hasOwnProperty.call(evento, campo))
            copia[campo] = evento[campo];
    }
    copia.inicio = inicio;
    copia.fin = finDeInstancia(evento, inicio, duracion);
    copia.recurrenceId = inicio.toISOString();
    copia.rrule = "";
    copia.exdates = [];
    copia.rdates = [];
    return copia;
}

function activoEnRango(evento, desde, hasta) {
    if (!evento || !(evento.inicio instanceof Date)
            || isNaN(evento.inicio.getTime()))
        return false;
    if (String(evento.estado || "").toUpperCase() === "CANCELLED")
        return false;
    return tocaRango(evento.inicio, evento.fin, evento.todoElDia, desde, hasta);
}

/**
 * Instancias de un maestro recurrente que tocan [desde, hasta). `excluidas`
 * contiene los RECURRENCE-ID (en ISO) que ya tienen una sobrescritura.
 */
function instanciasDeMaestro(maestro, desde, hasta, excluidas) {
    const regla = parsearRegla(maestro.rrule);
    if (!regla && !(maestro.rdates && maestro.rdates.length > 0))
        return [];
    if (String(maestro.estado || "").toUpperCase() === "CANCELLED")
        return [];

    const salida = [];
    const utc = esUtc(maestro);
    const p = partes(maestro.inicio, utc);
    const duracion = duracionEvento(maestro, utc);
    const usadas = {};

    if (regla) {
        let cursor = crear(p.y, p.m, p.d, 0, 0, 0, utc);
        let cuenta = 0;
        const limiteDias = 60000;

        for (let i = 0; i < limiteDias; ++i) {
            if (cursor.getTime() >= hasta.getTime())
                break;
            const c = partes(cursor, utc);

            if (coincide(regla, maestro.inicio, c, utc)) {
                const inicio = crear(c.y, c.m, c.d, p.h, p.mi, p.s, utc);
                if (inicio.getTime() >= maestro.inicio.getTime()) {
                    if (regla.until && inicio.getTime() > regla.until.getTime())
                        break;
                    if (regla.count > 0 && cuenta >= regla.count)
                        break;
                    ++cuenta;

                    const clave = inicio.toISOString();
                    usadas[clave] = true;
                    if (!fechaExcluida(inicio, maestro.exdates, utc)
                            && !(excluidas && excluidas[clave])) {
                        const instancia = copiarConInicio(maestro, inicio, duracion);
                        if (tocaRango(inicio, instancia.fin, maestro.todoElDia,
                                      desde, hasta))
                            salida.push(instancia);
                    }
                    if (regla.count > 0 && cuenta >= regla.count)
                        break;
                }
            }
            cursor = crear(c.y, c.m, c.d + 1, 0, 0, 0, utc);
        }
    } else {
        // Sin RRULE pero con RDATE: DTSTART es la primera ocurrencia.
        const inicio = new Date(maestro.inicio.getTime());
        const clave = inicio.toISOString();
        usadas[clave] = true;
        if (!fechaExcluida(inicio, maestro.exdates, utc)
                && !(excluidas && excluidas[clave])) {
            const instancia = copiarConInicio(maestro, inicio, duracion);
            if (tocaRango(inicio, instancia.fin, maestro.todoElDia, desde, hasta))
                salida.push(instancia);
        }
    }

    for (let i = 0; maestro.rdates && i < maestro.rdates.length; ++i) {
        const fecha = maestro.rdates[i];
        if (!(fecha instanceof Date) || isNaN(fecha.getTime()))
            continue;
        let inicio;
        if (maestro.todoElDia) {
            inicio = new Date(fecha.getFullYear(), fecha.getMonth(), fecha.getDate());
        } else {
            const horaFecha = utc ? fecha.getUTCHours() : fecha.getHours();
            const minutoFecha = utc ? fecha.getUTCMinutes() : fecha.getMinutes();
            const segundoFecha = utc ? fecha.getUTCSeconds() : fecha.getSeconds();
            const tieneHora = horaFecha !== 0 || minutoFecha !== 0 || segundoFecha !== 0;
            const hora = tieneHora ? horaFecha : p.h;
            const minuto = tieneHora ? minutoFecha : p.mi;
            const segundo = tieneHora ? segundoFecha : p.s;
            inicio = utc
                    ? new Date(Date.UTC(fecha.getUTCFullYear(), fecha.getUTCMonth(),
                                        fecha.getUTCDate(), hora, minuto, segundo))
                    : new Date(fecha.getFullYear(), fecha.getMonth(), fecha.getDate(),
                               hora, minuto, segundo);
        }
        const clave = inicio.toISOString();
        if (usadas[clave])
            continue;
        usadas[clave] = true;
        if (fechaExcluida(inicio, maestro.exdates, utc)
                || (excluidas && excluidas[clave]))
            continue;
        const instancia = copiarConInicio(maestro, inicio, duracion);
        if (tocaRango(inicio, instancia.fin, maestro.todoElDia, desde, hasta))
            salida.push(instancia);
    }

    return salida;
}

/**
 * Expande todos los eventos externos en [desde, hasta). Los maestros con la
 * misma UID que una sobrescritura RECURRENCE-ID no generan la instancia
 * sobrescrita; la sobrescritura se conserva.
 */
function expandir(eventos, desde, hasta) {
    const salida = [];
    if (!eventos || !desde || !hasta)
        return salida;

    const grupos = {};
    const sinUid = [];
    for (let i = 0; i < eventos.length; ++i) {
        const ev = eventos[i];
        if (!ev || !(ev.inicio instanceof Date) || isNaN(ev.inicio.getTime()))
            continue;
        if (ev.uid)
            (grupos[ev.uid] = grupos[ev.uid] || []).push(ev);
        else
            sinUid.push(ev);
    }

    for (let i = 0; i < sinUid.length; ++i) {
        const ev = sinUid[i];
        if (ev.rrule || (ev.rdates && ev.rdates.length > 0)) {
            const instancias = instanciasDeMaestro(ev, desde, hasta, null);
            for (let j = 0; j < instancias.length; ++j)
                salida.push(instancias[j]);
        } else if (activoEnRango(ev, desde, hasta)) {
            salida.push(ev);
        }
    }

    const uids = Object.keys(grupos);
    for (let i = 0; i < uids.length; ++i) {
        const grupo = grupos[uids[i]];
        const sobrescrituras = [];
        const maestros = [];
        const simples = [];
        const excluidas = {};

        for (let j = 0; j < grupo.length; ++j) {
            const ev = grupo[j];
            if (ev.recurrenceId) {
                sobrescrituras.push(ev);
                excluidas[ev.recurrenceId] = true;
            } else if (ev.rrule || (ev.rdates && ev.rdates.length > 0)) {
                maestros.push(ev);
            } else {
                simples.push(ev);
            }
        }

        for (let j = 0; j < simples.length; ++j) {
            if (activoEnRango(simples[j], desde, hasta))
                salida.push(simples[j]);
        }
        for (let j = 0; j < sobrescrituras.length; ++j) {
            if (activoEnRango(sobrescrituras[j], desde, hasta))
                salida.push(sobrescrituras[j]);
        }
        for (let j = 0; j < maestros.length; ++j) {
            const instancias = instanciasDeMaestro(maestros[j], desde, hasta, excluidas);
            for (let k = 0; k < instancias.length; ++k)
                salida.push(instancias[k]);
        }
    }

    return salida;
}
