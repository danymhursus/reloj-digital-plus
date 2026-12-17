/*
 * Contenedor común de las páginas de configuración.
 *
 * Es una página nativa de Kirigami con desplazamiento, cabecera y fondo del
 * tema. Plasma pasa el título de la categoría a la página y ella lo muestra en
 * su cabecera; el contenido de cada página se coloca en el ColumnLayout
 * interior con un margen exterior homogéneo.
 */

import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import "../lib"

Kirigami.ScrollablePage {
    id: raiz

    /** Los hijos de la página van al ColumnLayout interior. */
    default property alias contenidoDatos: contenido.data

    /** Separación entre bloques principales de la página. */
    property real contentSpacing: estilo.pageSpacing

    /** Margen exterior de la página. */
    property real contentMargin: estilo.pageMargin

    leftPadding: contentMargin
    rightPadding: contentMargin
    topPadding: contentMargin
    bottomPadding: contentMargin

    ColumnLayout {
        id: contenido
        spacing: raiz.contentSpacing
    }

    ConfigStyle {
        id: estilo
    }
}
