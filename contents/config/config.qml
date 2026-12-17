import QtQuick
import org.kde.plasma.configuration

ConfigModel {
    ConfigCategory {
        name: i18n("Hora y fecha")
        icon: "preferences-system-time"
        source: "config/HoraFecha.qml"
    }
    ConfigCategory {
        name: i18n("Tipografía")
        icon: "preferences-desktop-font"
        source: "config/Tipografia.qml"
    }
    ConfigCategory {
        name: i18n("Apariencia")
        icon: "preferences-desktop-theme"
        source: "config/Apariencia.qml"
    }
    ConfigCategory {
        name: i18n("Distribución")
        icon: "view-grid"
        source: "config/Distribucion.qml"
    }
    ConfigCategory {
        name: i18n("Clima")
        icon: "weather-clear"
        source: "config/Clima.qml"
    }
    ConfigCategory {
        name: i18n("Calendario")
        icon: "view-calendar"
        source: "config/Calendario.qml"
    }
    ConfigCategory {
        name: i18n("Eventos y efemérides")
        icon: "view-calendar-day"
        source: "config/Eventos.qml"
    }
    ConfigCategory {
        name: i18n("Fuentes de calendarios")
        icon: "folder-remote"
        source: "config/Fuentes.qml"
    }
    ConfigCategory {
        name: i18n("Donaciones")
        icon: "emblem-favorite"
        source: "config/Donaciones.qml"
    }
}
