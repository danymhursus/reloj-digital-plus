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

    readonly property var nombres: ["Tipografia", "Formato", "Estilo", "Calendarios", "Donaciones"]
    readonly property var cargadores: [cargaTipografia, cargaFormato, cargaEstilo, cargaCalendarios,
                                       cargaDonaciones]

    function test_01_todas_las_paginas_cargan() {
        for (let i = 0; i < cargadores.length; ++i) {
            const cargador = cargadores[i];
            tryCompare(cargador, "status", Loader.Ready, 5000,
                       "la página " + nombres[i] + " no carga");
            verify(cargador.item !== null,
                   "la página " + nombres[i] + " se ha quedado sin contenido");
        }
    }

    Item {
        id: caja
        width: 400
        height: 300

        Loader { id: cargaTipografia; source: "../contents/ui/config/Tipografia.qml" }
        Loader { id: cargaFormato; source: "../contents/ui/config/Formato.qml" }
        Loader { id: cargaEstilo; source: "../contents/ui/config/Estilo.qml" }
        Loader { id: cargaCalendarios; source: "../contents/ui/config/Calendarios.qml" }
        Loader { id: cargaDonaciones; source: "../contents/ui/config/Donaciones.qml" }
    }
}
