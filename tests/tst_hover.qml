/*
 * Pruebas del Reloj Digital+ (qmltestrunner).
 *
 *   qmltestrunner -input tests/tst_hover.qml
 *
 * Verifica el modo compacto —solo la hora en reposo y la fecha al pasar el
 * cursor— con eventos de mouse reales, inyectando una configuración simulada
 * (fuera de Plasma, Plasmoid.configuration no existe).
 *
 * Los 30 ajustes que lee ClockView deben coincidir con contents/config/main.xml
 * (los 7 de calendarios no se usan aquí): si se añade uno nuevo hay que añadirlo
 * también en este objeto.
 */

import QtQuick
import QtQuick.Window
import QtTest
import "../contents/ui"

TestCase {
    id: app
    name: "RelojDigitalPlus"
    when: windowShown

    readonly property var cfgBase: ({
        useCustomFont: false,
        customFontFamily: "Noto Sans",
        fontSize: 14,
        autoFit: false,
        bold: false,
        italic: false,
        letterSpacing: 0,
        showSeconds: true,
        timeFormat: "",
        showDate: true,
        hoverShowsDate: false,
        dateFitMode: 0,
        dateFontSizeMode: 0,
        dateFontScalePercent: 80,
        dateFontSize: 12,
        dateOwnFont: false,
        dateFontFamily: "Noto Sans",
        dateFontStyle: 0,
        dateFormat: "",
        localeName: "",
        useSystemLocale: true,
        useThemeTextColor: true,
        textColor: "#ffffff",
        outlineEnabled: false,
        outlineColor: "#000000",
        backgroundEnabled: false,
        backgroundColor: "#000000",
        backgroundOpacity: 0.35,
        backgroundRadius: 4,
        textAlignment: 1
    })

    property var cfgActual: cfgBase

    function config(overrides) {
        const c = {};
        for (const k in cfgBase)
            c[k] = cfgBase[k];
        for (const k in overrides)
            c[k] = overrides[k];
        return c;
    }

    Window {
        id: ventana
        width: 700
        height: 160
        visible: true

        ClockView {
            id: reloj
            cfg: app.cfgActual
            width: 220
            height: 150
            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
        }
    }

    SignalSpy {
        id: spyActivado
        target: reloj
        signalName: "activated"
    }

    SignalSpy {
        id: spyCalendario
        target: reloj
        signalName: "calendarRequested"
    }

    function hora() {
        return findChild(reloj, "timeLabel");
    }
    function fecha() {
        return findChild(reloj, "dateLabel");
    }
    function centrarCursor() {
        mouseMove(reloj, reloj.width / 2, reloj.height / 2);
        wait(80);
    }
    function sacarCursor() {
        mouseMove(ventana.contentItem, 600, 80);
        wait(80);
    }

    // QtTest llama a init() antes de cada función de prueba: dejamos el cursor
    // fuera del reloj para que ninguna prueba herede el hover de la anterior.
    function init() {
        sacarCursor();
    }

    function test_01_modo_compacto_en_reposo_solo_hora() {
        app.cfgActual = config({ hoverShowsDate: true });
        wait(50);
        verify(hora().visible, "en reposo debe verse la hora");
        verify(!fecha().visible, "en reposo no debe verse la fecha");
    }

    function test_02_al_pasar_el_cursor_se_ve_solo_la_fecha() {
        app.cfgActual = config({ hoverShowsDate: true });
        wait(50);
        centrarCursor();
        verify(!hora().visible, "la hora debe ocultarse con el cursor encima");
        verify(fecha().visible, "la fecha debe mostrarse con el cursor encima");
        verify(fecha().text.length > 0, "la fecha no debe estar vacía");
    }

    function test_03_al_salir_el_cursor_vuelve_la_hora() {
        app.cfgActual = config({ hoverShowsDate: true });
        wait(50);
        centrarCursor();
        verify(fecha().visible, "fecha visible con el cursor encima");
        sacarCursor();
        verify(hora().visible, "la hora debe volver al salir el cursor");
        verify(!fecha().visible, "la fecha debe ocultarse al salir el cursor");
    }

    function test_04_el_ancho_reservado_no_cambia_al_pasar_el_cursor() {
        app.cfgActual = config({ hoverShowsDate: true });
        wait(50);
        const anchoEnReposo = reloj.implicitWidth;
        centrarCursor();
        const anchoConCursor = reloj.implicitWidth;
        // Tolerancia de 1 px: una diferencia sub-píxel es irrelevante para el
        // panel; un salto real (al añadir/quitar la línea de la fecha) sería
        // de decenas de píxeles.
        verify(Math.abs(anchoConCursor - anchoEnReposo) < 1,
               "el ancho reservado no debe cambiar: el panel no debe saltar ("
               + anchoEnReposo + " vs " + anchoConCursor + ")");
    }

    function test_05_sin_modo_compacto_se_ven_hora_y_fecha() {
        app.cfgActual = config({ hoverShowsDate: false, showDate: true });
        wait(50);
        verify(hora().visible, "la hora debe verse");
        verify(fecha().visible, "la fecha debe verse en la segunda línea");
    }

    function test_06_el_modo_compacto_ignora_mostrar_fecha() {
        app.cfgActual = config({ hoverShowsDate: true, showDate: true });
        wait(50);
        verify(hora().visible, "en modo compacto se ve la hora");
        verify(!fecha().visible, "en modo compacto nunca hay dos líneas a la vez");
    }

    function test_07_la_fecha_usada_al_pasar_el_cursor_respeta_el_formato() {
        app.cfgActual = config({ hoverShowsDate: true, dateFormat: "yyyy-MM-dd" });
        wait(50);
        centrarCursor();
        verify(/^\d{4}-\d{2}-\d{2}$/.test(fecha().text),
               "la fecha debe respetar el formato configurado, y es: " + fecha().text);
    }

    function test_08_el_ancho_no_depende_del_formato_de_fecha() {
        // El ancho lo fija la hora: un formato de fecha larguísimo no debe
        // ensanchar el reloj (era el problema del espacio reservado en blanco).
        app.cfgActual = config({ hoverShowsDate: true, dateFormat: "d MMM yyyy" });
        wait(80);
        const anchoConFechaCorta = reloj.implicitWidth;

        app.cfgActual = config({ hoverShowsDate: true, dateFormat: "dddd d 'de' MMMM 'de' yyyy" });
        wait(80);
        const anchoConFechaLarga = reloj.implicitWidth;

        verify(Math.abs(anchoConFechaLarga - anchoConFechaCorta) < 1,
               "la fecha no debe cambiar el ancho del reloj ("
               + anchoConFechaCorta + " vs " + anchoConFechaLarga + ")");
    }

    function test_09_la_fecha_larga_se_desplaza_al_pasar_el_cursor() {
        app.cfgActual = config({ hoverShowsDate: true, dateFormat: "dddd d 'de' MMMM 'de' yyyy" });
        wait(80);
        // OJO: las pruebas de clic dejan el estado de hover "pegado" en la
        // plataforma offscreen, así que esta prueba (que debe empezar sin el
        // cursor encima) tiene que ir antes que ellas.
        const marquesina = findChild(reloj, "dateMarquee");
        verify(marquesina !== null, "debe existir la animación de desplazamiento");
        verify(!marquesina.running, "sin cursor encima no debe desplazarse nada");

        centrarCursor();
        verify(fecha().visible, "la fecha debe verse con el cursor encima");
        verify(marquesina.running, "una fecha que no cabe debe desplazarse");

        // La marquesina empieza con una pausa: esperamos a que esté en marcha.
        wait(1300);
        const xInicial = fecha().x;
        wait(500);
        const xFinal = fecha().x;
        verify(Math.abs(xFinal - xInicial) > 0.5,
               "el texto debe moverse en horizontal (" + xInicial + " -> " + xFinal + ")");
    }

    function test_10_el_clic_izquierdo_activa_el_reloj() {
        // Cadena del calendario: clic -> señal `activated` -> main.qml alterna
        // `expanded` -> el panel despliega el popup.
        spyActivado.clear();
        wait(50);
        mouseClick(reloj, reloj.width / 2, reloj.height / 2);
        wait(80);
        compare(spyActivado.count, 1, "un clic izquierdo debe activar el reloj");
    }

    function test_11_el_clic_central_pide_abrir_el_calendario() {
        // Como el reloj digital de KDE: el botón central abre la aplicación de
        // calendario/correo, no el calendario propio.
        spyActivado.clear();
        spyCalendario.clear();
        wait(50);
        mouseClick(reloj, reloj.width / 2, reloj.height / 2, Qt.MiddleButton);
        wait(80);
        compare(spyCalendario.count, 1, "el clic central debe pedir la app de calendario");
        compare(spyActivado.count, 0, "…y no abrir el calendario propio");
    }

    function test_12_el_boton_derecho_no_abre_el_calendario() {
        // El botón derecho no se acepta nunca: queda para el menú contextual del
        // panel, que es donde está «Configurar».
        const area = findChild(reloj, "hoverArea");
        verify(area !== null, "debe existir la zona de ratón");
        compare(area.acceptedButtons & Qt.RightButton, 0, "el botón derecho no se acepta");

        spyActivado.clear();
        spyCalendario.clear();
        wait(50);
        mouseClick(reloj, reloj.width / 2, reloj.height / 2, Qt.RightButton);
        wait(80);
        compare(spyActivado.count, 0, "el botón derecho no debe abrir el calendario");
        compare(spyCalendario.count, 0, "ni pedir la app de calendario");
    }

    function test_13_el_formato_automatico_no_incluye_la_zona_horaria() {
        // Con segundos, el formato largo del locale añade la zona horaria:
        // "hh:mm:ss t" mostraba "12:01:30 p.m. hora estándar central", que además
        // dispara el ancho del reloj.
        app.cfgActual = config({ showSeconds: true, timeFormat: "" });
        wait(50);
        verify(reloj.timeFormat.indexOf("t") < 0,
               "el formato automático no debe llevar zona horaria: " + reloj.timeFormat);
        verify(reloj.timeText.length < 20,
               "la hora no debe arrastrar el nombre de la zona: " + reloj.timeText);
    }

    function test_14_la_fecha_se_puede_ajustar_al_ancho_del_reloj() {
        // Con la opción de encoger, la fecha se reduce para caber en el ancho
        // reservado (el de la hora) en lugar de desplazarse.
        app.cfgActual = config({ hoverShowsDate: true, dateFitMode: 1,
                                 // Formato de hora con ancho fijo y holgado: el
                                 // encogido no debe depender del locale del equipo.
                                 timeFormat: "HH:mm:ss 'hora local'",
                                 dateFormat: "dddd d 'de' MMMM 'de' yyyy" });
        wait(80);
        centrarCursor();

        verify(fecha().visible, "la fecha debe verse con el cursor encima");
        verify(fecha().pointSize < reloj.effectivePointSize,
               "la fecha debe encogerse para caber (" + fecha().pointSize
               + "pt frente a " + reloj.effectivePointSize + "pt)");
        verify(fecha().implicitWidth <= fecha().parent.width + 0.5,
               "ya encogida, la fecha no debe pasarse del ancho reservado ("
               + fecha().implicitWidth + " > " + fecha().parent.width + ")");

        const marquesina = findChild(reloj, "dateMarquee");
        verify(!marquesina.running, "con ajuste al ancho no debe haber desplazamiento");
    }

    function test_15_con_mostrar_fecha_el_reloj_se_ensancha_hasta_la_fecha() {
        // En modo de dos líneas con desplazamiento, la fecha está siempre a la
        // vista: el reloj debe reservar su ancho en vez de dejarla recortada.
        app.cfgActual = config({ hoverShowsDate: false, showDate: true, dateFitMode: 0,
                                 dateFormat: "dddd d 'de' MMMM 'de' yyyy" });
        wait(80);
        const anchoDosLineas = reloj.implicitWidth;
        const anchoReservado = reloj.textWidth;
        const anchoFecha = fecha().implicitWidth;

        app.cfgActual = config({ hoverShowsDate: true, showDate: false, dateFitMode: 0,
                                 dateFormat: "dddd d 'de' MMMM 'de' yyyy" });
        wait(80);
        const anchoCompacto = reloj.implicitWidth;

        verify(anchoDosLineas > anchoCompacto + 1,
               "en dos líneas el reloj debe ser más ancho, para que la fecha quepa ("
               + anchoDosLineas + " vs " + anchoCompacto + ")");
        verify(anchoFecha <= anchoReservado + 0.5,
               "y la fecha debe caber entera, sin recortes (fecha " + anchoFecha
               + " > reservado " + anchoReservado + ")");
    }

    function test_16_la_fecha_se_puede_repartir_en_dos_lineas() {
        // Tercer modo: la fecha ocupa las dos líneas del panel para completarse.
        app.cfgActual = config({ hoverShowsDate: true, showDate: false, dateFitMode: 2,
                                 dateFormat: "dddd d 'de' MMMM 'de' yyyy" });
        wait(80);
        centrarCursor();

        verify(fecha().visible, "la fecha debe verse con el cursor encima");
        verify(fecha().lineCount === 2,
               "la fecha debe repartirse en dos líneas, y tiene " + fecha().lineCount);
        verify(fecha().height > findChild(reloj, "timeLabel").height + 1,
               "dos líneas deben ocupar más alto que una (" + fecha().height
               + " frente a " + findChild(reloj, "timeLabel").height + ")");
    }

    function test_17_la_fecha_queda_centrada_verticalmente() {
        // Al encogerse, la fuente es más pequeña que el alto reservado: debe
        // quedar centrada, no pegada arriba.
        app.cfgActual = config({ hoverShowsDate: true, showDate: false, dateFitMode: 1,
                                 dateFormat: "dddd d 'de' MMMM 'de' yyyy" });
        wait(80);
        centrarCursor();

        const clip = findChild(reloj, "dateClip");
        const centroTexto = fecha().y + fecha().height / 2;
        const centroClip = clip.height / 2;
        verify(Math.abs(centroTexto - centroClip) < 1.5,
               "el texto debe estar centrado en su línea (centro " + centroTexto
               + " frente a " + centroClip + ")");
    }

    function test_18_la_fecha_puede_tener_tamano_fijo_propio() {
        // Tamaño independiente: la fecha a 8 pt aunque la hora esté a 14 pt.
        app.cfgActual = config({ hoverShowsDate: true, showDate: false, autoFit: false,
                                 fontSize: 14, dateFontSizeMode: 2, dateFontSize: 8 });
        wait(80);
        centrarCursor();

        compare(reloj.effectivePointSize, 14, "la hora mantiene su tamaño");
        compare(fecha().pointSize, 8, "la fecha usa el suyo, independiente");
    }

    function test_19_la_fecha_puede_escalar_con_la_hora() {
        app.cfgActual = config({ hoverShowsDate: true, showDate: false, autoFit: false,
                                 fontSize: 14, dateFontSizeMode: 1, dateFontScalePercent: 50 });
        wait(80);
        centrarCursor();

        compare(reloj.effectivePointSize, 14, "la hora mantiene su tamaño");
        verify(Math.abs(fecha().pointSize - 7) < 0.01,
               "la fecha debe quedar a la mitad: " + fecha().pointSize);

        // Con el modo por defecto vuelven a compartir tamaño.
        app.cfgActual = config({ hoverShowsDate: true, showDate: false, autoFit: false,
                                 fontSize: 14, dateFontSizeMode: 0 });
        wait(80);
        compare(fecha().pointSize, reloj.effectivePointSize,
                "por defecto la fecha usa el tamaño de la hora");
    }

    function test_20_la_fecha_puede_tener_su_propia_tipografia() {
        // Familia y estilo propios de la fecha, independientes de la hora.
        app.cfgActual = config({ hoverShowsDate: true, showDate: false, autoFit: false, fontSize: 14,
                                 bold: false, italic: false,
                                 dateOwnFont: true, dateFontFamily: "DejaVu Serif", dateFontStyle: 4 });
        wait(80);
        centrarCursor();

        compare(fecha().font.family, "DejaVu Serif", "la fecha usa su propia familia");
        compare(fecha().font.bold, true, "y su propia negrita");
        compare(fecha().font.italic, true, "y su propia cursiva");
        verify(hora().font.family !== "DejaVu Serif", "la hora conserva la suya");

        // Con «igual que la hora» vuelve a heredar todo.
        app.cfgActual = config({ hoverShowsDate: true, showDate: false, autoFit: false, fontSize: 14,
                                 bold: true, italic: false, dateOwnFont: false, dateFontStyle: 0 });
        wait(80);
        compare(fecha().font.bold, true, "sin estilo propio hereda la negrita");
        compare(fecha().font.italic, false, "…y la cursiva");
        verify(Math.abs(fecha().pointSize - reloj.effectivePointSize) < 0.01,
               "y el tamaño de la hora");
    }

    function test_21_la_alineacion_se_aplica_a_la_hora_y_a_la_fecha() {
        // La hora es más ancha que la fecha para que sobre sitio: si el texto
        // ocupara todo el ancho, las tres alineaciones se verían igual.
        app.cfgActual = config({ hoverShowsDate: false, showDate: true, autoFit: false,
                                 fontSize: 14, timeFormat: "HH:mm:ss 'hora local'",
                                 dateFormat: "d MMM yy", dateFitMode: 0, textAlignment: 0 });
        wait(80);

        const etiquetaHora = hora();
        const etiquetaFecha = fecha();
        const anchoFecha = etiquetaFecha.implicitWidth;
        const anchoReservado = etiquetaFecha.parent.width;
        verify(anchoReservado > anchoFecha, "debe sobrar sitio para distinguir la alineación");
        compare(Math.round(etiquetaFecha.x), 0,
                "a la izquierda la fecha empieza en el borde");
        compare(etiquetaHora.horizontalAlignment, Text.AlignLeft, "la hora usa la izquierda");
        verify(Math.abs(etiquetaHora.width - reloj.textWidth) < 0.5,
               "la hora ocupa todo el ancho reservado");

        app.cfgActual = config({ hoverShowsDate: false, showDate: true, autoFit: false,
                                 fontSize: 14, timeFormat: "HH:mm:ss 'hora local'",
                                 dateFormat: "d MMM yy", dateFitMode: 0, textAlignment: 2 });
        wait(80);
        compare(Math.round(etiquetaFecha.x), Math.round(anchoReservado - anchoFecha),
                "a la derecha la fecha termina en el borde");
        compare(etiquetaHora.horizontalAlignment, Text.AlignRight,
                "la hora usa la derecha");

        app.cfgActual = config({ hoverShowsDate: false, showDate: true, autoFit: false,
                                 fontSize: 14, timeFormat: "HH:mm:ss 'hora local'",
                                 dateFormat: "d MMM yy", dateFitMode: 0, textAlignment: 1 });
        wait(80);
        compare(Math.round(etiquetaFecha.x),
                Math.round((anchoReservado - anchoFecha) / 2),
                "centrada, la fecha queda en medio");
        compare(etiquetaHora.horizontalAlignment, Text.AlignHCenter,
                "la hora usa el centro");
    }

    function test_22_la_reserva_de_ancho_se_reajusta_al_cambiar_el_estilo() {
        // La reserva de ancho solo crece mientras no cambie la tipografía; al
        // cambiar el tamaño de la fecha debe volver al ancho medido, no quedarse
        // con el antiguo.
        app.cfgActual = config({ hoverShowsDate: true, showDate: false, fontSize: 14,
                                 dateFontSizeMode: 0 });
        wait(80);
        const reservaGrande = reloj.reservedDateWidth;

        app.cfgActual = config({ hoverShowsDate: true, showDate: false, fontSize: 14,
                                 dateFontSizeMode: 2, dateFontSize: 6 });
        wait(80);
        verify(reloj.reservedDateWidth < reservaGrande,
               "la reserva debe encogerse al achicar la fecha");
        verify(Math.abs(reloj.reservedDateWidth - reloj.measuredDateWidth) < 0.01,
               "y quedar exactamente en el ancho medido");
    }

    function test_23_el_idioma_personalizado_solo_se_usa_si_esta_desmarcado() {
        app.cfgActual = config({ useSystemLocale: true, localeName: "en_US" });
        wait(50);
        compare(reloj.clockLocale.name, Qt.locale().name,
                "con «Usar el idioma del sistema» marcado se ignora el personalizado");

        app.cfgActual = config({ useSystemLocale: false, localeName: "en_US" });
        wait(50);
        compare(reloj.clockLocale.name, "en_US",
                "desmarcado se usa el idioma personalizado");

        app.cfgActual = config({ useSystemLocale: false, localeName: "" });
        wait(50);
        compare(reloj.clockLocale.name, Qt.locale().name,
                "sin código personalizado se vuelve al idioma del sistema");
    }
}
