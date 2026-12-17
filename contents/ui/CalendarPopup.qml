/*
 * Popup del reloj: el calendario del mes y los detalles del día elegido.
 *
 * Se intenta primero el calendario nativo de KDE (MonthView de
 * org.kde.plasma.workspace.calendar, el mismo que usa el reloj stock). Ese
 * componente depende de un backend C++ con su fecha inicial; cuando no arranca
 * (su año se queda en 0) la rejilla sale degenerada, así que en ese caso se
 * muestra la rejilla propia de MonthGrid.qml.
 *
 * El periodo de gracia evita el parpadeo: hasta saber cuál de los dos se va a
 * usar no se muestra ninguno.
 *
 * A la izquierda se despliega el panel con los detalles del día seleccionado.
 *
 * IMPORTANTE: los dos calendarios van anclados directamente al popup, nunca
 * dentro de un Layout. El MonthView de KDE no tiene tamaño implícito propio, así
 * que anidado en un RowLayout/ColumnLayout se queda sin espacio y no pinta nada
 * (y como su motor sí arranca, tampoco se ve la rejilla de respaldo). El hueco
 * del panel se reserva con un margen.
 */

import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.plasma.workspace.calendar as PlasmaCalendar
import "lib"
import "../js/calendariosPropios.js" as Propios

Item {
    id: popup

    Material3 {
        id: m3
    }

    /** Preferir el calendario nativo de KDE cuando su motor arranque. */
    property bool preferirNativo: true

    /** Locale efectivo para nombres de mes/día y fecha de detalles. */
    property string localeName: ""

    readonly property var loc: Qt.locale(String(popup.localeName || "").trim().length > 0
                                         ? popup.localeName
                                         : Qt.locale().name)

    /** Calendarios externos de efemérides en formato ICS (lista vacía = ninguno). */
    property var urlsCalendarios: []

    /** Calendarios propios ya resueltos desde el manifiesto. */
    property var fuentesPropias: Propios.calendarios

    /** Metadatos de las fuentes externas registradas. */
    property var fuentesExternas: []

    /** Categorías que se despliegan en el panel de detalles y en los marcadores. */
    property var categoriasActivas:
        ["festivos_oficiales", "conmemoraciones", "celebraciones_culturales",
         "celebraciones_religiosas", "fechas_internacionales",
         "efemerides_historicas", "fases_lunares", "estaciones",
         "eventos_astronomicos", "eventos_personales", "otros"]

    /** Usar también los plugins de KDE para marcar los días del calendario. */
    property bool marcarConKde: false

    /** Gestor único del reloj; si no se pasa, se crea uno local para pruebas. */
    property var gestorCompartido: null

    /** Proveedor meteorológico compartido con el reloj; nunca se crea otro. */
    property var weatherProvider: null

    /** Añadir además la fase lunar calculada por el reloj. */
    property bool mostrarFaseCalculada: false

    /** Los nombres de estaciones se invierten en el hemisferio sur. */
    property bool hemisferioSur: false

    /**
     * Si el popup está desplegado. Plasma **reutiliza** esta representación en
     * lugar de volver a crearla, así que sin esto el calendario se quedaba en el
     * último día y mes que se hubieran seleccionado.
     */
    property bool abierto: false

    onAbiertoChanged: {
        if (abierto) {
            popup.irAHoy();
            // Solo descarga si alguna fuente caducó o pasó el reintento; no
            // vuelve a pedir los calendarios cada vez que se abre el popup.
            if (popup.gestorCentral)
                popup.gestorCentral.cargarSiHaceFalta();
        }
    }

    /** ¿Ha arrancado el backend del calendario de KDE con una fecha válida? */
    readonly property bool kdeFunciona: monthView.selectedYear > 0

    /** Se le concede un instante al backend antes de decidir cuál mostrar. */
    property bool decisionTomada: false

    /**
     * Habilitar los plugins de calendario de KDE. Solo se desactiva desde
     * tests/check_popup.qml: cargarlos fuera de un plasmashell deja el proceso
     * colgado, y ahí lo que se mide es la geometría, no los datos.
     */
    property bool habilitarPlugins: true

    /** El nativo manda si arrancó y no se pidió lo contrario. */
    readonly property bool usaKde: popup.decisionTomada && popup.kdeFunciona && popup.preferirNativo

    // La rejilla propia no necesita esperar al backend nativo: si no se ha
    // pedido, se muestra antes (antes salía el popup vacío 700 ms siempre).
    onPreferirNativoChanged: {
        if (!popup.preferirNativo)
            popup.decisionTomada = true;
    }

    // ------------------------------------------- detalles del día elegido ----
    // El calendario nativo ya selecciona el día al hacer clic (su delegado emite
    // `activated` y actualiza currentDate), así que aquí se reúne lo que se sabe
    // de ese día: la fecha, la fecha lunar y la fase de la luna (calculadas) y la
    // etiqueta que publique el plugin de KDE.

    /** Ancho del panel de detalles. */
    readonly property real anchoDetalles: Math.round(Kirigami.Units.gridUnit * 14)

    readonly property date diaDetallado: {
        if (popup.usaKde && monthView.currentDate && !isNaN(monthView.currentDate.getTime()))
            return monthView.currentDate;
        return rejillaPropia.fechaSeleccionada;
    }

    readonly property string tituloDetalles: (popup.diaDetallado && !isNaN(popup.diaDetallado.getTime()))
                                             ? popup.loc.toString(popup.diaDetallado, popup.loc.dateFormat(Locale.LongFormat))
                                             : ""

    /** Eventos estructurados del día seleccionado, ya filtrados por el gestor. */
    readonly property var eventosDia: {
        const dia = popup.diaDetallado;
        if (!dia || isNaN(dia.getTime()) || !popup.gestorCentral)
            return [];
        return popup.gestorCentral.eventosDelDia(dia);
    }

    /**
     * Fecha, fase lunar diaria y estación vigente. Son información contextual,
     * no acontecimientos puntuales; por eso no generan marcadores.
     */
    readonly property var informacionDia: {
        const dia = popup.diaDetallado;
        if (!dia || isNaN(dia.getTime()))
            return [];
        return formateador.informacionDia(
                    dia, popup.eventosDia, popup.mostrarFaseCalculada,
                    popup.gestorCentral
                    && popup.gestorCentral.categoriaVisible("fases_lunares"));
    }

    /**
     * Etiquetas de los plugins nativos de KDE. Solo se añaden en el modo
     * nativo, donde son las marcas visibles del calendario, y nunca repiten un
     * evento que ya esté en el gestor central.
     */
    readonly property var extrasDia: {
        if (!popup.usaKde || !popup.marcarConKde || !popup.habilitarPlugins)
            return [];
        return formateador.etiquetasPluginNativo(
                    String(monthView.currentDateAuxilliaryText), popup.eventosDia);
    }

    /** Mapa de categorías presentes por día, derivado del mismo modelo filtrado. */
    readonly property var marcadoresDia: {
        if (!popup.gestorCentral)
            return {};
        return popup.gestorCentral.marcadoresDelMes(
                    rejillaPropia.shownYear, rejillaPropia.shownMonth);
    }

    readonly property var diasConEfemerides: Object.keys(popup.marcadoresDia)


    readonly property bool hayDetalles: popup.tituloDetalles.length > 0

    /** Hueco que hay que dejarle al panel de detalles. */
    readonly property real margenIzquierdo: popup.hayDetalles
                                            ? popup.anchoDetalles + m3.space8
                                            : 0

    implicitWidth: (popup.usaKde ? Kirigami.Units.gridUnit * 21 : rejillaPropia.implicitWidth)
                   + popup.margenIzquierdo
    implicitHeight: popup.usaKde ? Kirigami.Units.gridUnit * 20 : rejillaPropia.implicitHeight

    Timer {
        interval: 700
        running: popup.preferirNativo && !popup.decisionTomada
        onTriggered: popup.decisionTomada = true
    }

    /** Formato común de eventos e información astronómica. */
    EventoTexto {
        id: formateador
        localeName: popup.localeName
        hemisferioSur: popup.hemisferioSur
    }

    /**
     * El widget comparte un solo gestor con el tooltip y el popup. Las
     * herramientas que instancian el popup fuera de main.qml usan este respaldo.
     */
    Component {
        id: componenteGestorLocal

        GestorEventos {
            objectName: "gestorEventosCentral"
            urls: popup.urlsCalendarios
            fuentesPropias: popup.fuentesPropias
            fuentesExternas: popup.fuentesExternas
            categoriasActivas: popup.categoriasActivas
            mostrarFaseCalculada: popup.mostrarFaseCalculada
        }
    }

    Loader {
        id: gestorLocal

        visible: false
        active: popup.gestorCompartido === null
        sourceComponent: componenteGestorLocal
    }

    readonly property var gestorCentral: popup.gestorCompartido !== null
                                         ? popup.gestorCompartido : gestorLocal.item

    // ------------------------------------------- panel de detalles ----------
    ColumnLayout {
        id: columnaDetalles

        anchors.left: parent.left
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        width: popup.anchoDetalles
        spacing: 0

        CalendarDetails {
            id: panelDetalles

            objectName: "panelDetalles"
            Layout.fillWidth: true
            Layout.fillHeight: true
            titulo: popup.tituloDetalles
            eventos: popup.eventosDia
            informacion: popup.informacionDia
            extras: popup.extrasDia
            fecha: popup.diaDetallado
            localeName: popup.localeName
            hemisferioSur: popup.hemisferioSur
            visible: popup.hayDetalles
        }

        WeatherForecast {
            id: pronosticoClima

            Layout.fillWidth: true
            weather: popup.weatherProvider
            localeName: popup.localeName
        }
    }

    // ------------------------------------------------ calendario de KDE -----
    // El gestor arranca sin ningún plugin habilitado (en el reloj stock lo
    // rellena su parte C++ con lo que el usuario elija en sus ajustes). Se
    // habilitan los que aportan datos:
    //   holidaysevents     → festivos (usa las regiones configuradas)
    //   astronomicalevents → efemérides (fases lunares, solsticios…)
    // alternatecalendar queda fuera a propósito: publica los números diminutos
    // bajo cada día, que a ese tamaño no se leen; la fecha lunar se muestra en
    // el panel de la izquierda.
    // Ojo: no llamar a populateEnabledPluginsList(), que fuera del reloj stock
    // deja el gestor bloqueado.
    PlasmaCalendar.EventPluginsManager {
        id: gestorEventos
        // Solo modo nativo: la rejilla Material 3 usa siempre el gestor central.
        enabledPlugins: (popup.habilitarPlugins && popup.marcarConKde)
                             ? ["holidaysevents", "astronomicalevents"] : []
    }

    PlasmaCalendar.MonthView {
        id: monthView
        objectName: "vistaKde"

        anchors.fill: parent
        anchors.leftMargin: popup.margenIzquierdo
        visible: popup.usaKde
        eventPluginsManager: gestorEventos
    }

    // ------------------------------------------------------- respaldo -------

    MonthGrid {
        id: rejillaPropia

        anchors.fill: parent
        anchors.leftMargin: popup.margenIzquierdo
        localeName: popup.localeName
        diasMarcados: popup.diasConEfemerides
        marcadoresDia: popup.marcadoresDia
        // Se ve cuando el nativo no es el elegido y, además, si el nativo se
        // quedara sin espacio: así nunca queda el hueco en blanco que ya nos
        // pasó con el calendario dentro de un Layout.
        visible: popup.decisionTomada
                 && (!popup.usaKde || monthView.width < 1 || monthView.height < 1)
    }

    /**
     * Deja el calendario y los detalles en el día de hoy. Se llama cada vez que
     * se abre el popup, porque Plasma reutiliza la representación.
     */
    function irAHoy() {
        const ahora = new Date();

        monthView.today = ahora;
        Qt.callLater(monthView.resetToToday);

        rejillaPropia.today = ahora;
        rejillaPropia.goToToday();
        rejillaPropia.fechaSeleccionada = ahora;
    }

    // El MonthView de Plasma no arranca su motor de calendario: su `today` es un
    // alias que se apunta a sí mismo (property alias today: calendarBackend.today
    // dentro de un Calendar cuya `today: root.today`), así que el motor se queda
    // sin fecha —año 0— y su rejilla sale degenerada. `today` sí es escribible
    // desde fuera, así que se la damos nosotros.
    Component.onCompleted: {
        if (!popup.preferirNativo)
            popup.decisionTomada = true;
        monthView.today = new Date();
        Qt.callLater(monthView.resetToToday);
    }
}
