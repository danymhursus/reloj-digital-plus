/*
 * Página de configuración: apoyo voluntario mediante PayPal.
 *
 * El «Acerca de» del widget lo pone Plasma a partir de metadata.json; esta
 * página no repite autoría, licencia ni versión. No procesa pagos: solo abre
 * PayPal.Me en el navegador predeterminado y ofrece copiar el enlace si el
 * navegador no se puede abrir.
 */

import QtQuick
import QtQuick.Controls as QQC
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import "../../js/paypal.js" as PayPal

ConfigPageScroll {
    id: pagina

    readonly property string monedaActual: "MXN"
    readonly property var niveles: ["libre", "50", "100", "200"]
    readonly property real maxContentWidth: Kirigami.Units.gridUnit * 36
    readonly property string repositorioUrl: "https://github.com/danymhursus/reloj-digital-plus"
    readonly property string incidenciasUrl: repositorioUrl + "/issues/new"
    readonly property string contribuirUrl: repositorioUrl + "/blob/main/README.md#desarrollo"

    /**
     * Permite inyectar un abridor en las pruebas. En producción queda a null y
     * se usa Qt.openUrlExternally.
     */
    property var abridor: null

    /** "libre", "50", "100" o "200". */
    property string nivelSeleccionado: "libre"

    /** Estado de la última apertura; nunca se usa como confirmación de pago. */
    property bool errorApertura: false
    property bool enlaceCopiado: false
    property string enlacePendiente: ""

    readonly property real tarjetaAncho: Math.max(
        Kirigami.Units.gridUnit * 7,
        Math.min(Kirigami.Units.gridUnit * 10,
                 (flujoTarjetas.width - 3 * flujoTarjetas.spacing) / 4))
    readonly property real tarjetaAlto: Kirigami.Units.gridUnit * 7

    Component.onCompleted: seleccionarNivel(nivelSeleccionado)

    function abrirEnNavegador(url) {
        if (abridor !== null)
            return !!abridor(url)
        return !!Qt.openUrlExternally(url)
    }

    function seleccionarNivel(nivel) {
        const clave = (nivel === null || nivel === undefined) ? "libre" : String(nivel)
        if (niveles.indexOf(clave) < 0)
            return false
        nivelSeleccionado = clave
        tarjetaLibre.checked = clave === "libre"
        tarjeta50.checked = clave === "50"
        tarjeta100.checked = clave === "100"
        tarjeta200.checked = clave === "200"
        errorApertura = false
        enlaceCopiado = false
        enlacePendiente = ""
        return true
    }

    function abrirEnlace(url) {
        if (!url || String(url).indexOf("https://") !== 0)
            return false
        enlacePendiente = String(url)
        enlaceCopiado = false
        errorApertura = !abrirEnNavegador(enlacePendiente)
        return !errorApertura
    }

    function abrirAporte(importe, moneda) {
        const divisa = (moneda === null || moneda === undefined)
                ? monedaActual : moneda
        const url = PayPal.urlAporte(importe, divisa)
        if (url.length === 0) {
            errorApertura = false
            enlaceCopiado = false
            enlacePendiente = ""
            return false
        }
        return abrirEnlace(url)
    }

    function apoyar() {
        if (nivelSeleccionado === "libre")
            return abrirAporte(null, monedaActual)
        return abrirAporte(Number(nivelSeleccionado), monedaActual)
    }

    function abrirRepositorio() {
        return abrirEnlace(repositorioUrl)
    }

    function abrirIncidencias() {
        return abrirEnlace(incidenciasUrl)
    }

    function abrirContribuir() {
        return abrirEnlace(contribuirUrl)
    }

    function copiarEnlace() {
        if (enlacePendiente.length === 0)
            return false
        portapapeles.text = enlacePendiente
        portapapeles.selectAll()
        portapapeles.copy()
        enlaceCopiado = true
        return true
    }

    RowLayout {
        Layout.fillWidth: true
        spacing: Kirigami.Units.largeSpacing

        Kirigami.Icon {
            source: "chronometer"
            implicitWidth: Kirigami.Units.iconSizes.huge
            implicitHeight: Kirigami.Units.iconSizes.huge
            Layout.alignment: Qt.AlignTop
            Accessible.ignored: true
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: Kirigami.Units.smallSpacing

            Kirigami.Heading {
                objectName: "tituloApoyo"
                Layout.fillWidth: true
                level: 2
                text: i18n("Apoya Reloj Digital+")
                wrapMode: Text.WordWrap
            }

            QQC.Label {
                objectName: "subtituloApoyo"
                Layout.fillWidth: true
                wrapMode: Text.WordWrap
                textFormat: Text.PlainText
                font: Kirigami.Theme.smallFont
                opacity: 0.8
                text: i18n("Software libre creado para la comunidad KDE.")
            }
        }
    }

    ColumnLayout {
        Layout.fillWidth: true
        Layout.maximumWidth: pagina.maxContentWidth
        spacing: Kirigami.Units.smallSpacing

        QQC.Label {
            Layout.fillWidth: true
            wrapMode: Text.WordWrap
            textFormat: Text.PlainText
            text: i18n("Reloj Digital+ es un proyecto independiente, gratuito y de código abierto, diseñado para mejorar la experiencia de los usuarios de KDE Plasma.")
        }

        QQC.Label {
            Layout.fillWidth: true
            wrapMode: Text.WordWrap
            textFormat: Text.PlainText
            text: i18n("Si disfrutas utilizando este widget, puedes apoyar voluntariamente su desarrollo mediante una aportación. Tu contribución ayuda a mantener el proyecto, corregir errores, realizar pruebas e incorporar nuevas funcionalidades.")
        }

        QQC.Label {
            Layout.fillWidth: true
            wrapMode: Text.WordWrap
            textFormat: Text.PlainText
            text: i18n("Todas las funcionalidades seguirán siendo gratuitas, independientemente de que realices una aportación.")
        }

        QQC.Label {
            Layout.fillWidth: true
            wrapMode: Text.WordWrap
            textFormat: Text.PlainText
            text: i18n("Gracias por formar parte de este proyecto.")
        }
    }

    ConfigSection {
        text: i18n("Cantidades sugeridas")
    }

    Flow {
        id: flujoTarjetas
        objectName: "flujoTarjetas"
        Layout.fillWidth: true
        spacing: Kirigami.Units.largeSpacing

        TarjetaAporte {
            id: tarjeta50
            objectName: "tarjeta50"
            nivel: "50"
            importe: "50"
            titulo: i18n("Invítame un café")
            width: pagina.tarjetaAncho
            height: pagina.tarjetaAlto
            onClicked: pagina.seleccionarNivel("50")
        }

        TarjetaAporte {
            id: tarjeta100
            objectName: "tarjeta100"
            nivel: "100"
            importe: "100"
            titulo: i18n("Apoya el desarrollo")
            width: pagina.tarjetaAncho
            height: pagina.tarjetaAlto
            onClicked: pagina.seleccionarNivel("100")
        }

        TarjetaAporte {
            id: tarjeta200
            objectName: "tarjeta200"
            nivel: "200"
            importe: "200"
            titulo: i18n("Impulsa el proyecto")
            width: pagina.tarjetaAncho
            height: pagina.tarjetaAlto
            onClicked: pagina.seleccionarNivel("200")
        }

        TarjetaAporte {
            id: tarjetaLibre
            objectName: "tarjetaLibre"
            nivel: "libre"
            titulo: i18n("El importe se indica en PayPal")
            width: pagina.tarjetaAncho
            height: pagina.tarjetaAlto
            onClicked: pagina.seleccionarNivel("libre")
        }
    }

    QQC.Button {
        objectName: "botonApoyar"
        Layout.fillWidth: true
        Layout.maximumWidth: pagina.maxContentWidth
        Layout.preferredHeight: Kirigami.Units.gridUnit * 2.5
        text: i18n("Apoyar mediante PayPal")
        icon.name: "internet-web-browser"
        display: QQC.AbstractButton.TextBesideIcon
        highlighted: true
        Accessible.description: i18n("Abre PayPal en el navegador predeterminado con la cantidad seleccionada.")
        onClicked: pagina.apoyar()
    }

    ColumnLayout {
        objectName: "bloqueErrorApertura"
        Layout.fillWidth: true
        Layout.maximumWidth: pagina.maxContentWidth
        spacing: Kirigami.Units.smallSpacing
        visible: pagina.errorApertura || pagina.enlaceCopiado

        QQC.Label {
            objectName: "mensajeErrorApertura"
            Layout.fillWidth: true
            visible: pagina.errorApertura
            wrapMode: Text.WordWrap
            textFormat: Text.PlainText
            color: Kirigami.Theme.negativeTextColor
            text: i18n("No se pudo abrir el navegador. Puedes copiar el enlace y abrirlo manualmente.")
        }

        QQC.Button {
            objectName: "botonCopiarEnlace"
            visible: pagina.errorApertura && pagina.enlacePendiente.length > 0
            text: i18n("Copiar enlace")
            icon.name: "edit-copy"
            display: QQC.AbstractButton.TextBesideIcon
            onClicked: pagina.copiarEnlace()
        }

        QQC.Label {
            objectName: "mensajeEnlaceCopiado"
            visible: pagina.enlaceCopiado
            text: i18n("Enlace copiado al portapapeles.")
            font: Kirigami.Theme.smallFont
            opacity: 0.8
        }
    }

    RowLayout {
        Layout.fillWidth: true
        Layout.maximumWidth: pagina.maxContentWidth
        spacing: Kirigami.Units.largeSpacing

        Kirigami.Icon {
            source: "security-high"
            implicitWidth: Kirigami.Units.iconSizes.smallMedium
            implicitHeight: Kirigami.Units.iconSizes.smallMedium
            Layout.alignment: Qt.AlignTop
            Accessible.ignored: true
        }

        QQC.Label {
            objectName: "avisoSeguridad"
            Layout.fillWidth: true
            wrapMode: Text.WordWrap
            textFormat: Text.PlainText
            font: Kirigami.Theme.smallFont
            opacity: 0.8
            text: i18n("Los pagos se procesan externamente mediante PayPal. Reloj Digital+ no recopila ni almacena información financiera.")
        }
    }

    ConfigSection {
        text: i18n("Otras formas de colaborar")
    }

    ColumnLayout {
        Layout.fillWidth: true
        Layout.maximumWidth: pagina.maxContentWidth
        spacing: Kirigami.Units.smallSpacing

        QQC.Button {
            objectName: "accionRepositorio"
            Layout.fillWidth: true
            flat: true
            text: i18n("Visitar el repositorio de GitHub")
            icon.name: "internet-web-browser"
            display: QQC.AbstractButton.TextBesideIcon
            onClicked: pagina.abrirRepositorio()
        }

        QQC.Button {
            objectName: "accionErrores"
            Layout.fillWidth: true
            flat: true
            text: i18n("Reportar errores")
            icon.name: "tools-report-bug"
            display: QQC.AbstractButton.TextBesideIcon
            onClicked: pagina.abrirIncidencias()
        }

        QQC.Button {
            objectName: "accionMejoras"
            Layout.fillWidth: true
            flat: true
            text: i18n("Proponer mejoras")
            icon.name: "document-edit"
            display: QQC.AbstractButton.TextBesideIcon
            onClicked: pagina.abrirIncidencias()
        }

        QQC.Button {
            objectName: "accionContribuir"
            Layout.fillWidth: true
            flat: true
            text: i18n("Contribuir al código")
            icon.name: "applications-development"
            display: QQC.AbstractButton.TextBesideIcon
            onClicked: pagina.abrirContribuir()
        }

        QQC.Button {
            objectName: "accionEstrella"
            Layout.fillWidth: true
            flat: true
            text: i18n("Dar una estrella al repositorio")
            icon.name: "favorite"
            display: QQC.AbstractButton.TextBesideIcon
            onClicked: pagina.abrirRepositorio()
        }
    }

    QQC.Label {
        Layout.fillWidth: true
        Layout.maximumWidth: pagina.maxContentWidth
        wrapMode: Text.WordWrap
        textFormat: Text.PlainText
        font: Kirigami.Theme.smallFont
        opacity: 0.8
        text: i18n("La autoría y la licencia están en la página «Acerca de».")
    }

    TextEdit {
        id: portapapeles
        visible: false
        width: 1
        height: 1
    }
}
