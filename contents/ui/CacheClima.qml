/*
 * Última lectura meteorológica válida del widget.
 *
 * La escribe MainView cuando WeatherProvider obtiene datos y la lee la vista
 * previa de la página Clima. Así la configuración puede mostrar los valores
 * reales sin hacer una consulta de red adicional. Es una caché local, no una
 * preferencia: no interviene en Aplicar, Cancelar ni Predeterminados.
 */

import QtQuick
import QtQuick.LocalStorage

QtObject {
    id: cache

    property string nombre: "relojplus-clima"
    property string version: "1.0"
    property bool usar: true

    readonly property bool disponible: _disponible
    property bool _disponible: false
    property string error: ""
    property bool _intentado: false
    property bool _avisado: false
    property var _db: null

    function _abrir() {
        if (!cache.usar)
            return false;
        if (cache._intentado)
            return cache._disponible;

        cache._intentado = true;
        try {
            const db = LocalStorage.openDatabaseSync(
                cache.nombre,
                cache.version,
                "Última lectura meteorológica de Reloj Digital+",
                256 * 1024);
            db.transaction(function (tx) {
                tx.executeSql("CREATE TABLE IF NOT EXISTS clima ("
                              + "id TEXT PRIMARY KEY, "
                              + "datos TEXT NOT NULL, "
                              + "actualizado INTEGER NOT NULL)");
            });
            cache._db = db;
            cache._disponible = true;
            cache.error = "";
        } catch (e) {
            cache._db = null;
            cache._disponible = false;
            cache.error = String(e);
            if (!cache._avisado) {
                cache._avisado = true;
                console.warn("Reloj Digital+: no se puede abrir la caché del clima ("
                             + e + "). La vista previa no podrá mostrar datos guardados.");
            }
        }
        return cache._disponible;
    }

    /** Devuelve el último objeto guardado o null. */
    function leer() {
        if (!cache._abrir())
            return null;

        let resultado = null;
        try {
            cache._db.readTransaction(function (tx) {
                const fila = tx.executeSql(
                    "SELECT datos, actualizado FROM clima WHERE id=?",
                    ["ultimo"]);
                if (fila.rows.length > 0) {
                    let datos = null;
                    try {
                        datos = JSON.parse(String(fila.rows.item(0).datos || ""));
                    } catch (e) {
                        datos = null;
                    }
                    if (datos && typeof datos === "object") {
                        datos.actualizado = Number(
                            fila.rows.item(0).actualizado || datos.actualizado || 0);
                        resultado = datos;
                    }
                }
            });
        } catch (e) {
            cache.error = String(e);
            return null;
        }
        return resultado;
    }

    /** Guarda un objeto serializable; devuelve true si terminó. */
    function guardar(datos) {
        if (!datos || typeof datos !== "object" || !cache._abrir())
            return false;

        let serializado = "";
        try {
            serializado = JSON.stringify(datos);
        } catch (e) {
            cache.error = String(e);
            return false;
        }

        let guardado = false;
        try {
            cache._db.transaction(function (tx) {
                tx.executeSql(
                    "INSERT OR REPLACE INTO clima(id, datos, actualizado) VALUES(?,?,?)",
                    ["ultimo", serializado, Number(datos.actualizado || Date.now())]);
                guardado = true;
            });
        } catch (e) {
            cache.error = String(e);
            return false;
        }
        return guardado;
    }
}
