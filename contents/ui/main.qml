/*
 * Reloj Digital+ — plasmoid de panel para Plasma 6
 * Punto de entrada: define las representaciones (panel y popup) y el tooltip.
 */

import QtQuick
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import "../js/registro.js" as Registro
import "../js/calendariosPropios.js" as Propios

PlasmoidItem {
    id: root

    /**
     * Idioma efectivo para mostrar fechas y horas. Si la casilla del sistema está
     * marcada (o no hay código personalizado), se usa el locale del sistema.
     */
    readonly property string displayLocaleName: {
        const personalizado = String(Plasmoid.configuration.localeName || "").trim();
        if (Plasmoid.configuration.useSystemLocale === false && personalizado.length > 0)
            return personalizado;
        return Qt.locale().name;
    }

    /** Resumen del clima para el tooltip; lo publica la representación compacta. */
    property string weatherTooltip: ""

    // En el panel se muestra la representación compacta (el reloj).
    preferredRepresentation: compactRepresentation

    compactRepresentation: MainView {
        cfg: Plasmoid.configuration
        verticalPanel: Plasmoid.formFactor === PlasmaCore.Types.Vertical
        compact: Plasmoid.formFactor !== PlasmaCore.Types.Planar
        autoFitEnabled: true

        onWeatherTooltipChanged: root.weatherTooltip = weatherTooltip
        Component.onCompleted: root.weatherTooltip = weatherTooltip
        Component.onDestruction: root.weatherTooltip = ""

        // El clic lo consume el propio widget y alterna `expanded`, igual que
        // hacen los demás relojes en QML puro.
        onActivated: root.expanded = !root.expanded

        // Clic central: abrir la aplicación de calendario/correo, como el reloj
        // digital de KDE.
        onCalendarRequested: relojInfo.abrirCalendario()
    }

    // Se desactiva la activación automática del framework porque el clic lo
    // gestionamos nosotros: así no hay doble toogle (abrir y cerrar de golpe).
    // Es el mismo patrón que usa Panel Colorizer, probado en este panel.
    activationTogglesExpanded: false

    // Al hacer clic en el reloj se despliega este popup (el calendario del mes).
    fullRepresentation: CalendarPopup {
        // El calendario muestra meses, días y la fecha de detalles en este locale.
        localeName: root.displayLocaleName

        // Por defecto se usa la rejilla propia: es la que puede poner los días
        // con efemérides (punto indicador) y dejar elegir un día. El calendario nativo
        // de KDE solo marca con sus propios puntos.
        preferirNativo: Plasmoid.configuration.useNativeCalendar === true

        // Plasma reutiliza el popup, así que hay que avisarle de cuándo se abre
        // para que vuelva al día de hoy en vez de quedarse en el último elegido.
        abierto: root.expanded

        // Los calendarios: los del país del sistema (si están activados), el de
        // fases lunares (independiente del país) y los añadidos a mano.
        urlsCalendarios: paises.listaDeCalendarios(
                             Qt.locale().name,
                             Plasmoid.configuration.usarCalendariosAutomaticos !== false,
                             Plasmoid.configuration.mostrarFasesLunares !== false,
                             Registro.urlsExternasActivas(
                                 Plasmoid.configuration.fuentesCalendario,
                                 Plasmoid.configuration.externalCalendarUrls).join("\n"))

        fuentesExternas: Registro.fuentesExternas(
                             Plasmoid.configuration.fuentesCalendario,
                             Plasmoid.configuration.externalCalendarUrls)

        fuentesPropias: Registro.aplicarAjustesPropias(
                            Propios.calendarios,
                            Plasmoid.configuration.fuentesCalendario)

        marcarConKde: Plasmoid.configuration.marcarConKde === true

        // La cadena se normaliza en el gestor central, que entiende tanto la
        // taxonomía nueva como los tokens guardados por versiones anteriores.
        categoriasActivas: String(Plasmoid.configuration.tiposEfemerides || "")

        mostrarFaseCalculada: Plasmoid.configuration.mostrarFaseCalculada === true
    }

    // Evita que el containment meta márgenes del fondo del panel alrededor del
    // reloj: sin esto, el alto útil es menor que el grosor real del panel.
    Plasmoid.constraintHints: Plasmoid.CanFillArea

    Plasmoid.backgroundHints: PlasmaCore.Types.DefaultBackground | PlasmaCore.Types.ConfigurableBackground

    // ------------------------------------------------------------- tooltip ----
    // Como el reloj de KDE: al pasar el ratón, una ventana de aviso con la hora
    // y su zona horaria, la fecha completa y las pistas de los botones. Se usa
    // un item propio para poder centrar el texto: con el texto principal y
    // secundario del PlasmoidItem, Plasma lo pinta en texto plano (y el HTML
    // aparecía literal).
    toolTipItem: TooltipBox {
        principal: relojInfo.textoPrincipal
        secundario: relojInfo.textoSecundario
        clima: root.weatherTooltip
    }

    TooltipInfo {
        id: relojInfo
        cfg: Plasmoid.configuration
    }

    /** Calendarios de festivos que corresponden al país del sistema. */
    CalendariosPais {
        id: paises
    }
}
