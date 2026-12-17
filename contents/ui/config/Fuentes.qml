/*
 * Página de configuración: origen de los calendarios y las efemérides.
 *
 * Las URLs externas ya no se editan como un bloque de texto: se administran
 * como fuentes con nombre, categoría, prioridad, estado y última actualización.
 * `externalCalendarUrls` se conserva solo como compatibilidad y se migra de
 * forma idempotente al registro nuevo.
 */

import QtQuick
import QtQuick.Controls as QQC
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import ".."
import "../../js/registro.js" as Registro
import "../../js/calendariosPropios.js" as Propios

ConfigPageScroll {
    id: pagina

    property alias cfg_usarCalendariosAutomaticos: automaticos.checked
    property alias cfg_mostrarFasesLunares: fasesLunares.checked
    property string cfg_externalCalendarUrls: ""
    property string cfg_fuentesCalendario: ""

    /** Se incrementa para que la vista vuelva a consultar la caché. */
    property int refresco: 0

    /** Instantánea de la caché: { url: { actualizado } | null }. */
    property var estadosExternos: ({})

    /** Calendarios de festivos por país (para el desplegable y sus URLs). */
    CalendariosPais {
        id: paises
    }

    CacheCalendarios {
        id: cacheFuentes
        nombre: "relojplus-calendarios"
    }

    /** Solo se usa cuando el usuario pide actualizar una fuente. */
    CalendarioExterno {
        id: actualizador
        visible: false
        urls: []
    }

    Timer {
        id: forzarActualizacionFuente
        interval: 150
        repeat: false
        onTriggered: actualizador.forzarActualizacion()
    }

    Timer {
        interval: 2000
        repeat: true
        running: pagina.visible
        onTriggered: pagina._refrescarEstados()
    }

    readonly property var codigosPais: ["MX", "US", "ES", "DE", "FR", "IT", "PT", "BR",
                                        "GB", "NL", "PL", "RU", "JP", "IN", "CA"]
    readonly property var nombresPais: ["México", "Estados Unidos", "España", "Alemania",
                                        "Francia", "Italia", "Portugal", "Brasil",
                                        "Reino Unido", "Países Bajos", "Polonia",
                                        "Rusia", "Japón", "India", "Canadá"]

    readonly property var categoriasValores: [
        "", "festivos_oficiales", "conmemoraciones", "celebraciones_culturales",
        "celebraciones_religiosas", "fechas_internacionales",
        "efemerides_historicas", "fases_lunares", "estaciones",
        "eventos_astronomicos", "eventos_personales", "otros"
    ]
    readonly property var categoriasTextos: [
        i18n("Automática (según el contenido)"), i18n("Festivos oficiales"),
        i18n("Conmemoraciones nacionales"), i18n("Celebraciones culturales"),
        i18n("Celebraciones religiosas"), i18n("Fechas internacionales"),
        i18n("Efemérides históricas"), i18n("Fases lunares"),
        i18n("Equinoccios y solsticios"), i18n("Eventos astronómicos"),
        i18n("Eventos personales"), i18n("Otras efemérides")
    ]

    readonly property var fuentesExternas: Registro.fuentesExternas(
                                               cfg_fuentesCalendario,
                                               cfg_externalCalendarUrls)
    readonly property var fuentesPropias: Registro.aplicarAjustesPropias(
                                             Propios.calendarios,
                                             cfg_fuentesCalendario)

    Component.onCompleted: {
        pagina._migrarSiHaceFalta();
        pagina._refrescarEstados();
    }
    onCfg_externalCalendarUrlsChanged: pagina._migrarSiHaceFalta()

    function _migrarSiHaceFalta() {
        if (String(cfg_fuentesCalendario || "").trim().length > 0)
            return;
        if (String(cfg_externalCalendarUrls || "").trim().length === 0)
            return;
        const registro = Registro.leer("");
        registro.externas = Registro.migrarExternas(cfg_externalCalendarUrls);
        pagina._guardarRegistro(registro);
    }

    function _guardarRegistro(registro) {
        cfg_fuentesCalendario = Registro.serializar(registro);
        pagina._sincronizarLegacy();
    }

    function _sincronizarLegacy() {
        const urls = Registro.urlsExternasActivas(cfg_fuentesCalendario, "");
        cfg_externalCalendarUrls = urls.join("\n");
    }

    /** Lee la caché fuera de las uniones para no provocar reentradas de QML. */
    function _refrescarEstados() {
        const mapa = {};
        const todas = [];
        for (let i = 0; i < pagina.fuentesExternas.length; ++i)
            todas.push(pagina.fuentesExternas[i]);
        for (let i = 0; i < pagina.fuentesPropias.length; ++i)
            todas.push(pagina.fuentesPropias[i]);
        for (let i = 0; i < todas.length; ++i) {
            const fuente = todas[i];
            const url = String(fuente.url || "");
            if (url.length === 0 || String(fuente.texto || "").length > 0)
                continue;
            if (Object.prototype.hasOwnProperty.call(mapa, url))
                continue;
            const datos = cacheFuentes.leer(url);
            mapa[url] = datos && datos.texto
                        ? { actualizado: Number(datos.actualizado) || 0 } : null;
        }
        estadosExternos = mapa;
        refresco += 1;
    }

    function textoCategoria(valor) {
        const indice = pagina.categoriasValores.indexOf(String(valor || ""));
        return indice >= 0 ? pagina.categoriasTextos[indice] : pagina.categoriasTextos[0];
    }

    function indiceCategoria(valor) {
        const indice = pagina.categoriasValores.indexOf(String(valor || ""));
        return indice >= 0 ? indice : 0;
    }

    function _nuevoIdExterna(registro) {
        let id = "ext-" + Date.now().toString(36) + "-" + registro.externas.length;
        let sufijo = 0;
        while (registro.externas.some(function (fuente) { return fuente.id === id; }))
            id = "ext-" + Date.now().toString(36) + "-" + registro.externas.length + "-" + (++sufijo);
        return id;
    }

    function anadirUrlsExternas(urls, nombreBase) {
        pagina._migrarSiHaceFalta();
        const registro = Registro.leer(cfg_fuentesCalendario);
        for (let i = 0; i < urls.length; ++i) {
            const url = String(urls[i] || "").trim();
            if (url.length === 0)
                continue;
            let existe = false;
            for (let j = 0; j < registro.externas.length; ++j) {
                if (registro.externas[j].url === url) {
                    existe = true;
                    break;
                }
            }
            if (existe)
                continue;
            registro.externas.push({
                id: pagina._nuevoIdExterna(registro),
                nombre: urls.length > 1
                        ? nombreBase + " " + (i + 1) : nombreBase,
                url: url,
                categoria: "",
                habilitada: true,
                prioridad: 50,
                actualizacionHoras: 24
            });
        }
        pagina._guardarRegistro(registro);
    }

    function anadirPais(codigo) {
        const indice = pagina.codigosPais.indexOf(codigo);
        const nombre = indice >= 0 ? pagina.nombresPais[indice] : codigo;
        const urls = paises.urlsDeCodigo(codigo, String(Qt.locale().name).split("_")[0]);
        pagina.anadirUrlsExternas(urls, i18n("Festivos de %1", nombre));
    }

    function alternarExterna(id, activar) {
        const registro = Registro.leer(cfg_fuentesCalendario);
        for (let i = 0; i < registro.externas.length; ++i) {
            if (registro.externas[i].id === id) {
                registro.externas[i].habilitada = activar === true;
                break;
            }
        }
        pagina._guardarRegistro(registro);
    }

    function cambiarPrioridadExterna(id, prioridad) {
        const registro = Registro.leer(cfg_fuentesCalendario);
        for (let i = 0; i < registro.externas.length; ++i) {
            if (registro.externas[i].id === id) {
                registro.externas[i].prioridad = Number(prioridad) || 0;
                break;
            }
        }
        pagina._guardarRegistro(registro);
    }

    function eliminarExterna(id) {
        const registro = Registro.leer(cfg_fuentesCalendario);
        const lista = [];
        for (let i = 0; i < registro.externas.length; ++i) {
            if (registro.externas[i].id !== id)
                lista.push(registro.externas[i]);
        }
        registro.externas = lista;
        pagina._guardarRegistro(registro);
    }

    function ajustarPropia(id, cambios) {
        cfg_fuentesCalendario = Registro.ajustarPropia(cfg_fuentesCalendario, id, cambios);
        pagina._sincronizarLegacy();
    }

    function estadoFuente(fuente) {
        const marca = pagina.refresco;
        if (!fuente)
            return "";
        if (fuente.habilitada === false)
            return i18n("Deshabilitada");
        if (String(fuente.texto || "").length > 0)
            return i18n("Incluido en el paquete");
        if (String(fuente.url || "").length === 0)
            return i18n("Incluido en el paquete");
        const datos = pagina.estadosExternos[fuente.url];
        return datos
               ? i18n("Con datos en caché") : i18n("Sin datos en caché");
    }

    function ultimaActualizacion(fuente) {
        const marca = pagina.refresco;
        if (!fuente || String(fuente.texto || "").length > 0
                || String(fuente.url || "").length === 0)
            return "—";
        const datos = pagina.estadosExternos[fuente.url];
        if (!datos || !datos.actualizado)
            return "—";
        return Qt.formatDateTime(new Date(Number(datos.actualizado)),
                                 "dd/MM/yyyy HH:mm");
    }

    function actualizarFuente(fuente) {
        if (!fuente || String(fuente.url || "").length === 0)
            return;
        actualizador.urls = [fuente.url];
        forzarActualizacionFuente.restart();
    }

    function abrirNuevaFuente() {
        dialogo.fuenteId = "";
        campoNombre.text = "";
        campoUrl.text = "";
        campoCategoria.currentIndex = 0;
        campoPrioridad.value = 50;
        campoActualizacion.value = 24;
        campoHabilitada.checked = true;
        errorDialogo.text = "";
        dialogo.title = i18n("Añadir calendario externo");
        dialogo.open();
    }

    function abrirEdicionFuente(fuente) {
        dialogo.fuenteId = fuente.id;
        campoNombre.text = fuente.nombre;
        campoUrl.text = fuente.url;
        campoCategoria.currentIndex = pagina.indiceCategoria(fuente.categoria);
        campoPrioridad.value = Number(fuente.prioridad) || 0;
        campoActualizacion.value = Number(fuente.actualizacionHoras) || 0;
        campoHabilitada.checked = fuente.habilitada !== false;
        errorDialogo.text = "";
        dialogo.title = i18n("Editar calendario externo");
        dialogo.open();
    }

    function guardarDialogo() {
        const url = campoUrl.text.trim();
        if (!Registro.esUrlValida(url)) {
            errorDialogo.text = i18n("La URL debe empezar por http:// o https:// e incluir un servidor.");
            return;
        }
        const registro = Registro.leer(cfg_fuentesCalendario);
        const ficha = {
            id: dialogo.fuenteId,
            nombre: campoNombre.text.trim() || url,
            url: url,
            categoria: pagina.categoriasValores[campoCategoria.currentIndex],
            habilitada: campoHabilitada.checked,
            prioridad: campoPrioridad.value,
            actualizacionHoras: campoActualizacion.value
        };
        if (ficha.id.length === 0)
            ficha.id = pagina._nuevoIdExterna(registro);
        let encontrada = false;
        for (let i = 0; i < registro.externas.length; ++i) {
            if (registro.externas[i].id === ficha.id) {
                registro.externas[i] = ficha;
                encontrada = true;
                break;
            }
        }
        if (!encontrada)
            registro.externas.push(ficha);
        pagina._guardarRegistro(registro);
        dialogo.close();
    }

    ConfigPageIntro {
        description: i18n("Origen de los calendarios y las efemérides. Gestiona aquí las fuentes externas, su prioridad y su activación; los calendarios automáticos tienen sus propias casillas.")
    }

    Kirigami.FormLayout {
        Layout.fillWidth: true

        ConfigSection {
            first: true
            text: i18n("Fuentes del sistema")
        }

        QQC.Label {
            Layout.fillWidth: true
            Layout.maximumWidth: Kirigami.Units.gridUnit * 28
            wrapMode: Text.WordWrap
            opacity: 0.8
            font: Kirigami.Theme.smallFont
            text: i18n("Los festivos y conmemoraciones regionales de KDE se generan durante la instalación a partir de la región configurada en el sistema y se usan en ambos calendarios.")
        }

        ConfigSection {
            text: i18n("Calendarios automáticos")
        }

        QQC.CheckBox {
            id: automaticos
            text: i18n("Usar los festivos del país del sistema (%1)", Qt.locale().nativeTerritoryName)
        }

        QQC.CheckBox {
            id: fasesLunares
            text: i18n("Fases de la luna (Google Calendar)")
        }

        QQC.ComboBox {
            id: paisPreset

            Kirigami.FormData.label: i18n("Añadir los festivos de otro país:")
            Layout.preferredWidth: Kirigami.Units.gridUnit * 16
            model: [i18n("(ninguno)"), "México", "Estados Unidos", "España", "Alemania",
                    "Francia", "Italia", "Portugal", "Brasil", "Reino Unido",
                    "Países Bajos", "Polonia", "Rusia", "Japón", "India", "Canadá"]
            Accessible.name: i18n("Añadir los festivos de otro país")
            onActivated: function (indice) {
                if (indice > 0)
                    pagina.anadirPais(pagina.codigosPais[indice - 1]);
            }
        }

        ConfigSection {
            text: i18n("Calendarios externos")
        }

        QQC.Label {
            Layout.fillWidth: true
            Layout.maximumWidth: Kirigami.Units.gridUnit * 28
            wrapMode: Text.WordWrap
            opacity: 0.8
            font: Kirigami.Theme.smallFont
            text: i18n("Cada fuente se descarga de forma asíncrona, se valida y se guarda en caché. La categoría automática deja que el contenido decida; una categoría explícita se aplica a todos sus eventos.")
        }

        QQC.Label {
            Layout.fillWidth: true
            visible: pagina.fuentesExternas.length === 0
            text: i18n("No hay calendarios externos añadidos.")
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: Kirigami.Units.smallSpacing

            Repeater {
                model: pagina.fuentesExternas

                delegate: QQC.Frame {
                id: tarjeta
                required property var modelData
                Layout.fillWidth: true

                background: Rectangle {
                    color: Kirigami.Theme.alternateBackgroundColor
                    radius: 6
                }

                contentItem: ColumnLayout {
                    spacing: Kirigami.Units.smallSpacing

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: Kirigami.Units.smallSpacing

                        QQC.CheckBox {
                            checked: tarjeta.modelData.habilitada !== false
                            onToggled: pagina.alternarExterna(tarjeta.modelData.id, checked)
                            Accessible.name: i18n("Activar %1", tarjeta.modelData.nombre)
                        }

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 0

                            QQC.Label {
                                Layout.fillWidth: true
                                elide: Text.ElideRight
                                font.bold: true
                                text: tarjeta.modelData.nombre
                            }

                            QQC.Label {
                                Layout.fillWidth: true
                                elide: Text.ElideRight
                                opacity: 0.75
                                font: Kirigami.Theme.smallFont
                                text: tarjeta.modelData.url
                            }
                        }

                        QQC.SpinBox {
                            from: 0
                            to: 100
                            value: Number(tarjeta.modelData.prioridad) || 0
                            Accessible.name: i18n("Prioridad de %1", tarjeta.modelData.nombre)
                            onValueModified: pagina.cambiarPrioridadExterna(tarjeta.modelData.id, value)
                        }

                        QQC.Button {
                            text: i18n("Actualizar")
                            enabled: tarjeta.modelData.habilitada !== false
                            onClicked: pagina.actualizarFuente(tarjeta.modelData)
                        }

                        QQC.Button {
                            text: i18n("Editar")
                            onClicked: pagina.abrirEdicionFuente(tarjeta.modelData)
                        }

                        QQC.Button {
                            text: i18n("Eliminar")
                            onClicked: pagina.eliminarExterna(tarjeta.modelData.id)
                        }
                    }

                    RowLayout {
                        Layout.leftMargin: Kirigami.Units.gridUnit * 1.8
                        spacing: Kirigami.Units.smallSpacing

                        QQC.Label {
                            text: pagina.textoCategoria(tarjeta.modelData.categoria)
                            font: Kirigami.Theme.smallFont
                        }

                        QQC.Label {
                            opacity: 0.75
                            font: Kirigami.Theme.smallFont
                            text: "· " + pagina.estadoFuente(tarjeta.modelData)
                                  + " · " + pagina.ultimaActualizacion(tarjeta.modelData)
                        }
                    }
                }
                }
            }
        }

        QQC.Button {
            text: i18n("Añadir calendario externo")
            onClicked: pagina.abrirNuevaFuente()
        }

        ConfigSection {
            text: i18n("Calendarios propios")
        }

        QQC.Label {
            Layout.fillWidth: true
            Layout.maximumWidth: Kirigami.Units.gridUnit * 28
            wrapMode: Text.WordWrap
            opacity: 0.8
            font: Kirigami.Theme.smallFont
            text: i18n("Los calendarios propios se incorporan desde calendarios/manifiesto.json. Aquí puedes habilitarlos y ajustar su prioridad; su nombre y su categoría salen del manifiesto.")
        }

        QQC.Label {
            Layout.fillWidth: true
            visible: pagina.fuentesPropias.length === 0
            text: i18n("No hay calendarios propios instalados.")
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: Kirigami.Units.smallSpacing

            Repeater {
                model: pagina.fuentesPropias

                delegate: QQC.Frame {
                id: tarjetaPropia
                required property var modelData
                Layout.fillWidth: true

                background: Rectangle {
                    color: Kirigami.Theme.alternateBackgroundColor
                    radius: 6
                }

                contentItem: ColumnLayout {
                    spacing: Kirigami.Units.smallSpacing

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: Kirigami.Units.smallSpacing

                        QQC.CheckBox {
                            checked: tarjetaPropia.modelData.habilitada !== false
                            onToggled: pagina.ajustarPropia(tarjetaPropia.modelData.id,
                                                           { habilitada: checked })
                            Accessible.name: i18n("Activar %1", tarjetaPropia.modelData.nombre)
                        }

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 0

                            QQC.Label {
                                Layout.fillWidth: true
                                elide: Text.ElideRight
                                font.bold: true
                                text: tarjetaPropia.modelData.nombre
                            }

                            QQC.Label {
                                Layout.fillWidth: true
                                elide: Text.ElideRight
                                opacity: 0.75
                                font: Kirigami.Theme.smallFont
                                text: tarjetaPropia.modelData.version
                                      + (String(tarjetaPropia.modelData.licencia || "").length > 0
                                         ? " · " + tarjetaPropia.modelData.licencia : "")
                            }
                        }

                        QQC.SpinBox {
                            from: 0
                            to: 100
                            value: Number(tarjetaPropia.modelData.prioridad) || 0
                            Accessible.name: i18n("Prioridad de %1", tarjetaPropia.modelData.nombre)
                            onValueModified: pagina.ajustarPropia(
                                                 tarjetaPropia.modelData.id,
                                                 { prioridad: value })
                        }
                    }

                    RowLayout {
                        Layout.leftMargin: Kirigami.Units.gridUnit * 1.8
                        spacing: Kirigami.Units.smallSpacing

                        QQC.Label {
                            text: pagina.textoCategoria(tarjetaPropia.modelData.categoria)
                            font: Kirigami.Theme.smallFont
                        }

                        QQC.Label {
                            opacity: 0.75
                            font: Kirigami.Theme.smallFont
                            text: "· " + pagina.estadoFuente(tarjetaPropia.modelData)
                                  + " · " + pagina.ultimaActualizacion(tarjetaPropia.modelData)
                        }
                    }
                }
                }
            }
        }
    }

    QQC.Dialog {
        id: dialogo

        property string fuenteId: ""

        modal: true
        standardButtons: QQC.Dialog.NoButton
        x: parent ? (parent.width - width) / 2 : 0
        y: parent ? (parent.height - height) / 2 : 0
        width: Kirigami.Units.gridUnit * 34

        contentItem: ColumnLayout {
            spacing: Kirigami.Units.smallSpacing

            QQC.Label { text: i18n("Nombre") }
            QQC.TextField {
                id: campoNombre
                Layout.fillWidth: true
                placeholderText: i18n("Calendario de…")
            }

            QQC.Label { text: i18n("URL del ICS") }
            QQC.TextField {
                id: campoUrl
                Layout.fillWidth: true
                placeholderText: "https://…/basic.ics"
                inputMethodHints: Qt.ImhUrlCharactersOnly
            }

            QQC.Label { text: i18n("Categoría") }
            QQC.ComboBox {
                id: campoCategoria
                Layout.fillWidth: true
                model: pagina.categoriasTextos
            }

            RowLayout {
                spacing: Kirigami.Units.gridUnit

                ColumnLayout {
                    QQC.Label { text: i18n("Prioridad") }
                    QQC.SpinBox {
                        id: campoPrioridad
                        from: 0
                        to: 100
                    }
                }

                ColumnLayout {
                    QQC.Label { text: i18n("Actualizar cada (horas)") }
                    QQC.SpinBox {
                        id: campoActualizacion
                        from: 0
                        to: 8760
                    }
                }
            }

            QQC.CheckBox {
                id: campoHabilitada
                text: i18n("Fuente habilitada")
            }

            QQC.Label {
                id: errorDialogo
                Layout.fillWidth: true
                wrapMode: Text.WordWrap
                color: Kirigami.Theme.negativeTextColor
                font: Kirigami.Theme.smallFont
            }

            RowLayout {
                Layout.fillWidth: true

                Item { Layout.fillWidth: true }

                QQC.Button {
                    text: i18n("Cancelar")
                    onClicked: dialogo.close()
                }

                QQC.Button {
                    text: i18n("Guardar")
                    enabled: campoUrl.text.trim().length > 0
                    onClicked: pagina.guardarDialogo()
                }
            }
        }
    }
}
