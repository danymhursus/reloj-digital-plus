/*
 * Página de configuración: origen de los calendarios y las efemérides.
 */

import QtQuick
import QtQuick.Controls as QQC
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import ".."

ConfigPageScroll {
    id: pagina

    property alias cfg_usarCalendariosAutomaticos: automaticos.checked
    property alias cfg_mostrarFasesLunares: fasesLunares.checked
    property string cfg_externalCalendarUrls: ""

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

    ConfigPageIntro {
        description: i18n("Origen de los calendarios y las efemérides: fuentes del sistema, automáticas y externas.")
    }

    Kirigami.FormLayout {
        Layout.fillWidth: true

        ConfigSection {
            first: true
            text: i18n("Fuentes del sistema")
        }

        QQC.Label {
            Layout.fillWidth: true
            Layout.maximumWidth: Kirigami.Units.gridUnit * 28
            wrapMode: Text.WordWrap
            opacity: 0.8
            font: Kirigami.Theme.smallFont
            text: i18n("Los festivos y conmemoraciones regionales de KDE se generan durante la instalación a partir de la región configurada en el sistema y se usan en ambos calendarios.")
        }

        ConfigSection {
            text: i18n("Calendarios automáticos")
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

        ConfigSection {
            text: i18n("Calendarios externos")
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

        ConfigSection {
            text: i18n("Calendarios propios")
        }

        QQC.Label {
            Layout.fillWidth: true
            Layout.maximumWidth: Kirigami.Units.gridUnit * 28
            wrapMode: Text.WordWrap
            opacity: 0.8
            font: Kirigami.Theme.smallFont
            text: i18n("La colección de calendarios ICS del proyecto se incorporará mediante el manifiesto de fuentes. La lista de administración con nombre, prioridad, estado y última actualización se añadirá con ese registro.")
        }
    }
}
