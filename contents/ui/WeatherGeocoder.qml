/*
 * Reloj Digital+ — búsqueda de ubicaciones para el clima.
 *
 * Usa el servicio de geocodificación de Open-Meteo (público, sin clave) y
 * devuelve una lista de resultados con nombre, latitud y longitud. No dibuja
 * nada: la página Clima pone los campos y la lista.
 */

import QtQuick

QtObject {
    id: geocodificador

    property bool searching: false
    property var results: []
    property string errorCode: ""
    property int httpStatus: 0

    property var peticion: null

    function limpiar() {
        results = [];
        errorCode = "";
        httpStatus = 0;
    }

    function abortar() {
        if (peticion) {
            peticion.abort();
            peticion = null;
        }
        searching = false;
    }

    function buscar(consulta) {
        const texto = String(consulta || "").trim();
        if (texto.length === 0) {
            limpiar();
            return;
        }

        abortar();
        searching = true;
        limpiar();

        const idioma = String(Qt.locale().name || "es").split(/[_-]/)[0].toLowerCase();
        const url = "https://geocoding-api.open-meteo.com/v1/search"
                  + "?name=" + encodeURIComponent(texto)
                  + "&count=5"
                  + "&language=" + encodeURIComponent(idioma)
                  + "&format=json";

        const xhr = new XMLHttpRequest();
        peticion = xhr;
        xhr.open("GET", url, true);
        xhr.timeout = 15000;

        xhr.onreadystatechange = function () {
            if (xhr.readyState !== XMLHttpRequest.DONE)
                return;
            if (geocodificador.peticion !== xhr)
                return;

            geocodificador.peticion = null;
            geocodificador.searching = false;
            geocodificador.httpStatus = xhr.status;

            if (xhr.status !== 200) {
                geocodificador.errorCode = "http";
                return;
            }

            let datos;
            try {
                datos = JSON.parse(xhr.responseText);
            } catch (e) {
                geocodificador.errorCode = "parse";
                return;
            }

            const lista = [];
            const resultados = datos && datos.results;
            if (Array.isArray(resultados)) {
                for (let i = 0; i < resultados.length; ++i) {
                    const r = resultados[i];
                    const lat = Number(r.latitude);
                    const lon = Number(r.longitude);
                    if (!r || !r.name || isNaN(lat) || isNaN(lon))
                        continue;
                    const partes = [r.name, r.admin1, r.country].filter(function (p) {
                        return p !== undefined && p !== null && String(p).length > 0;
                    });
                    lista.push({
                        name: String(r.name),
                        latitude: lat,
                        longitude: lon,
                        label: partes.join(", ")
                    });
                }
            }

            geocodificador.results = lista;
            if (lista.length === 0)
                geocodificador.errorCode = "notfound";
        };

        xhr.onerror = function () {
            if (geocodificador.peticion !== xhr)
                return;
            geocodificador.peticion = null;
            geocodificador.searching = false;
            geocodificador.httpStatus = 0;
            geocodificador.errorCode = "network";
        };

        xhr.ontimeout = function () {
            if (geocodificador.peticion !== xhr)
                return;
            geocodificador.peticion = null;
            geocodificador.searching = false;
            geocodificador.httpStatus = 0;
            geocodificador.errorCode = "timeout";
        };

        xhr.send();
    }

    Component.onDestruction: abortar()
}
