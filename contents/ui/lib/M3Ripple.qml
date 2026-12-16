/*
 * Onda (ripple) de Material 3 para botones y celdas del calendario.
 *
 * Al pulsar, un círculo crece desde el centro del control y permanece mientras
 * se mantiene pulsado; al soltar se desvanece. El color lo decide el control,
 * normalmente el mismo que su texto o icono.
 */

import QtQuick

Item {
    id: ripple

    property bool active: false
    property color color: "#ffffff"
    property real peakOpacity: 0.16

    /** Diámetro máximo de la onda: el control debe caber entero. */
    readonly property real maxDiameter: Math.min(width, height)

    Rectangle {
        id: onda

        objectName: "onda"
        anchors.centerIn: parent
        width: 0
        height: 0
        radius: width / 2
        color: ripple.color
        opacity: 0
    }

    onActiveChanged: {
        if (active) {
            fade.stop();
            onda.width = 0;
            onda.height = 0;
            onda.opacity = 0;
            grow.restart();
        } else {
            grow.stop();
            fade.restart();
        }
    }

    ParallelAnimation {
        id: grow

        NumberAnimation {
            target: onda
            property: "width"
            to: ripple.maxDiameter
            duration: 220
            easing.type: Easing.OutCubic
        }
        NumberAnimation {
            target: onda
            property: "height"
            to: ripple.maxDiameter
            duration: 220
            easing.type: Easing.OutCubic
        }
        NumberAnimation {
            target: onda
            property: "opacity"
            to: ripple.peakOpacity
            duration: 90
        }
    }

    ParallelAnimation {
        id: fade

        NumberAnimation {
            target: onda
            property: "opacity"
            to: 0
            duration: 240
            easing.type: Easing.OutCubic
        }
        onFinished: {
            onda.width = 0;
            onda.height = 0;
        }
    }
}
