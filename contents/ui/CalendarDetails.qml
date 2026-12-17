/*
 * Acontecimientos del día elegido en el calendario.
 *
 * El panel ya no es una tarjeta de altura completa: la fecha queda arriba y los
 * acontecimientos se presentan como tarjetas compactas con desplazamiento
 * propio. El pronóstico meteorológico es un bloque aparte.
 *
 * El orden por categorías se conserva, pero no se pinta ningún rótulo de
 * sección ni de grupo: la categoría queda representada por el marcador y la
 * lista dispone de más altura. La información contextual se mantiene en la
 * propiedad `informacion` por compatibilidad, aunque este panel ya no la
 * muestra.
 */

import QtQuick
import QtQuick.Controls as QQC
import QtQuick.Layouts
import "lib"
import "../js/eventos.js" as Eventos

Item {
    id: tarjeta

    property string titulo: ""
    property var hechos: []
    property var eventos: []
    /** Se conserva por compatibilidad; el panel ya no pinta esta sección. */
    property var informacion: []
    property var extras: []
    property var fecha: null
    property string localeName: ""
    property bool hemisferioSur: false

    Material3 {
        id: m3
    }

    EventoTexto {
        id: formateador
        localeName: tarjeta.localeName
        hemisferioSur: tarjeta.hemisferioSur
    }

    CategoriaEvento {
        id: categorias
    }

    /** Compatibilidad con consumidores anteriores que pasaban textos planos. */
    readonly property bool usandoHechos: {
        const eventos = tarjeta.eventos || [];
        const extras = tarjeta.extras || [];
        const hechos = tarjeta.hechos || [];
        return eventos.length === 0 && extras.length === 0 && hechos.length > 0;
    }

    /**
     * Agrupa los eventos por categoría principal. Las etiquetas sueltas del
     * calendario nativo de KDE se incorporan al grupo «otras».
     */
    readonly property var grupos: {
        const lista = tarjeta.usandoHechos
                ? [] : Eventos.gruposDeEventos(tarjeta.eventos);

        if (tarjeta.usandoHechos) {
            const legado = [];
            for (let i = 0; i < tarjeta.hechos.length; ++i) {
                const texto = String(tarjeta.hechos[i] || "").trim();
                if (texto.length > 0) {
                    legado.push({
                        titulo: texto,
                        categoria: "otros",
                        categorias: ["otros"],
                        todoElDia: true,
                        esHechoLegacy: true
                    });
                }
            }
            if (legado.length > 0)
                lista.push({ clave: "otras", eventos: legado });
            return lista;
        }

        if (!tarjeta.extras || tarjeta.extras.length === 0)
            return lista;

        for (let i = 0; i < lista.length; ++i) {
            if (lista[i].clave === "otras") {
                for (let j = 0; j < tarjeta.extras.length; ++j) {
                    lista[i].eventos.push({
                        titulo: tarjeta.extras[j],
                        categoria: "otros",
                        categorias: ["otros"],
                        todoElDia: true,
                        esExtraNativo: true
                    });
                }
                return lista;
            }
        }

        const grupo = { clave: "otras", eventos: [] };
        for (let j = 0; j < tarjeta.extras.length; ++j) {
            grupo.eventos.push({
                titulo: tarjeta.extras[j],
                categoria: "otros",
                categorias: ["otros"],
                todoElDia: true,
                esExtraNativo: true
            });
        }
        lista.push(grupo);
        return lista;
    }

    readonly property bool sinAcontecimientos: grupos.length === 0

    readonly property var loc: Qt.locale(String(tarjeta.localeName || "").trim().length > 0
                                         ? tarjeta.localeName : Qt.locale().name)
    readonly property bool fechaValida: tarjeta.fecha instanceof Date
                                        && !isNaN(tarjeta.fecha.getTime())
    readonly property string diaSemana: {
        if (!tarjeta.fechaValida)
            return "";
        const nombre = tarjeta.loc.dayName(tarjeta.fecha.getDay(), Locale.LongFormat);
        return nombre.length > 0
                ? nombre.charAt(0).toUpperCase() + nombre.slice(1) : "";
    }
    readonly property int numeroDia: tarjeta.fechaValida ? tarjeta.fecha.getDate() : 0
    readonly property string textoFecha: tarjeta.fechaValida
        ? tarjeta.diaSemana + " " + tarjeta.numeroDia : tarjeta.titulo

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: m3.space16
        spacing: m3.space16

        Text {
            objectName: "tituloDetalles"
            Layout.fillWidth: true
            text: tarjeta.textoFecha
            color: m3.surfaceText
            font: m3.headline
            wrapMode: Text.NoWrap
            maximumLineCount: 1
            elide: Text.ElideRight
        }

        ColumnLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: m3.space4

            Flickable {
                id: desplazamiento
                objectName: "listaAcontecimientos"

                Layout.fillWidth: true
                Layout.fillHeight: true
                clip: true
                contentWidth: width
                contentHeight: contenidoScroll.implicitHeight
                boundsBehavior: Flickable.StopAtBounds
                interactive: contentHeight > height

                QQC.ScrollBar.vertical: QQC.ScrollBar {
                    id: barra
                    objectName: "barraDesplazamiento"
                    policy: QQC.ScrollBar.AsNeeded
                    width: m3.space8
                }

                ColumnLayout {
                    id: contenidoScroll
                    objectName: "contenidoAcontecimientos"

                    width: Math.max(0, desplazamiento.width - barra.width - m3.space16)
                    spacing: m3.space8

                    // --------------------------------------------- categorías ----
                    Repeater {
                        model: tarjeta.grupos

                        delegate: ColumnLayout {
                            required property var modelData

                            Layout.fillWidth: true
                            spacing: m3.space8

                            Repeater {
                                model: modelData.eventos

                                delegate: Rectangle {
                                    id: tarjetaEvento
                                    required property var modelData

                                    property bool expandido: false

                                    Layout.fillWidth: true
                                    implicitHeight: contenidoEvento.implicitHeight
                                                    + 2 * (m3.space8 + Math.round(m3.space4 / 2))
                                    radius: m3.space8
                                    color: m3.surfaceContainer

                                    ColumnLayout {
                                        id: contenidoEvento

                                        anchors.fill: parent
                                        anchors.margins: m3.space8 + Math.round(m3.space4 / 2)
                                        spacing: m3.space4

                                        RowLayout {
                                            Layout.fillWidth: true
                                            spacing: m3.space8

                                            Item {
                                                readonly property string forma:
                                                    categorias.forma(tarjetaEvento.modelData.categoria)

                                                Accessible.role: Accessible.StaticText
                                                Accessible.name: categorias.etiqueta(
                                                    tarjetaEvento.modelData.categoria)
                                                Layout.alignment: Qt.AlignTop
                                                Layout.topMargin: m3.space4
                                                implicitWidth: m3.space8
                                                implicitHeight: implicitWidth

                                                Rectangle {
                                                    anchors.centerIn: parent
                                                    width: parent.width
                                                    height: parent.height
                                                    radius: parent.forma === "circulo"
                                                            || parent.forma === "anillo"
                                                            ? width / 2 : 0
                                                    color: parent.forma === "anillo"
                                                           ? "transparent"
                                                           : categorias.color(
                                                               tarjetaEvento.modelData.categoria)
                                                    border.width: parent.forma === "anillo" ? 1 : 0
                                                    border.color: categorias.color(
                                                        tarjetaEvento.modelData.categoria)
                                                    rotation: parent.forma === "rombo" ? 45 : 0
                                                }
                                            }

                                            Text {
                                                id: textoEvento
                                                objectName: "textoEvento"

                                                Layout.fillWidth: true
                                                text: formateador.textoEvento(tarjetaEvento.modelData)
                                                color: m3.surfaceText
                                                font: m3.body
                                                wrapMode: Text.Wrap
                                                maximumLineCount: 2
                                                elide: Text.ElideRight

                                                MouseArea {
                                                    id: ratonTexto
                                                    anchors.fill: parent
                                                    acceptedButtons: Qt.NoButton
                                                    hoverEnabled: true
                                                }

                                                QQC.ToolTip.visible: ratonTexto.containsMouse
                                                QQC.ToolTip.text: text
                                            }

                                            QQC.ToolButton {
                                                visible: formateador.tieneDetalle(tarjetaEvento.modelData)
                                                text: tarjetaEvento.expandido ? "▾" : "▸"
                                                Accessible.name: tarjetaEvento.expandido
                                                                 ? i18n("Ocultar detalles de %1",
                                                                        formateador.nombreEvento(tarjetaEvento.modelData))
                                                                 : i18n("Mostrar detalles de %1",
                                                                        formateador.nombreEvento(tarjetaEvento.modelData))
                                                implicitWidth: m3.space16 + m3.space4
                                                implicitHeight: implicitWidth
                                                padding: 0
                                                flat: true
                                                Layout.alignment: Qt.AlignTop
                                                onClicked: tarjetaEvento.expandido = !tarjetaEvento.expandido
                                            }
                                        }

                                        Repeater {
                                            model: tarjetaEvento.expandido
                                                   ? formateador.detallesEvento(tarjetaEvento.modelData,
                                                                                tarjeta.fecha)
                                                   : []

                                            delegate: Text {
                                                required property string modelData

                                                Layout.fillWidth: true
                                                Layout.leftMargin: m3.space16
                                                text: modelData
                                                color: m3.surfaceVariantText
                                                font: m3.label
                                                wrapMode: Text.WordWrap
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }

                    QQC.Label {
                        objectName: "sinAcontecimientos"
                        Layout.fillWidth: true
                        visible: tarjeta.sinAcontecimientos
                        text: i18n("Sin acontecimientos")
                        color: m3.surfaceVariantText
                        font: m3.body
                        opacity: 0.8
                        wrapMode: Text.WordWrap
                    }
                }
            }
        }
    }
}
