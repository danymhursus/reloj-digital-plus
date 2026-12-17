/*
 * Página de configuración: tipos de acontecimientos que se muestran.
 */

import QtQuick
import QtQuick.Controls as QQC
import QtQuick.Layouts
import org.kde.kirigami as Kirigami

ConfigPageScroll {
    id: pagina

    property string cfg_tiposEfemerides: "festivos,celebraciones,lunares,estaciones,otras"
    property alias cfg_mostrarFaseCalculada: mostrarFase.checked

    /** ¿Está activado ese tipo de efeméride? */
    function tipoActivo(tipo) {
        return String(cfg_tiposEfemerides || "").split(",").indexOf(tipo) >= 0;
    }

    /** Activa o desactiva un tipo de efeméride. */
    function alternarTipo(tipo, activar) {
        const partes = String(cfg_tiposEfemerides || "").split(",");
        const lista = [];
        for (let i = 0; i < partes.length; ++i) {
            const actual = partes[i].trim();
            if (actual.length > 0 && actual !== tipo)
                lista.push(actual);
        }
        if (activar)
            lista.push(tipo);
        cfg_tiposEfemerides = lista.join(",");
    }

    ConfigPageIntro {
        description: i18n("Elige qué tipos de acontecimientos se muestran en los detalles del día.")
    }

    Kirigami.FormLayout {
        Layout.fillWidth: true

        ConfigSection {
            first: true
            text: i18n("Eventos civiles y celebraciones")
        }

        QQC.CheckBox {
            id: tipoFestivos
            text: i18n("Festivos de los calendarios")
            checked: pagina.tipoActivo("festivos")
            onToggled: pagina.alternarTipo("festivos", checked)
        }

        QQC.CheckBox {
            id: tipoCelebraciones
            text: i18n("Celebraciones y conmemoraciones")
            checked: pagina.tipoActivo("celebraciones")
            onToggled: pagina.alternarTipo("celebraciones", checked)
        }

        ConfigSection {
            text: i18n("Información astronómica")
        }

        QQC.CheckBox {
            id: tipoLunares
            text: i18n("Fases lunares")
            checked: pagina.tipoActivo("lunares")
            onToggled: pagina.alternarTipo("lunares", checked)
        }

        QQC.CheckBox {
            id: tipoEstaciones
            text: i18n("Estaciones: solsticios y equinoccios (calculadas)")
            checked: pagina.tipoActivo("estaciones")
            onToggled: pagina.alternarTipo("estaciones", checked)
        }

        ConfigSection {
            text: i18n("Otras efemérides")
        }

        QQC.CheckBox {
            id: tipoOtras
            text: i18n("Otras efemérides de los calendarios añadidos")
            checked: pagina.tipoActivo("otras")
            onToggled: pagina.alternarTipo("otras", checked)
        }

        ConfigSection {
            text: i18n("Cálculo local")
        }

        QQC.CheckBox {
            id: mostrarFase
            text: i18n("Añadir también la fase lunar calculada por el reloj")
        }

        QQC.Label {
            Layout.fillWidth: true
            Layout.maximumWidth: Kirigami.Units.gridUnit * 28
            wrapMode: Text.WordWrap
            opacity: 0.8
            font: Kirigami.Theme.smallFont
            text: i18n("Las efemérides históricas, los eventos personales y los acontecimientos astronómicos puntuales se incorporarán con el gestor central de acontecimientos.")
        }
    }
}
