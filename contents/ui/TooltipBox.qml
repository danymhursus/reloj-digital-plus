/*
 * Contenido del tooltip (la ventana de aviso que sale al pasar el cursor por el
 * reloj), con el texto centrado.
 *
 * No se usa el texto principal/secundario del PlasmoidItem porque el tooltip de
 * Plasma los pinta en texto plano: al intentar centrarlos con HTML aparecían las
 * etiquetas <div> tal cual. Con un `toolTipItem` propio el contenido es QML y se
 * puede alinear sin trucos.
 */

import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami

Item {
    id: caja

    /** Hora con zona horaria. */
    property string principal: ""
    /** Fecha completa y pistas de los botones (puede llevar saltos de línea). */
    property string secundario: ""
    /** Resumen breve de los acontecimientos del día y el próximo evento. */
    property string eventos: ""
    /** Resumen del clima, si está configurado. */
    property string clima: ""

    implicitWidth: columna.implicitWidth
    implicitHeight: columna.implicitHeight

    ColumnLayout {
        id: columna

        anchors.centerIn: parent
        spacing: Kirigami.Units.smallSpacing

        Text {
            objectName: "tooltipPrincipal"

            Layout.alignment: Qt.AlignHCenter
            text: caja.principal
            color: Kirigami.Theme.textColor
            font.bold: true
            horizontalAlignment: Text.AlignHCenter
        }

        Text {
            objectName: "tooltipSecundario"

            Layout.alignment: Qt.AlignHCenter
            text: caja.secundario
            color: Kirigami.Theme.textColor
            horizontalAlignment: Text.AlignHCenter
        }

        Text {
            objectName: "tooltipEventos"

            Layout.alignment: Qt.AlignHCenter
            Layout.maximumWidth: Kirigami.Units.gridUnit * 26
            visible: caja.eventos.length > 0
            text: caja.eventos
            color: Kirigami.Theme.textColor
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.WordWrap
        }

        Text {
            objectName: "tooltipClima"

            Layout.alignment: Qt.AlignHCenter
            visible: caja.clima.length > 0
            text: caja.clima
            color: Kirigami.Theme.textColor
            horizontalAlignment: Text.AlignHCenter
        }
    }
}
