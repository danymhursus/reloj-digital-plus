/*
 * Caché local de los últimos ICS válidos de cada fuente.
 *
 * Usa QtQuick.LocalStorage, que no añade dependencias externas y guarda los
 * datos en el perfil del usuario. El acceso se hace de forma perezosa: si el
 * almacenamiento no está disponible (por ejemplo, en un entorno sin el
 * directorio de datos de la aplicación), se devuelve null/false y el gestor
 * sigue funcionando solo con la caché en memoria.
 *
 * La URL es la clave de la tabla y se pasa siempre como parámetro SQL; el
 * contenido se guarda como texto, nunca se evalúa.
 */

import QtQuick
import QtQuick.LocalStorage

QtObject {
    id: cache

    /** Identificador de la base de datos de LocalStorage. */
    property string nombre: "relojplus-calendarios"
    property string version: "1.0"

    /** Permite desactivar la persistencia desde pruebas o configuraciones futuras. */
    property bool usar: true

    /** Indica si la base de datos se pudo abrir en este proceso. */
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
                "Caché local de calendarios de Reloj Digital+",
                8 * 1024 * 1024);
            db.transaction(function (tx) {
                tx.executeSql("CREATE TABLE IF NOT EXISTS fuentes ("
                              + "url TEXT PRIMARY KEY, "
                              + "texto TEXT NOT NULL, "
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
                console.warn("Reloj Digital+: no se puede abrir la caché de calendarios ("
                             + e + "). Se usará solo la memoria.");
            }
        }
        return cache._disponible;
    }

    /** Devuelve { texto, actualizado } o null si no hay entrada. */
    function leer(url) {
        if (!cache._abrir())
            return null;

        let resultado = null;
        let fallo = "";
        try {
            cache._db.readTransaction(function (tx) {
                const fila = tx.executeSql(
                    "SELECT texto, actualizado FROM fuentes WHERE url=?",
                    [String(url)]);
                if (fila.rows.length > 0) {
                    resultado = {
                        texto: String(fila.rows.item(0).texto || ""),
                        actualizado: Number(fila.rows.item(0).actualizado || 0)
                    };
                }
            });
        } catch (e) {
            fallo = String(e);
        }

        if (fallo.length > 0) {
            cache.error = fallo;
            return null;
        }
        return resultado;
    }

    /** Guarda o reemplaza una entrada; devuelve true si la operación terminó. */
    function guardar(url, texto, actualizado) {
        if (!cache._abrir())
            return false;

        let guardado = false;
        let fallo = "";
        try {
            cache._db.transaction(function (tx) {
                tx.executeSql(
                    "INSERT OR REPLACE INTO fuentes(url, texto, actualizado) VALUES(?,?,?)",
                    [String(url), String(texto), Number(actualizado)]);
                guardado = true;
            });
        } catch (e) {
            fallo = String(e);
        }

        if (fallo.length > 0) {
            cache.error = fallo;
            return false;
        }
        return guardado;
    }

    /** Elimina una entrada. */
    function borrar(url) {
        if (!cache._abrir())
            return false;

        let borrado = false;
        try {
            cache._db.transaction(function (tx) {
                tx.executeSql("DELETE FROM fuentes WHERE url=?", [String(url)]);
                borrado = true;
            });
        } catch (e) {
            cache.error = String(e);
            return false;
        }
        return borrado;
    }
}
