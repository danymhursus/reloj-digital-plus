/*
 * Página de configuración: representación y comportamiento del calendario.
 */

import QtQuick
import QtQuick.Controls as QQC
import QtQuick.Layouts
import org.kde.kirigami as Kirigami

ConfigPageScroll {
    id: pagina

    property alias cfg_useNativeCalendar: useNativeCalendar.checked
    property alias cfg_marcarConKde: marcarConKde.checked
    property alias cfg_hemisferioSur: hemisferioSur.checked

    ConfigPageIntro {
        description: i18n("Elige cómo se representa el calendario y cómo se marcan sus días.")
    }

    Kirigami.FormLayout {
        Layout.fillWidth: true

        ConfigSection {
            first: true
            text: i18n("Tipo de calendario")
        }

        QQC.CheckBox {
            id: useNativeCalendar
            text: i18n("Usar el calendario nativo de KDE en lugar de la rejilla Material 3")
            Accessible.description: i18n("El calendario nativo conserva el estilo de KDE; la rejilla propia usa Material 3 y admite efemérides y selección de día.")
            QQC.ToolTip.visible: hovered
            QQC.ToolTip.text: Accessible.description
        }

        QQC.Label {
            Layout.fillWidth: true
            Layout.maximumWidth: Kirigami.Units.gridUnit * 28
            wrapMode: Text.WordWrap
            opacity: 0.8
            font: Kirigami.Theme.smallFont
            text: i18n("Por defecto se usa la rejilla propia con aspecto Material 3: los días con efemérides llevan un punto indicador y se puede elegir cualquier día. El calendario nativo de KDE conserva su estilo propio y solo admite sus marcas y su selección de día.")
        }

        ConfigSection {
            text: i18n("Marcadores")
        }

        QQC.CheckBox {
            id: marcarConKde
            text: i18n("Marcar los días del calendario nativo con los plugins de KDE")
            Accessible.description: i18n("Activa los plugins de festivos y efemérides del calendario nativo de KDE. La rejilla propia utiliza sus propios datos de KDE.")
            QQC.ToolTip.visible: hovered
            QQC.ToolTip.text: Accessible.description
        }

        QQC.Label {
            Layout.fillWidth: true
            Layout.maximumWidth: Kirigami.Units.gridUnit * 28
            wrapMode: Text.WordWrap
            opacity: 0.8
            font: Kirigami.Theme.smallFont
            text: i18n("Las marcas de los plugins de KDE solo se muestran en el calendario nativo. La rejilla Material 3 usa siempre el gestor de acontecimientos del reloj.")
        }

        ConfigSection {
            text: i18n("Estaciones")
        }

        QQC.CheckBox {
            id: hemisferioSur
            text: i18n("Usar el hemisferio sur para las estaciones")
            Accessible.description: i18n("Invierte los nombres de las estaciones y de los equinoccios/solsticios; no cambia las fechas astronómicas.")
            QQC.ToolTip.visible: hovered
            QQC.ToolTip.text: Accessible.description
        }

        QQC.Label {
            Layout.fillWidth: true
            Layout.maximumWidth: Kirigami.Units.gridUnit * 28
            wrapMode: Text.WordWrap
            opacity: 0.8
            font: Kirigami.Theme.smallFont
            text: i18n("La estación actual y los inicios de estación se muestran con los nombres del hemisferio elegido. Las fechas de los equinoccios y solsticios son las mismas en ambos hemisferios.")
        }
    }
}
