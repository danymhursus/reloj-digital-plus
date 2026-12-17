/*
 * Página de configuración: categorías de acontecimientos que se muestran.
 */

import QtQuick
import QtQuick.Controls as QQC
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import "../../js/eventos.js" as Eventos

ConfigPageScroll {
    id: pagina

    property string cfg_tiposEfemerides: "festivos_oficiales,conmemoraciones,celebraciones_culturales,celebraciones_religiosas,fechas_internacionales,efemerides_historicas,fases_lunares,estaciones,eventos_astronomicos,eventos_personales,otros"
    property alias cfg_mostrarFaseCalculada: mostrarFase.checked

    /** ¿Está activada esa categoría canónica? */
    function tipoActivo(tipo) {
        return Eventos.expandirCategorias(cfg_tiposEfemerides).indexOf(tipo) >= 0;
    }

    /** Activa o desactiva una categoría canónica. */
    function alternarTipo(tipo, activar) {
        const actuales = Eventos.expandirCategorias(cfg_tiposEfemerides);
        const lista = [];
        for (let i = 0; i < actuales.length; ++i) {
            if (actuales[i] !== tipo)
                lista.push(actuales[i]);
        }
        if (activar && lista.indexOf(tipo) < 0)
            lista.push(tipo);
        cfg_tiposEfemerides = lista.join(",");
    }

    ConfigPageIntro {
        description: i18n("Elige qué categorías de acontecimientos se muestran en los detalles del día y en los marcadores del calendario.")
    }

    Kirigami.FormLayout {
        Layout.fillWidth: true

        ConfigSection {
            first: true
            text: i18n("Eventos civiles")
        }

        QQC.CheckBox {
            id: tipoFestivosOficiales
            text: i18n("Festivos oficiales")
            checked: pagina.tipoActivo("festivos_oficiales")
            onToggled: pagina.alternarTipo("festivos_oficiales", checked)
        }

        QQC.CheckBox {
            id: tipoConmemoraciones
            text: i18n("Conmemoraciones nacionales")
            checked: pagina.tipoActivo("conmemoraciones")
            onToggled: pagina.alternarTipo("conmemoraciones", checked)
        }

        QQC.CheckBox {
            id: tipoCulturales
            text: i18n("Celebraciones culturales")
            checked: pagina.tipoActivo("celebraciones_culturales")
            onToggled: pagina.alternarTipo("celebraciones_culturales", checked)
        }

        QQC.CheckBox {
            id: tipoReligiosas
            text: i18n("Celebraciones religiosas")
            checked: pagina.tipoActivo("celebraciones_religiosas")
            onToggled: pagina.alternarTipo("celebraciones_religiosas", checked)
        }

        QQC.CheckBox {
            id: tipoInternacionales
            text: i18n("Fechas internacionales")
            checked: pagina.tipoActivo("fechas_internacionales")
            onToggled: pagina.alternarTipo("fechas_internacionales", checked)
        }

        ConfigSection {
            text: i18n("Información astronómica")
        }

        QQC.CheckBox {
            id: tipoFases
            text: i18n("Fases lunares")
            checked: pagina.tipoActivo("fases_lunares")
            onToggled: pagina.alternarTipo("fases_lunares", checked)
        }

        QQC.CheckBox {
            id: tipoEstaciones
            text: i18n("Equinoccios y solsticios")
            checked: pagina.tipoActivo("estaciones")
            onToggled: pagina.alternarTipo("estaciones", checked)
        }

        QQC.CheckBox {
            id: tipoAstronomia
            text: i18n("Eventos astronómicos")
            checked: pagina.tipoActivo("eventos_astronomicos")
            onToggled: pagina.alternarTipo("eventos_astronomicos", checked)
        }

        ConfigSection {
            text: i18n("Efemérides históricas")
        }

        QQC.CheckBox {
            id: tipoHistoricas
            text: i18n("Efemérides históricas")
            checked: pagina.tipoActivo("efemerides_historicas")
            onToggled: pagina.alternarTipo("efemerides_historicas", checked)
        }

        ConfigSection {
            text: i18n("Eventos personales")
        }

        QQC.CheckBox {
            id: tipoPersonales
            text: i18n("Eventos personales (calendarios propios y fuentes externas)")
            checked: pagina.tipoActivo("eventos_personales")
            onToggled: pagina.alternarTipo("eventos_personales", checked)
        }

        QQC.Label {
            Layout.fillWidth: true
            Layout.maximumWidth: Kirigami.Units.gridUnit * 28
            wrapMode: Text.WordWrap
            opacity: 0.8
            font: Kirigami.Theme.smallFont
            text: i18n("Activa esta categoría si tienes un calendario personal, propio o externo, clasificado como tal en el registro de fuentes.")
        }

        ConfigSection {
            text: i18n("Otras efemérides")
        }

        QQC.CheckBox {
            id: tipoOtros
            text: i18n("Otras efemérides de los calendarios añadidos")
            checked: pagina.tipoActivo("otros")
            onToggled: pagina.alternarTipo("otros", checked)
        }

        ConfigSection {
            text: i18n("Cálculo local")
        }

        QQC.CheckBox {
            id: mostrarFase
            text: i18n("Añadir también la fase lunar calculada por el reloj")
        }
    }
}
