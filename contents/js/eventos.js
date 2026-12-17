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

var FESTIVOS_OFICIALES = "festivos_oficiales";
var CONMEMORACIONES = "conmemoraciones";
var CELEBRACIONES_CULTURALES = "celebraciones_culturales";
var CELEBRACIONES_RELIGIOSAS = "celebraciones_religiosas";
var FECHAS_INTERNACIONALES = "fechas_internacionales";
var EFEMERIDES_HISTORICAS = "efemerides_historicas";
var FASES_LUNARES = "fases_lunares";
var ESTACIONES = "estaciones";
var EVENTOS_ASTRONOMICOS = "eventos_astronomicos";
var EVENTOS_PERSONALES = "eventos_personales";
var OTROS = "otros";

var CATEGORIAS = [FESTIVOS_OFICIALES, CONMEMORACIONES,
                  CELEBRACIONES_CULTURALES, CELEBRACIONES_RELIGIOSAS,
                  FECHAS_INTERNACIONALES, EFEMERIDES_HISTORICAS,
                  FASES_LUNARES, ESTACIONES, EVENTOS_ASTRONOMICOS,
                  EVENTOS_PERSONALES, OTROS];

/**
 * Categorías activas por defecto. «eventos_personales» no tiene todavía una
 * fuente, así que se deja fuera hasta que existan los calendarios propios.
 */
var CATEGORIAS_POR_DEFECTO = [FESTIVOS_OFICIALES, CONMEMORACIONES,
                              CELEBRACIONES_CULTURALES, CELEBRACIONES_RELIGIOSAS,
                              FECHAS_INTERNACIONALES, EFEMERIDES_HISTORICAS,
                              FASES_LUNARES, ESTACIONES, EVENTOS_ASTRONOMICOS,
                              OTROS];

/**
 * Orden de preferencia para la categoría principal de una ficha fusionada. Las
 * categorías de la ficha se conservan todas en `categorias`; este orden solo
 * decide cuál se usa como principal.
 */
var PRIORIDAD_CATEGORIAS = [FESTIVOS_OFICIALES, FECHAS_INTERNACIONALES,
                            CONMEMORACIONES, CELEBRACIONES_RELIGIOSAS,
                            CELEBRACIONES_CULTURALES, EFEMERIDES_HISTORICAS,
                            FASES_LUNARES, ESTACIONES, EVENTOS_ASTRONOMICOS,
                            EVENTOS_PERSONALES, OTROS];

/**
 * Tokens de versiones anteriores. Las categorías antiguas se expanden a las
 * nuevas que las componían; las intermedias de la Fase 4 se conservan para no
 * romper configuraciones que ya se hubieran guardado.
 */
var LEGADO = {
    festivos: [FESTIVOS_OFICIALES],
    celebraciones: [CONMEMORACIONES, CELEBRACIONES_CULTURALES,
                    CELEBRACIONES_RELIGIOSAS, FECHAS_INTERNACIONALES,
                    EFEMERIDES_HISTORICAS],
    lunares: [FASES_LUNARES],
    estaciones: [ESTACIONES],
    otras: [OTROS],
    civil: [FESTIVOS_OFICIALES, CONMEMORACIONES, FECHAS_INTERNACIONALES],
    celebracion: [CONMEMORACIONES, CELEBRACIONES_CULTURALES,
                  CELEBRACIONES_RELIGIOSAS, FECHAS_INTERNACIONALES],
    astronomico: [FASES_LUNARES, ESTACIONES, EVENTOS_ASTRONOMICOS],
    historico: [EFEMERIDES_HISTORICAS],
    personal: [EVENTOS_PERSONALES],
    otro: [OTROS]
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
    return OTROS;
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
        return { id: texto, nombre: texto, origen: texto, tipo: "",
                 categoria: "", descripcion: "", pais: "", region: "",
                 idioma: "", prioridad: 0, prioridades: {}, version: "",
                 licencia: "", actualizacionHoras: 0, url: "", archivoLocal: "",
                 formato: "", referencias: [], habilitada: true };
    }
    const id = String(valor.id || valor.url || valor.origen || valor.nombre || "").trim();
    const origen = String(valor.origen || valor.url || id).trim();
    if (id.length === 0 && origen.length === 0)
        return null;
    const prioridades = {};
    if (valor.prioridades && typeof valor.prioridades === "object") {
        for (const categoria in valor.prioridades) {
            if (Object.prototype.hasOwnProperty.call(valor.prioridades, categoria))
                prioridades[categoria] = Number(valor.prioridades[categoria]) || 0;
        }
    }
    return {
        id: id || origen,
        nombre: String(valor.nombre || origen || id).trim(),
        origen: origen || id,
        tipo: String(valor.tipo || "").trim(),
        categoria: String(valor.categoria || "").trim(),
        descripcion: String(valor.descripcion || "").trim(),
        pais: String(valor.pais || "").trim(),
        region: String(valor.region || "").trim(),
        idioma: String(valor.idioma || "").trim(),
        prioridad: Number(valor.prioridad) || 0,
        prioridades: prioridades,
        version: String(valor.version || "").trim(),
        licencia: String(valor.licencia || "").trim(),
        actualizacionHoras: Number(valor.actualizacionHoras) || 0,
        url: String(valor.url || "").trim(),
        archivoLocal: String(valor.archivoLocal || "").trim(),
        formato: String(valor.formato || "").trim(),
        referencias: Array.isArray(valor.referencias) ? valor.referencias.slice(0) : [],
        habilitada: valor.habilitada !== false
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

function copiarMapa(valor) {
    const salida = {};
    if (!valor || typeof valor !== "object")
        return salida;
    for (const campo in valor) {
        if (Object.prototype.hasOwnProperty.call(valor, campo))
            salida[campo] = valor[campo];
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
 * porque son cambios de horario, no efemérides. Las reglas que mezclan
 * categorías usan la más concreta de ellas.
 */
function categoriaKde(categorias, titulo) {
    const texto = textoDeCategoriaKde(categorias).toLowerCase();
    const nombre = normalizarTexto(titulo);
    const internacional = esFechaInternacional(nombre);
    if (/\bpublic\b/.test(texto))
        return FESTIVOS_OFICIALES;
    if (/\bcivil\b/.test(texto))
        return internacional ? FECHAS_INTERNACIONALES : CONMEMORACIONES;
    if (/\breligious\b/.test(texto))
        return CELEBRACIONES_RELIGIOSAS;
    if (/\bcultural\b/.test(texto))
        return CELEBRACIONES_CULTURALES;
    if (/\bschool\b/.test(texto))
        return internacional ? FECHAS_INTERNACIONALES : CONMEMORACIONES;
    if (/\bcommemorative\b/.test(texto))
        return EFEMERIDES_HISTORICAS;
    if (/\bseasonal\b/.test(texto))
        return "";

    const legado = expandirCategorias(texto);
    return legado.length > 0 ? legado[0] : OTROS;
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

function esFechaInternacional(texto) {
    const t = normalizarTexto(texto);
    return t.indexOf("día internacional") >= 0
            || t.indexOf("dia internacional") >= 0
            || t.indexOf("jornada internacional") >= 0
            || t.indexOf("international day") >= 0
            || t.indexOf("día mundial") >= 0
            || t.indexOf("dia mundial") >= 0
            || t.indexOf("world day") >= 0;
}

function esReligioso(texto) {
    const t = normalizarTexto(texto);
    return /(virgen|santo|santa|jesús|jesus|navidad|pascua|cuaresma|adviento|reyes magos|candelaria|guadalupe|difuntos|todos los santos|ramadán|ramadan|eid|hanukkah|nochebuena|domingo de resurrección)/.test(t);
}

function esAstronomicoPuntual(texto) {
    const t = normalizarTexto(texto);
    return /(eclipse|eclips|meteor|meteoro|lluvia de estrellas|perigeo|apogeo|conjunción|conjuncion|astronomical|astronómico)/.test(t);
}

function categoriaDeCategoriasIcs(categorias) {
    for (let i = 0; categorias && i < categorias.length; ++i) {
        const token = String(categorias[i] || "").trim().toLowerCase();
        const directa = normalizarCategoria(token);
        if (directa.length > 0)
            return directa;
    }
    return "";
}

/**
 * Clasifica un evento ICS. La fuente por sí sola ya no convierte en festivo
 * oficial cualquier entrada: se necesitan indicios explícitos o la categoría
 * propia del calendario. Los calendarios de Google/Apple aportan, como mucho,
 * la categoría de conmemoración cuando no dicen otra cosa.
 */
function categoriaExterna(evento, origenesFestivos) {
    if (!evento)
        return OTROS;

    if (evento.categoria) {
        const explicita = normalizarCategoria(evento.categoria);
        if (explicita.length > 0)
            return explicita;
    }
    const porCategorias = categoriaDeCategoriasIcs(evento.categoriasIcs);
    if (porCategorias.length > 0)
        return porCategorias;

    const titulo = normalizarTexto(evento.titulo);
    if (titulo.indexOf("moon") >= 0 || titulo.indexOf("luna") >= 0
            || titulo.indexOf("quarter") >= 0 || titulo.indexOf("cuarto") >= 0)
        return FASES_LUNARES;
    if (codigoEstacionExterna(titulo, evento.inicio).length > 0)
        return ESTACIONES;

    const origen = origenDeEvento(evento);
    const descripcion = normalizarTexto(evento.descripcion);

    if (esFechaInternacional(titulo) || esFechaInternacional(descripcion))
        return FECHAS_INTERNACIONALES;
    if (descripcion.indexOf("día festivo") >= 0 || descripcion.indexOf("dia festivo") >= 0
            || descripcion.indexOf("festivo oficial") >= 0
            || descripcion.indexOf("feriado") >= 0
            || descripcion.indexOf("public holiday") >= 0
            || titulo.indexOf("día festivo") >= 0 || titulo.indexOf("dia festivo") >= 0)
        return FESTIVOS_OFICIALES;
    if (descripcion.indexOf("históric") >= 0 || descripcion.indexOf("historic") >= 0
            || descripcion.indexOf("aniversario") >= 0
            || descripcion.indexOf("anniversary") >= 0)
        return EFEMERIDES_HISTORICAS;
    if (descripcion.indexOf("celebra") >= 0 || descripcion.indexOf("celebrat") >= 0
            || descripcion.indexOf("conmemora") >= 0
            || descripcion.indexOf("commemorat") >= 0) {
        if (esReligioso(titulo) || esReligioso(descripcion))
            return CELEBRACIONES_RELIGIOSAS;
        return CELEBRACIONES_CULTURALES;
    }
    if (esReligioso(titulo) || esReligioso(descripcion))
        return CELEBRACIONES_RELIGIOSAS;
    if (esAstronomicoPuntual(titulo) || esAstronomicoPuntual(descripcion))
        return EVENTOS_ASTRONOMICOS;

    // Google y Apple usan calendarios de festivos que también traen
    // celebraciones y conmemoraciones. Sin una indicación explícita no se
    // clasifican como festivos oficiales.
    if (esUrlDeFestivos(origen)
            || (Array.isArray(origenesFestivos) && origenesFestivos.indexOf(origen) >= 0))
        return CONMEMORACIONES;

    return OTROS;
}

/**
 * Código de estación de un evento astronómico externo. Se reconoce por el
 * nombre de la estación o, si solo dice «equinoccio»/«solsticio», por el mes.
 * La equivalencia es la del hemisferio norte; la interfaz invierte el nombre
 * mostrado cuando el usuario elige el hemisferio sur.
 */
function codigoEstacionExterna(titulo, fecha) {
    const texto = normalizarTexto(titulo);
    const tieneInicio = /(inicio|comienzo|start|beginning)/.test(texto);
    const tieneEquinoccio = /(equinoccio|equinox|solsticio|solstice)/.test(texto);
    if (!tieneInicio && !tieneEquinoccio)
        return "";

    if (texto.indexOf("primavera") >= 0 || texto.indexOf("spring") >= 0)
        return "primavera";
    if (texto.indexOf("verano") >= 0 || texto.indexOf("summer") >= 0)
        return "verano";
    if (texto.indexOf("otoño") >= 0 || texto.indexOf("otono") >= 0
            || texto.indexOf("autumn") >= 0 || texto.indexOf("fall") >= 0)
        return "otono";
    if (texto.indexOf("invierno") >= 0 || texto.indexOf("winter") >= 0)
        return "invierno";

    if (!tieneEquinoccio || !(fecha instanceof Date) || isNaN(fecha.getTime()))
        return "";
    const mes = fecha.getMonth();
    if (mes === 2)
        return "primavera";
    if (mes === 5)
        return "verano";
    if (mes === 8)
        return "otono";
    if (mes === 11)
        return "invierno";
    // Algunos feeds usan fechas cercanas al cambio de mes.
    if (mes >= 1 && mes <= 3)
        return "primavera";
    if (mes >= 4 && mes <= 6)
        return "verano";
    if (mes >= 7 && mes <= 9)
        return "otono";
    return "invierno";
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
    salida.recurrenciaId = salida.recurrenceId;
    salida.zonaHoraria = String(evento.zonaHoraria || "");
    salida.rrule = String(evento.rrule || "");
    salida.exdates = copiarFechas(evento.exdates);
    salida.rdates = copiarFechas(evento.rdates);
    salida.ubicacion = String(evento.ubicacion || "");
    salida.url = String(evento.url || "");
    salida.urlReferencia = salida.url;
    salida.categoriasIcs = Array.isArray(evento.categoriasIcs)
                           ? evento.categoriasIcs.slice(0) : [];
    salida.subtipo = String(evento.subtipo || "");
    salida.codigo = String(evento.codigo || "");
    salida.momento = copiarFecha(evento.momento);
    salida.claveSemantica = String(evento.claveSemantica || "");
    salida.estado = String(evento.estado || "CONFIRMED").trim().toUpperCase();
    salida.secuencia = Number(evento.secuencia) || 0;
    salida.ultimaModificacion = copiarFecha(evento.ultimaModificacion);
    salida.duracion = String(evento.duracion || "");
    salida.idExterno = String(evento.idExterno || "");
    salida.subcategoria = String(evento.subcategoria || "");
    salida.pais = String(evento.pais || "");
    salida.region = String(evento.region || "");
    salida.idioma = String(evento.idioma || "");
    salida.historicalYear = Number(evento.historicalYear) || 0;
    salida.metadatos = copiarMapa(evento.metadatos);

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
    salida.fuenteId = salida.fuente ? salida.fuente.id : "";
    salida.tipoFuente = salida.fuente ? salida.fuente.tipo : "";
    salida.prioridad = Number(evento.prioridad)
                       || (salida.fuente ? Number(salida.fuente.prioridad) : 0)
                       || 0;
    salida.fuentesOriginales = salida.fuentes.slice(0);
    if (!salida.pais && salida.fuente)
        salida.pais = salida.fuente.pais;
    if (!salida.region && salida.fuente)
        salida.region = salida.fuente.region;
    if (!salida.idioma && salida.fuente)
        salida.idioma = salida.fuente.idioma;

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
        categorias.push(OTROS);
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

function prioridadDeFuente(fuente, categoria) {
    if (!fuente)
        return 0;
    if (fuente.prioridades && typeof fuente.prioridades === "object") {
        const especifica = fuente.prioridades[categoria];
        if (typeof especifica === "number" && isFinite(especifica))
            return especifica;
    }
    return Number(fuente.prioridad) || 0;
}

function prioridadDeEvento(evento, categoria) {
    if (!evento)
        return 0;
    let mejor = Number(evento.prioridad) || 0;
    if (Array.isArray(evento.fuentes)) {
        for (let i = 0; i < evento.fuentes.length; ++i)
            mejor = Math.max(mejor, prioridadDeFuente(evento.fuentes[i], categoria));
    } else if (evento.fuente) {
        mejor = Math.max(mejor, prioridadDeFuente(evento.fuente, categoria));
    }
    return mejor;
}

function copiarFicha(evento) {
    const copia = {};
    for (const campo in evento) {
        if (!Object.prototype.hasOwnProperty.call(evento, campo))
            continue;
        if (Array.isArray(evento[campo]))
            copia[campo] = evento[campo].slice(0);
        else if (evento[campo] instanceof Date)
            copia[campo] = copiarFecha(evento[campo]);
        else
            copia[campo] = evento[campo];
    }
    return copia;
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
        let hayPersonales = false;
        const idsExternos = {};
        for (let i = 0; i < indices.length; ++i) {
            const raiz = encontrar(indices[i]);
            if (raices.indexOf(raiz) < 0)
                raices.push(raiz);
            const evento = lista[indices[i]];
            if (Array.isArray(evento.categorias)
                    && evento.categorias.indexOf(EVENTOS_PERSONALES) >= 0)
                hayPersonales = true;
            if (evento.idExterno.length > 0)
                idsExternos[evento.idExterno] = true;
            const descripcion = normalizarTexto(evento.descripcion);
            if (descripcion.length > 0)
                descripciones[descripcion] = true;
        }
        // Un calendario personal puede tener dos citas distintas con el mismo
        // título y a la misma hora. Un EVENT-ID propio distinto también delata
        // acontecimientos distintos. En ambos casos no se fusiona por parecido.
        if (hayPersonales || Object.keys(idsExternos).length > 1)
            continue;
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
        const categorias = [];
        const uids = [];
        const semanticas = [];
        for (let j = 0; j < grupo.length; ++j) {
            const ev = grupo[j];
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
        const categoriasFinales = categorias.length > 0 ? categorias : [OTROS];
        const categoriaFinal = categoriaPrincipal(categoriasFinales);

        // La prioridad se evalúa para la categoría final del grupo. Si no hay
        // prioridades explícitas se conserva el orden de llegada de las fuentes.
        let indicePrincipal = 0;
        let mejorPrioridad = -1;
        for (let j = 0; j < grupo.length; ++j) {
            const valor = prioridadDeEvento(grupo[j], categoriaFinal);
            if (valor > mejorPrioridad) {
                mejorPrioridad = valor;
                indicePrincipal = j;
            }
        }
        const principal = grupo[indicePrincipal];
        const fusionado = copiarFicha(principal);
        const fuentes = [];
        if (Array.isArray(principal.fuentes))
            fuentes.push.apply(fuentes, principal.fuentes);
        for (let j = 0; j < grupo.length; ++j) {
            if (j === indicePrincipal)
                continue;
            const ev = grupo[j];
            if (Array.isArray(ev.fuentes))
                fuentes.push.apply(fuentes, ev.fuentes);
        }

        fusionado.fuentes = fuentesUnicas(fuentes);
        fusionado.fuente = fusionado.fuentes.length > 0 ? fusionado.fuentes[0] : null;
        fusionado.fuentesOriginales = fusionado.fuentes.slice(0);
        if (fusionado.fuente) {
            fusionado.fuenteId = fusionado.fuente.id;
            fusionado.tipoFuente = fusionado.fuente.tipo;
            if (!fusionado.prioridad)
                fusionado.prioridad = Number(fusionado.fuente.prioridad) || 0;
        }
        if (mejorPrioridad >= 0)
            fusionado.prioridad = mejorPrioridad;
        fusionado.categorias = categoriasFinales;
        fusionado.categoria = categoriaPrincipal(fusionado.categorias);
        fusionado.claveSemantica = semanticas.length > 0 ? semanticas[0] : "";

        // Completar huecos con las demás fuentes sin sustituir los datos de la
        // principal. Si dos descripciones difieren no se fusionan (véase arriba),
        // así que aquí la primera no vacía suele ser también la más completa.
        for (let j = 0; j < grupo.length; ++j) {
            if (j === indicePrincipal)
                continue;
            const otra = grupo[j];
            if (!fusionado.descripcion && otra.descripcion)
                fusionado.descripcion = otra.descripcion;
            if (!fusionado.ubicacion && otra.ubicacion)
                fusionado.ubicacion = otra.ubicacion;
            if (!fusionado.url && otra.url) {
                fusionado.url = otra.url;
                fusionado.urlReferencia = otra.url;
            }
            if (!fusionado.idExterno && otra.idExterno)
                fusionado.idExterno = otra.idExterno;
            if (!fusionado.subcategoria && otra.subcategoria)
                fusionado.subcategoria = otra.subcategoria;
            if (!fusionado.pais && otra.pais)
                fusionado.pais = otra.pais;
            if (!fusionado.region && otra.region)
                fusionado.region = otra.region;
            if (!fusionado.idioma && otra.idioma)
                fusionado.idioma = otra.idioma;
            if (!fusionado.historicalYear && otra.historicalYear)
                fusionado.historicalYear = otra.historicalYear;
            for (const campo in otra.metadatos) {
                if (Object.prototype.hasOwnProperty.call(otra.metadatos, campo)
                        && !Object.prototype.hasOwnProperty.call(fusionado.metadatos, campo))
                    fusionado.metadatos[campo] = otra.metadatos[campo];
            }
        }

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

/**
 * Agrupación de presentación del panel de detalles. Cada evento va a un solo
 * grupo (el de su categoría principal) para no repetirlo en dos secciones.
 */
var GRUPOS_DETALLE = [
    { clave: "festivos", categorias: [FESTIVOS_OFICIALES] },
    { clave: "celebraciones", categorias: [
        CONMEMORACIONES, CELEBRACIONES_CULTURALES,
        CELEBRACIONES_RELIGIOSAS, FECHAS_INTERNACIONALES] },
    { clave: "historicas", categorias: [EFEMERIDES_HISTORICAS] },
    { clave: "astronomia", categorias: [
        FASES_LUNARES, ESTACIONES, EVENTOS_ASTRONOMICOS] },
    { clave: "personales", categorias: [EVENTOS_PERSONALES] },
    { clave: "otras", categorias: [OTROS] }
];

function grupoDeCategoria(categoria) {
    const texto = normalizarCategoria(categoria);
    for (let i = 0; i < GRUPOS_DETALLE.length; ++i) {
        if (GRUPOS_DETALLE[i].categorias.indexOf(texto) >= 0)
            return GRUPOS_DETALLE[i].clave;
    }
    return "otras";
}

function gruposDeEventos(eventos) {
    const porGrupo = {};
    for (let i = 0; i < GRUPOS_DETALLE.length; ++i)
        porGrupo[GRUPOS_DETALLE[i].clave] = [];

    for (let i = 0; eventos && i < eventos.length; ++i) {
        const evento = eventos[i];
        if (!evento)
            continue;
        const categoria = evento.categoria || categoriaPrincipal(evento.categorias);
        const clave = grupoDeCategoria(categoria);
        (porGrupo[clave] = porGrupo[clave] || []).push(evento);
    }

    const salida = [];
    for (let i = 0; i < GRUPOS_DETALLE.length; ++i) {
        const clave = GRUPOS_DETALLE[i].clave;
        if (porGrupo[clave] && porGrupo[clave].length > 0)
            salida.push({ clave: clave, eventos: porGrupo[clave] });
    }
    return salida;
}

/** Orden estable de categorías para los marcadores del mes. */
function ordenarCategorias(lista) {
    return lista.slice(0).sort(function (a, b) {
        const ia = CATEGORIAS.indexOf(a);
        const ib = CATEGORIAS.indexOf(b);
        return (ia < 0 ? CATEGORIAS.length : ia) - (ib < 0 ? CATEGORIAS.length : ib);
    });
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
