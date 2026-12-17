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
import org.kde.kirigami as Kirigami
import org.kde.plasma.workspace.calendar as PlasmaCalendar
import "lib"
import "../js/eventos.js" as Eventos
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
         "eventos_astronomicos", "otros"]

    /** Usar también los plugins de KDE para marcar los días del calendario. */
    property bool marcarConKde: false


    /** Añadir además la fase lunar calculada por el reloj. */
    property bool mostrarFaseCalculada: false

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
            gestorCentral.cargarSiHaceFalta();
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
    readonly property real anchoDetalles: Math.round(Kirigami.Units.gridUnit * 13)

    readonly property date diaDetallado: {
        if (popup.usaKde && monthView.currentDate && !isNaN(monthView.currentDate.getTime()))
            return monthView.currentDate;
        return rejillaPropia.fechaSeleccionada;
    }

    readonly property string tituloDetalles: (popup.diaDetallado && !isNaN(popup.diaDetallado.getTime()))
                                             ? popup.loc.toString(popup.diaDetallado, popup.loc.dateFormat(Locale.LongFormat))
                                             : ""

    /** Un dato por línea: se muestran todos los del día que estén activados. */
    readonly property var hechosDia: {
        const dia = popup.diaDetallado;
        if (!dia || isNaN(dia.getTime()))
            return [];

        const lista = [];
        const eventos = gestorCentral.eventosDelDia(dia);
        const titulos = [];

        for (let i = 0; i < eventos.length; ++i) {
            const evento = eventos[i];
            const texto = popup.textoEvento(evento);
            if (texto.length === 0)
                continue;
            lista.push(texto);
            titulos.push(Eventos.normalizarTexto(evento.titulo));
        }

        // La fase del día se conserva como información adicional. En los días
        // con un cuarto concreto ya hay una línea de evento más precisa.
        if (popup.mostrarFaseCalculada
                && gestorCentral.categoriaVisible("fases_lunares")
                && !popup.hayFaseLunar(eventos)) {
            lista.push(i18n("Fase de la luna: %1",
                            rejillaPropia.nombreFaseLunar(dia)));
        }

        // Etiqueta que publique el plugin nativo de KDE para ese día. Se
        // compara con los títulos ya reunidos para no repetir el mismo festivo.
        const delPlugin = popup.usaKde ? String(monthView.currentDateAuxilliaryText) : "";
        popup.agregarEtiquetaPlugin(lista, titulos, delPlugin);

        return lista;
    }

    /**
     * Días del mes que se está viendo que tienen alguna efeméride, como claves
     * «año-mes-día». Los que no tienen nada no entran, así que no llevan punto.
     */
    readonly property var diasConEfemerides:
        gestorCentral.diasConEventos(rejillaPropia.shownYear, rejillaPropia.shownMonth)

    /** Texto visible de un evento que ya ha pasado por el gestor central. */
    function textoEvento(evento) {
        if (!evento)
            return "";
        if (evento.subtipo === "fase_lunar" && String(evento.codigo || "").length > 0)
            return popup.textoFaseLunar(evento.codigo, evento.momento, evento.inicio);
        if (evento.subtipo === "estacion" && String(evento.codigo || "").length > 0)
            return popup.nombreEstacion(evento.codigo);
        if (evento.todoElDia || !evento.inicio)
            return String(evento.titulo || "").trim();
        const hora = popup.loc.toString(evento.inicio, popup.loc.timeFormat(Locale.ShortFormat));
        return hora + "  " + String(evento.titulo || "").trim();
    }

    function hayFaseLunar(eventos) {
        for (let i = 0; eventos && i < eventos.length; ++i) {
            if (eventos[i].subtipo === "fase_lunar")
                return true;
        }
        return false;
    }

    /** Añade la etiqueta del plugin nativo si no repite algo ya listado. */
    function agregarEtiquetaPlugin(lista, titulos, etiqueta) {
        const texto = String(etiqueta || "").trim();
        if (texto.length === 0)
            return;

        const lineas = texto.split(/\n+/);
        const existentes = [];
        for (let i = 0; i < lista.length; ++i)
            existentes.push(Eventos.normalizarTexto(lista[i]));

        for (let i = 0; i < lineas.length; ++i) {
            const linea = lineas[i].trim();
            const normalizada = Eventos.normalizarTexto(linea);
            if (normalizada.length === 0)
                continue;
            if (titulos.indexOf(normalizada) >= 0 || existentes.indexOf(normalizada) >= 0)
                continue;
            lista.push(linea);
            existentes.push(normalizada);
        }
    }

    /**
     * Texto de una fase lunar, con su icono: «🌓 Cuarto creciente (10:13)».
     */
    function textoFaseLunar(codigo, momento, dia) {
        let nombre = "";

        switch (codigo) {
        case "nueva":
            nombre = i18n("Luna nueva");
            break;
        case "creciente":
            nombre = i18n("Cuarto creciente");
            break;
        case "llena":
            nombre = i18n("Luna llena");
            break;
        case "menguante":
            nombre = i18n("Cuarto menguante");
            break;
        default:
            return "";
        }

        let texto = "";
        const icono = luna.iconoDe(codigo);
        if (icono.length > 0)
            texto = icono + " ";
        texto += nombre;

        if (momento instanceof Date && !isNaN(momento.getTime())) {
            texto += " (" + popup.loc.toString(momento, popup.loc.timeFormat(Locale.ShortFormat)) + ")";
            // El calendario da las fechas en UTC: puede caer en otro día local.
            if (dia && !isNaN(dia.getTime())
                    && (momento.getDate() !== dia.getDate()
                        || momento.getMonth() !== dia.getMonth()
                        || momento.getFullYear() !== dia.getFullYear()))
                texto += " " + i18n("(día %1)", momento.getDate());
        }

        return texto;
    }

    /** Nombre traducible del inicio de estación. */
    function nombreEstacion(codigo) {
        switch (codigo) {
        case "primavera":
            return i18n("Inicio de la primavera (equinoccio)");
        case "verano":
            return i18n("Inicio del verano (solsticio)");
        case "otono":
            return i18n("Inicio del otoño (equinoccio)");
        case "invierno":
            return i18n("Inicio del invierno (solsticio)");
        }
        return codigo;
    }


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

    /** Nombres e iconos de las fases lunares (ver Luna.qml). */
    Luna {
        id: luna
    }

    /** Fuente única de acontecimientos: ICS, KDE y cálculos locales. */
    GestorEventos {
        id: gestorCentral
        objectName: "gestorEventosCentral"
        urls: popup.urlsCalendarios
        fuentesPropias: popup.fuentesPropias
        fuentesExternas: popup.fuentesExternas
        categoriasActivas: popup.categoriasActivas
        mostrarFaseCalculada: popup.mostrarFaseCalculada
    }

    // ------------------------------------------- panel de detalles ----------
    CalendarDetails {
        id: panelDetalles

        objectName: "panelDetalles"
        anchors.left: parent.left
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        width: popup.anchoDetalles
        titulo: popup.tituloDetalles
        hechos: popup.hechosDia
        visible: popup.hayDetalles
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
