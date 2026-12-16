/*
 * Roles de color de Material 3 adaptados al tema activo de KDE.
 *
 * No se usa una paleta fija de Google: los colores salen de Kirigami para que
 * el calendario siga integrándose con el esquema claro u oscuro del escritorio.
 * Las superficies tonales y las capas de estado se aproximan mezclando el color
 * de fondo con el del texto, como hace Material 3 con sus roles neutrales.
 */

import QtQuick
import org.kde.kirigami as Kirigami

QtObject {
    readonly property color primary: Kirigami.Theme.highlightColor
    readonly property color primaryText: Kirigami.Theme.highlightedTextColor
    readonly property color surface: Kirigami.Theme.backgroundColor
    readonly property color surfaceText: Kirigami.Theme.textColor

    /**
     * Acento para texto, anillos y puntos sobre la superficie. En un tema oscuro
     * el color de selección puede ser demasiado oscuro para leerse; se mezcla un
     * poco con el color del texto para obtener un acento más claro, como hace la
     * paleta de Material 3 en modo oscuro.
     */
    readonly property color accentText: {
        if (Kirigami.ColorUtils.brightnessForColor(Kirigami.Theme.backgroundColor)
                === Kirigami.ColorUtils.Dark) {
            return Kirigami.ColorUtils.linearInterpolation(
                Kirigami.Theme.highlightColor, Kirigami.Theme.textColor, 0.55);
        }
        return Kirigami.Theme.highlightColor;
    }

    /** Texto con menor énfasis (días de otro mes, etiquetas). */
    readonly property color surfaceVariantText: Kirigami.ColorUtils.linearInterpolation(
        Kirigami.Theme.textColor, Kirigami.Theme.backgroundColor, 0.28)

    /** Jerarquía de superficies tonales, sin divisores ni sombras pesadas. */
    readonly property color surfaceContainerLow: Kirigami.ColorUtils.tintWithAlpha(
        Kirigami.Theme.backgroundColor, Kirigami.Theme.textColor, 0.04)
    readonly property color surfaceContainer: Kirigami.ColorUtils.tintWithAlpha(
        Kirigami.Theme.backgroundColor, Kirigami.Theme.textColor, 0.07)
    readonly property color surfaceContainerHigh: Kirigami.ColorUtils.tintWithAlpha(
        Kirigami.Theme.backgroundColor, Kirigami.Theme.textColor, 0.10)
    readonly property color surfaceContainerHighest: Kirigami.ColorUtils.tintWithAlpha(
        Kirigami.Theme.backgroundColor, Kirigami.Theme.textColor, 0.14)

    /** Capa de estado al pasar el cursor o pulsar (8 % y 12 % de surfaceText). */
    readonly property color stateHover: Kirigami.ColorUtils.tintWithAlpha(
        Kirigami.Theme.backgroundColor, Kirigami.Theme.textColor, 0.08)
    readonly property color statePressed: Kirigami.ColorUtils.tintWithAlpha(
        Kirigami.Theme.backgroundColor, Kirigami.Theme.textColor, 0.12)

    /** Opacidad de los elementos deshabilitados en Material 3. */
    readonly property real disabledOpacity: 0.38

    /** Cuadrícula de 8 dp; 4 dp solo para ajustes finos. */
    readonly property real space4: 4
    readonly property real space8: 8
    readonly property real space16: 16
    readonly property real space24: 24
    readonly property real space32: 32

    /** Altura estándar de botones de icono/texto (40 dp = 5 × 8). */
    readonly property real controlHeight: 40

    /**
     * Escala tipográfica de Material 3: Display, Headline, Title, Body y Label.
     * Los tamaños se derivan de la fuente del tema para respetar la
     * accesibilidad y el escalado de KDE. `labelLarge` es la variante de Label
     * para números de día y botones; `display` queda reservado para títulos
     * grandes, por lo que no se usa en este popup compacto.
     */
    readonly property real baseFontSize: Kirigami.Theme.defaultFont.pixelSize
    readonly property string fontFamily: Kirigami.Theme.defaultFont.family

    readonly property font display: Qt.font({
        family: fontFamily,
        pixelSize: Math.round(baseFontSize * 3.2),
        weight: Font.Normal
    })
    readonly property font headline: Qt.font({
        family: fontFamily,
        pixelSize: Math.round(baseFontSize * 1.9),
        weight: Font.Medium
    })
    readonly property font title: Qt.font({
        family: fontFamily,
        pixelSize: Math.round(baseFontSize * 1.4),
        weight: Font.Medium
    })
    readonly property font body: Qt.font({
        family: fontFamily,
        pixelSize: Math.round(baseFontSize * 1.05),
        weight: Font.Normal
    })
    readonly property font label: Qt.font({
        family: fontFamily,
        pixelSize: Math.round(baseFontSize * 0.9),
        weight: Font.Medium,
        letterSpacing: 0.5
    })
    readonly property font labelLarge: Qt.font({
        family: fontFamily,
        pixelSize: Math.round(baseFontSize * 1.05),
        weight: Font.Medium,
        letterSpacing: 0.2
    })
}
