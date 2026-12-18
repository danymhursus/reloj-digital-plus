/*
 * Contenido visual del tooltip del reloj.
 *
 * Plasma aporta el fondo nativo; aquí solo se compone el contenido. Las
 * propiedades de texto antiguas se conservan como respaldo para otros
 * consumidores y pruebas; el widget usa las propiedades estructuradas.
 */

import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import "lib"

Item {
    id: caja

    /** Propiedades anteriores; se mantienen por compatibilidad. */
    property string principal: ""
    property string secundario: ""
    property string eventos: ""
    property string clima: ""

    /** Hora y fecha estructuradas. */
    property string horaPrincipal: ""
    property string segundos: ""
    property string sufijoHora: ""
    property string fecha: ""
    property string fechaCompleta: ""
    property string anio: ""
    property string zonaHoraria: ""
    property string zonaHorariaCompacta: ""

    /** Acontecimientos y siguiente evento sin concatenar. */
    property var eventosHoy: []
    property var siguienteEvento: null
    property var formateador: null
    property string localeName: ""

    /** Pistas de los clics. */
    property string pistaCalendario: ""
    property string pistaCalendarioCentral: ""

    /** Proveedor compartido con el reloj; nunca se crea otro. */
    property var weatherProvider: null
    property int weatherIconStyle: 0

    Material3 {
        id: m3
    }

    CategoriaEvento {
        id: categorias
    }

    readonly property var loc: Qt.locale(String(caja.localeName || "").trim().length > 0
                                          ? caja.localeName : Qt.locale().name)
    readonly property bool hayHoraEstructurada: caja.horaPrincipal.length > 0
                                                || caja.segundos.length > 0
                                                || caja.sufijoHora.length > 0
    readonly property bool hayFechaEstructurada: caja.fechaCompleta.length > 0
                                                || caja.fecha.length > 0
    readonly property bool hayClima: caja.weatherProvider !== null
                                     && caja.weatherProvider.enabled
                                     && caja.weatherProvider.hasLocation
                                     && caja.weatherProvider.hasData
    readonly property bool hayClimaLegado: caja.weatherProvider === null
                                           && caja.clima.length > 0
    readonly property bool hayEventos: caja.eventosHoy !== null
                                       && caja.eventosHoy.length > 0
    readonly property date siguienteFecha: {
        if (!caja.siguienteEvento || !caja.siguienteEvento.inicio)
            return new Date(NaN);
        return caja.siguienteEvento.inicio;
    }
    readonly property bool hayProximo: !isNaN(caja.siguienteFecha.getTime())
    readonly property bool hayEventosLegado: !caja.hayEventos && !caja.hayProximo
                                             && caja.eventos.length > 0
    readonly property bool hayPie: caja.pistaCalendario.length > 0
                                   || caja.pistaCalendarioCentral.length > 0
    readonly property string fechaSecundaria: {
        if (caja.zonaHorariaCompacta.length > 0)
            return caja.zonaHorariaCompacta;
        const partes = [];
        if (caja.anio.length > 0)
            partes.push(caja.anio);
        if (caja.zonaHoraria.length > 0)
            partes.push(caja.zonaHoraria);
        return partes.join(" · ");
    }
    readonly property string ciudadClima: {
        if (!caja.weatherProvider)
            return "";
        const nombre = String(caja.weatherProvider.locationName || "").trim();
        const coma = nombre.indexOf(",");
        return (coma >= 0 ? nombre.slice(0, coma) : nombre).trim();
    }
    readonly property string mesProximo: {
        if (!caja.hayProximo)
            return "";
        const nombre = caja.loc.monthName(caja.siguienteFecha.getMonth(),
                                          Locale.ShortFormat);
        return nombre.length > 0
                ? nombre.charAt(0).toUpperCase() + nombre.slice(1) : "";
    }
    readonly property string diaProximo: caja.hayProximo
        ? String(caja.siguienteFecha.getDate()) : ""
    readonly property string nombreSiguiente: {
        if (!caja.siguienteEvento)
            return "";
        return caja.formateador
                ? caja.formateador.nombreEvento(caja.siguienteEvento)
                : String(caja.siguienteEvento.titulo || "");
    }
    readonly property real tamanoHora: Math.round(Math.max(28, Math.min(32,
                                                                       Kirigami.Units.gridUnit * 1.65)))
    readonly property real tamanoSegundos: Math.round(caja.tamanoHora * 0.55)
    readonly property real tamanoSufijo: Math.round(caja.tamanoHora * 0.6)
    readonly property real margenExterior: m3.space8 + m3.space4
    readonly property real tamanoIconoClima: Math.round(Math.max(28, Math.min(32,
                                                                             Kirigami.Units.gridUnit * 1.7)))
    readonly property real tamanoTemperatura: Math.round(Math.max(18, Math.min(20,
                                                                               Kirigami.Units.gridUnit * 1.05)))
    readonly property font fuenteTemperatura: Qt.font({
        family: Kirigami.Theme.defaultFont.family,
        pixelSize: caja.tamanoTemperatura,
        weight: Font.Medium
    })

    implicitWidth: Kirigami.Units.gridUnit * 16
    implicitHeight: columna.implicitHeight + 2 * caja.margenExterior

    function nombreEvento(evento) {
        if (!evento)
            return "";
        return caja.formateador
                ? caja.formateador.nombreEvento(evento)
                : String(evento.titulo || "");
    }

    ColumnLayout {
        id: columna

        x: caja.margenExterior
        y: caja.margenExterior
        width: caja.implicitWidth - 2 * caja.margenExterior
        spacing: 0

        // ------------------------------------------------ hora y fecha ----
        ColumnLayout {
            id: seccionFechaHora

            Layout.fillWidth: true
            Layout.alignment: Qt.AlignHCenter
            spacing: m3.space4
            visible: caja.hayHoraEstructurada || caja.hayFechaEstructurada
                     || caja.principal.length > 0 || caja.secundario.length > 0

            RowLayout {
                Layout.alignment: Qt.AlignHCenter
                spacing: m3.space4
                visible: caja.hayHoraEstructurada

                Text {
                    objectName: "tooltipPrincipal"

                    visible: text.length > 0
                    text: caja.horaPrincipal
                    textFormat: Text.PlainText
                    color: m3.surfaceText
                    font.family: Kirigami.Theme.defaultFont.family
                    font.pixelSize: caja.tamanoHora
                    font.weight: Font.DemiBold
                    Layout.alignment: Qt.AlignBaseline
                }

                Text {
                    objectName: "tooltipSegundos"

                    visible: text.length > 0
                    text: caja.segundos
                    textFormat: Text.PlainText
                    color: m3.surfaceText
                    font.family: Kirigami.Theme.defaultFont.family
                    font.pixelSize: caja.tamanoSegundos
                    Layout.alignment: Qt.AlignBaseline
                }

                Text {
                    objectName: "tooltipSufijoHora"

                    visible: text.length > 0
                    text: caja.sufijoHora
                    textFormat: Text.PlainText
                    color: m3.surfaceText
                    font.family: Kirigami.Theme.defaultFont.family
                    font.pixelSize: caja.tamanoSufijo
                    Layout.alignment: Qt.AlignBaseline
                }
            }

            Text {
                objectName: "tooltipPrincipalLegado"

                Layout.fillWidth: true
                visible: !caja.hayHoraEstructurada && caja.principal.length > 0
                text: caja.principal
                textFormat: Text.PlainText
                color: m3.surfaceText
                font.bold: true
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.WordWrap
            }

            Text {
                objectName: "tooltipFecha"

                Layout.fillWidth: true
                visible: caja.hayFechaEstructurada
                text: caja.fechaCompleta.length > 0 ? caja.fechaCompleta : caja.fecha
                textFormat: Text.PlainText
                color: m3.surfaceText
                font: m3.body
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.NoWrap
                maximumLineCount: 1
                elide: Text.ElideRight
            }

            Text {
                objectName: "tooltipFechaSecundaria"

                Layout.fillWidth: true
                visible: caja.fechaSecundaria.length > 0
                text: caja.fechaSecundaria
                textFormat: Text.PlainText
                color: m3.surfaceVariantText
                font: m3.body
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.NoWrap
                maximumLineCount: 1
                elide: Text.ElideRight
            }

            Text {
                objectName: "tooltipSecundario"

                Layout.fillWidth: true
                visible: !caja.hayFechaEstructurada && caja.secundario.length > 0
                text: caja.secundario
                textFormat: Text.PlainText
                color: m3.surfaceText
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.WordWrap
            }
        }

        // --------------------------------------------------- clima ----
        Rectangle {
            visible: seccionClima.visible
            Layout.fillWidth: true
            Layout.preferredHeight: 1
            Layout.topMargin: m3.space4
            Layout.bottomMargin: m3.space4
            color: m3.surfaceVariantText
            opacity: 0.3
        }

        ColumnLayout {
            id: seccionClima

            Layout.fillWidth: true
            spacing: 0
            visible: caja.hayClima || caja.hayClimaLegado

            RowLayout {
                Layout.fillWidth: true
                Layout.minimumHeight: m3.space32 + m3.space4
                spacing: m3.space8
                visible: caja.hayClima

                WeatherView {
                    id: climaVista

                    objectName: "tooltipClimaIcono"
                    condition: caja.weatherProvider
                               ? caja.weatherProvider.condition : "unavailable"
                    isDay: caja.weatherProvider ? caja.weatherProvider.esDia : true
                    temperatureText: caja.weatherProvider
                                     ? caja.weatherProvider.temperatureText : "--"
                    hasData: caja.weatherProvider
                             ? caja.weatherProvider.hasData : false
                    loading: caja.weatherProvider
                             ? caja.weatherProvider.loading : false
                    showIcon: true
                    showTemperature: false
                    showDescription: false
                    compact: false
                    iconSizeMode: 4
                    customIconSize: caja.tamanoIconoClima
                    iconStyle: caja.weatherIconStyle
                    Layout.alignment: Qt.AlignVCenter
                }

                Text {
                    objectName: "tooltipClimaTemperatura"

                    Layout.alignment: Qt.AlignVCenter
                    text: caja.weatherProvider
                          ? caja.weatherProvider.temperatureText : ""
                    textFormat: Text.PlainText
                    color: m3.surfaceText
                    font: caja.fuenteTemperatura
                    elide: Text.ElideRight
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    Layout.alignment: Qt.AlignVCenter
                    spacing: 0

                    Text {
                        objectName: "tooltipClimaCiudad"

                        Layout.fillWidth: true
                        text: caja.ciudadClima
                        textFormat: Text.PlainText
                        color: m3.surfaceVariantText
                        font: m3.body
                        elide: Text.ElideRight
                        maximumLineCount: 1
                    }

                    Text {
                        objectName: "tooltipClimaDescripcion"

                        Layout.fillWidth: true
                        text: climaVista.conditionLabel
                        textFormat: Text.PlainText
                        color: m3.surfaceText
                        font: m3.body
                        elide: Text.ElideRight
                        maximumLineCount: 1
                    }
                }
            }

            Text {
                objectName: "tooltipClima"

                Layout.fillWidth: true
                visible: caja.hayClimaLegado
                text: caja.clima
                textFormat: Text.PlainText
                color: m3.surfaceVariantText
                font: m3.body
                wrapMode: Text.WordWrap
            }
        }

        // ----------------------------------------------- acontecimientos ----
        Rectangle {
            visible: seccionEventos.visible
            Layout.fillWidth: true
            Layout.preferredHeight: 1
            Layout.topMargin: m3.space4
            Layout.bottomMargin: m3.space4
            color: m3.surfaceVariantText
            opacity: 0.3
        }

        ColumnLayout {
            id: seccionEventos

            Layout.fillWidth: true
            spacing: m3.space4
            visible: caja.hayEventos || caja.hayEventosLegado

            Text {
                objectName: "tooltipHoy"

                Layout.fillWidth: true
                visible: caja.hayEventos
                text: i18n("Hoy")
                textFormat: Text.PlainText
                color: m3.surfaceVariantText
                font: m3.labelLarge
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: m3.space4
                visible: caja.hayEventos

                Repeater {
                    model: caja.eventosHoy

                    delegate: RowLayout {
                        id: filaEvento

                        required property var modelData
                        readonly property string categoria: {
                            if (!filaEvento.modelData)
                                return "";
                            if (filaEvento.modelData.categoria)
                                return String(filaEvento.modelData.categoria);
                            if (Array.isArray(filaEvento.modelData.categorias)
                                    && filaEvento.modelData.categorias.length > 0)
                                return String(filaEvento.modelData.categorias[0]);
                            return "";
                        }

                        Layout.fillWidth: true
                        spacing: m3.space8

                        Item {
                            readonly property string forma: categorias.forma(filaEvento.categoria)

                            Layout.alignment: Qt.AlignTop
                            Layout.topMargin: 3
                            implicitWidth: 8
                            implicitHeight: 8
                            Accessible.role: Accessible.StaticText
                            Accessible.name: categorias.etiqueta(filaEvento.categoria)

                            Rectangle {
                                anchors.centerIn: parent
                                width: parent.width
                                height: parent.height
                                radius: parent.forma === "circulo" || parent.forma === "anillo"
                                        ? width / 2 : 0
                                color: parent.forma === "anillo"
                                       ? "transparent" : categorias.color(filaEvento.categoria)
                                border.width: parent.forma === "anillo" ? 1 : 0
                                border.color: categorias.color(filaEvento.categoria)
                                rotation: parent.forma === "rombo" ? 45 : 0
                            }
                        }

                        Text {
                            objectName: "tooltipEvento"

                            Layout.fillWidth: true
                            text: caja.nombreEvento(filaEvento.modelData)
                            textFormat: Text.PlainText
                            color: m3.surfaceText
                            font: m3.body
                            wrapMode: Text.Wrap
                            maximumLineCount: 2
                            elide: Text.ElideRight
                            horizontalAlignment: Text.AlignLeft
                        }
                    }
                }
            }

            Text {
                objectName: "tooltipEventos"

                Layout.fillWidth: true
                visible: caja.hayEventosLegado
                text: caja.eventos
                textFormat: Text.PlainText
                color: m3.surfaceText
                font: m3.body
                wrapMode: Text.WordWrap
                horizontalAlignment: Text.AlignLeft
            }
        }

        // ------------------------------------------------- próximo ----
        Rectangle {
            visible: seccionProximo.visible
            Layout.fillWidth: true
            Layout.preferredHeight: 1
            Layout.topMargin: m3.space4
            Layout.bottomMargin: m3.space4
            color: m3.surfaceVariantText
            opacity: 0.3
        }

        RowLayout {
            id: seccionProximo

            Layout.fillWidth: true
            spacing: m3.space8
            visible: caja.hayProximo

            Rectangle {
                Layout.alignment: Qt.AlignVCenter
                implicitWidth: Math.max(40, Kirigami.Units.gridUnit * 2.2)
                implicitHeight: Kirigami.Units.gridUnit * 2.5
                radius: m3.space8
                color: m3.surfaceContainer

                ColumnLayout {
                    anchors.centerIn: parent
                    spacing: 0

                    Text {
                        objectName: "tooltipProximoMes"

                        Layout.alignment: Qt.AlignHCenter
                        text: caja.mesProximo
                        textFormat: Text.PlainText
                        color: m3.surfaceVariantText
                        font: m3.label
                        horizontalAlignment: Text.AlignHCenter
                    }

                    Text {
                        objectName: "tooltipProximoDia"

                        Layout.alignment: Qt.AlignHCenter
                        text: caja.diaProximo
                        textFormat: Text.PlainText
                        color: m3.surfaceText
                        font: m3.headline
                        horizontalAlignment: Text.AlignHCenter
                    }
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 0

                Text {
                    objectName: "tooltipProximoEtiqueta"

                    Layout.fillWidth: true
                    text: i18n("Próximo evento")
                    textFormat: Text.PlainText
                    color: m3.surfaceVariantText
                    font: m3.body
                }

                Text {
                    objectName: "tooltipProximoEvento"

                    Layout.fillWidth: true
                    text: caja.nombreSiguiente
                    textFormat: Text.PlainText
                    color: m3.surfaceText
                    font: m3.body
                    wrapMode: Text.Wrap
                    maximumLineCount: 2
                    elide: Text.ElideRight
                }
            }
        }

        // ----------------------------------------------------- pie ----
        Rectangle {
            visible: seccionPie.visible
            Layout.fillWidth: true
            Layout.preferredHeight: 1
            Layout.topMargin: m3.space4
            Layout.bottomMargin: m3.space4
            color: m3.surfaceVariantText
            opacity: 0.3
        }

        ColumnLayout {
            id: seccionPie

            Layout.fillWidth: true
            spacing: 0
            visible: caja.hayPie

            Text {
                objectName: "tooltipPistaCalendario"

                Layout.fillWidth: true
                visible: caja.pistaCalendario.length > 0
                text: caja.pistaCalendario
                textFormat: Text.PlainText
                color: m3.surfaceVariantText
                font: m3.body
                wrapMode: Text.WordWrap
            }

            Text {
                objectName: "tooltipPistaCalendarioCentral"

                Layout.fillWidth: true
                visible: caja.pistaCalendarioCentral.length > 0
                text: caja.pistaCalendarioCentral
                textFormat: Text.PlainText
                color: m3.surfaceVariantText
                font: m3.body
                wrapMode: Text.WordWrap
            }
        }
    }
}
