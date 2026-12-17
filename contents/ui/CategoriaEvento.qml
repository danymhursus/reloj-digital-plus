/*
 * Presentación común de las categorías de acontecimientos: etiquetas para la
 * interfaz, colores y formas de los marcadores. La clasificación vive en
 * contents/js/eventos.js; aquí solo se traduce al lenguaje visual.
 *
 * Las formas (cuadrado, rombo, anillo, círculo) permiten distinguir los grupos
 * principales sin depender únicamente del color.
 */

import QtQuick
import org.kde.kirigami as Kirigami
import "lib"

QtObject {
    id: categoria

    property Material3 m3: Material3 {}

    function etiqueta(valor) {
        switch (valor) {
        case "festivos_oficiales":
            return i18n("Festivos oficiales");
        case "conmemoraciones":
            return i18n("Conmemoraciones nacionales");
        case "celebraciones_culturales":
            return i18n("Celebraciones culturales");
        case "celebraciones_religiosas":
            return i18n("Celebraciones religiosas");
        case "fechas_internacionales":
            return i18n("Fechas internacionales");
        case "efemerides_historicas":
            return i18n("Efemérides históricas");
        case "fases_lunares":
            return i18n("Fases lunares");
        case "estaciones":
            return i18n("Equinoccios y solsticios");
        case "eventos_astronomicos":
            return i18n("Eventos astronómicos");
        case "eventos_personales":
            return i18n("Eventos personales");
        case "otros":
            return i18n("Otras efemérides");
        }
        return "";
    }

    function etiquetaGrupo(clave) {
        switch (clave) {
        case "festivos":
            return i18n("Festivos");
        case "celebraciones":
            return i18n("Conmemoraciones y celebraciones");
        case "historicas":
            return i18n("Efemérides históricas");
        case "astronomia":
            return i18n("Astronomía");
        case "personales":
            return i18n("Eventos personales");
        case "otras":
            return i18n("Otras efemérides");
        }
        return "";
    }

    function color(valor) {
        switch (valor) {
        case "festivos_oficiales":
            return categoria.m3.accentText;
        case "efemerides_historicas":
            return Kirigami.Theme.linkColor;
        case "fases_lunares":
        case "estaciones":
        case "eventos_astronomicos":
            return Kirigami.Theme.positiveTextColor;
        case "eventos_personales":
            return Kirigami.Theme.neutralTextColor;
        case "otros":
            return Kirigami.Theme.disabledTextColor;
        }
        return Kirigami.Theme.activeTextColor;
    }

    function forma(valor) {
        switch (valor) {
        case "festivos_oficiales":
            return "cuadrado";
        case "efemerides_historicas":
            return "rombo";
        case "eventos_personales":
            return "anillo";
        }
        return "circulo";
    }
}
