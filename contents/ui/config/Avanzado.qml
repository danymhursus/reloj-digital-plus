/*
 * Configuración avanzada: calendarios, festivos y efemérides.
 *
 * El widget no está hecho para ningún país: por defecto usa los calendarios de
 * festivos del país que indique la configuración regional del sistema, y aquí se
 * puede añadir cualquier otro calendario en formato ICS.
 */

import QtQuick
import QtQuick.Controls as QQC
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import ".."   // CalendariosPais vive en contents/ui

ConfigPageScroll {
    id: pagina

    property alias cfg_useNativeCalendar: useNativeCalendar.checked
    property alias cfg_usarCalendariosAutomaticos: automaticos.checked
    property alias cfg_mostrarFasesLunares: fasesLunares.checked
    property alias cfg_marcarConKde: marcarConKde.checked
    property string cfg_externalCalendarUrls: ""
    property string cfg_tiposEfemerides: "festivos,celebraciones,lunares,estaciones,otras"
    property alias cfg_mostrarFaseCalculada: mostrarFase.checked

    /** Calendarios de festivos por país (para el desplegable). */
    CalendariosPais {
        id: paises
    }

    readonly property var codigosPais: ["MX", "US", "ES", "DE", "FR", "IT", "PT", "BR",
                                        "GB", "NL", "PL", "RU", "JP", "IN", "CA"]

    /** Añade o quita una URL de la lista de calendarios. */
    function alternar(url, activar) {
        const partes = String(cfg_externalCalendarUrls || "").split("\n");
        const lista = [];
        for (let i = 0; i < partes.length; ++i) {
            const actual = partes[i].trim();
            if (actual.length > 0 && actual !== url)
                lista.push(actual);
        }
        if (activar && url.length > 0)
            lista.push(url);
        cfg_externalCalendarUrls = lista.join("\n");
    }

    /** Añade los calendarios de un país al listado. */
    function anadirPais(codigo) {
        const urls = paises.urlsDeCodigo(codigo, String(Qt.locale().name).split("_")[0]);
        for (let i = 0; i < urls.length; ++i)
            alternar(urls[i], true);
    }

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
        description: i18n("Calendarios, festivos, fases lunares y efemérides.")
    }

    Kirigami.FormLayout {
        Layout.fillWidth: true

        // ------------------------------------------------------- el calendario ---

        Kirigami.Heading {
            Layout.fillWidth: true
            level: 3
            text: i18n("Calendario")
            Kirigami.FormData.isSection: true
        }

        QQC.CheckBox {
            id: useNativeCalendar
            text: i18n("Usar el calendario nativo de KDE en lugar de la rejilla Material 3")
            Accessible.description: i18n("El calendario nativo conserva el estilo de KDE; la rejilla propia usa Material 3 y admite efemérides y selección de día.")
            QQC.ToolTip.visible: hovered
            QQC.ToolTip.text: Accessible.description
        }

        QQC.CheckBox {
            id: marcarConKde
            text: i18n("Marcar también los días con los plugins de festivos de KDE")
            Accessible.description: i18n("Añade los marcadores de los plugins de calendario de KDE a la rejilla propia.")
            QQC.ToolTip.visible: hovered
            QQC.ToolTip.text: Accessible.description
        }

        QQC.Label {
            Layout.fillWidth: true
            Layout.maximumWidth: Kirigami.Units.gridUnit * 28
            wrapMode: Text.WordWrap
            opacity: 0.8
            font: Kirigami.Theme.smallFont
            text: i18n("Por defecto se usa la rejilla propia con aspecto Material 3: los días con efemérides llevan un punto indicador y se puede elegir cualquier día. El calendario nativo de KDE conserva su estilo propio y solo admite sus marcas de color y su selección de día.")
        }

        // -------------------------------------------------- calendarios externos --

        Kirigami.Heading {
            Layout.fillWidth: true
            Layout.topMargin: Kirigami.Units.largeSpacing * 2 + Kirigami.Units.smallSpacing
            level: 3
            text: i18n("Calendarios de efemérides (formato ICS)")
            Kirigami.FormData.isSection: true
        }

        QQC.CheckBox {
            id: automaticos
            text: i18n("Usar los festivos del país del sistema (%1)", Qt.locale().nativeTerritoryName)
        }

        QQC.CheckBox {
            id: fasesLunares
            text: i18n("Fases de la luna (Google Calendar)")
        }

        QQC.ComboBox {
            id: paisPreset

            Kirigami.FormData.label: i18n("Añadir los festivos de otro país:")
            Layout.preferredWidth: Kirigami.Units.gridUnit * 16
            model: [i18n("(ninguno)"), "México", "Estados Unidos", "España", "Alemania",
                    "Francia", "Italia", "Portugal", "Brasil", "Reino Unido", "Países Bajos",
                    "Polonia", "Rusia", "Japón", "India", "Canadá"]
            Accessible.name: i18n("Añadir los festivos de otro país")
            onActivated: function (indice) {
                if (indice > 0)
                    pagina.anadirPais(pagina.codigosPais[indice - 1]);
            }
        }

        QQC.TextArea {
            id: urlsCalendarios

            Kirigami.FormData.label: i18n("Otros calendarios:")
            Layout.preferredWidth: Kirigami.Units.gridUnit * 18
            Layout.preferredHeight: Kirigami.Units.gridUnit * 4
            text: cfg_externalCalendarUrls
            placeholderText: "https://…/basic.ics"
            Accessible.name: i18n("URLs de otros calendarios en formato ICS")
            onTextEdited: cfg_externalCalendarUrls = text
        }

        QQC.Label {
            Layout.fillWidth: true
            Layout.maximumWidth: Kirigami.Units.gridUnit * 28
            wrapMode: Text.WordWrap
            opacity: 0.8
            font: Kirigami.Theme.smallFont
            text: i18n("Una URL por línea (solo http:// o https://): se combinan tantos calendarios como quieras y se deduplican. Se descargan de forma segura, se validan y se guardan en caché seis horas. Cualquier calendario en formato ICS sirve: festivos de un país, efemérides astronómicas, tu calendario personal…")
        }

        // ------------------------------------------------- tipos de efemérides ---

        Kirigami.Heading {
            Layout.fillWidth: true
            Layout.topMargin: Kirigami.Units.largeSpacing * 2 + Kirigami.Units.smallSpacing
            level: 3
            text: i18n("Qué efemérides se despliegan en los detalles del día")
            Kirigami.FormData.isSection: true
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

        QQC.CheckBox {
            id: tipoOtras
            text: i18n("Otras efemérides de los calendarios añadidos")
            checked: pagina.tipoActivo("otras")
            onToggled: pagina.alternarTipo("otras", checked)
        }

        QQC.CheckBox {
            id: mostrarFase
            text: i18n("Añadir también la fase lunar calculada por el reloj")
        }
    }
}
