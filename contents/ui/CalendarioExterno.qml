/*
 * Calendarios externos de efemérides en formato iCalendar (ICS).
 *
 * Los festivos que KDE marca en el calendario viven en el modelo de eventos de
 * sus plugins, y ese modelo NO se puede recorrer desde QML (devuelve filas, pero
 * ningún delegado de QML llega a crearse, y el API QML de kholidays solo expone
 * regiones, fases lunares y amanecer/atardecer). Por eso el reloj lee calendarios
 * externos: así se tienen TODAS las efemérides de un día, sean festivos o no.
 *
 * Admite varios calendarios a la vez (se combinan y se deduplican). La descarga
 * se hace con curl a través del motor de datos `executable` de Plasma, que es la
 * forma habitual en los widgets (y curl viene con pacman).
 *
 * El análisis del ICS está en funciones puras (analizar y analizarVarios) para
 * poder probarlas sin red.
 */

import QtQuick
import org.kde.plasma.plasma5support as Plasma5Support

// Item y no QtObject: un QtObject no tiene propiedad por defecto, así que no
// admite el DataSource como hijo (es un error de instanciación que qmllint no
// detecta). No se ve: es un objeto de servicio.
Item {
    id: externo

    visible: false
    width: 0
    height: 0

    /** URLs de los calendarios ICS. Lista vacía = desactivado. */
    property var urls: []

    /**
     * Calendarios cuyos eventos son festivos aunque no lo digan en la
     * descripción (los de Apple, por ejemplo, no la traen).
     */
    property var origenesFestivos: []

    /** Eventos combinados: [{ inicio, fin, titulo, todoElDia }]. */
    property var eventos: []

    /** Cuántos eventos hay (cómodo para las pruebas y para el panel). */
    readonly property int cuantosEventos: externo.eventos.length

    /** Momento (epoch ms) de la última descarga correcta. */
    property double ultimaCarga: 0

    /** Seis horas de caché: el popup se abre muchas veces. */
    readonly property double caducidad: 6 * 60 * 60 * 1000

    /**
     * URLs sin las líneas vacías. Se usa para que el origen de cada comando
     * descargado siga cuadrando: `ordenes` omite las vacías, así que indexar con
     * `urls` directamente desalineaba los orígenes en cuanto había una línea en
     * blanco en la configuración.
     */
    readonly property var urlsValidas: {
        const lista = [];
        for (let i = 0; i < externo.urls.length; ++i) {
            const url = String(externo.urls[i]).trim();
            if (url.length > 0)
                lista.push(url);
        }
        return lista;
    }

    /** Un comando curl por calendario. */
    readonly property var ordenes: {
        const lista = [];
        for (let i = 0; i < externo.urlsValidas.length; ++i)
            lista.push("curl -sSL --max-time 25 \"" + externo.urlsValidas[i] + "\"");
        return lista;
    }

    onUrlsChanged: {
        externo.eventos = [];
        externo.ultimaCarga = 0;
        // Y se vuelve a descargar: antes solo se pedían al crear el popup, así
        // que al cambiar los calendarios en la configuración no aparecía nada
        // hasta reiniciar plasmashell.
        Qt.callLater(externo.cargarSiHaceFalta);
    }

    Plasma5Support.DataSource {
        id: fuente

        engine: "executable"
        interval: 0
        connectedSources: externo.ordenes
    }

    Connections {
        target: fuente

        function onNewData(source, data) {
            externo.recolectar();
        }
        function onDataUpdated(source, data) {
            externo.recolectar();
        }
    }

    /** Junta lo descargado de todos los calendarios y lo analiza. */
    function recolectar() {
        const textos = [];
        const origenes = [];
        for (let i = 0; i < externo.ordenes.length; ++i) {
            const datos = fuente.data[externo.ordenes[i]];
            const salida = datos ? String(datos["stdout"] || "") : "";
            if (salida.indexOf("BEGIN:VCALENDAR") >= 0) {
                textos.push(salida);
                origenes.push(externo.urlsValidas[i]);
            }
        }

        if (textos.length === 0)
            return;

        externo.eventos = externo.analizarVarios(textos, origenes);
        externo.ultimaCarga = Date.now();
    }

    /** Descarga solo si cambió la lista o si los datos han caducado. */
    function cargarSiHaceFalta() {
        if (externo.ordenes.length === 0)
            return;
        if (externo.eventos.length > 0 && (Date.now() - externo.ultimaCarga) < externo.caducidad)
            return;

        for (let i = 0; i < externo.ordenes.length; ++i) {
            fuente.disconnectSource(externo.ordenes[i]);
            fuente.connectSource(externo.ordenes[i]);
        }
    }

    // ------------------------------------------------ análisis del ICS -------

    /** Fecha a partir de 20260916 o 20260916T143000Z. */
    function aFecha(valor, todoElDia) {
        const texto = String(valor).trim();
        const anio = parseInt(texto.substring(0, 4), 10);
        const mes = parseInt(texto.substring(4, 6), 10) - 1;
        const dia = parseInt(texto.substring(6, 8), 10);
        if (todoElDia || texto.length === 8)
            return new Date(anio, mes, dia);

        const hora = parseInt(texto.substring(9, 11), 10);
        const minuto = parseInt(texto.substring(11, 13), 10);
        const segundo = parseInt(texto.substring(13, 15), 10);
        if (texto.charAt(texto.length - 1) === "Z")
            return new Date(Date.UTC(anio, mes, dia, hora, minuto, segundo));
        return new Date(anio, mes, dia, hora, minuto, segundo);
    }

    /** Deshace los escapes de texto de iCalendar (\, \; \n \\). */
    function aTexto(valor) {
        return String(valor)
            .replace(/\\[nN]/g, "\n")
            .replace(/\\,/g, ",")
            .replace(/\\;/g, ";")
            .replace(/\\\\/g, "\\");
    }

    /** Analiza un ICS completo y devuelve la lista de eventos. */
    function analizar(texto) {
        if (!texto || String(texto).length === 0)
            return [];

        // 1) Desplegar las líneas plegadas: la continuación empieza por espacio
        //    o tabulador (los feeds de Google traen un centenar).
        const crudas = String(texto).replace(/\r\n/g, "\n").replace(/\r/g, "\n").split("\n");
        const lineas = [];
        for (let i = 0; i < crudas.length; ++i) {
            const linea = crudas[i];
            if ((linea.charAt(0) === " " || linea.charAt(0) === "\t") && lineas.length > 0)
                lineas[lineas.length - 1] += linea.substring(1);
            else
                lineas.push(linea);
        }

        const lista = [];
        let actual = null;
        let enAlarma = false;

        for (let i = 0; i < lineas.length; ++i) {
            const linea = lineas[i];

            if (linea === "BEGIN:VEVENT") {
                actual = { inicio: undefined, fin: undefined, titulo: "", descripcion: "",
                           todoElDia: false, origen: "" };
                enAlarma = false;
                continue;
            }
            if (linea === "END:VEVENT") {
                if (actual && actual.inicio && actual.titulo.length > 0)
                    lista.push(actual);
                actual = null;
                continue;
            }
            if (!actual)
                continue;
            if (linea === "BEGIN:VALARM") {
                enAlarma = true;
                continue;
            }
            if (linea === "END:VALARM") {
                enAlarma = false;
                continue;
            }
            if (enAlarma)
                continue;

            const corte = linea.indexOf(":");
            if (corte < 0)
                continue;

            const nombre = linea.substring(0, corte).split(";")[0].toUpperCase();
            const valor = linea.substring(corte + 1);

            if (nombre === "DTSTART") {
                actual.todoElDia = linea.toUpperCase().indexOf("VALUE=DATE") >= 0;
                actual.inicio = externo.aFecha(valor, actual.todoElDia);
            } else if (nombre === "DTEND") {
                actual.fin = externo.aFecha(valor, String(valor).trim().length === 8);
            } else if (nombre === "SUMMARY") {
                actual.titulo = externo.aTexto(valor);
            } else if (nombre === "DESCRIPTION") {
                actual.descripcion = externo.aTexto(valor);
            }
        }

        return lista;
    }

    /**
     * Analiza varios ICS y los combina. Se descartan los repetidos (mismo día y
     * mismo título), que es lo que pasa cuando dos calendarios traen el mismo
     * festivo. `origenes` es opcional: sirve para saber de qué calendario salió
     * cada evento.
     */
    function analizarVarios(textos, origenes) {
        const combinados = [];
        const vistos = {};

        for (let i = 0; textos && i < textos.length; ++i) {
            const lista = externo.analizar(textos[i]);
            const origen = (origenes && i < origenes.length) ? String(origenes[i]) : "";
            for (let j = 0; j < lista.length; ++j) {
                const ev = lista[j];
                ev.origen = origen;
                const clave = ev.inicio.getFullYear() + "-" + ev.inicio.getMonth() + "-"
                              + ev.inicio.getDate() + " " + ev.titulo.toLowerCase();
                if (vistos[clave])
                    continue;
                vistos[clave] = true;
                combinados.push(ev);
            }
        }

        return combinados;
    }

    /**
     * Tipo de efeméride, para poder elegir cuáles se muestran en el panel.
     * Los calendarios de Google marcan los festivos con «Día festivo» y el resto
     * con «Celebración» en la descripción; las fases lunares no traen
     * descripción, así que se reconocen por el título.
     */
    function tipoDe(ev) {
        if (!ev)
            return "otras";

        const titulo = String(ev.titulo || "").toLowerCase();
        if (titulo.indexOf("moon") >= 0 || titulo.indexOf("luna") >= 0
                || titulo.indexOf("quarter") >= 0 || titulo.indexOf("cuarto") >= 0)
            return "lunares";

        const descripcion = String(ev.descripcion || "").toLowerCase();
        if (descripcion.indexOf("festivo") >= 0)
            return "festivos";
        if (descripcion.indexOf("celebra") >= 0)
            return "celebraciones";

        // Sin descripción: si viene de un calendario de festivos, lo es.
        if (externo.origenesFestivos.indexOf(String(ev.origen || "")) >= 0)
            return "festivos";

        return "otras";
    }

    /** Eventos que empiezan ese día. */
    function eventosDelDia(fecha) {
        if (!fecha || isNaN(fecha.getTime()))
            return [];

        const lista = [];
        for (let i = 0; i < externo.eventos.length; ++i) {
            const ev = externo.eventos[i];
            if (!ev || !ev.inicio)
                continue;
            if (ev.inicio.getFullYear() === fecha.getFullYear()
                    && ev.inicio.getMonth() === fecha.getMonth()
                    && ev.inicio.getDate() === fecha.getDate())
                lista.push(ev);
        }
        return lista;
    }

    /** Texto de un evento para el panel: la hora delante si no es de todo el día. */
    function textoDe(ev) {
        if (!ev)
            return "";
        if (ev.todoElDia || !ev.inicio)
            return ev.titulo;
        return Qt.locale().toString(ev.inicio, "HH:mm") + "  " + ev.titulo;
    }
}
