/*
 * Texto visible de acontecimientos y de la información astronómica del día.
 *
 * El gestor central entrega datos ya clasificados y filtrados; este objeto solo
 * los convierte en texto, reutilizando el mismo formato en el panel de detalles,
 * el tooltip y los marcadores accesibles. También concentra la fase lunar diaria
 * y la estación actual, que son información del día y no acontecimientos
 * puntuales.
 */

import QtQuick
import "../js/fasesLunares.js" as Fases
import "../js/eventos.js" as Eventos

QtObject {
    id: textos

    property string localeName: ""
    property bool hemisferioSur: false
    property Luna luna: Luna {}
    property Estaciones estaciones: Estaciones {}

    readonly property var loc: Qt.locale(String(textos.localeName || "").trim().length > 0
                                          ? textos.localeName : Qt.locale().name)

    function hayFaseLunar(eventos) {
        for (let i = 0; eventos && i < eventos.length; ++i) {
            if (eventos[i].subtipo === "fase_lunar")
                return true;
        }
        return false;
    }

    function nombreFase(codigo) {
        switch (codigo) {
        case "nueva":
            return i18n("Luna nueva");
        case "creciente":
            return i18n("Cuarto creciente");
        case "llena":
            return i18n("Luna llena");
        case "menguante":
            return i18n("Cuarto menguante");
        }
        return "";
    }

    /** Como nombreFase, pero con su icono Unicode y, si se indica, su hora. */
    function textoFaseLunar(codigo, momento, dia) {
        let texto = "";
        const icono = textos.luna.iconoDe(codigo);
        if (icono.length > 0)
            texto = icono + " ";
        texto += textos.nombreFase(codigo);

        if (momento instanceof Date && !isNaN(momento.getTime())) {
            texto += " (" + textos.loc.toString(momento,
                                                 textos.loc.timeFormat(Locale.ShortFormat)) + ")";
            // El calendario da las fechas en UTC: puede caer en otro día local.
            if (dia && !isNaN(dia.getTime())
                    && (momento.getDate() !== dia.getDate()
                        || momento.getMonth() !== dia.getMonth()
                        || momento.getFullYear() !== dia.getFullYear()))
                texto += " " + i18n("(día %1)", momento.getDate());
        }
        return texto;
    }

    function codigoEstacionVisible(codigo) {
        if (!textos.hemisferioSur)
            return codigo;
        switch (codigo) {
        case "primavera":
            return "otono";
        case "verano":
            return "invierno";
        case "otono":
            return "primavera";
        case "invierno":
            return "verano";
        }
        return codigo;
    }

    /** Nombre corto de la estación (según el hemisferio configurado). */
    function nombreEstacionCorta(codigo) {
        switch (textos.codigoEstacionVisible(codigo)) {
        case "primavera":
            return i18n("primavera");
        case "verano":
            return i18n("verano");
        case "otono":
            return i18n("otoño");
        case "invierno":
            return i18n("invierno");
        }
        return "";
    }

    /** Nombre traducible del inicio de estación, con la estación del hemisferio. */
    function nombreEstacion(codigo) {
        const visible = textos.codigoEstacionVisible(codigo);
        switch (visible) {
        case "primavera":
            return i18n("Inicio de la primavera (equinoccio)");
        case "verano":
            return i18n("Inicio del verano (solsticio)");
        case "otono":
            return i18n("Inicio del otoño (equinoccio)");
        case "invierno":
            return i18n("Inicio del invierno (solsticio)");
        }
        return codigo;
    }

    /** Estación vigente ese día, como información contextual. */
    function textoEstacionActual(fecha) {
        const codigo = textos.estaciones.estacionActual(fecha);
        if (codigo.length === 0)
            return "";
        return i18n("Estación actual: %1", textos.nombreEstacionCorta(codigo));
    }

    /** Fase lunar diaria en cuartos, usada como información del día. */
    function nombreFaseDiaria(fecha) {
        if (!fecha || isNaN(fecha.getTime()))
            return "";
        const f = Fases.fraccion(fecha);
        if (f < 0.0625 || f >= 0.9375)
            return i18n("luna nueva");
        if (f < 0.1875)
            return i18n("luna creciente");
        if (f < 0.3125)
            return i18n("cuarto creciente");
        if (f < 0.4375)
            return i18n("creciente gibosa");
        if (f < 0.5625)
            return i18n("luna llena");
        if (f < 0.6875)
            return i18n("menguante gibosa");
        if (f < 0.8125)
            return i18n("cuarto menguante");
        return i18n("luna menguante");
    }

    /** Texto breve, sin hora, para resúmenes y comparaciones. */
    function nombreEvento(evento) {
        if (!evento)
            return "";
        if (evento.subtipo === "fase_lunar" && String(evento.codigo || "").length > 0)
            return textos.nombreFase(evento.codigo);
        if (evento.subtipo === "estacion" && String(evento.codigo || "").length > 0)
            return textos.nombreEstacion(evento.codigo);
        return String(evento.titulo || "").trim();
    }

    function textoEvento(evento, incluirAnioHistorico) {
        if (!evento)
            return "";
        let texto = "";
        if (evento.subtipo === "fase_lunar" && String(evento.codigo || "").length > 0) {
            texto = textos.textoFaseLunar(evento.codigo, evento.momento, evento.inicio);
        } else if (evento.subtipo === "estacion" && String(evento.codigo || "").length > 0) {
            texto = textos.nombreEstacion(evento.codigo);
        } else if (evento.todoElDia || !evento.inicio) {
            texto = String(evento.titulo || "").trim();
        } else {
            const hora = textos.loc.toString(evento.inicio,
                                             textos.loc.timeFormat(Locale.ShortFormat));
            texto = hora + "  " + String(evento.titulo || "").trim();
        }

        if (texto.length > 0 && incluirAnioHistorico !== false
                && Number(evento.historicalYear || 0) > 0)
            texto = i18n("En %1: %2", Number(evento.historicalYear), texto);
        return texto;
    }

    /** Alias normalizables para no repetir una etiqueta nativa de KDE. */
    function aliasEvento(evento) {
        const salida = [];
        if (!evento)
            return salida;
        const titulo = String(evento.titulo || "");
        if (titulo.length > 0)
            salida.push(titulo);
        const breve = textos.nombreEvento(evento);
        if (breve.length > 0)
            salida.push(breve);
        if (evento.subtipo === "estacion" && String(evento.codigo || "").length > 0)
            salida.push(textos.nombreEstacionCorta(evento.codigo));
        const largo = textos.textoEvento(evento);
        if (largo.length > 0)
            salida.push(largo);
        return salida;
    }

    /**
     * Información contextual del día: fase lunar diaria (si se ha pedido y no
     * hay un cuarto concreto ese día) y estación vigente.
     */
    function informacionDia(fecha, eventos, mostrarFase, faseActiva) {
        if (!fecha || isNaN(fecha.getTime()))
            return [];
        const lista = [];
        if (mostrarFase && faseActiva && !textos.hayFaseLunar(eventos)) {
            lista.push(i18n("Fase de la luna: %1", textos.nombreFaseDiaria(fecha)));
        }
        const estacion = textos.textoEstacionActual(fecha);
        if (estacion.length > 0)
            lista.push(estacion);
        return lista;
    }

    /**
     * Etiquetas del calendario nativo de KDE que no repiten ningún evento ya
     * presente en el gestor. Los plugins astronómicos pueden usar solo el
     * nombre de la fase o de la estación, sin la hora que añade el gestor.
     */
    function etiquetasPluginNativo(texto, eventos) {
        const valor = String(texto || "").trim();
        if (valor.length === 0)
            return [];

        const existentes = [];
        for (let i = 0; eventos && i < eventos.length; ++i) {
            const alias = textos.aliasEvento(eventos[i]);
            for (let j = 0; j < alias.length; ++j) {
                const normalizado = Eventos.normalizarTexto(alias[j]);
                if (normalizado.length > 0 && existentes.indexOf(normalizado) < 0)
                    existentes.push(normalizado);
            }
        }

        const salida = [];
        const vistos = {};
        const lineas = valor.split(/\n+/);
        for (let i = 0; i < lineas.length; ++i) {
            const linea = lineas[i].trim();
            const normalizada = Eventos.normalizarTexto(linea);
            if (normalizada.length === 0 || vistos[normalizada])
                continue;
            let repetida = existentes.indexOf(normalizada) >= 0;
            if (!repetida) {
                for (let j = 0; eventos && j < eventos.length && !repetida; ++j) {
                    const evento = eventos[j];
                    if (evento.subtipo === "fase_lunar") {
                        const nombre = Eventos.normalizarTexto(
                                    textos.nombreFase(evento.codigo));
                        if (nombre.length > 0 && normalizada.indexOf(nombre) >= 0)
                            repetida = true;
                    } else if (evento.subtipo === "estacion") {
                        const nombre = Eventos.normalizarTexto(
                                    textos.nombreEstacionCorta(evento.codigo));
                        if (nombre.length > 0 && normalizada.indexOf(nombre) >= 0)
                            repetida = true;
                    }
                }
            }
            if (repetida)
                continue;
            vistos[normalizada] = true;
            salida.push(linea);
        }
        return salida;
    }

    function tieneDetalle(evento) {
        if (!evento)
            return false;
        return String(evento.descripcion || "").trim().length > 0
                || Number(evento.historicalYear || 0) > 0
                || String(evento.ubicacion || "").trim().length > 0
                || String(evento.urlReferencia || evento.url || "").trim().length > 0
                || (Array.isArray(evento.fuentes) && evento.fuentes.length > 1);
    }

    /** Líneas de información adicional que se pueden desplegar. */
    function detallesEvento(evento, fecha) {
        const salida = [];
        if (!evento)
            return salida;

        const descripcion = String(evento.descripcion || "").trim();
        if (descripcion.length > 0)
            salida.push(descripcion);

        const anio = Number(evento.historicalYear || 0);
        if (anio > 0) {
            salida.push(i18n("Año original: %1", anio));
            const anioVisible = fecha && !isNaN(fecha.getTime()) ? fecha.getFullYear() : 0;
            if (anioVisible >= anio)
                salida.push(i18n("Años transcurridos: %1", anioVisible - anio));
        }

        const lugar = String(evento.ubicacion || "").trim();
        if (lugar.length > 0)
            salida.push(i18n("Lugar: %1", lugar));

        if (Array.isArray(evento.fuentes) && evento.fuentes.length > 0) {
            const nombres = [];
            for (let i = 0; i < evento.fuentes.length; ++i) {
                const nombre = String(evento.fuentes[i].nombre
                                      || evento.fuentes[i].id
                                      || evento.fuentes[i].origen || "").trim();
                if (nombre.length > 0 && nombres.indexOf(nombre) < 0)
                    nombres.push(nombre);
            }
            if (nombres.length > 0)
                salida.push(i18n("Fuentes: %1", nombres.join(", ")));
        }

        const enlace = String(evento.urlReferencia || evento.url || "").trim();
        if (enlace.length > 0)
            salida.push(i18n("Enlace: %1", enlace));

        return salida;
    }
}
