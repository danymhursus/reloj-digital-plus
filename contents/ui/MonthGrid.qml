/*
 * Rejilla de mes propia: respaldo del calendario nativo de KDE.
 *
 * CalendarPopup usa el MonthView de Plasma (el mismo del reloj stock), que es el
 * que trae festivos y fechas lunares de los plugins de calendario. Pero ese
 * componente depende de un backend C++ que no arranca en todos los contextos
 * (su año se queda en 0 y la rejilla sale degenerada), así que si no llega a
 * inicializarse se muestra esta rejilla, que solo depende de Date y del Locale
 * de Qt y funciona en cualquier sitio.
 *
 * Se reservan siempre 6 semanas (42 celdas), de modo que el popup no cambia de
 * tamaño al pasar de un mes de 5 semanas a uno de 6.
 *
 * El aspecto sigue el selector de fechas de Material 3: superficies tonales,
 * botones circulares, día elegido con relleno primario, día de hoy con anillo y
 * marcas por categoría para los días con efemérides. Los colores salen del tema
 * de KDE (ver lib/Material3.qml), no de una paleta fija.
 */

import QtQuick
import QtQuick.Controls as QQC
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PlasmaComponents
import "lib"
import "../js/fasesLunares.js" as Fases

Item {
    id: rejilla
    objectName: "monthGrid"

    Material3 {
        id: m3
    }

    CategoriaEvento {
        id: categorias
    }

    /** Locale para nombres de mes/día; vacío = locale del sistema. */
    property string localeName: ""
    readonly property var loc: Qt.locale(String(rejilla.localeName || "").trim().length > 0
                                         ? rejilla.localeName
                                         : Qt.locale().name)

    property date today: new Date()
    property int shownYear: rejilla.today.getFullYear()
    property int shownMonth: rejilla.today.getMonth()

    // Qt numera los días 1 = lunes … 7 = domingo; JS getDay() usa
    // 0 = domingo … 6 = sábado. Aquí trabajamos con 0 = primer día local.
    readonly property int weekStart: rejilla.loc.firstDayOfWeek - 1

    readonly property var monthCells: rejilla.buildCells()

    readonly property bool showingCurrentMonth: rejilla.shownYear === rejilla.today.getFullYear()
                                               && rejilla.shownMonth === rejilla.today.getMonth()

    // ------------------------------------------------------------ marcado ----
    // Días con efemérides (festivos, conmemoraciones, religiosos, fases,
    // estaciones…). Se reciben como claves «año-mes-día» (ver claveDia) y se
    // distinguen con un punto en la parte inferior. Los días sin nada no lo llevan.
    property var diasMarcados: []

    /**
     * Categorías presentes por día: { "año-mes-día": ["festivos_oficiales", …] }.
     * Es el mismo modelo filtrado que alimenta los detalles del día.
     */
    property var marcadoresDia: ({})

    /** Día elegido; por defecto, hoy. */
    property date fechaSeleccionada: rejilla.today

    /** Clave de un día, para comparar con diasMarcados. */
    function claveDia(fecha) {
        if (!fecha || isNaN(fecha.getTime()))
            return "";
        return fecha.getFullYear() + "-" + (fecha.getMonth() + 1) + "-" + fecha.getDate();
    }

    /** ¿Ese día del mes que se está viendo tiene efemérides? */
    function marcado(dia) {
        return categoriasDia(dia).length > 0;
    }

    /** Categorías que marcan un día; el respaldo antiguo usa "_simple". */
    function categoriasDia(dia) {
        if (dia <= 0)
            return [];
        const clave = rejilla.shownYear + "-" + (rejilla.shownMonth + 1) + "-" + dia;
        if (rejilla.marcadoresDia
                && Object.prototype.hasOwnProperty.call(rejilla.marcadoresDia, clave)) {
            const lista = rejilla.marcadoresDia[clave];
            if (Array.isArray(lista))
                return lista;
        }
        return rejilla.diasMarcados.indexOf(clave) >= 0 ? ["_simple"] : [];
    }

    /** Hasta tres marcas visuales por día; el resto queda en el nombre accesible. */
    function marcadoresDeDia(dia) {
        const lista = categoriasDia(dia).slice(0, 3);
        const salida = [];
        for (let i = 0; i < lista.length; ++i) {
            const simple = lista[i] === "_simple";
            salida.push({
                categoria: simple ? "" : lista[i],
                color: simple ? m3.accentText : categorias.color(lista[i]),
                forma: simple ? "circulo" : categorias.forma(lista[i]),
                etiqueta: simple ? "" : categorias.etiqueta(lista[i])
            });
        }
        return salida;
    }

    /** Texto accesible de la celda, con las categorías que representa. */
    function nombreAccesibleDia(celda) {
        if (!celda)
            return "";
        const fecha = celda.fecha instanceof Date ? celda.fecha
                                                   : new Date(rejilla.shownYear,
                                                              rejilla.shownMonth,
                                                              celda.day);
        let nombre = rejilla.loc.toString(fecha, Locale.LongFormat);
        if (celda.enMes === false)
            return nombre;
        const marcas = categoriasDia(celda.day);
        const etiquetas = [];
        for (let i = 0; i < marcas.length; ++i) {
            if (marcas[i] === "_simple") {
                etiquetas.push(i18n("con efemérides"));
                continue;
            }
            const etiqueta = categorias.etiqueta(marcas[i]);
            if (etiqueta.length > 0)
                etiquetas.push(etiqueta);
        }
        if (etiquetas.length > 0)
            nombre += " — " + etiquetas.join(", ");
        return nombre;
    }

    /** ¿Ese día del mes que se está viendo está elegido? */
    function esSeleccionado(dia) {
        if (dia <= 0)
            return false;
        const fecha = rejilla.fechaSeleccionada;
        return fecha.getDate() === dia
               && fecha.getMonth() === rejilla.shownMonth
               && fecha.getFullYear() === rejilla.shownYear;
    }

    /** Elige un día del mes que se está viendo. */
    function seleccionar(dia) {
        if (dia <= 0)
            return;
        rejilla.fechaSeleccionada = new Date(rejilla.shownYear, rejilla.shownMonth, dia);
    }

    /** Si el día elegido no está en el mes que se ve, se elige el día 1. */
    function ajustarSeleccion() {
        const fecha = rejilla.fechaSeleccionada;
        if (fecha.getMonth() !== rejilla.shownMonth || fecha.getFullYear() !== rejilla.shownYear)
            rejilla.fechaSeleccionada = new Date(rejilla.shownYear, rejilla.shownMonth, 1);
    }

    onShownMonthChanged: rejilla.ajustarSeleccion()
    onShownYearChanged: rejilla.ajustarSeleccion()

    // ------------------------- fecha lunar (calendario islámico) -------------
    // Se calcula aquí porque los datos de KDE dependen de que su plugin de
    // calendario alternativo esté instalado *y configurado*, y esa configuración
    // vive en el applet del reloj stock, no en un plasmoid QML. Es el calendario
    // islámico tabular (civil), el mismo que KDE llama «islamic-civil»: puede
    // desviarse ±1 día del calendario observado (Umm al-Qura).

    /** Día juliano a partir de una fecha gregoriana. */
    function aDiaJuliano(fecha) {
        let anio = fecha.getFullYear();
        let mes = fecha.getMonth() + 1;
        const dia = fecha.getDate();
        if (mes <= 2) {
            anio -= 1;
            mes += 12;
        }
        const a = Math.floor(anio / 100);
        const b = 2 - a + Math.floor(a / 4);
        return Math.floor(365.25 * (anio + 4716))
               + Math.floor(30.6001 * (mes + 1)) + dia + b - 1524;
    }

    /** Fecha del calendario islámico tabular: { day, month, year }. */
    function fechaLunar(fecha) {
        let l = rejilla.aDiaJuliano(fecha) - 1948440 + 10632;
        const n = Math.floor((l - 1) / 10631);
        l = l - 10631 * n + 354;
        const j = Math.floor((10985 - l) / 5316) * Math.floor((50 * l) / 17719)
                  + Math.floor(l / 5670) * Math.floor((43 * l) / 15238);
        l = l - Math.floor((30 - j) / 15) * Math.floor((17719 * j) / 50)
              - Math.floor(j / 16) * Math.floor((15238 * j) / 43) + 29;
        const mes = Math.floor((24 * l) / 709);
        const dia = l - Math.floor((709 * mes) / 24);
        return { day: dia, month: mes, year: 30 * n + j - 30 };
    }

    // ------------------------------ fase de la luna --------------------------
    // Efeméride calculada aquí: la fase lunar es astronómica y no depende de
    // ningún plugin de KDE. Referencia: luna nueva del 6 de enero de 2000 a las
    // 18:14 UTC, con el mes sinódico medio.

    /** Fracción del ciclo lunar: 0 = luna nueva, 0.5 = luna llena. */
    function faseLunar(fecha) {
        return Fases.fraccion(fecha);
    }

    readonly property real altoCelda: rejilla.anchoCelda
    readonly property real altoNumero: rejilla.altoCelda

    // Igual que el calendario de KDE: 21 gridUnits de ancho para 7 columnas, de
    // modo que cada celda mide 3 gridUnits y las celdas salen cuadradas.
    readonly property real anchoCelda: Kirigami.Units.gridUnit * 3
    implicitWidth: rejilla.anchoCelda * 7
    // Altura calculada a partir de las partes fijas: nada de fillHeight, para no
    // crear dependencias entre el tamaño del popup y el de su propio contenido.
    implicitHeight: layout.implicitHeight

    // ------------------------------------------------------------ lógica ----

    /** 42 celdas (6 semanas x 7 días); day = 0 significa celda vacía. */
    function buildCells() {
        const primero = new Date(rejilla.shownYear, rejilla.shownMonth, 1);
        const primerDiaSemana = (primero.getDay() + 6) % 7;   // 0 = lunes … 6 = domingo
        const huecos = (primerDiaSemana - rejilla.weekStart + 7) % 7;

        const celdas = [];
        for (let i = 0; i < 42; ++i) {
            // La fecha se calcula para todas las celdas: las de los meses vecinos
            // se pintan atenuadas y sin punto, como en un calendario Material 3.
            const fecha = new Date(rejilla.shownYear, rejilla.shownMonth, i - huecos + 1);
            celdas.push({
                day: fecha.getDate(),
                fecha: fecha,
                enMes: fecha.getMonth() === rejilla.shownMonth
                       && fecha.getFullYear() === rejilla.shownYear,
                isToday: fecha.getDate() === rejilla.today.getDate()
                         && fecha.getMonth() === rejilla.today.getMonth()
                         && fecha.getFullYear() === rejilla.today.getFullYear()
            });
        }
        return celdas;
    }

    function monthLabel() {
        const nombre = rejilla.loc.standaloneMonthName(rejilla.shownMonth, Locale.LongFormat);
        return nombre.charAt(0).toUpperCase() + nombre.slice(1) + " " + rejilla.shownYear;
    }

    function shiftMonth(delta) {
        const destino = new Date(rejilla.shownYear, rejilla.shownMonth + delta, 1);
        rejilla.shownYear = destino.getFullYear();
        rejilla.shownMonth = destino.getMonth();
    }

    function goToToday() {
        rejilla.shownYear = rejilla.today.getFullYear();
        rejilla.shownMonth = rejilla.today.getMonth();
    }

    // En Qt 6 el sentido de escritura se consulta en el singleton Application
    // (Qt.application.layoutDirection no existe).
    readonly property bool rightToLeft: Application.layoutDirection === Qt.RightToLeft

    // ------------------------------------------------------------ vista ----

    ColumnLayout {
        id: layout

        anchors.fill: parent
        spacing: m3.space8

        // ------------------------------------------------------ cabecera ----
        RowLayout {
            Layout.fillWidth: true
            spacing: m3.space8

            // Nota: se usa QtQuick.Controls en lugar del ToolButton de
            // org.kde.plasma.components porque ese último cuelga al instanciarse
            // dentro de un TestCase de qmltestrunner (y así el popup es testeable).
            QQC.ToolButton {
                id: previousButton

                objectName: "botonMesAnterior"
                Accessible.name: i18n("Mes anterior")
                implicitWidth: m3.controlHeight
                implicitHeight: implicitWidth
                hoverEnabled: true
                flat: true
                onClicked: rejilla.shiftMonth(-1)

                // Glifo de texto en vez de icono del tema: así el color es
                // siempre el del tema y no depende de que el tema de iconos
                // tenga una variante clara.
                contentItem: Text {
                    text: rejilla.rightToLeft ? "❯" : "❮"
                    font.family: Kirigami.Theme.defaultFont.family
                    font.pixelSize: 24
                    color: m3.surfaceText
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }

                background: Rectangle {
                    radius: width / 2
                    color: previousButton.down ? m3.statePressed
                           : (previousButton.hovered ? m3.stateHover : "transparent")

                    M3Ripple {
                        objectName: "rippleMesAnterior"
                        anchors.fill: parent
                        active: previousButton.pressed
                        color: m3.surfaceText
                    }
                }

                QQC.ToolTip.visible: hovered
                QQC.ToolTip.text: i18n("Mes anterior")
            }

            PlasmaComponents.Label {
                Layout.fillWidth: true
                horizontalAlignment: Text.AlignHCenter
                elide: Text.ElideRight
                color: m3.surfaceText
                font: m3.title
                text: rejilla.monthLabel()
            }

            // Botón de texto Material 3: pastilla al pasar el cursor y, si está
            // deshabilitado, el 38 % de opacidad de los elementos inactivos.
            QQC.ToolButton {
                id: todayButton

                objectName: "botonHoy"
                text: i18n("Hoy")
                enabled: !rejilla.showingCurrentMonth
                flat: true
                implicitHeight: m3.controlHeight
                leftPadding: m3.space16
                rightPadding: m3.space16
                topPadding: m3.space8
                bottomPadding: m3.space8
                hoverEnabled: true
                onClicked: rejilla.goToToday()

                contentItem: Text {
                    text: todayButton.text
                    font: m3.labelLarge
                    color: m3.surfaceText
                    opacity: todayButton.enabled ? 1.0 : m3.disabledOpacity
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }

                background: Rectangle {
                    radius: height / 2
                    color: todayButton.down ? m3.statePressed
                           : (todayButton.hovered && todayButton.enabled
                              ? m3.stateHover : "transparent")

                    M3Ripple {
                        objectName: "rippleHoy"
                        anchors.fill: parent
                        active: todayButton.pressed
                        color: m3.surfaceText
                    }
                }
            }

            QQC.ToolButton {
                id: nextButton

                objectName: "botonMesSiguiente"
                Accessible.name: i18n("Mes siguiente")
                implicitWidth: m3.controlHeight
                implicitHeight: implicitWidth
                hoverEnabled: true
                flat: true
                onClicked: rejilla.shiftMonth(1)

                contentItem: Text {
                    text: rejilla.rightToLeft ? "❮" : "❯"
                    font.family: Kirigami.Theme.defaultFont.family
                    font.pixelSize: 24
                    color: m3.surfaceText
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }

                background: Rectangle {
                    radius: width / 2
                    color: nextButton.down ? m3.statePressed
                           : (nextButton.hovered ? m3.stateHover : "transparent")

                    M3Ripple {
                        objectName: "rippleMesSiguiente"
                        anchors.fill: parent
                        active: nextButton.pressed
                        color: m3.surfaceText
                    }
                }

                QQC.ToolTip.visible: hovered
                QQC.ToolTip.text: i18n("Mes siguiente")
            }
        }

        // --------------------------------------------- días de la semana ----
        GridLayout {
            Layout.fillWidth: true
            columns: 7
            columnSpacing: 0

            Repeater {
                model: 7

                PlasmaComponents.Label {
                    required property int index

                    Layout.fillWidth: true
                    horizontalAlignment: Text.AlignHCenter
                    color: m3.surfaceVariantText
                    font: m3.label
                    // index 0 = primer día de la semana local, en numeración de Qt (1-7)
                    text: rejilla.loc.dayName(((index + rejilla.weekStart) % 7) + 1,
                                              Locale.ShortFormat).toUpperCase()
                }
            }
        }

        // -------------------------------------------------------- rejilla ----
        GridLayout {
            id: grid

            Layout.fillWidth: true
            columns: 7
            columnSpacing: 0
            rowSpacing: 0

            Repeater {
                model: rejilla.monthCells

                Item {
                    required property var modelData

                    objectName: "celda-" + modelData.day
                    Accessible.role: Accessible.Button
                    Accessible.name: rejilla.nombreAccesibleDia(modelData)
                    // Solo los días del mes que se ve pueden tener efemérides
                    // (los de los meses vecinos van atenuados y sin punto).
                    readonly property bool conEfemerides: modelData.enMes !== false
                                                          && rejilla.marcado(modelData.day)
                    readonly property bool elegido: modelData.enMes !== false
                                                    && rejilla.esSeleccionado(modelData.day)
                    readonly property bool esHoy: modelData.isToday === true

                    Layout.fillWidth: true
                    Layout.preferredHeight: rejilla.altoCelda

                    // Capa de estado al pasar el cursor: un círculo del 8 % de
                    // surfaceText, como en el selector de fechas de Material 3.
                    Rectangle {
                        id: fondoHover

                        anchors.centerIn: parent
                        width: circuloDia.width
                        height: width
                        radius: width / 2
                        color: m3.stateHover
                        visible: zonaDia.containsMouse
                                 && modelData.enMes !== false && !elegido
                    }

                    Rectangle {
                        id: circuloDia

                        anchors.centerIn: parent
                        // El círculo no llena toda la celda: queda un margen
                        // alrededor, como en el selector de Material 3.
                        width: Math.min(parent.width, parent.height,
                                        Math.round(Kirigami.Units.gridUnit * 2.2))
                        height: width
                        radius: width / 2
                        color: elegido ? m3.primary : "transparent"
                        // El día de hoy se distingue con un anillo aunque se haya
                        // elegido otro día; si es el elegido, ya lleva el relleno.
                        border.width: esHoy && !elegido
                                      ? Math.max(1, Math.round(Kirigami.Units.smallSpacing / 2)) : 0
                        border.color: m3.accentText

                        M3Ripple {
                            objectName: "rippleDia"
                            anchors.fill: parent
                            active: zonaDia.pressed
                            color: elegido ? m3.primaryText
                                           : (esHoy ? m3.accentText : m3.surfaceText)
                        }

                        PlasmaComponents.Label {
                            id: etiquetaDia

                            anchors.centerIn: parent
                            text: String(modelData.day)
                            font: m3.labelLarge
                            // Los días de los meses vecinos se ven atenuados.
                            opacity: modelData.enMes !== false ? 1.0 : m3.disabledOpacity
                            color: elegido ? m3.primaryText
                                           : (esHoy ? m3.accentText : m3.surfaceText)
                        }
                    }

                    // Marcadores: hasta tres por día, uno por categoría. La
                    // forma distingue los grupos principales sin depender solo
                    // del color; el nombre accesible enumera todas.
                    Row {
                        objectName: "punto-" + modelData.day
                        visible: conEfemerides
                        anchors.horizontalCenter: parent.horizontalCenter
                        anchors.bottom: parent.bottom
                        anchors.bottomMargin: Math.max(
                            1, Math.round(Kirigami.Units.smallSpacing * 0.4))
                        spacing: Math.max(1, Math.round(m3.space4 / 2))

                        Repeater {
                            model: rejilla.marcadoresDeDia(modelData.day)

                            delegate: Item {
                                required property var modelData

                                width: m3.space4
                                height: width

                                Rectangle {
                                    anchors.centerIn: parent
                                    width: parent.width
                                    height: parent.height
                                    radius: modelData.forma === "circulo" ? width / 2
                                            : (modelData.forma === "anillo" ? width / 2 : 0)
                                    color: modelData.forma === "anillo"
                                           ? "transparent" : modelData.color
                                    border.width: modelData.forma === "anillo" ? 1 : 0
                                    border.color: modelData.color
                                    rotation: modelData.forma === "rombo" ? 45 : 0
                                }
                            }
                        }
                    }

                    MouseArea {
                        id: zonaDia
                        objectName: "pulsa-" + modelData.day
                        anchors.fill: parent
                        hoverEnabled: true
                        enabled: modelData.enMes !== false
                        onClicked: rejilla.seleccionar(modelData.day)
                    }
                }
            }
        }
    }
}
