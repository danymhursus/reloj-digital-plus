/*
 * Tarjeta con los detalles del día elegido en el calendario.
 *
 * Recibe acontecimientos estructurados del gestor central (no textos ya
 * preparados) y los agrupa por categorías. La información del día —fase lunar
 * y estación actual— se muestra aparte de los acontecimientos puntuales. Los
 * detalles adicionales de cada acontecimiento se pueden desplegar para no
 * saturar la vista principal.
 */

import QtQuick
import QtQuick.Controls as QQC
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import "lib"
import "../js/eventos.js" as Eventos

Rectangle {
    id: tarjeta

    property string titulo: ""
    property var eventos: []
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

    /**
     * Agrupa los eventos por categoría principal. Las etiquetas sueltas del
     * calendario nativo de KDE, si existen, se incorporan al grupo «otras».
     */
    readonly property var grupos: {
        const lista = Eventos.gruposDeEventos(tarjeta.eventos);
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

    // Elevación tonal: la tarjeta se separa de la superficie del popup sin
    // divisores ni sombras.
    radius: m3.space16
    color: m3.surfaceContainerHigh
    clip: true

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: m3.space16
        spacing: m3.space8

        Text {
            objectName: "tituloDetalles"

            Layout.fillWidth: true
            text: tarjeta.titulo
            color: m3.surfaceText
            font: m3.title
            wrapMode: Text.WordWrap
        }

        QQC.ScrollView {
            id: scroll

            Layout.fillWidth: true
            Layout.fillHeight: true
            clip: true
            background: null

            contentItem: ColumnLayout {
                width: scroll.availableWidth
                spacing: m3.space8

                // ------------------------------------ información del día ----
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: m3.space4
                    visible: tarjeta.informacion.length > 0

                    Text {
                        objectName: "seccionInformacion"
                        Layout.fillWidth: true
                        text: i18n("Información del día")
                        color: m3.surfaceText
                        font: m3.labelLarge
                        wrapMode: Text.WordWrap
                    }

                    Repeater {
                        model: tarjeta.informacion

                        delegate: RowLayout {
                            required property string modelData

                            Layout.fillWidth: true
                            spacing: m3.space8

                            Rectangle {
                                Layout.alignment: Qt.AlignTop
                                Layout.topMargin: m3.space4
                                implicitWidth: m3.space4
                                implicitHeight: implicitWidth
                                radius: implicitWidth / 2
                                color: m3.accentText
                            }

                            Text {
                                Layout.fillWidth: true
                                text: modelData
                                color: m3.surfaceVariantText
                                font: m3.body
                                wrapMode: Text.WordWrap
                            }
                        }
                    }
                }

                // --------------------------------------------- categorías ----
                Repeater {
                    model: tarjeta.grupos

                    delegate: ColumnLayout {
                        required property var modelData

                        Layout.fillWidth: true
                        spacing: m3.space4

                        Text {
                            objectName: "grupo-" + modelData.clave
                            Layout.fillWidth: true
                            text: categorias.etiquetaGrupo(modelData.clave)
                            color: m3.surfaceText
                            font: m3.labelLarge
                            wrapMode: Text.WordWrap
                        }

                        Repeater {
                            model: modelData.eventos

                            delegate: ColumnLayout {
                                id: filaEvento
                                required property var modelData

                                property bool expandido: false

                                Layout.fillWidth: true
                                spacing: m3.space4

                                RowLayout {
                                    Layout.fillWidth: true
                                    spacing: m3.space8

                                    Rectangle {
                                        Layout.alignment: Qt.AlignTop
                                        Layout.topMargin: m3.space4
                                        implicitWidth: m3.space4
                                        implicitHeight: implicitWidth
                                        radius: implicitWidth / 2
                                        color: categorias.color(filaEvento.modelData.categoria)
                                    }

                                    Text {
                                        Layout.fillWidth: true
                                        text: formateador.textoEvento(filaEvento.modelData)
                                        color: m3.surfaceVariantText
                                        font: m3.body
                                        wrapMode: Text.WordWrap
                                    }

                                    QQC.ToolButton {
                                        visible: formateador.tieneDetalle(filaEvento.modelData)
                                        text: filaEvento.expandido ? "▾" : "▸"
                                        Accessible.name: filaEvento.expandido
                                                         ? i18n("Ocultar detalles de %1",
                                                                formateador.nombreEvento(filaEvento.modelData))
                                                         : i18n("Mostrar detalles de %1",
                                                                formateador.nombreEvento(filaEvento.modelData))
                                        implicitWidth: m3.space24
                                        implicitHeight: m3.space24
                                        padding: 0
                                        flat: true
                                        onClicked: filaEvento.expandido = !filaEvento.expandido
                                    }
                                }

                                Repeater {
                                    model: filaEvento.expandido
                                           ? formateador.detallesEvento(filaEvento.modelData,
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
        }
    }
}
