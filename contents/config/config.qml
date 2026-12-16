import QtQuick
import org.kde.plasma.configuration

ConfigModel {
    ConfigCategory {
        name: i18n("General")
        icon: "configure"
        source: "config/General.qml"
    }
    ConfigCategory {
        name: i18n("Apariencia")
        icon: "preferences-desktop-theme"
        source: "config/Apariencia.qml"
    }
    ConfigCategory {
        name: i18n("Clima")
        icon: "weather-clear"
        source: "config/Clima.qml"
    }
    ConfigCategory {
        name: i18n("Distribución")
        icon: "view-grid"
        source: "config/Distribucion.qml"
    }
    ConfigCategory {
        name: i18n("Avanzado")
        icon: "preferences-system"
        source: "config/Avanzado.qml"
    }
    ConfigCategory {
        name: i18n("Donaciones")
        icon: "emblem-favorite"
        source: "config/Donaciones.qml"
    }
}
