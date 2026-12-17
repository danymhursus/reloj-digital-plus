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

    property string cfg_tiposEfemerides: "civil,celebracion,astronomico,historico,otro"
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
            text: i18n("Eventos civiles y celebraciones")
        }

        QQC.CheckBox {
            id: tipoCivil
            text: i18n("Eventos civiles y festivos")
            checked: pagina.tipoActivo("civil")
            onToggled: pagina.alternarTipo("civil", checked)
        }

        QQC.CheckBox {
            id: tipoCelebracion
            text: i18n("Celebraciones y conmemoraciones")
            checked: pagina.tipoActivo("celebracion")
            onToggled: pagina.alternarTipo("celebracion", checked)
        }

        QQC.CheckBox {
            id: tipoHistorico
            text: i18n("Efemérides históricas")
            checked: pagina.tipoActivo("historico")
            onToggled: pagina.alternarTipo("historico", checked)
        }

        ConfigSection {
            text: i18n("Información astronómica")
        }

        QQC.CheckBox {
            id: tipoAstronomico
            text: i18n("Fases lunares y estaciones")
            checked: pagina.tipoActivo("astronomico")
            onToggled: pagina.alternarTipo("astronomico", checked)
        }

        QQC.Label {
            Layout.fillWidth: true
            Layout.maximumWidth: Kirigami.Units.gridUnit * 28
            wrapMode: Text.WordWrap
            opacity: 0.8
            font: Kirigami.Theme.smallFont
            text: i18n("Incluye las fases lunares de los calendarios, las estaciones calculadas y los cuartos lunares calculados cuando está activada la opción de cálculo local.")
        }

        ConfigSection {
            text: i18n("Otras efemérides")
        }

        QQC.CheckBox {
            id: tipoOtro
            text: i18n("Otras efemérides de los calendarios añadidos")
            checked: pagina.tipoActivo("otro")
            onToggled: pagina.alternarTipo("otro", checked)
        }

        ConfigSection {
            text: i18n("Cálculo local")
        }

        QQC.CheckBox {
            id: mostrarFase
            text: i18n("Añadir también la fase lunar calculada por el reloj")
        }

        ConfigSection {
            text: i18n("Categorías preparadas")
        }

        QQC.CheckBox {
            id: tipoPersonal
            enabled: false
            text: i18n("Eventos personales (calendarios propios)")
            checked: false
        }

        QQC.Label {
            Layout.fillWidth: true
            Layout.maximumWidth: Kirigami.Units.gridUnit * 28
            wrapMode: Text.WordWrap
            opacity: 0.8
            font: Kirigami.Theme.smallFont
            text: i18n("La categoría de eventos personales se activará cuando estén disponibles los calendarios propios y su registro de fuentes.")
        }
    }
}
