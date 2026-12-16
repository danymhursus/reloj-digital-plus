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

    /** Tipos de efeméride que se despliegan en el panel de detalles. */
    property var tiposEfemerides: ["festivos", "celebraciones",
                                   "lunares", "estaciones", "otras"]

    /** Calendarios que cuentan como festivos (los del país), para clasificar. */
    property var urlsFestivos: []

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
            externo.cargarSiHaceFalta();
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

        // 1) Efemérides de los calendarios externos, cada una en su tipo. Las
        //    fases lunares se traducen y se explican (el calendario las titula en
        //    inglés y con la hora en UTC).
        const externos = externo.eventosDelDia(dia);
        for (let i = 0; i < externos.length; ++i) {
            const evento = externos[i];
            const tipo = externo.tipoDe(evento);
            if (tipo === "lunares") {
                const fase = luna.desglosar(evento.titulo, evento.inicio);
                if (fase.clave.length > 0) {
                    popup.admitirDato(lista, tipo, popup.textoFaseLunar(fase, evento.inicio));
                    continue;
                }
            }
            popup.admitirDato(lista, tipo, externo.textoDe(evento));
        }

        // 2 bis) Festivos y conmemoraciones de la región de KDE, que es la
        //        fuente más completa (civiles, culturales, religiosos, escolares).
        const deKde = festivosKde.festivosDe(dia);
        for (let i = 0; i < deKde.length; ++i)
            popup.admitirDato(lista, deKde[i].tipo, deKde[i].nombre);

        // 3) Inicio de estación, calculado: es lo que el plugin de KDE marca
        //    como «solsticios y equinoccios» y no aparecía en los detalles.
        const estacion = estaciones.estacionDe(dia);
        if (estacion.length > 0)
            popup.admitirDato(lista, "estaciones", popup.nombreEstacion(estacion));

        // 4) Fase lunar calculada, opcional: el calendario de fases ya la trae.
        if (popup.mostrarFaseCalculada)
            popup.admitirDato(lista, "lunares",
                              i18n("Fase de la luna: %1", rejillaPropia.nombreFaseLunar(dia)));

        // 5) Etiqueta que publique el plugin nativo de KDE para ese día.
        const delPlugin = popup.usaKde ? String(monthView.currentDateAuxilliaryText) : "";
        if (delPlugin.length > 0 && lista.indexOf(delPlugin) < 0)
            lista.push(delPlugin);

        return lista;
    }

    /**
     * Días del mes que se está viendo que tienen alguna efeméride, como claves
     * «año-mes-día». Los que no tienen nada no entran, así que no llevan punto.
     */
    readonly property var diasConEfemerides: {
        const lista = [];

        // Los que traen los calendarios externos, si su tipo está activo.
        for (let i = 0; i < externo.eventos.length; ++i) {
            const evento = externo.eventos[i];
            if (!evento || !evento.inicio)
                continue;
            if (popup.tiposEfemerides.indexOf(externo.tipoDe(evento)) < 0)
                continue;
            const clave = rejillaPropia.claveDia(evento.inicio);
            if (clave.length > 0 && lista.indexOf(clave) < 0)
                lista.push(clave);
        }

        // Y los que se calculan: festivos de KDE y cambios de estación.
        const anio = rejillaPropia.shownYear;
        const mes = rejillaPropia.shownMonth;
        const ultimoDia = new Date(anio, mes + 1, 0).getDate();

        for (let dia = 1; dia <= ultimoDia; ++dia) {
            const fecha = new Date(anio, mes, dia);
            let hay = false;

            if (popup.tiposEfemerides.indexOf("estaciones") >= 0
                    && estaciones.estacionDe(fecha).length > 0)
                hay = true;

            if (!hay) {
                const deKde = festivosKde.festivosDe(fecha);
                for (let k = 0; k < deKde.length; ++k) {
                    if (popup.tiposEfemerides.indexOf(deKde[k].tipo) >= 0) {
                        hay = true;
                        break;
                    }
                }
            }

            if (hay) {
                const clave = rejillaPropia.claveDia(fecha);
                if (lista.indexOf(clave) < 0)
                    lista.push(clave);
            }
        }

        return lista;
    }

    /** Añade un dato si su tipo está activo y no estaba ya en la lista. */
    function admitirDato(lista, tipo, texto) {
        if (popup.tiposEfemerides.indexOf(tipo) < 0)
            return;
        const limpio = String(texto).trim();
        if (limpio.length === 0 || lista.indexOf(limpio) >= 0)
            return;
        lista.push(limpio);
    }

    /**
     * Texto de una fase lunar, con su icono: «🌓 Cuarto creciente (10:13)».
     */
    function textoFaseLunar(fase, dia) {
        let nombre = "";

        switch (fase.clave) {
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
        const icono = luna.iconoDe(fase.clave);
        if (icono.length > 0)
            texto = icono + " ";
        texto += nombre;

        const momento = fase.momento;
        if (momento && !isNaN(momento.getTime())) {
            texto += " (" + popup.loc.toString(momento, popup.loc.timeFormat(Locale.ShortFormat)) + ")";
            // El calendario da las fechas en UTC: puede caer en otro día local.
            if (dia && !isNaN(dia.getTime()) && momento.getDate() !== dia.getDate())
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

    /** Inicios de estación (calculados, ver Estaciones.qml). */
    Estaciones {
        id: estaciones
    }

    /** Fases lunares del calendario de Google (ver Luna.qml). */
    Luna {
        id: luna
    }

    /** Festivos de la región de KDE (ver FestivosKde.qml). */
    FestivosKde {
        id: festivosKde
    }

    /** Efemérides de los calendarios externos en ICS (ver CalendarioExterno.qml). */
    CalendarioExterno {
        id: externo

        urls: popup.urlsCalendarios
        origenesFestivos: popup.urlsFestivos
        Component.onCompleted: externo.cargarSiHaceFalta()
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
