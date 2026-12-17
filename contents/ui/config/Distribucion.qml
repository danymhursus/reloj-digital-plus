/*
 * Página de configuración: alineación, ajuste de la fecha y posición del clima.
 */

import QtQuick
import QtQuick.Controls as QQC
import QtQuick.Layouts
import org.kde.kirigami as Kirigami

ConfigPageScroll {
    id: pagina

    property int cfg_textAlignment: 1
    property int cfg_dateFitMode: 0
    property int cfg_weatherIconPosition: 0

    ConfigPageIntro {
        description: i18n("Alineación, ajuste de la fecha y posición del clima. El autoajuste tipográfico está en Tipografía y el modo compacto en Hora y fecha.")
    }

    ConfigPreviewCard {
        title: i18n("Vista previa")

        ConfigClockPreview {
            fuente: pagina
            fechaSiempreVisible: true
            usarAutoAjuste: false
        }
    }

    Kirigami.FormLayout {
        Layout.fillWidth: true

        ConfigSection {
            first: true
            text: i18n("Alineación")
        }

        QQC.ComboBox {
            Kirigami.FormData.label: i18n("Alineación del texto:")
            Layout.preferredWidth: Kirigami.Units.gridUnit * 10
            model: [i18n("Izquierda"), i18n("Centro"), i18n("Derecha")]
            currentIndex: cfg_textAlignment
            Accessible.name: i18n("Alineación del texto")
            onActivated: cfg_textAlignment = currentIndex
        }

        ConfigSection {
            text: i18n("Ajuste de la fecha")
        }

        QQC.ComboBox {
            id: dateFitMode

            Kirigami.FormData.label: i18n("Si la fecha no cabe:")
            Layout.preferredWidth: Kirigami.Units.gridUnit * 15
            model: [i18n("Desplazarla en horizontal"),
                    i18n("Encogerla para que quepa"),
                    i18n("Repartirla en dos líneas")]
            currentIndex: cfg_dateFitMode
            Accessible.name: i18n("Comportamiento de la fecha si no cabe")
            Accessible.description: i18n("Elige si la fecha se desplaza, se encoge o se reparte en dos líneas cuando no cabe en el ancho disponible.")
            onActivated: cfg_dateFitMode = currentIndex
        }

        QQC.Label {
            Layout.fillWidth: true
            Layout.maximumWidth: Kirigami.Units.gridUnit * 24
            wrapMode: Text.WordWrap
            opacity: 0.8
            font: Kirigami.Theme.smallFont
            text: i18n("Con «Mostrar la fecha» activado y el desplazamiento elegido, se reserva el ancho de la línea más larga, porque la fecha está siempre a la vista. Si eliges encoger o repartir, el ancho lo fija la hora y la fecha se adapta a él.")
        }

        ConfigSection {
            text: i18n("Módulo de clima")
        }

        QQC.ComboBox {
            id: iconPositionBox

            Kirigami.FormData.label: i18n("Posición del bloque de clima:")
            Layout.preferredWidth: Kirigami.Units.gridUnit * 14
            model: [i18n("Izquierda del reloj"), i18n("Derecha del reloj")]
            currentIndex: cfg_weatherIconPosition
            Accessible.name: i18n("Posición del bloque de clima respecto al reloj")
            Accessible.description: i18n("El bloque de clima se coloca a la izquierda o a la derecha del reloj.")
            QQC.ToolTip.visible: hovered
            QQC.ToolTip.text: Accessible.description
            onActivated: cfg_weatherIconPosition = currentIndex
        }

        QQC.Label {
            Layout.fillWidth: true
            Layout.maximumWidth: Kirigami.Units.gridUnit * 24
            wrapMode: Text.WordWrap
            opacity: 0.8
            font: Kirigami.Theme.smallFont
            text: i18n("La posición del bloque de clima se aplica cuando la información meteorológica está activada en Clima.")
        }
    }
}
