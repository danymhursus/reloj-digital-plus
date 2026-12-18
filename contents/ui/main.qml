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

    /**
     * Proveedor meteorológico de la representación compacta. Se entrega al
     * calendario para mostrar el pronóstico sin crear otra instancia ni otra
     * consulta de red.
     */
    readonly property var weatherProvider: root.compactRepresentationItem
                                          ? root.compactRepresentationItem.weatherProvider
                                          : null

    /** Configuración efectiva de las fuentes y categorías. */
    readonly property var calendariosUrls: paises.listaDeCalendarios(
        Qt.locale().name,
        Plasmoid.configuration.usarCalendariosAutomaticos !== false,
        Plasmoid.configuration.mostrarFasesLunares !== false,
        Registro.urlsExternasActivas(
            Plasmoid.configuration.fuentesCalendario,
            Plasmoid.configuration.externalCalendarUrls).join("\n"))
    readonly property var fuentesExternasConfig: Registro.fuentesExternas(
        Plasmoid.configuration.fuentesCalendario,
        Plasmoid.configuration.externalCalendarUrls)
    readonly property var fuentesPropiasConfig: Registro.aplicarAjustesPropias(
        Propios.calendarios,
        Plasmoid.configuration.fuentesCalendario)
    readonly property string categoriasConfig:
        String(Plasmoid.configuration.tiposEfemerides || "")
    readonly property bool hemisferioSur:
        Plasmoid.configuration.hemisferioSur === true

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

        // Por defecto se usa la rejilla propia: es la que puede poner marcas por
        // categoría y dejar elegir un día. El calendario nativo de KDE solo
        // marca con sus propios plugins.
        preferirNativo: Plasmoid.configuration.useNativeCalendar === true

        // Plasma reutiliza el popup, así que hay que avisarle de cuándo se abre
        // para que vuelva al día de hoy en vez de quedarse en el último elegido.
        abierto: root.expanded

        // Los calendarios: los del país del sistema (si están activados), el de
        // fases lunares (independiente del país) y los añadidos a mano.
        urlsCalendarios: root.calendariosUrls

        fuentesExternas: root.fuentesExternasConfig

        fuentesPropias: root.fuentesPropiasConfig

        marcarConKde: Plasmoid.configuration.marcarConKde === true

        // La cadena se normaliza en el gestor central, que entiende tanto la
        // taxonomía nueva como los tokens guardados por versiones anteriores.
        categoriasActivas: root.categoriasConfig

        mostrarFaseCalculada: Plasmoid.configuration.mostrarFaseCalculada === true

        hemisferioSur: root.hemisferioSur

        // Un solo gestor para el calendario, los detalles y el tooltip.
        gestorCompartido: gestorEventosCompartido

        // El pronóstico reutiliza el proveedor del reloj; WeatherForecast no
        // crea red ni temporizadores propios.
        weatherProvider: root.weatherProvider
    }

    // Evita que el containment meta márgenes del fondo del panel alrededor del
    // reloj: sin esto, el alto útil es menor que el grosor real del panel.
    Plasmoid.constraintHints: Plasmoid.CanFillArea

    Plasmoid.backgroundHints: PlasmaCore.Types.DefaultBackground | PlasmaCore.Types.ConfigurableBackground

    // ------------------------------------------------------------- tooltip ----
    // Como el reloj de KDE: al pasar el ratón, una ventana de aviso con hora,
    // fecha, clima, acontecimientos y pistas de los botones. Se usa un item
    // propio porque el texto principal/secundario de PlasmoidItem es plano y
    // no permite componer las secciones.
    toolTipItem: TooltipBox {
        principal: relojInfo.textoPrincipal
        secundario: relojInfo.textoSecundario
        eventos: relojInfo.textoEventos
        clima: root.weatherTooltip
        horaPrincipal: relojInfo.horaPrincipal
        segundos: relojInfo.segundos
        sufijoHora: relojInfo.sufijoHora
        fecha: relojInfo.fecha
        fechaCompleta: relojInfo.fechaCompleta
        anio: relojInfo.anio
        zonaHoraria: relojInfo.zonaHoraria
        zonaHorariaCompacta: relojInfo.zonaHorariaCompacta
        eventosHoy: relojInfo.eventosHoy
        siguienteEvento: relojInfo.siguienteEvento
        pistaCalendario: relojInfo.pistaCalendario
        pistaCalendarioCentral: relojInfo.pistaCalendarioCentral
        formateador: relojInfo.formateador
        localeName: relojInfo.nombreLocale
        weatherProvider: root.weatherProvider
        weatherIconStyle: Math.round(Number(Plasmoid.configuration.weatherIconStyle) || 0)
    }

    TooltipInfo {
        id: relojInfo
        cfg: Plasmoid.configuration
        gestor: gestorEventosCompartido
    }

    /** Fuente única de acontecimientos compartida por popup y tooltip. */
    GestorEventos {
        id: gestorEventosCompartido
        objectName: "gestorEventosGlobal"
        urls: root.calendariosUrls
        fuentesExternas: root.fuentesExternasConfig
        fuentesPropias: root.fuentesPropiasConfig
        categoriasActivas: root.categoriasConfig
        mostrarFaseCalculada: Plasmoid.configuration.mostrarFaseCalculada === true
    }

    /** Calendarios de festivos que corresponden al país del sistema. */
    CalendariosPais {
        id: paises
    }
}
