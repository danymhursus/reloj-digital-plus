/*
 * Textos del tooltip del reloj, al estilo del reloj digital de KDE:
 *
 *   - línea principal : la hora con la zona horaria (y con segundos)
 *   - línea secundaria: la fecha completa y las pistas de lo que hace cada botón
 *
 * Tiene su propio temporizador de un segundo porque el tooltip muestra los
 * segundos en vivo aunque el reloj del panel no los muestre.
 *
 * La integración con la aplicación de calendario/correo de KDE
 * (org.kde.plasma.private.digitalclock) es API privada, así que se carga de
 * forma tolerante a fallos: si algún día desaparece, el reloj sigue funcionando
 * sin la acción de clic central.
 */

import QtQuick

QtObject {
    id: info

    property var cfg

    property date ahora: new Date()

    /** El tooltip cuenta segundos siempre, independientemente del reloj. */
    property Timer actualizador: Timer {
        interval: 1000
        running: true
        repeat: true
        onTriggered: info.ahora = new Date()
    }

    readonly property string nombreLocale: {
        const usarSistema = !info.cfg || info.cfg.useSystemLocale !== false;
        const configurado = info.cfg ? String(info.cfg.localeName || "").trim() : "";
        return (!usarSistema && configurado.length > 0) ? configurado : Qt.locale().name;
    }

    readonly property var loc: Qt.locale(info.nombreLocale)

    /** Objeto con la integración del calendario, o null si no está disponible. */
    property var integracion: null

    Component.onCompleted: {
        try {
            info.integracion = Qt.createQmlObject(
                'import QtQml\n'
                + 'import org.kde.plasma.private.digitalclock as DC\n'
                + 'QtObject {\n'
                + '    readonly property bool instalado: DC.ApplicationIntegration.calendarInstalled\n'
                + '    readonly property string nombre: DC.ApplicationIntegration.calendarApplicationName\n'
                + '    function abrir() { DC.ApplicationIntegration.launchCalendar(); }\n'
                + '}\n', info, "integracionCalendario");
        } catch (e) {
            console.warn("Reloj Digital+: sin integración con el calendario de KDE (" + e + ")");
        }
    }

    readonly property bool calendarioInstalado: info.integracion !== null && info.integracion.instalado
    readonly property string nombreCalendario: info.integracion !== null ? info.integracion.nombre : ""

    /** Clic central: abrir la aplicación de calendario, si la hay. */
    function abrirCalendario() {
        if (info.integracion !== null)
            info.integracion.abrir();
    }

    /** Hora con zona horaria, como el tooltip del reloj de KDE. */
    readonly property string textoPrincipal: info.loc.toString(info.ahora, info.loc.timeFormat(Locale.LongFormat))

    /**
     * Fecha completa más las pistas de los botones.
     * Ojo: en texto plano. Con RichText el tooltip de Plasma mostraba las
     * etiquetas <div> tal cual, así que aquí no se usa HTML.
     */
    readonly property string textoSecundario: {
        const fecha = info.loc.toString(info.ahora, info.loc.dateFormat(Locale.LongFormat));
        const pistas = [i18n("Clic: calendario")];
        if (info.calendarioInstalado)
            pistas.push(i18n("Clic central: abrir %1", info.nombreCalendario));
        return fecha + "\n" + pistas.join(" · ");
    }
}
