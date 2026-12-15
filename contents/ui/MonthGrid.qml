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
 */

import QtQuick
import QtQuick.Controls as QQC
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PlasmaComponents

Item {
    id: rejilla
    objectName: "monthGrid"

    readonly property var loc: Qt.locale()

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
    // distinguen con un banderín en la esquina. Los días sin nada no lo llevan.
    property var diasMarcados: []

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
        if (dia <= 0)
            return false;
        const clave = rejilla.shownYear + "-" + (rejilla.shownMonth + 1) + "-" + dia;
        return rejilla.diasMarcados.indexOf(clave) >= 0;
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
        const referencia = Date.UTC(2000, 0, 6, 18, 14);
        const sinodico = 29.530588853;
        const dias = (fecha.getTime() - referencia) / 86400000;
        let fraccion = (dias % sinodico) / sinodico;
        if (fraccion < 0)
            fraccion += 1;
        return fraccion;
    }

    /** Nombre de la fase lunar, en cuartos. */
    function nombreFaseLunar(fecha) {
        const f = rejilla.faseLunar(fecha);
        if (f < 0.0625 || f >= 0.9375)
            return i18n("luna nueva");
        if (f < 0.1875)
            return i18n("luna creciente");
        if (f < 0.3125)
            return i18n("cuarto creciente");
        if (f < 0.4375)
            return i18n("creciente gibosa");
        if (f < 0.5625)
            return i18n("luna llena");
        if (f < 0.6875)
            return i18n("menguante gibosa");
        if (f < 0.8125)
            return i18n("cuarto menguante");
        return i18n("luna menguante");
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
            // se pintan atenuadas y sin banderín, como en el calendario de KDE.
            const fecha = new Date(rejilla.shownYear, rejilla.shownMonth, i - huecos + 1);
            celdas.push({
                day: fecha.getDate(),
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
        spacing: Kirigami.Units.smallSpacing

        // ------------------------------------------------------ cabecera ----
        RowLayout {
            Layout.fillWidth: true
            spacing: Kirigami.Units.smallSpacing

            // Nota: se usa QtQuick.Controls en lugar del ToolButton de
            // org.kde.plasma.components porque ese último cuelga al instanciarse
            // dentro de un TestCase de qmltestrunner (y así el popup es testeable).
            QQC.ToolButton {
                id: previousButton

                Accessible.name: i18n("Mes anterior")
                icon.name: rejilla.rightToLeft ? "go-next" : "go-previous"
                display: QQC.AbstractButton.IconOnly
                flat: true
                onClicked: rejilla.shiftMonth(-1)

                QQC.ToolTip.visible: hovered
                QQC.ToolTip.text: i18n("Mes anterior")
            }

            PlasmaComponents.Label {
                Layout.fillWidth: true
                horizontalAlignment: Text.AlignHCenter
                elide: Text.ElideRight
                font.bold: true
                text: rejilla.monthLabel()
            }

            // Como en el calendario de Plasma: el atajo a "hoy" es de solo texto.
            QQC.ToolButton {
                id: todayButton

                text: i18n("Hoy")
                flat: true
                enabled: !rejilla.showingCurrentMonth
                onClicked: rejilla.goToToday()
            }

            QQC.ToolButton {
                id: nextButton

                Accessible.name: i18n("Mes siguiente")
                icon.name: rejilla.rightToLeft ? "go-previous" : "go-next"
                display: QQC.AbstractButton.IconOnly
                flat: true
                onClicked: rejilla.shiftMonth(1)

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
                    opacity: 0.6
                    font: Kirigami.Theme.smallFont
                    // index 0 = primer día de la semana local, en numeración de Qt (1-7)
                    text: rejilla.loc.dayName(((index + rejilla.weekStart) % 7) + 1, Locale.ShortFormat)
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
                    // Solo los días del mes que se ve pueden tener efemérides
                    // (los de los meses vecinos van atenuados y sin banderín).
                    readonly property bool conEfemerides: modelData.enMes !== false
                                                          && rejilla.marcado(modelData.day)
                    readonly property bool elegido: modelData.enMes !== false
                                                    && rejilla.esSeleccionado(modelData.day)
                    readonly property bool esHoy: modelData.isToday === true

                    Layout.fillWidth: true
                    Layout.preferredHeight: rejilla.altoCelda

                    Rectangle {
                        id: circuloDia

                        anchors.centerIn: parent
                        // El círculo del día no llena toda la celda: como en KDE,
                        // queda un margen alrededor.
                        width: Math.min(parent.width, parent.height,
                                        Math.round(Kirigami.Units.gridUnit * 2.2))
                        height: width
                        radius: width / 2
                        color: elegido ? Kirigami.Theme.highlightColor : "transparent"
                        // El día de hoy se distingue con un anillo aunque se haya
                        // elegido otro día; si es el elegido, ya lleva el relleno.
                        border.width: esHoy && !elegido
                                      ? Math.max(1, Math.round(Kirigami.Units.smallSpacing / 2)) : 0
                        border.color: Kirigami.Theme.highlightColor

                        PlasmaComponents.Label {
                            id: etiquetaDia

                            anchors.centerIn: parent
                            text: String(modelData.day)
                            // El mismo tamaño que usa KDE para el número del día
                            // (DayDelegate): un 35 % más que la fuente del tema, y
                            // nunca menos de un tercio del alto de la celda.
                            font.pixelSize: Math.max(
                                Kirigami.Theme.defaultFont.pixelSize * 1.35,
                                rejilla.altoCelda / 3)
                            // Como en KDE: los días de los meses vecinos se ven
                            // atenuados.
                            opacity: modelData.enMes !== false ? 1.0 : 0.5
                            color: elegido ? Kirigami.Theme.highlightedTextColor
                                           : Kirigami.Theme.textColor
                        }
                    }

                    // Banderín: ese día tiene efemérides. Es un triangulito en la
                    // esquina del día, con el color de acento del tema. Se dibuja
                    // con un cuadrado girado 45° recortado por la esquina; con
                    // Shape no sale en las capturas, así que no se usa.
                    Item {
                        objectName: "banderin-" + modelData.day
                        visible: conEfemerides
                        // Pegado a la esquina del círculo del día (que es su
                        // hermano: anclar al número, que va dentro del círculo, no
                        // vale porque no comparten padre).
                        anchors.top: circuloDia.top
                        anchors.right: circuloDia.right
                        anchors.topMargin: -Math.round(height * 0.25)
                        anchors.rightMargin: -Math.round(width * 0.25)
                        // Del alto de un gridUnit, como el número del día: más
                        // pequeño apenas se veía.
                        width: Math.round(Kirigami.Units.gridUnit)
                        height: width
                        clip: true

                        Rectangle {
                            width: Math.round(parent.width * 0.7)
                            height: width
                            x: Math.round(parent.width - width * 0.5)
                            y: Math.round(-height * 0.5)
                            rotation: 45
                            // Siempre el color de acento del tema. (Ponerlo del
                            // color del texto del resalte en el día elegido lo
                            // dejaba blanco sobre blanco, porque el banderín cae
                            // fuera del círculo.)
                            color: Kirigami.Theme.highlightColor
                        }
                    }

                    MouseArea {
                        objectName: "pulsa-" + modelData.day
                        anchors.fill: parent
                        enabled: modelData.enMes !== false
                        onClicked: rejilla.seleccionar(modelData.day)
                    }
                }
            }
        }
    }
}
