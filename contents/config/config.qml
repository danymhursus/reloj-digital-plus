import QtQuick
import org.kde.plasma.configuration

ConfigModel {
    ConfigCategory {
        name: i18n("Tipografía")
        icon: "preferences-desktop-font"
        source: "config/Tipografia.qml"
    }
    ConfigCategory {
        name: i18n("Hora y fecha")
        icon: "view-calendar-day"
        source: "config/Formato.qml"
    }
    ConfigCategory {
        name: i18n("Calendarios")
        icon: "view-calendar"
        source: "config/Calendarios.qml"
    }
    ConfigCategory {
        name: i18n("Estilo")
        icon: "preferences-desktop-color"
        source: "config/Estilo.qml"
    }
    ConfigCategory {
        name: i18n("Donaciones")
        icon: "emblem-favorite"
        source: "config/Donaciones.qml"
    }
}
