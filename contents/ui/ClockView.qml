/*
 * Reloj Digital+ — vista del reloj (hora + fecha)
 *
 * Todo el aspecto se lee de la configuración del applet; aquí solo viven la
 * lógica de refresco, el cálculo de tamaño y la composición de la vista.
 *
 * Anchura: en modo compacto (la fecha solo se ve al pasar el cursor) manda la
 * hora, para no dejar huecos en blanco. En modo de dos líneas —con la fecha
 * siempre visible— manda la línea más ancha de las dos, salvo que se haya pedido
 * que la fecha se encoja o se reparta en dos líneas, en cuyo caso sigue mandando
 * la hora y la fecha se adapta.
 */

import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.kirigami as Kirigami

Item {
    id: view

    /** false en el popup: evita bucles de binding con implicitHeight. */
    property bool autoFitEnabled: true

    /** Clic izquierdo: el dueño del widget decide qué hacer (abrir el calendario). */
    signal activated()

    /** Clic central: abrir la aplicación de calendario/correo (como el reloj de KDE). */
    signal calendarRequested()

    /**
     * Configuración del applet. No es readonly a propósito: así las pruebas
     * pueden inyectar una configuración simulada sin arrancar Plasma.
     */
    property var cfg: Plasmoid.configuration

    /**
     * Hover controlado por un contenedor externo (MainView). Así el modo
     * compacto sigue funcionando aunque el área de ratón del widget completo
     * esté por encima de la vista del reloj.
     */
    property bool externalHovered: false

    // ------------------------------------------------------------- reloj ----

    property date now: new Date()

    Timer {
        id: ticker
        repeat: true
        running: true
        triggeredOnStart: true
        interval: 1000
        onTriggered: {
            view.now = new Date();
            // Auto-corrección: nos re-alineamos al siguiente límite exacto de
            // segundo (o de minuto si no se muestran segundos).
            const period = view.cfg.showSeconds ? 1000 : 60000;
            ticker.interval = Math.max(50, period - (Date.now() % period));
        }
    }

    // Qt.locale() devuelve el objeto Locale como valor JS: la sintaxis
    // declarativa "Locale { }" no es válida porque Locale no es creable.
    readonly property bool useSystemLocale: view.cfg.useSystemLocale !== false
    readonly property string effectiveLocaleName: {
        if (view.useSystemLocale)
            return Qt.locale().name;
        const personalizado = String(view.cfg.localeName || "").trim();
        return personalizado.length > 0 ? personalizado : Qt.locale().name;
    }
    readonly property var clockLocale: Qt.locale(view.effectiveLocaleName)

    // Modo compacto: el reloj ocupa una sola línea y la fecha sustituye a la
    // hora mientras el cursor está encima.
    readonly property bool hoverShowsDate: view.cfg.hoverShowsDate
    readonly property bool hovered: view.externalHovered || hoverArea.containsMouse

    // "showDate" significa aquí "hay una segunda línea con la fecha": en el modo
    // compacto la fecha nunca se muestra en reposo.
    readonly property bool showDate: view.cfg.showDate && !view.hoverShowsDate

    // --- Qué hacer cuando la fecha no cabe en el ancho reservado -------------
    // 0 = desplazarla en horizontal, 1 = encogerla, 2 = repartirla en dos líneas
    readonly property int dateFitMode: {
        const modo = Number(view.cfg.dateFitMode);
        return isNaN(modo) ? 0 : modo;
    }
    readonly property bool dateScrolls: view.dateFitMode === 0
    readonly property bool dateShrinks: view.dateFitMode === 1
    readonly property bool dateWraps: view.dateFitMode === 2

    /** Alineación del texto: 0 = izquierda, 1 = centro, 2 = derecha. */
    readonly property int textAlignment: {
        const alineacion = Number(view.cfg.textAlignment);
        return alineacion === 0 ? 0 : (alineacion === 2 ? 2 : 1);
    }

    // --- Tamaño de fuente de la fecha, independiente del de la hora ---------
    // 0 = el mismo que la hora, 1 = proporción de la hora, 2 = puntos fijos
    readonly property int dateFontSizeMode: {
        const modo = Number(view.cfg.dateFontSizeMode);
        return isNaN(modo) ? 0 : modo;
    }

    /** Proporción de la fecha respecto a la hora (modo 1). */
    readonly property real dateFontScale: {
        const pct = Number(view.cfg.dateFontScalePercent);
        return (isNaN(pct) || pct <= 0) ? 0.8 : pct / 100;
    }

    /** Líneas de alto que ocupa la fecha respecto a la hora (para el autoajuste). */
    readonly property real dateHeightFactor: (view.dateWraps ? 2 : 1)
                                             * (view.dateFontSizeMode === 1 ? view.dateFontScale : 1)

    readonly property string timeFormat: {
        const custom = String(view.cfg.timeFormat || "").trim();
        if (custom.length > 0)
            return custom;
        // El formato largo del locale incluye la zona horaria ("t"), que en el
        // panel sobra y además dispara el ancho: "hh:mm:ss t" pasaría a mostrar
        // "12:01:30 p.m. hora estándar central".
        return view.withoutTimeZone(view.cfg.showSeconds ? view.clockLocale.timeFormat(Locale.LongFormat)
                                                         : view.clockLocale.timeFormat(Locale.ShortFormat));
    }

    /**
     * Quita los campos de zona horaria ("t") de un formato de hora de Qt,
     * respetando el texto entre comillas simples. Solo se aplica al formato
     * automático: un formato personalizado se usa tal cual lo escriba el usuario.
     */
    function withoutTimeZone(formato) {
        let salida = "";
        let entreComillas = false;
        for (let i = 0; i < formato.length; ++i) {
            const c = formato.charAt(i);
            if (c === "'") {
                entreComillas = !entreComillas;
                salida += c;
            } else if (c === "t" && !entreComillas) {
                // se omite
            } else {
                salida += c;
            }
        }
        return salida.replace(/\s+/g, " ").trim();
    }

    readonly property string dateFormat: {
        const custom = String(view.cfg.dateFormat || "").trim();
        return custom.length > 0 ? custom : view.clockLocale.dateFormat(Locale.LongFormat);
    }

    readonly property string timeText: view.clockLocale.toString(view.now, view.timeFormat)
    readonly property string dateText: view.clockLocale.toString(view.now, view.dateFormat)

    // Medimos siempre con "8" en lugar de dígitos reales: así el ancho no
    // baila cada vez que cambia un número (evita que el panel se re-ajuste).
    readonly property string measuringTimeText: view.timeText.replace(/[0-9]/g, "8")
    readonly property string measuringDateText: view.dateText.replace(/[0-9]/g, "8")

    // -------------------------------------------------------- tipografía ----

    readonly property string fontFamily: (view.cfg.useCustomFont
                                          && String(view.cfg.customFontFamily || "").length > 0)
                                         ? view.cfg.customFontFamily
                                         : Kirigami.Theme.defaultFont.family

    // --- Tipografía propia de la fecha --------------------------------------
    readonly property bool dateOwnFont: view.cfg.dateOwnFont === true

    readonly property string dateFontFamily: (view.dateOwnFont
                                              && String(view.cfg.dateFontFamily || "").length > 0)
                                             ? view.cfg.dateFontFamily
                                             : view.fontFamily

    /** 0 = igual que la hora, 1 = normal, 2 = negrita, 3 = cursiva, 4 = ambas. */
    readonly property int dateFontStyle: {
        const estilo = Number(view.cfg.dateFontStyle);
        return isNaN(estilo) ? 0 : estilo;
    }

    readonly property bool dateBold: {
        switch (view.dateFontStyle) {
        case 1:
            return false;
        case 2:
        case 4:
            return true;
        default:
            return view.cfg.bold === true;
        }
    }

    readonly property bool dateItalic: {
        switch (view.dateFontStyle) {
        case 1:
            return false;
        case 3:
        case 4:
            return true;
        default:
            return view.cfg.italic === true;
        }
    }

    readonly property real manualPointSize: view.cfg.fontSize > 0
                                            ? view.cfg.fontSize
                                            : Kirigami.Theme.defaultFont.pointSize

    // Ajuste automático al grosor del panel: se reparte el alto entre la línea
    // de la hora y la de la fecha (1.4 px por punto y línea, más la separación).
    readonly property real autoPointSize: {
        if (!view.autoFitEnabled || !view.cfg.autoFit || view.height <= 0)
            return view.manualPointSize;
        const lineas = view.showDate ? (1 + view.dateHeightFactor)
                                     : Math.max(1, view.dateHeightFactor);
        const factor = 1.4 * lineas + 0.2;
        return Math.max(5, Math.min(240, Math.floor(view.height / factor)));
    }

    readonly property real effectivePointSize: (view.autoFitEnabled && view.cfg.autoFit)
                                               ? view.autoPointSize
                                               : view.manualPointSize

    /** Tamaño de la fecha antes de encogerla para que quepa. */
    readonly property real dateBasePointSize: {
        switch (view.dateFontSizeMode) {
        case 1:
            return view.effectivePointSize * view.dateFontScale;
        case 2:
            return view.cfg.dateFontSize > 0 ? view.cfg.dateFontSize : view.effectivePointSize;
        default:
            return view.effectivePointSize;
        }
    }

    /**
     * Lo mismo pero partiendo del tamaño manual. Se usa para la altura que se
     * publica: esa no puede depender del tamaño efectivo, porque el efectivo se
     * calcula desde la altura del panel y el panel se dimensiona con la altura
     * publicada (sería el ciclo de bindings que ya nos mordió una vez).
     */
    readonly property real manualDateBasePointSize: {
        switch (view.dateFontSizeMode) {
        case 1:
            return view.manualPointSize * view.dateFontScale;
        case 2:
            return view.cfg.dateFontSize > 0 ? view.cfg.dateFontSize : view.manualPointSize;
        default:
            return view.manualPointSize;
        }
    }

    readonly property real spacing: Math.round(view.effectivePointSize * 0.15)

    /** Tamaño mínimo al que se encoge la fecha si se pide que quepa. */
    readonly property real minimumDatePointSize: 5

    // ----------------------------------------------------------- colores ----

    readonly property color textColor: view.cfg.useThemeTextColor
                                       ? Kirigami.Theme.textColor
                                       : view.cfg.textColor

    readonly property real pad: view.cfg.backgroundEnabled ? Kirigami.Units.smallSpacing : 0

    // --------------------------------------------------------- geometría ----

    TextMetrics {
        id: timeMetrics
        font.family: view.fontFamily
        font.pointSize: view.effectivePointSize
        font.bold: view.cfg.bold
        font.italic: view.cfg.italic
        font.letterSpacing: view.cfg.letterSpacing
        text: view.measuringTimeText
    }

    // El texto real puede ser un pelo más ancho que el medido con "8", según la
    // tipografía: se toman los dos para no recortar nunca la hora.
    TextMetrics {
        id: timeRealMetrics
        font.family: view.fontFamily
        font.pointSize: view.effectivePointSize
        font.bold: view.cfg.bold
        font.italic: view.cfg.italic
        font.letterSpacing: view.cfg.letterSpacing
        text: view.timeText
    }

    // Ancho natural de la fecha al tamaño efectivo; sirve para reservarle sitio
    // (en el modo de dos líneas) y para encogerla proporcionalmente.
    TextMetrics {
        id: dateMetrics
        font.family: view.dateFontFamily
        font.pointSize: view.dateBasePointSize
        font.bold: view.dateBold
        font.italic: view.dateItalic
        font.letterSpacing: view.cfg.letterSpacing
        text: view.measuringDateText
    }

    readonly property real measuredTimeWidth: Math.max(timeMetrics.advanceWidth,
                                                       timeRealMetrics.advanceWidth)
    readonly property real measuredDateWidth: dateMetrics.advanceWidth

    /**
     * Reservas de ancho. Dentro de una misma tipografía y formato nunca encogen,
     * para que el panel no oscile al cambiar un número o el nombre del día.
     */
    property real reservedTimeWidth: 0
    property real reservedDateWidth: 0

    onMeasuredTimeWidthChanged: view.reservedTimeWidth = Math.max(view.reservedTimeWidth, view.measuredTimeWidth)
    onMeasuredDateWidthChanged: view.reservedDateWidth = Math.max(view.reservedDateWidth, view.measuredDateWidth)

    /**
     * Cualquier cambio de tipografía o formato invalida la reserva. Sin esto,
     * al quitar la negrita o cambiar la fuente de la fecha la reserva (que solo
     * crece) se quedaba con el ancho antiguo y el reloj seguía de más ancho.
     */
    readonly property string widthKey: [view.fontFamily, view.effectivePointSize,
                                        view.timeFormat, view.dateFormat,
                                        view.dateFontFamily, view.dateBasePointSize,
                                        view.dateBold, view.dateItalic,
                                        view.cfg.bold, view.cfg.italic,
                                        view.cfg.letterSpacing,
                                        view.useSystemLocale,
                                        view.effectiveLocaleName].join("|")
    onWidthKeyChanged: view.resetReservedWidths()
    Component.onCompleted: view.resetReservedWidths()

    function resetReservedWidths() {
        view.reservedTimeWidth = view.measuredTimeWidth;
        view.reservedDateWidth = view.measuredDateWidth;
    }

    readonly property real timeWidth: Math.max(view.measuredTimeWidth, view.reservedTimeWidth)
    readonly property real dateWidth: Math.max(view.measuredDateWidth, view.reservedDateWidth)

    /**
     * Ancho del texto. En modo de dos líneas con el desplazamiento activo la
     * fecha está siempre a la vista, así que se le reserva su sitio; en el resto
     * de casos manda la hora y la fecha se adapta.
     */
    readonly property real textWidth: (view.showDate && view.dateScrolls)
                                      ? Math.max(view.timeWidth, view.dateWidth)
                                      : view.timeWidth

    readonly property real contentWidth: view.textWidth + 2 * view.pad

    /** Alto de la línea (o de las dos líneas) de la fecha. */
    readonly property real dateBlockHeight: view.dateWraps ? 2 * dateMetrics.height : dateMetrics.height

    readonly property real contentHeight: (view.showDate
                                           ? timeMetrics.height + view.spacing + view.dateBlockHeight
                                           : Math.max(timeMetrics.height, view.dateBlockHeight)) + 2 * view.pad

    /**
     * Tamaño de fuente de la fecha cuando se pide que quepa: se escala de forma
     * proporcional al ancho que le falta, con un mínimo. Se calcula a mano en
     * lugar de usar Text.Fit porque aquel realimenta la altura implícita.
     */
    readonly property real datePointSize: {
        if (!view.dateShrinks)
            return view.dateBasePointSize;
        const ancho = view.textWidth;
        const natural = dateMetrics.advanceWidth;
        if (natural <= ancho || natural <= 0)
            return view.dateBasePointSize;
        // Margen del 5 %: el ancho de una fuente no escala de forma
        // perfectamente lineal con el tamaño, y quedarse corto por dos píxeles
        // haría aparecer puntos suspensivos teniendo sitio de sobra.
        return Math.max(view.minimumDatePointSize,
                        view.dateBasePointSize * (ancho - 1) * 0.95 / natural);
    }

    /**
     * Altura que se publica cuando el ajuste automático está activo. No puede
     * depender del tamaño de fuente efectivo: ese se calcula a partir de la
     * altura del applet (el grosor del panel) y el panel dimensiona el applet
     * justo con esta altura implícita, así que se cerraba un ciclo de bindings
     * («Binding loop detected for property implicitHeight»). Se calcula con el
     * tamaño manual, que no depende de la altura.
     */
    readonly property real autoFitPublishedHeight: {
        const lineaHora = Math.ceil(view.manualPointSize * 1.4);
        const lineaFecha = Math.ceil(view.manualDateBasePointSize * 1.4);
        const bloqueFecha = lineaFecha * (view.dateWraps ? 2 : 1);
        const separacion = Math.round(view.manualPointSize * 0.15);
        if (view.showDate)
            return lineaHora + separacion + bloqueFecha + 2 * view.pad;
        // En compacto se ve una cosa u otra: vale la más alta.
        return Math.max(lineaHora, bloqueFecha) + 2 * view.pad;
    }

    implicitWidth: view.contentWidth
    implicitHeight: view.cfg.autoFit ? view.autoFitPublishedHeight : view.contentHeight
    Layout.preferredWidth: view.contentWidth
    Layout.minimumWidth: view.contentWidth
    Layout.preferredHeight: -1

    // ----------------------------------------------------------- pintado ----

    Rectangle {
        anchors.fill: parent
        z: -1
        visible: view.cfg.backgroundEnabled
        color: view.cfg.backgroundColor
        opacity: view.cfg.backgroundOpacity
        radius: view.cfg.backgroundRadius
    }

    ColumnLayout {
        id: layout
        anchors.centerIn: parent
        spacing: view.spacing

        ClockLabel {
            id: timeLabel
            objectName: "timeLabel"
            // Ocupa todo el ancho reservado para que la alineación configurada
            // (izquierda / centro / derecha) tenga efecto de verdad.
            Layout.preferredWidth: view.textWidth
            cfg: view.cfg
            visible: !(view.hoverShowsDate && view.hovered)
            text: view.timeText
            pointSize: view.effectivePointSize
            fontFamily: view.fontFamily
            bold: view.cfg.bold === true
            italic: view.cfg.italic === true
            letterSpacing: view.cfg.letterSpacing
            textColor: view.textColor
        }

        // La fecha vive en un contenedor del ancho reservado: si sobra sitio se
        // centra; si no cabe, se desplaza, se encoge o se reparte en dos líneas.
        Item {
            id: dateClip
            objectName: "dateClip"

            visible: view.hoverShowsDate ? view.hovered : view.showDate
            clip: true
            Layout.preferredWidth: view.textWidth
            Layout.preferredHeight: view.dateBlockHeight

            ClockLabel {
                id: dateLabel
                objectName: "dateLabel"
                cfg: view.cfg
                // Se refleja la visibilidad del contenedor para que el estado de
                // la etiqueta sea el real (y no solo el de su padre).
                visible: dateClip.visible
                text: view.dateText
                pointSize: view.datePointSize
                fontFamily: view.dateFontFamily
                bold: view.dateBold
                italic: view.dateItalic
                letterSpacing: view.cfg.letterSpacing
                textColor: view.textColor

                // Centrada verticalmente en su línea: al encogerse, la fuente es
                // más pequeña que el alto reservado y si no se centrara quedaría
                // pegada arriba.
                anchors.verticalCenter: parent.verticalCenter

                // Encogida o repartida ocupa el ancho disponible y recorta con
                // puntos suspensivos solo si de verdad no cupiera.
                width: (view.dateShrinks || view.dateWraps) ? dateClip.width : implicitWidth
                wrapMode: view.dateWraps ? Text.WordWrap : Text.NoWrap
                maximumLineCount: view.dateWraps ? 2 : 1
                elide: (view.dateShrinks || view.dateWraps) ? Text.ElideRight : Text.ElideNone

                readonly property real overflow: Math.max(0, implicitWidth - dateClip.width)
                readonly property real libre: dateClip.width - implicitWidth
                property real offset: 0

                x: {
                    if (view.dateShrinks || view.dateWraps)
                        return 0;
                    if (overflow > 0)
                        return -offset;
                    if (view.textAlignment === 0)
                        return 0;
                    if (view.textAlignment === 2)
                        return Math.round(libre);
                    return Math.round(libre / 2);
                }
            }

            // Desplazamiento horizontal (marquesina) mientras el cursor está
            // encima: así el panel mantiene siempre el mismo ancho.
            SequentialAnimation {
                id: marquee
                objectName: "dateMarquee"

                running: dateClip.visible && view.dateScrolls
                         && dateLabel.overflow > 0 && view.hovered
                loops: Animation.Infinite

                PauseAnimation {
                    duration: 900
                }
                NumberAnimation {
                    target: dateLabel
                    property: "offset"
                    from: 0
                    to: dateLabel.overflow
                    duration: Math.max(700, dateLabel.overflow * 40)
                    easing.type: Easing.Linear
                }
                PauseAnimation {
                    duration: 900
                }
                NumberAnimation {
                    target: dateLabel
                    property: "offset"
                    from: dateLabel.overflow
                    to: 0
                    duration: Math.max(500, dateLabel.overflow * 25)
                    easing.type: Easing.InOutQuad
                }

                onRunningChanged: if (!running) dateLabel.offset = 0
            }
        }
    }

    // Clic y seguimiento del cursor. Se aceptan el botón izquierdo (abrir el
    // calendario) y el central (abrir la aplicación de calendario, como el reloj
    // de KDE); el derecho NO se acepta nunca, así el menú contextual del panel
    // —y con él la configuración— sigue funcionando.
    MouseArea {
        id: hoverArea
        objectName: "hoverArea"
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.MiddleButton
        onClicked: mouse => mouse.button === Qt.MiddleButton ? view.calendarRequested()
                                                             : view.activated()
    }
}
