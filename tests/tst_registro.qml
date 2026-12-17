/*
 * Pruebas del módulo puro de registro de fuentes (sin red ni QML visual).
 */

import QtQuick
import QtTest
import "../contents/js/registro.js" as Registro

TestCase {
    name: "RegistroFuentes"
    when: windowShown

    function test_01_migra_urls_antiguas() {
        const fuentes = Registro.fuentesExternas(
                    "", "https://a.example/uno.ics\nhttps://b.example/dos.ics\n"
                    + "https://a.example/uno.ics");
        compare(fuentes.length, 2, "dos fuentes únicas");
        compare(fuentes[0].prioridad, 50, "prioridad inicial");
        compare(fuentes[0].habilitada, true, "activa por defecto");
    }

    function test_02_registro_es_autoritario_y_filtra_activas() {
        const registro = Registro.leer("");
        registro.externas = [
            { id: "a", nombre: "A", url: "https://a.example/a.ics",
              habilitada: true, prioridad: 80 },
            { id: "b", nombre: "B", url: "https://b.example/b.ics",
              habilitada: false, prioridad: 30 }
        ];
        const texto = Registro.serializar(registro);
        const activas = Registro.urlsExternasActivas(texto,
                                 "https://antigua.example/cal.ics");
        compare(activas, ["https://a.example/a.ics"],
                "solo las activas, sin recurrir a la lista antigua");
    }

    function test_03_ajustes_de_calendarios_propios() {
        const propios = [
            { id: "mx-historia", nombre: "Historia", habilitada: true, prioridad: 80 },
            { id: "mx-fiestas", nombre: "Fiestas", habilitada: true, prioridad: 60 }
        ];
        const texto = Registro.ajustarPropia("", "mx-historia",
                                             { habilitada: false, prioridad: 95 });
        const ajustados = Registro.aplicarAjustesPropias(propios, texto);
        compare(ajustados[0].habilitada, false, "la fuente propia se deshabilita");
        compare(ajustados[0].prioridad, 95, "la prioridad propia se respeta");
        compare(ajustados[1].habilitada, true, "las demás no cambian");
    }

    function test_04_categoria_desconocida_no_se_inventa() {
        const registro = Registro.leer("");
        registro.externas = [{ url: "https://a.example/a.ics",
                               categoria: "inventada", prioridad: 10 }];
        const fuentes = Registro.fuentesExternas(Registro.serializar(registro), "");
        compare(fuentes.length, 1, "la fuente se conserva");
        compare(fuentes[0].categoria, "", "la categoría inválida queda automática");
    }
}
