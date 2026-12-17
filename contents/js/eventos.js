/*
 * Taxonomía, normalización y combinación de acontecimientos.
 *
 * El módulo no sabe de QML ni de red: trabaja con objetos ya obtenidos de las
 * fuentes. Las categorías canónicas están separadas de los tokens antiguos
 * («festivos», «celebraciones», «lunares»…) para poder migrar sin romper las
 * preferencias guardadas.
 *
 * La deduplicación es deliberadamente conservadora:
 *   - un mismo UID y RECURRENCE-ID identifica al mismo acontecimiento;
 *   - una ficha semántica (fase lunar, estación…) identifica aunque cambie el
 *     título que use cada fuente;
 *   - si no hay identidad fuerte se comparan título, inicio, fin y carácter de
 *     todo el día. Si varias fichas traen descripciones distintas no se
 *     fusionan, para no esconder dos acontecimientos que solo comparten fecha.
 *   - Toda ficha conserva la procedencia de cada fuente.
 */

.pragma library

var CIVIL = "civil";
var CELEBRACION = "celebracion";
var ASTRONOMICO = "astronomico";
var HISTORICO = "historico";
var PERSONAL = "personal";
var OTRO = "otro";

var CATEGORIAS = [CIVIL, CELEBRACION, ASTRONOMICO, HISTORICO, PERSONAL, OTRO];

/**
 * Categorías activas por defecto. «personal» no tiene todavía una fuente, así
 * que se deja fuera hasta que existan los calendarios propios.
 */
var CATEGORIAS_POR_DEFECTO = [CIVIL, CELEBRACION, ASTRONOMICO, HISTORICO, OTRO];

/**
 * Orden de preferencia para la categoría principal de una ficha fusionada. Las
 * categorías de la ficha se conservan todas en `categorias`; este orden solo
 * decide cuál se usa como principal.
 */
var PRIORIDAD_CATEGORIAS = [CIVIL, ASTRONOMICO, HISTORICO, CELEBRACION, PERSONAL, OTRO];

/**
 * Tokens de versiones anteriores. «celebraciones» incluía las conmemoraciones
 * que ahora son históricas, así que se expande a las dos categorías.
 */
var LEGADO = {
    festivos: [CIVIL],
    celebraciones: [CELEBRACION, HISTORICO],
    lunares: [ASTRONOMICO],
    estaciones: [ASTRONOMICO],
    otras: [OTRO]
};

function esCategoria(valor) {
    return CATEGORIAS.indexOf(String(valor || "").trim().toLowerCase()) >= 0;
}

/** Convierte un token, también antiguo, a la categoría principal. */
function normalizarCategoria(valor) {
    const texto = String(valor || "").trim().toLowerCase();
    if (CATEGORIAS.indexOf(texto) >= 0)
        return texto;
    if (LEGADO[texto] && LEGADO[texto].length > 0)
        return LEGADO[texto][0];
    return "";
}

function categoriaPrincipal(categorias) {
    const lista = Array.isArray(categorias) ? categorias : [categorias];
    for (let i = 0; i < PRIORIDAD_CATEGORIAS.length; ++i) {
        if (lista.indexOf(PRIORIDAD_CATEGORIAS[i]) >= 0)
            return PRIORIDAD_CATEGORIAS[i];
    }
    return OTRO;
}

function listaDeTokens(filtros) {
    if (Array.isArray(filtros))
        return filtros;
    if (filtros === null || filtros === undefined)
        return [];
    return String(filtros).split(/[,\s]+/);
}

/**
 * Expande tokens canónicos y antiguos. Devuelve una lista sin repeticiones.
 * El resultado no es nunca la lista por defecto: la decisión de qué hacer con
 * un filtro vacío corresponde a quien llama.
 */
function expandirCategorias(filtros) {
    const tokens = listaDeTokens(filtros);
    const salida = [];
    for (let i = 0; i < tokens.length; ++i) {
        const token = String(tokens[i] || "").trim().toLowerCase();
        if (token.length === 0)
            continue;
        const candidatas = LEGADO[token] || (CATEGORIAS.indexOf(token) >= 0 ? [token] : []);
        for (let j = 0; j < candidatas.length; ++j) {
            if (salida.indexOf(candidatas[j]) < 0)
                salida.push(candidatas[j]);
        }
    }
    return salida;
}

/** Filtro de la configuración: nulo significa «todas las activas por defecto». */
function categoriasDeFiltro(filtros) {
    if (filtros === null || filtros === undefined)
        return CATEGORIAS_POR_DEFECTO.slice(0);
    return expandirCategorias(filtros);
}

/** Contenido normalizado para comparar títulos y descripciones. */
function normalizarTexto(valor) {
    return String(valor === null || valor === undefined ? "" : valor)
        .replace(/\s+/g, " ")
        .trim()
        .toLowerCase();
}

function tieneTexto(valor) {
    return normalizarTexto(valor).length > 0;
}

function normalizarFuente(valor) {
    if (!valor)
        return null;
    if (typeof valor === "string") {
        const texto = valor.trim();
        if (texto.length === 0)
            return null;
        return { id: texto, nombre: texto, origen: texto, tipo: "" };
    }
    const id = String(valor.id || valor.url || valor.origen || valor.nombre || "").trim();
    const origen = String(valor.origen || valor.url || id).trim();
    if (id.length === 0 && origen.length === 0)
        return null;
    return {
        id: id || origen,
        nombre: String(valor.nombre || origen || id).trim(),
        origen: origen || id,
        tipo: String(valor.tipo || "").trim()
    };
}

function fuentesUnicas(lista) {
    const salida = [];
    const vistos = {};
    for (let i = 0; lista && i < lista.length; ++i) {
        const fuente = normalizarFuente(lista[i]);
        if (!fuente)
            continue;
        const clave = fuente.id || fuente.origen;
        if (vistos[clave])
            continue;
        vistos[clave] = true;
        salida.push(fuente);
    }
    return salida;
}

function copiarFecha(valor) {
    if (!(valor instanceof Date) || isNaN(valor.getTime()))
        return null;
    return new Date(valor.getTime());
}

function copiarFechas(lista) {
    const salida = [];
    if (!Array.isArray(lista))
        return salida;
    for (let i = 0; i < lista.length; ++i) {
        const fecha = copiarFecha(lista[i]);
        if (fecha)
            salida.push(fecha);
    }
    return salida;
}

function inicioDia(fecha) {
    return new Date(fecha.getFullYear(), fecha.getMonth(), fecha.getDate());
}

function siguienteDia(fecha) {
    return new Date(fecha.getFullYear(), fecha.getMonth(), fecha.getDate() + 1);
}

function claveDia(fecha) {
    if (!fecha || isNaN(fecha.getTime()))
        return "";
    return fecha.getFullYear() + "-" + (fecha.getMonth() + 1) + "-" + fecha.getDate();
}

function textoDeCategoriaKde(categorias) {
    return Array.isArray(categorias) ? categorias.join(" ") : String(categorias || "");
}

/**
 * Traduce las categorías de las reglas de kholidays. `seasonal` se descarta
 * porque son cambios de horario, no efemérides. `commemorative` alimenta la
 * categoría histórica.
 */
function categoriaKde(categorias) {
    const texto = textoDeCategoriaKde(categorias).toLowerCase();
    if (/\bpublic\b/.test(texto) || /\bcivil\b/.test(texto))
        return CIVIL;
    if (/\bcommemorative\b/.test(texto))
        return HISTORICO;
    if (/\bcultural\b/.test(texto) || /\breligious\b/.test(texto)
            || /\bschool\b/.test(texto))
        return CELEBRACION;
    if (/\bseasonal\b/.test(texto))
        return "";

    const legado = expandirCategorias(texto);
    return legado.length > 0 ? legado[0] : OTRO;
}

function origenDeEvento(evento) {
    if (!evento)
        return "";
    if (evento.origen)
        return String(evento.origen);
    if (evento.fuente && evento.fuente.origen)
        return String(evento.fuente.origen);
    if (Array.isArray(evento.fuentes) && evento.fuentes.length > 0)
        return String(evento.fuentes[0].origen || evento.fuentes[0].id || "");
    return "";
}

/** URLs de los calendarios públicos de festivos de Google y Apple. */
function esUrlDeFestivos(origen) {
    const url = String(origen || "").toLowerCase();
    if (url.indexOf("calendars.icloud.com/holidays/") >= 0)
        return true;
    if (url.indexOf("%23holiday%40group.v.calendar.google.com") >= 0
            || url.indexOf("#holiday@group.v.calendar.google.com") >= 0)
        return true;
    return false;
}

/**
 * Clasifica un evento ICS. Los calendarios que sabemos que son de festivos
 * tienen prioridad; el resto se reconoce por su descripción o su título.
 */
function categoriaExterna(evento, origenesFestivos) {
    if (!evento)
        return OTRO;

    if (evento.categoria)
        return normalizarCategoria(evento.categoria) || OTRO;

    const titulo = normalizarTexto(evento.titulo);
    if (titulo.indexOf("moon") >= 0 || titulo.indexOf("luna") >= 0
            || titulo.indexOf("quarter") >= 0 || titulo.indexOf("cuarto") >= 0)
        return ASTRONOMICO;

    const origen = origenDeEvento(evento);
    if (esUrlDeFestivos(origen)
            || (Array.isArray(origenesFestivos) && origenesFestivos.indexOf(origen) >= 0))
        return CIVIL;

    const categoriasIcs = Array.isArray(evento.categoriasIcs)
                          ? evento.categoriasIcs.join(" ").toLowerCase() : "";
    if (/\bholiday\b/.test(categoriasIcs))
        return CIVIL;

    const descripcion = normalizarTexto(evento.descripcion);
    if (descripcion.indexOf("festivo") >= 0 || descripcion.indexOf("feriado") >= 0
            || descripcion.indexOf("holiday") >= 0)
        return CIVIL;
    if (descripcion.indexOf("históric") >= 0 || descripcion.indexOf("historic") >= 0
            || descripcion.indexOf("aniversario") >= 0
            || descripcion.indexOf("anniversary") >= 0)
        return HISTORICO;
    if (descripcion.indexOf("celebra") >= 0 || descripcion.indexOf("celebrat") >= 0
            || descripcion.indexOf("conmemora") >= 0
            || descripcion.indexOf("commemorat") >= 0)
        return CELEBRACION;

    return OTRO;
}

/**
 * Normaliza una ficha. No calcula `id` (eso lo hace la combinación) porque una
 * ficha aislada no conoce las demás fuentes con las que puede fusionarse.
 */
function normalizarEvento(evento, fuentePorDefecto) {
    if (!evento || !(evento.inicio instanceof Date) || isNaN(evento.inicio.getTime()))
        return null;

    const salida = {};
    salida.titulo = String(evento.titulo || "").trim();
    if (salida.titulo.length === 0)
        return null;

    salida.descripcion = String(evento.descripcion || "");
    salida.inicio = new Date(evento.inicio.getTime());
    salida.todoElDia = evento.todoElDia === true;
    salida.fin = copiarFecha(evento.fin);

    if (salida.todoElDia) {
        salida.inicio = inicioDia(salida.inicio);
        if (!salida.fin || salida.fin.getTime() <= salida.inicio.getTime())
            salida.fin = siguienteDia(salida.inicio);
        else
            salida.fin = inicioDia(salida.fin);
        if (salida.fin.getTime() <= salida.inicio.getTime())
            salida.fin = siguienteDia(salida.inicio);
    } else if (salida.fin && salida.fin.getTime() < salida.inicio.getTime()) {
        salida.fin = null;
    }

    salida.uid = String(evento.uid || "").trim();
    salida.recurrenceId = String(evento.recurrenceId || "").trim();
    salida.zonaHoraria = String(evento.zonaHoraria || "");
    salida.rrule = String(evento.rrule || "");
    salida.exdates = copiarFechas(evento.exdates);
    salida.rdates = copiarFechas(evento.rdates);
    salida.ubicacion = String(evento.ubicacion || "");
    salida.url = String(evento.url || "");
    salida.categoriasIcs = Array.isArray(evento.categoriasIcs)
                           ? evento.categoriasIcs.slice(0) : [];
    salida.subtipo = String(evento.subtipo || "");
    salida.codigo = String(evento.codigo || "");
    salida.momento = copiarFecha(evento.momento);
    salida.claveSemantica = String(evento.claveSemantica || "");

    const fuentes = [];
    if (Array.isArray(evento.fuentes))
        fuentes.push.apply(fuentes, evento.fuentes);
    if (evento.fuente)
        fuentes.push(evento.fuente);
    if (fuentePorDefecto)
        fuentes.push(fuentePorDefecto);
    if (fuentes.length === 0 && evento.origen)
        fuentes.push(String(evento.origen));
    salida.fuentes = fuentesUnicas(fuentes);
    salida.fuente = salida.fuentes.length > 0 ? salida.fuentes[0] : null;
    salida.origen = String(evento.origen
                           || (salida.fuente ? salida.fuente.origen : "")
                           || "");

    const categorias = [];
    function anadirCategoria(valor) {
        const lista = Array.isArray(valor) ? valor : [valor];
        for (let i = 0; i < lista.length; ++i) {
            const categoria = normalizarCategoria(lista[i]);
            if (categoria.length > 0 && categorias.indexOf(categoria) < 0)
                categorias.push(categoria);
        }
    }
    if (Array.isArray(evento.categorias)) {
        for (let i = 0; i < evento.categorias.length; ++i)
            anadirCategoria(evento.categorias[i]);
    }
    if (evento.categoria)
        anadirCategoria(evento.categoria);
    if (categorias.length === 0)
        categorias.push(OTRO);
    salida.categorias = categorias;
    salida.categoria = categoriaPrincipal(categorias);
    salida.id = String(evento.id || "");

    return salida;
}

/**
 * Clave de identidad débil: título, inicio, fin y todo el día. Incluye el fin
 * normalizado de los eventos de todo el día (un día si no traían DTEND).
 */
function claveBase(evento) {
    return normalizarTexto(evento.titulo)
           + "|" + evento.inicio.getTime()
           + "|" + (evento.fin ? evento.fin.getTime() : 0)
           + "|" + (evento.todoElDia ? "1" : "0");
}

function claveDebil(evento) {
    if (evento.claveSemantica.length > 0)
        return "sem|" + evento.claveSemantica;
    return "ev|" + claveBase(evento);
}

/**
 * Une las fichas que comparten UID, las que comparten clave semántica y las
 * que coinciden en título/tiempo/todo el día. En este último caso no se unen
 * dos grupos con descripciones no vacías distintas.
 */
function fusionar(eventos) {
    const lista = [];
    for (let i = 0; eventos && i < eventos.length; ++i) {
        const normalizado = normalizarEvento(eventos[i]);
        if (normalizado)
            lista.push(normalizado);
    }
    if (lista.length === 0)
        return [];

    const padre = [];
    for (let i = 0; i < lista.length; ++i)
        padre.push(i);

    function encontrar(indice) {
        let i = indice;
        while (padre[i] !== i) {
            padre[i] = padre[padre[i]];
            i = padre[i];
        }
        return i;
    }
    function unir(a, b) {
        const ra = encontrar(a);
        const rb = encontrar(b);
        if (ra !== rb)
            padre[rb] = ra;
    }

    const porUid = {};
    const porSemantica = {};
    const porBase = {};
    for (let i = 0; i < lista.length; ++i) {
        const ev = lista[i];
        if (ev.uid.length > 0) {
            const clave = ev.uid + "|" + ev.recurrenceId;
            if (Object.prototype.hasOwnProperty.call(porUid, clave))
                unir(porUid[clave], i);
            else
                porUid[clave] = i;
        }
        if (ev.claveSemantica.length > 0) {
            if (Object.prototype.hasOwnProperty.call(porSemantica, ev.claveSemantica))
                unir(porSemantica[ev.claveSemantica], i);
            else
                porSemantica[ev.claveSemantica] = i;
        }
        const base = claveBase(ev);
        if (!Object.prototype.hasOwnProperty.call(porBase, base))
            porBase[base] = [];
        porBase[base].push(i);
    }

    // Mismo título y mismo tiempo: solo se fusionan si no hay descripciones
    // distintas que delaten dos acontecimientos diferentes.
    const bases = Object.keys(porBase);
    for (let b = 0; b < bases.length; ++b) {
        const indices = porBase[bases[b]];
        if (indices.length < 2)
            continue;
        const raices = [];
        const descripciones = {};
        for (let i = 0; i < indices.length; ++i) {
            const raiz = encontrar(indices[i]);
            if (raices.indexOf(raiz) < 0)
                raices.push(raiz);
            const descripcion = normalizarTexto(lista[indices[i]].descripcion);
            if (descripcion.length > 0)
                descripciones[descripcion] = true;
        }
        const distintas = Object.keys(descripciones).length;
        if (distintas <= 1) {
            for (let i = 1; i < raices.length; ++i)
                unir(raices[0], raices[i]);
        }
    }

    const grupos = {};
    const orden = [];
    for (let i = 0; i < lista.length; ++i) {
        const raiz = encontrar(i);
        if (!Object.prototype.hasOwnProperty.call(grupos, raiz)) {
            grupos[raiz] = [];
            orden.push(raiz);
        }
        grupos[raiz].push(lista[i]);
    }

    const salida = [];
    for (let i = 0; i < orden.length; ++i) {
        const grupo = grupos[orden[i]];
        const principal = grupo[0];
        const fusionado = {};

        // Copiar la ficha principal y completar huecos con las demás fuentes.
        for (const campo in principal) {
            if (!Object.prototype.hasOwnProperty.call(principal, campo))
                continue;
            if (Array.isArray(principal[campo]))
                fusionado[campo] = principal[campo].slice(0);
            else if (principal[campo] instanceof Date)
                fusionado[campo] = copiarFecha(principal[campo]);
            else
                fusionado[campo] = principal[campo];
        }

        const fuentes = [];
        const categorias = [];
        const uids = [];
        const semanticas = [];
        for (let j = 0; j < grupo.length; ++j) {
            const ev = grupo[j];
            if (Array.isArray(ev.fuentes))
                fuentes.push.apply(fuentes, ev.fuentes);
            if (Array.isArray(ev.categorias)) {
                for (let k = 0; k < ev.categorias.length; ++k) {
                    if (categorias.indexOf(ev.categorias[k]) < 0)
                        categorias.push(ev.categorias[k]);
                }
            }
            if (ev.uid.length > 0) {
                const uid = ev.uid + "|" + ev.recurrenceId;
                if (uids.indexOf(uid) < 0)
                    uids.push(uid);
            }
            if (ev.claveSemantica.length > 0
                    && semanticas.indexOf(ev.claveSemantica) < 0)
                semanticas.push(ev.claveSemantica);
        }
        fusionado.fuentes = fuentesUnicas(fuentes);
        fusionado.fuente = fusionado.fuentes.length > 0 ? fusionado.fuentes[0] : null;
        fusionado.categorias = categorias.length > 0 ? categorias : [OTRO];
        fusionado.categoria = categoriaPrincipal(fusionado.categorias);
        fusionado.claveSemantica = semanticas.length > 0 ? semanticas[0] : "";

        if (uids.length === 1) {
            fusionado.id = "uid:" + uids[0];
        } else if (semanticas.length === 1) {
            fusionado.id = "sem:" + semanticas[0];
        } else {
            fusionado.id = "base:" + claveBase(principal);
        }

        // Si la principal no traía UID pero otra sí, conservarlo para que la
        // ficha fusionada siga siendo reconocible al volver a combinarla.
        if (!fusionado.uid && uids.length > 0) {
            const partes = uids[0].split("|");
            fusionado.uid = partes[0] || "";
            fusionado.recurrenceId = partes[1] || "";
        }

        salida.push(fusionado);
    }
    return salida;
}

function categoriaActiva(evento, categorias) {
    if (!Array.isArray(categorias))
        categorias = categoriasDeFiltro(categorias);
    if (!evento || !Array.isArray(evento.categorias))
        return false;
    for (let i = 0; i < evento.categorias.length; ++i) {
        if (categorias.indexOf(evento.categorias[i]) >= 0)
            return true;
    }
    return false;
}

/** ¿Toca ese día? Los eventos de todo el día usan DTEND exclusivo. */
function eventoEnDia(evento, fecha) {
    if (!evento || !evento.inicio || !fecha || isNaN(fecha.getTime()))
        return false;
    const diaInicio = new Date(fecha.getFullYear(), fecha.getMonth(), fecha.getDate()).getTime();
    const diaFin = new Date(fecha.getFullYear(), fecha.getMonth(), fecha.getDate() + 1).getTime();
    const inicio = evento.inicio.getTime();
    let fin = evento.fin ? evento.fin.getTime() : inicio;
    if (!evento.fin && evento.todoElDia)
        fin = new Date(evento.inicio.getFullYear(), evento.inicio.getMonth(),
                       evento.inicio.getDate() + 1).getTime();
    if (fin <= inicio)
        fin = inicio + 1;
    return inicio < diaFin && fin > diaInicio;
}

function eventosEnDia(eventos, fecha) {
    const salida = [];
    for (let i = 0; eventos && i < eventos.length; ++i) {
        if (eventoEnDia(eventos[i], fecha))
            salida.push(eventos[i]);
    }
    return salida;
}

function eventoEnRango(evento, desde, hasta) {
    if (!evento || !evento.inicio || !desde || !hasta)
        return false;
    const inicio = evento.inicio.getTime();
    let fin = evento.fin ? evento.fin.getTime() : inicio;
    if (!evento.fin && evento.todoElDia)
        fin = new Date(evento.inicio.getFullYear(), evento.inicio.getMonth(),
                       evento.inicio.getDate() + 1).getTime();
    if (fin <= inicio)
        fin = inicio + 1;
    return inicio < hasta.getTime() && fin > desde.getTime();
}
