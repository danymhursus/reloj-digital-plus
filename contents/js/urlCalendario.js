/*
 * Validación y normalización de URLs de calendarios.
 *
 * Se permite únicamente HTTP y HTTPS. Los esquemas locales o de datos se
 * rechazan aquí a propósito: la descarga remota se hace con XMLHttpRequest y
 * las fuentes locales tendrán su propio mecanismo seguro más adelante.
 *
 * Devuelve un objeto con { ok, url, protocolo, codigo }. No usa i18n: la capa
 * visual traducirá los códigos de error.
 */

.pragma library

var MAX_LONGITUD_URL = 2048;

function validar(valor) {
    const original = String(valor === null || valor === undefined ? "" : valor).trim();
    if (original.length === 0)
        return { ok: false, url: "", protocolo: "", codigo: "vacia" };
    if (original.length > MAX_LONGITUD_URL)
        return { ok: false, url: "", protocolo: "", codigo: "demasiado_larga" };
    if (/[\u0000-\u001f\u007f]/.test(original))
        return { ok: false, url: "", protocolo: "", codigo: "caracteres_control" };
    // Una URL pegada desde un correo o un documento puede traer espacios; los
    // espacios válidos dentro de una URL deben ir codificados como %20.
    if (/\s/.test(original))
        return { ok: false, url: "", protocolo: "", codigo: "espacios" };

    let parsed;
    try {
        parsed = new URL(original);
    } catch (e) {
        return { ok: false, url: "", protocolo: "", codigo: "malformada" };
    }

    if (parsed.protocol !== "http:" && parsed.protocol !== "https:")
        return { ok: false, url: "", protocolo: parsed.protocol, codigo: "protocolo" };
    if (!parsed.hostname)
        return { ok: false, url: "", protocolo: parsed.protocol, codigo: "sin_host" };
    if (parsed.username || parsed.password)
        return { ok: false, url: "", protocolo: parsed.protocol, codigo: "credenciales" };

    return {
        ok: true,
        url: parsed.toString(),
        protocolo: parsed.protocol,
        codigo: ""
    };
}

function esHttps(protocolo) {
    return String(protocolo || "").toLowerCase() === "https:";
}
