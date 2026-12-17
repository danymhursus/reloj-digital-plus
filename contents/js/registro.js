/*
 * Registro de fuentes externas y propietarias.
 *
 * La forma persistente es un objeto JSON pequeño:
 *   {
 *       "version": 1,
 *       "externas": [ { id, nombre, url, categoria, habilitada, prioridad,
 *                       actualizacionHoras } ],
 *       "ajustesPropias": { "<id-propio>": { habilitada, prioridad } }
 *   }
 *
 * Las URLs antiguas de externalCalendarUrls se migran como fuentes externas
 * cuando el registro todavía no contiene ninguna. El módulo no hace red.
 */

.pragma library

var VERSION = 1;

var CATEGORIAS = [
    "festivos_oficiales", "conmemoraciones", "celebraciones_culturales",
    "celebraciones_religiosas", "fechas_internacionales",
    "efemerides_historicas", "fases_lunares", "estaciones",
    "eventos_astronomicos", "eventos_personales", "otros"
];

var LEGADO = {
    festivos: ["festivos_oficiales"],
    celebraciones: ["conmemoraciones", "celebraciones_culturales",
                    "celebraciones_religiosas", "fechas_internacionales",
                    "efemerides_historicas"],
    lunares: ["fases_lunares"],
    estaciones: ["estaciones"],
    otras: ["otros"],
    civil: ["festivos_oficiales", "conmemoraciones", "fechas_internacionales"],
    celebracion: ["conmemoraciones", "celebraciones_culturales",
                  "celebraciones_religiosas", "fechas_internacionales"],
    astronomico: ["fases_lunares", "estaciones", "eventos_astronomicos"],
    historico: ["efemerides_historicas"],
    personal: ["eventos_personales"],
    otro: ["otros"]
};

/** Equivalente reducido de Eventos.normalizarCategoria para este módulo. */
function normalizarCategoria(valor) {
    const texto = String(valor || "").trim().toLowerCase();
    if (CATEGORIAS.indexOf(texto) >= 0)
        return texto;
    if (LEGADO[texto] && LEGADO[texto].length > 0)
        return LEGADO[texto][0];
    return "";
}

function registroVacio() {
    return { version: VERSION, externas: [], ajustesPropias: {} };
}

function esUrlValida(url) {
    return /^https?:\/\/[^\s/]+/i.test(String(url || "").trim());
}

function _idExterna(indice, url) {
    return "url-" + indice + "-" + String(url || "").length;
}

function normalizarExterna(valor, indice) {
    if (!valor || typeof valor !== "object")
        return null;
    const url = String(valor.url || "").trim();
    if (url.length === 0)
        return null;
    const id = String(valor.id || "").trim()
               || _idExterna(indice === undefined ? 0 : indice, url);
    const categoria = String(valor.categoria || "").trim();
    return {
        id: id,
        nombre: String(valor.nombre || url).trim(),
        url: url,
        categoria: categoria.length > 0
                   ? (normalizarCategoria(categoria) || "") : "",
        habilitada: valor.habilitada !== false,
        prioridad: Number(valor.prioridad) || 0,
        actualizacionHoras: Number(valor.actualizacionHoras) || 0
    };
}

function leer(texto) {
    const salida = registroVacio();
    if (texto === null || texto === undefined || String(texto).trim().length === 0)
        return salida;
    let datos;
    try {
        datos = JSON.parse(String(texto));
    } catch (error) {
        return salida;
    }
    if (!datos || typeof datos !== "object" || Array.isArray(datos))
        return salida;

    if (Array.isArray(datos.externas)) {
        const vistos = {};
        for (let i = 0; i < datos.externas.length; ++i) {
            const entrada = normalizarExterna(datos.externas[i], i);
            if (!entrada || vistos[entrada.id])
                continue;
            vistos[entrada.id] = true;
            salida.externas.push(entrada);
        }
    }

    if (datos.ajustesPropias && typeof datos.ajustesPropias === "object") {
        for (const id in datos.ajustesPropias) {
            if (!Object.prototype.hasOwnProperty.call(datos.ajustesPropias, id))
                continue;
            const valor = datos.ajustesPropias[id];
            if (!valor || typeof valor !== "object")
                continue;
            const ajuste = {};
            if (valor.habilitada !== undefined)
                ajuste.habilitada = valor.habilitada !== false;
            if (valor.prioridad !== undefined)
                ajuste.prioridad = Number(valor.prioridad) || 0;
            if (valor.categoria !== undefined) {
                const categoria = normalizarCategoria(valor.categoria);
                if (categoria.length > 0)
                    ajuste.categoria = categoria;
            }
            salida.ajustesPropias[String(id)] = ajuste;
        }
    }
    return salida;
}

function migrarExternas(urls) {
    const salida = [];
    const vistos = {};
    const partes = String(urls || "").split(/[\r\n]+/);
    for (let i = 0; i < partes.length; ++i) {
        const url = partes[i].trim();
        if (url.length === 0 || vistos[url])
            continue;
        vistos[url] = true;
        salida.push({
            id: _idExterna(salida.length, url),
            nombre: url,
            url: url,
            categoria: "",
            habilitada: true,
            prioridad: 50,
            actualizacionHoras: 24
        });
    }
    return salida;
}

function fuentesExternas(texto, urlsAntiguas) {
    const registro = leer(texto);
    if (registro.externas.length > 0)
        return registro.externas;
    return migrarExternas(urlsAntiguas);
}

function urlsExternasActivas(texto, urlsAntiguas) {
    const fuentes = fuentesExternas(texto, urlsAntiguas);
    const lista = [];
    for (let i = 0; i < fuentes.length; ++i) {
        if (fuentes[i].habilitada && fuentes[i].url.length > 0)
            lista.push(fuentes[i].url);
    }
    return lista;
}

function aplicarAjustesPropias(propios, texto) {
    const registro = leer(texto);
    const salida = [];
    for (let i = 0; propios && i < propios.length; ++i) {
        const original = propios[i];
        if (!original)
            continue;
        const copia = {};
        for (const campo in original) {
            if (Object.prototype.hasOwnProperty.call(original, campo))
                copia[campo] = original[campo];
        }
        const ajuste = registro.ajustesPropias[String(original.id || "")];
        if (ajuste) {
            if (ajuste.habilitada !== undefined)
                copia.habilitada = ajuste.habilitada;
            if (ajuste.prioridad !== undefined)
                copia.prioridad = ajuste.prioridad;
            if (ajuste.categoria !== undefined)
                copia.categoria = ajuste.categoria;
        }
        salida.push(copia);
    }
    return salida;
}

function serializar(registro) {
    const salida = registroVacio();
    if (registro && typeof registro === "object") {
        if (Array.isArray(registro.externas)) {
            for (let i = 0; i < registro.externas.length; ++i) {
                const entrada = normalizarExterna(registro.externas[i], i);
                if (entrada)
                    salida.externas.push(entrada);
            }
        }
        if (registro.ajustesPropias && typeof registro.ajustesPropias === "object")
            salida.ajustesPropias = registro.ajustesPropias;
    }
    return JSON.stringify(salida);
}

function ajustarPropia(texto, id, cambios) {
    const registro = leer(texto);
    const idTexto = String(id || "");
    const actual = registro.ajustesPropias[idTexto] || {};
    const ajuste = {};
    if (actual.habilitada !== undefined)
        ajuste.habilitada = actual.habilitada;
    if (actual.prioridad !== undefined)
        ajuste.prioridad = actual.prioridad;
    if (actual.categoria !== undefined)
        ajuste.categoria = actual.categoria;
    if (cambios && typeof cambios === "object") {
        if (cambios.habilitada !== undefined)
            ajuste.habilitada = cambios.habilitada !== false;
        if (cambios.prioridad !== undefined)
            ajuste.prioridad = Number(cambios.prioridad) || 0;
        if (cambios.categoria !== undefined) {
            const categoria = normalizarCategoria(cambios.categoria);
            if (categoria.length > 0)
                ajuste.categoria = categoria;
        }
    }
    registro.ajustesPropias[idTexto] = ajuste;
    return serializar(registro);
}
