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

    /** Contenedor tonal para tarjetas, como el panel de detalles. */
    readonly property color surfaceContainerLow: Kirigami.ColorUtils.tintWithAlpha(
        Kirigami.Theme.backgroundColor, Kirigami.Theme.textColor, 0.04)

    /** Borde sutil de los contenedores. */
    readonly property color outlineVariant: Kirigami.ColorUtils.linearInterpolation(
        Kirigami.Theme.backgroundColor, Kirigami.Theme.textColor, 0.16)

    /** Capa de estado al pasar el cursor o pulsar (8 % y 12 % de surfaceText). */
    readonly property color stateHover: Kirigami.ColorUtils.tintWithAlpha(
        Kirigami.Theme.backgroundColor, Kirigami.Theme.textColor, 0.08)
    readonly property color statePressed: Kirigami.ColorUtils.tintWithAlpha(
        Kirigami.Theme.backgroundColor, Kirigami.Theme.textColor, 0.12)

    /** Opacidad de los elementos deshabilitados en Material 3. */
    readonly property real disabledOpacity: 0.38
}
