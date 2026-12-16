/*
 * Una fuente de calendario ICS.
 *
 * Descarga el ICS de forma asíncrona con XMLHttpRequest, lo valida y mantiene
 * su propio estado. El fallo de una fuente no afecta a las demás y, si la
 * descarga falla, se conserva el último texto válido que haya en memoria o en
 * la caché local.
 *
 * La URL se valida antes de la petición. Solo se admiten HTTP y HTTPS; la
 * redirección final se comprueba para impedir un cambio a otro esquema o una
 * caída de HTTPS a HTTP. Los certificados TLS se verifican con el
 * comportamiento predeterminado de Qt.
 */

import QtQuick
import "../js/urlCalendario.js" as UrlCal

QtObject {
    id: fuente

    /** URL configurada por el usuario. */
    property string url: ""
    /** Origen que se conserva en los eventos agregados. */
    property string origen: url

    /** Caché persistente opcional (CacheCalendarios o equivalente). */
    property var cache: null

    /**
     * Permite inyectar un transporte para pruebas:
     *   descargador.descargar(url, opciones, function(resultado) {})
     * con resultado { ok, texto, estadoHttp, error, urlFinal }.
     */
    property var descargador: null

    property bool habilitada: true

    /** Callback que el gestor usa para enterarse de que hay texto nuevo. */
    property var alCambiarTexto: null

    /** Tiempo que un ICS se considera vigente. */
    property double caducidadMs: 6 * 60 * 60 * 1000

    /** Espera mínima antes de volver a intentar tras un error. */
    property double reintentoMs: 10 * 60 * 1000

    /** Límite de tamaño del documento ICS. */
    property int maxBytes: 2 * 1024 * 1024

    property int timeoutMs: 20000

    // ------------------------------------------------------------- estado ----
    readonly property string texto: _texto
    readonly property bool tieneDatos: _texto.length > 0
    readonly property bool cargando: _cargando
    readonly property string estado: _estado
    readonly property string estadoConexion: _estadoConexion
    readonly property string estadoSincronizacion: _estadoSincronizacion
    readonly property string codigoError: _codigoError
    readonly property string ultimoError: _ultimoError
    readonly property int estadoHttp: _estadoHttp
    readonly property double ultimaActualizacion: _ultimaActualizacion
    readonly property double ultimaActualizacionCorrecta: _ultimaActualizacionCorrecta
    readonly property bool datosDesdeCache: _datosDesdeCache
    readonly property bool esValida: _urlValida.length > 0

    /**
     * Próxima actualización programada: la caducidad si hay datos vigentes o
     * el reintento si el último intento falló.
     */
    readonly property double proximaActualizacion: {
        if (_cargando || !_iniciado)
            return 0;
        if (_codigoError.length > 0)
            return _ultimaActualizacion > 0 ? _ultimaActualizacion + reintentoMs : 0;
        if (_ultimaActualizacionCorrecta > 0)
            return _ultimaActualizacionCorrecta + caducidadMs;
        return 0;
    }

    property bool _iniciado: false
    property bool _destruyendo: false
    property bool _cargando: false
    property string _texto: ""
    property string _estado: "idle"
    property string _estadoConexion: "unknown"
    property string _estadoSincronizacion: "no-data"
    property string _codigoError: ""
    property string _ultimoError: ""
    property int _estadoHttp: 0
    property double _ultimaActualizacion: 0
    property double _ultimaActualizacionCorrecta: 0
    property bool _datosDesdeCache: false
    property string _urlValida: ""
    property string _protocolo: ""
    property var _peticion: null

    Component.onDestruction: {
        fuente._destruyendo = true;
        fuente.abortar();
    }

    /** Comprueba que el contenido sea un documento ICS y no un HTML de error. */
    function _esIcsValido(texto) {
        const contenido = String(texto || "");
        if (contenido.length === 0 || contenido.length > fuente.maxBytes)
            return false;
        const mayusculas = contenido.toUpperCase();
        return mayusculas.indexOf("BEGIN:VCALENDAR") >= 0
                && mayusculas.indexOf("END:VCALENDAR") >= 0;
    }

    function _avisarTexto() {
        if (typeof fuente.alCambiarTexto === "function")
            fuente.alCambiarTexto();
    }

    function _marcarError(codigo, detalle, estadoHttp, conexion) {
        fuente._cargando = false;
        fuente._peticion = null;
        fuente._ultimaActualizacion = Date.now();
        fuente._estado = "error";
        fuente._estadoConexion = conexion || "unknown";
        fuente._estadoSincronizacion = "error";
        fuente._codigoError = codigo;
        fuente._estadoHttp = Number(estadoHttp || 0);
        fuente._ultimoError = detalle || codigo;
    }

    function _validarUrl() {
        const validada = UrlCal.validar(fuente.url);
        if (!validada.ok) {
            fuente._urlValida = "";
            fuente._protocolo = "";
            fuente._marcarError("url", validada.codigo, 0, "unknown");
            return false;
        }
        fuente._urlValida = validada.url;
        fuente._protocolo = validada.protocolo;
        return true;
    }

    function _leerCache() {
        if (!fuente.cache)
            return;
        let guardado = null;
        try {
            guardado = fuente.cache.leer(fuente._urlValida);
        } catch (e) {
            console.warn("Reloj Digital+: error leyendo la caché de "
                         + fuente._urlValida + ": " + e);
            return;
        }
        if (!guardado || !fuente._esIcsValido(guardado.texto))
            return;

        const actualizado = Number(guardado.actualizado || 0);
        if (actualizado <= 0)
            return;

        fuente._texto = String(guardado.texto);
        fuente._ultimaActualizacion = actualizado;
        fuente._ultimaActualizacionCorrecta = actualizado;
        fuente._datosDesdeCache = true;
        fuente._estado = "ok";
        fuente._estadoConexion = "unknown";
        fuente._estadoSincronizacion = fuente._esFresca() ? "synced" : "stale";
        fuente._codigoError = "";
        fuente._estadoHttp = 0;
        fuente._ultimoError = "";
        fuente._avisarTexto();
    }

    function _esFresca() {
        if (fuente._ultimaActualizacionCorrecta <= 0)
            return false;
        const edad = Date.now() - fuente._ultimaActualizacionCorrecta;
        return edad >= 0 && edad < fuente.caducidadMs;
    }

    /** Prepara la fuente y, si hace falta, lanza la primera descarga. */
    function iniciar() {
        if (fuente._iniciado || fuente._destruyendo)
            return;
        fuente._iniciado = true;

        if (!fuente._validarUrl())
            return;

        if (!fuente.habilitada) {
            fuente._estado = "idle";
            fuente._estadoConexion = "unknown";
            fuente._estadoSincronizacion = "disabled";
            return;
        }

        fuente._leerCache();
        if (fuente._esFresca()) {
            fuente._estado = "ok";
            fuente._estadoConexion = "unknown";
            fuente._estadoSincronizacion = "synced";
            return;
        }

        fuente.cargarSiHaceFalta();
    }

    /** Descarga solo si no hay datos vigentes o si pasó el reintento. */
    function cargarSiHaceFalta() {
        if (!fuente._iniciado) {
            fuente.iniciar();
            return;
        }
        if (!fuente.habilitada || fuente._urlValida.length === 0 || fuente._cargando)
            return;

        const ahora = Date.now();
        if (fuente._ultimaActualizacionCorrecta > 0) {
            const edad = ahora - fuente._ultimaActualizacionCorrecta;
            if (edad >= 0 && edad < fuente.caducidadMs)
                return;
        }
        if (fuente._estado === "error" && fuente._ultimaActualizacion > 0) {
            const espera = ahora - fuente._ultimaActualizacion;
            if (espera >= 0 && espera < fuente.reintentoMs)
                return;
        }

        fuente._descargar();
    }

    /** Fuerza una actualización aunque los datos estén vigentes. */
    function forzarActualizacion() {
        if (fuente._destruyendo || fuente._cargando)
            return;
        if (!fuente._iniciado) {
            fuente._iniciado = true;
            if (!fuente._validarUrl())
                return;
            if (!fuente.habilitada) {
                fuente._estadoSincronizacion = "disabled";
                return;
            }
            fuente._leerCache();
        }
        if (!fuente.habilitada || fuente._urlValida.length === 0)
            return;
        fuente._descargar();
    }

    function _descargar() {
        if (fuente._destruyendo || fuente._cargando || fuente._urlValida.length === 0)
            return;

        fuente._cargando = true;
        fuente._ultimaActualizacion = Date.now();
        fuente._estado = "loading";
        fuente._estadoConexion = "checking";
        fuente._estadoSincronizacion = "syncing";
        fuente._codigoError = "";
        fuente._estadoHttp = 0;
        fuente._ultimoError = "";

        if (fuente.descargador && typeof fuente.descargador.descargar === "function") {
            try {
                fuente.descargador.descargar(
                    fuente._urlValida,
                    { maxBytes: fuente.maxBytes, timeoutMs: fuente.timeoutMs },
                    function (resultado) { fuente._recibir(resultado); });
            } catch (e) {
                fuente._recibir({ ok: false, error: "network", estadoHttp: 0 });
            }
            return;
        }

        fuente._descargarXhr();
    }

    /**
     * Desvincula los manejadores de una petición descartada.
     *
     * No se llama a xhr.abort(): en Qt 6.12 abortar desde estas callbacks puede
     * provocar un fallo de proceso. Se deja que la petición termine, pero ya no
     * puede actualizar el estado ni conservarse en memoria más allá de su
     * finalización.
     */
    function _soltarPeticion(xhr) {
        if (!xhr)
            return;
        xhr.onreadystatechange = null;
        xhr.onprogress = null;
        xhr.onerror = null;
        xhr.ontimeout = null;
        xhr.onabort = null;
    }

    function _descartarPeticion(codigo, estadoHttp) {
        const xhr = fuente._peticion;
        fuente._peticion = null;
        fuente._soltarPeticion(xhr);
        fuente._recibir({ ok: false, error: codigo, estadoHttp: estadoHttp });
    }

    function _descargarXhr() {
        const xhr = new XMLHttpRequest();
        fuente._peticion = xhr;
        try {
            xhr.open("GET", fuente._urlValida, true);
            xhr.timeout = fuente.timeoutMs;
            xhr.setRequestHeader("Accept", "text/calendar, text/plain, */*");
        } catch (e) {
            fuente._recibir({ ok: false, error: "network", estadoHttp: 0 });
            return;
        }

        xhr.onreadystatechange = function () {
            if (fuente._peticion !== xhr)
                return;

            if (xhr.readyState === XMLHttpRequest.HEADERS_RECEIVED) {
                if (xhr.status >= 400) {
                    fuente._descartarPeticion("http", xhr.status);
                    return;
                }
                if (xhr.status > 0) {
                    try {
                        const largo = Number(xhr.getResponseHeader("Content-Length") || 0);
                        if (isFinite(largo) && largo > fuente.maxBytes) {
                            fuente._descartarPeticion("size", xhr.status);
                            return;
                        }
                    } catch (e) {
                        // Algunos servidores no permiten leer esta cabecera.
                    }
                }
                return;
            }

            if (xhr.readyState !== XMLHttpRequest.DONE)
                return;

            if (xhr.status === 0) {
                fuente._recibir({ ok: false, error: "network", estadoHttp: 0 });
                return;
            }
            if (xhr.status < 200 || xhr.status >= 300) {
                fuente._recibir({ ok: false, error: "http", estadoHttp: xhr.status });
                return;
            }

            const finalUrl = String(xhr.responseURL || fuente._urlValida);
            fuente._recibir({
                ok: true,
                texto: String(xhr.responseText || ""),
                estadoHttp: xhr.status,
                urlFinal: finalUrl
            });
        };

        xhr.onprogress = function (e) {
            if (fuente._peticion !== xhr)
                return;
            if (e && e.loaded > fuente.maxBytes)
                fuente._descartarPeticion("size", xhr.status);
        };
        xhr.onerror = function () {
            if (fuente._peticion === xhr)
                fuente._recibir({ ok: false, error: "network", estadoHttp: 0 });
        };
        xhr.ontimeout = function () {
            if (fuente._peticion === xhr)
                fuente._recibir({ ok: false, error: "timeout", estadoHttp: 0 });
        };
        xhr.onabort = function () {
            if (fuente._peticion === xhr)
                fuente._recibir({ ok: false, error: "abort", estadoHttp: 0 });
        };

        xhr.send();
    }

    function _recibir(resultado) {
        if (fuente._destruyendo)
            return;

        const estadoHttp = Number(resultado && resultado.estadoHttp || 0);
        fuente._cargando = false;
        fuente._peticion = null;
        fuente._ultimaActualizacion = Date.now();

        if (!resultado || !resultado.ok) {
            const codigo = String(resultado && resultado.error || "network");
            let conexion = "unknown";
            if (codigo === "network" || codigo === "timeout")
                conexion = "offline";
            else if (estadoHttp > 0)
                conexion = "online";
            fuente._marcarError(codigo, codigo, estadoHttp, conexion);
            return;
        }

        const texto = String(resultado.texto || "");
        const finalUrl = String(resultado.urlFinal || fuente._urlValida);

        const validada = UrlCal.validar(finalUrl);
        if (!validada.ok) {
            fuente._marcarError("redirect", "URL final no válida", estadoHttp,
                                estadoHttp > 0 ? "online" : "unknown");
            return;
        }
        if (UrlCal.esHttps(fuente._protocolo) && !UrlCal.esHttps(validada.protocolo)) {
            fuente._marcarError("redirect", "redirección a HTTP", estadoHttp, "online");
            return;
        }
        if (!fuente._esIcsValido(texto)) {
            const codigo = texto.length > fuente.maxBytes ? "size" : "invalid";
            fuente._marcarError(codigo, codigo, estadoHttp,
                                estadoHttp > 0 ? "online" : "unknown");
            return;
        }

        const ahora = Date.now();
        fuente._texto = texto;
        fuente._ultimaActualizacion = ahora;
        fuente._ultimaActualizacionCorrecta = ahora;
        fuente._datosDesdeCache = false;
        fuente._estado = "ok";
        fuente._estadoConexion = "online";
        fuente._estadoSincronizacion = "synced";
        fuente._codigoError = "";
        fuente._ultimoError = "";
        fuente._estadoHttp = estadoHttp;

        if (fuente.cache) {
            try {
                fuente.cache.guardar(fuente._urlValida, texto, ahora);
            } catch (e) {
                console.warn("Reloj Digital+: no se pudo guardar la caché de "
                             + fuente._urlValida + ": " + e);
            }
        }
        fuente._avisarTexto();
    }

    function abortar() {
        const xhr = fuente._peticion;
        fuente._peticion = null;
        fuente._cargando = false;
        fuente._soltarPeticion(xhr);
    }
}
