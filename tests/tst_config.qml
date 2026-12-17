/*
 * Pruebas de las páginas de configuración.
 *
 *   QT_QPA_PLATFORM=offscreen /usr/lib/qt6/bin/qmltestrunner -input tests/tst_config.qml
 *
 * Cada página se carga de verdad, con un Loader. Hace falta: una página que
 * referencia un componente de otra carpeta sin el `import` correspondiente falla
 * al cargar, y en el diálogo de Plasma eso se ve como que la pestaña no muestra
 * nada y te deja en la anterior (que es justo lo que pasó con la de
 * calendarios). qmllint no lo detecta, porque no conoce las rutas del runtime.
 */

import QtQuick
import QtTest

TestCase {
    name: "Config"
    when: windowShown

    // qmltestrunner no define i18n fuera de Plasma; las páginas reales sí lo
    // tienen. Se usa un sustituto que rellena los marcadores %1, %2…
    function i18n(texto) {
        let resultado = String(texto);
        for (let i = 1; i < arguments.length; ++i)
            resultado = resultado.replace("%" + i, arguments[i]);
        return resultado;
    }

    readonly property var nombres: ["Hora y fecha", "Tipografía", "Apariencia", "Distribución",
                                    "Clima", "Calendario", "Eventos y efemérides",
                                    "Fuentes de calendarios", "Donaciones"]
    readonly property var cargadores: [cargaHoraFecha, cargaTipografia, cargaApariencia,
                                       cargaDistribucion, cargaClima, cargaCalendario,
                                       cargaEventos, cargaFuentes, cargaDonaciones]

    function test_01_todas_las_paginas_cargan() {
        for (let i = 0; i < cargadores.length; ++i) {
            const cargador = cargadores[i];
            tryCompare(cargador, "status", Loader.Ready, 5000,
                       "la página " + nombres[i] + " no carga");
            verify(cargador.item !== null,
                   "la página " + nombres[i] + " se ha quedado sin contenido");
            verify(cargador.item.flickable !== null && cargador.item.flickable !== undefined,
                   "la página " + nombres[i] + " debe tener su propia área de desplazamiento");
        }
    }

    Item {
        id: caja
        width: 400
        height: 300

        Loader { id: cargaHoraFecha; source: "../contents/ui/config/HoraFecha.qml" }
        Loader { id: cargaTipografia; source: "../contents/ui/config/Tipografia.qml" }
        Loader { id: cargaApariencia; source: "../contents/ui/config/Apariencia.qml" }
        Loader { id: cargaClima; source: "../contents/ui/config/Clima.qml" }
        Loader { id: cargaDistribucion; source: "../contents/ui/config/Distribucion.qml" }
        Loader { id: cargaCalendario; source: "../contents/ui/config/Calendario.qml" }
        Loader { id: cargaEventos; source: "../contents/ui/config/Eventos.qml" }
        Loader { id: cargaFuentes; source: "../contents/ui/config/Fuentes.qml" }
        Loader { id: cargaDonaciones; source: "../contents/ui/config/Donaciones.qml" }
    }
}
