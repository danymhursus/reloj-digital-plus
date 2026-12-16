/*
 * Página de configuración: cómo se adapta el reloj al panel y cómo se
 * comporta la fecha cuando no cabe.
 */

import QtQuick
import QtQuick.Controls as QQC
import QtQuick.Layouts
import org.kde.kirigami as Kirigami

ConfigPageScroll {
    id: pagina

    property alias cfg_autoFit: autoFit.checked
    property alias cfg_hoverShowsDate: hoverShowsDate.checked
    property int cfg_dateFitMode: 0

    ConfigPageIntro {
        description: i18n("Ajusta cómo se adaptan el reloj y la fecha al espacio del panel.")
    }

    Kirigami.FormLayout {
        Layout.fillWidth: true

        Kirigami.Heading {
            Layout.fillWidth: true
            level: 3
            text: i18n("Ajuste al panel")
            Kirigami.FormData.isSection: true
        }

        QQC.CheckBox {
            id: autoFit
            text: i18n("Ajustar el tamaño automáticamente al grosor del panel")
            Accessible.description: i18n("Calcula el tamaño de la letra según el alto disponible del panel.")
            QQC.ToolTip.visible: hovered
            QQC.ToolTip.text: Accessible.description
        }

        QQC.Label {
            Layout.fillWidth: true
            Layout.maximumWidth: Kirigami.Units.gridUnit * 24
            wrapMode: Text.WordWrap
            opacity: 0.8
            font: Kirigami.Theme.smallFont
            text: i18n("En un panel horizontal el alto útil es el grosor del panel. El ajuste automático reparte ese alto entre la hora y la fecha; el tamaño manual se configura en Apariencia.")
        }

        Kirigami.Heading {
            Layout.fillWidth: true
            Layout.topMargin: Kirigami.Units.largeSpacing * 2 + Kirigami.Units.smallSpacing
            level: 3
            text: i18n("Modo compacto")
            Kirigami.FormData.isSection: true
        }

        QQC.CheckBox {
            id: hoverShowsDate
            text: i18n("Mostrar solo la hora y, al pasar el cursor, la fecha")
            Accessible.description: i18n("El reloj ocupa una sola línea y la fecha sustituye a la hora mientras el cursor está encima.")
            QQC.ToolTip.visible: hovered
            QQC.ToolTip.text: Accessible.description
        }

        QQC.Label {
            Layout.fillWidth: true
            Layout.maximumWidth: Kirigami.Units.gridUnit * 24
            wrapMode: Text.WordWrap
            opacity: 0.8
            font: Kirigami.Theme.smallFont
            visible: cfg_hoverShowsDate
            text: i18n("El reloj ocupa una sola línea: se muestra la hora y, al pasar el cursor por encima, únicamente la fecha. La casilla «Mostrar la fecha» de General no se aplica en este modo.")
        }

        Kirigami.Heading {
            Layout.fillWidth: true
            Layout.topMargin: Kirigami.Units.largeSpacing * 2 + Kirigami.Units.smallSpacing
            level: 3
            text: i18n("Ajuste de la fecha")
            Kirigami.FormData.isSection: true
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
    }
}
