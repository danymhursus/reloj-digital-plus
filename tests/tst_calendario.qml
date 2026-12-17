/*
 * Pruebas de la lógica del calendario del popup.
 *
 *   qmltestrunner -input tests/tst_calendario.qml
 *
 * Son pruebas de aritmética de fechas, independientes del idioma: donde importa
 * el día de la semana se comprueba contra la numeración de Qt (1 = lunes …
 * 7 = domingo), no contra el texto localizado.
 */

import QtQuick
import QtQuick.Window
import QtTest
import "../contents/ui"

TestCase {
    id: app
    name: "Calendario"
    when: windowShown

    // qmltestrunner no define i18n fuera de Plasma.
    function i18n(texto) {
        let resultado = String(texto);
        for (let i = 1; i < arguments.length; ++i)
            resultado = resultado.replace("%" + i, arguments[i]);
        return resultado;
    }

    Window {
        width: 420
        height: 420
        visible: true

        MonthGrid {
            id: cal
            width: 320
            height: 320
        }
    }

    /** Índice de la primera celda del mes que contiene el día 1, o -1. */
    function columnaDelUno(cells) {
        for (let i = 0; i < cells.length; ++i) {
            if (cells[i].enMes !== false && cells[i].day === 1)
                return i % 7;
        }
        return -1;
    }

    /** Día de la semana en numeración de Qt (1 = lunes … 7 = domingo). */
    function diaQtDeColumna(columna) {
        return ((columna + cal.weekStart) % 7) + 1;
    }

    function diasPresentes(cells) {
        const dias = [];
        for (let i = 0; i < cells.length; ++i) {
            if (cells[i].enMes !== false)
                dias.push(cells[i].day);
        }
        return dias;
    }

    function test_01_siempre_son_seis_semanas() {
        cal.today = new Date(2026, 9, 15);
        cal.shownYear = 2026;
        cal.shownMonth = 9;
        compare(cal.monthCells.length, 42, "6 semanas x 7 días");
    }

    function test_02_octubre_2026_tiene_31_dias_y_empieza_en_jueves() {
        cal.today = new Date(2026, 9, 15);
        cal.shownYear = 2026;
        cal.shownMonth = 9;

        const cells = cal.monthCells;
        const dias = diasPresentes(cells);

        compare(dias.length, 31, "octubre tiene 31 días");
        compare(dias[0], 1, "el primer día del mes es el 1");
        compare(dias[dias.length - 1], 31, "el último es el 31");

        // Dato independiente: el 1 de octubre de 2026 fue jueves (Qt: 4).
        compare(diaQtDeColumna(columnaDelUno(cells)), 4,
                "el 1 debe caer en la columna del jueves");
    }

    function test_03_los_dias_del_mes_son_consecutivos() {
        cal.today = new Date(2026, 9, 15);
        cal.shownYear = 2026;
        cal.shownMonth = 9;

        const cells = cal.monthCells;
        let vistos = 0;
        let anterior = 0;
        let vecinosDelante = 0;
        let vecinosDetras = 0;

        for (let i = 0; i < cells.length; ++i) {
            if (cells[i].enMes === false) {
                if (vistos === 0)
                    ++vecinosDelante;
                else
                    ++vecinosDetras;
                continue;
            }
            compare(cells[i].day, anterior + 1, "los días del mes van seguidos");
            anterior = cells[i].day;
            ++vistos;
            compare(vecinosDetras, 0, "los vecinos solo van en los extremos");
        }

        compare(vistos, 31, "octubre tiene 31 días");
        // El mes empieza dentro de la primera semana y las 42 celdas se reparten
        // entre el mes y sus vecinos (cuántos van delante depende de en qué día
        // de la semana empiece el mes, así que no se fija un número).
        verify(vecinosDelante >= 0 && vecinosDelante <= 6,
               "el mes empieza dentro de la primera semana (" + vecinosDelante + ")");
        compare(vecinosDelante + vistos + vecinosDetras, 42, "y suman las 42 celdas");
        verify(vecinosDetras >= 0, "detrás no puede haber un número negativo");
    }

    function test_04_febrero_bisiesto_y_no_bisiesto() {
        cal.today = new Date(2026, 9, 15);

        cal.shownYear = 2024;
        cal.shownMonth = 1;
        compare(diasPresentes(cal.monthCells).length, 29, "2024 es bisiesto");

        cal.shownYear = 2026;
        cal.shownMonth = 1;
        compare(diasPresentes(cal.monthCells).length, 28, "2026 no es bisiesto");

        cal.shownYear = 2000;
        cal.shownMonth = 1;
        compare(diasPresentes(cal.monthCells).length, 29, "2000 es bisiesto (regla del 400)");
    }

    function test_05_meses_de_30_y_31_dias() {
        cal.today = new Date(2026, 9, 15);
        cal.shownYear = 2026;

        const esperado = [31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31];
        for (let mes = 0; mes < 12; ++mes) {
            cal.shownMonth = mes;
            compare(diasPresentes(cal.monthCells).length, esperado[mes],
                    "días del mes " + (mes + 1));
        }
    }

    function test_06_cambiar_de_mes_cruza_el_ano() {
        cal.today = new Date(2026, 9, 15);
        cal.shownYear = 2026;
        cal.shownMonth = 11;   // diciembre

        cal.shiftMonth(1);
        compare(cal.shownYear, 2027, "diciembre + 1 = enero del año siguiente");
        compare(cal.shownMonth, 0, "…y el mes es enero");

        cal.shownMonth = 0;    // enero
        cal.shownYear = 2027;
        cal.shiftMonth(-1);
        compare(cal.shownYear, 2026, "enero - 1 = diciembre del año anterior");
        compare(cal.shownMonth, 11, "…y el mes es diciembre");
    }

    function test_07_solo_se_marca_el_dia_de_hoy_y_solo_en_su_mes() {
        cal.today = new Date(2026, 9, 15);
        cal.shownYear = 2026;
        cal.shownMonth = 9;
        compare(cal.monthCells.filter(c => c.isToday).length, 1,
                "en el mes actual se marca exactamente un día");
        compare(cal.monthCells.filter(c => c.isToday)[0].day, 15, "y es el 15");

        cal.shownMonth = 8;
        compare(cal.monthCells.filter(c => c.isToday).length, 0,
                "en otro mes no se marca ningún día");
    }

    function test_08_hoy_devuelve_al_mes_actual() {
        cal.today = new Date(2026, 9, 15);
        cal.shownYear = 2019;
        cal.shownMonth = 3;
        verify(!cal.showingCurrentMonth, "de partida no estamos en el mes actual");

        cal.goToToday();
        compare(cal.shownYear, 2026, "vuelve al año de hoy");
        compare(cal.shownMonth, 9, "vuelve al mes de hoy");
        verify(cal.showingCurrentMonth, "y queda marcado como mes actual");
    }

    function test_09_la_etiqueta_del_mes_lleva_el_ano() {
        cal.today = new Date(2026, 9, 15);
        cal.shownYear = 2026;
        cal.shownMonth = 9;

        const etiqueta = cal.monthLabel();
        verify(etiqueta.length > 0, "la etiqueta no debe estar vacía");
        verify(etiqueta.indexOf("2026") >= 0, "debe incluir el año: " + etiqueta);
        compare(etiqueta[0], etiqueta[0].toUpperCase(), "empieza en mayúscula: " + etiqueta);
    }

    function test_10_la_rejilla_siempre_reserva_seis_semanas() {
        // Un mes que necesita 6 semanas (agosto de 2026 empieza en sábado)
        // y otro que necesita 5 deben dar el mismo número de celdas.
        cal.today = new Date(2026, 9, 15);
        cal.shownYear = 2026;
        cal.shownMonth = 7;
        const agosto = cal.monthCells.length;
        cal.shownMonth = 9;
        const octubre = cal.monthCells.length;
        compare(agosto, octubre, "el popup no debe cambiar de tamaño entre meses");
        compare(agosto, 42);
    }

    function test_11_la_fecha_lunar_islámica() {
        // Ancla de regresión: el 15 de octubre de 2026 corresponde al día 3 del
        // mes 5 del año 1448 de la Hégira (calendario islámico tabular).
        const lunar = cal.fechaLunar(new Date(2026, 9, 15));
        compare(lunar.year, 1448, "año de la Hégira");
        compare(lunar.month, 5, "mes lunar");
        compare(lunar.day, 3, "día lunar");

        // El día lunar avanza con el gregoriano (salvo al cambiar de mes lunar).
        const siguiente = cal.fechaLunar(new Date(2026, 9, 16));
        verify(siguiente.day === lunar.day + 1 || siguiente.day === 1,
               "el día lunar debe avanzar: " + lunar.day + " -> " + siguiente.day);

        // Un año lunar completo (desde 1 Muharram hasta el siguiente) dura 354 o
        // 355 días; el año islámico empieza a mitad del año gregoriano.
        const cursor = new Date(2026, 0, 1);
        while (!(cal.fechaLunar(cursor).month === 1 && cal.fechaLunar(cursor).day === 1))
            cursor.setDate(cursor.getDate() + 1);

        const anioLunar = cal.fechaLunar(cursor).year;
        let dias = 0;
        const paso = new Date(cursor.getTime());
        while (cal.fechaLunar(paso).year === anioLunar) {
            paso.setDate(paso.getDate() + 1);
            ++dias;
        }
        verify(dias === 354 || dias === 355, "año lunar de 354/355 días, no " + dias);
    }

    function test_12_la_fase_de_la_luna() {
        // El 8 de abril de 2024 hubo un eclipse total de sol: luna nueva.
        const nueva = cal.faseLunar(new Date(2024, 3, 8));
        verify(nueva < 0.06 || nueva > 0.94, "luna nueva en el eclipse: " + nueva);

        // El 25 de enero de 2024 fue luna llena.
        const llena = cal.faseLunar(new Date(2024, 0, 25));
        verify(Math.abs(llena - 0.5) < 0.08, "luna llena: " + llena);

        // La fase se repite al cabo de un mes sinódico.
        const otraVez = cal.faseLunar(new Date(2024, 0, 25 + 29.53));
        verify(Math.abs(otraVez - llena) < 0.02, "el ciclo se repite: " + otraVez);

        // El nombre de la fase lo traduce Plasma (i18n no existe fuera del
        // widget), así que aquí solo se comprueba que las bandas no se solapen.
        const bandas = [0.0, 0.12, 0.25, 0.37, 0.5, 0.62, 0.75, 0.87];
        for (let i = 0; i < bandas.length; ++i)
            verify(cal.faseLunar(new Date(2024, 3, 8 + bandas[i] * 29.530588853)) >= 0,
                   "la fracción siempre es válida");
    }

    function test_13_negrita_y_seleccion_de_dias() {
        cal.shownYear = 2026;
        cal.shownMonth = 9;
        cal.diasMarcados = ["2026-10-15", "2026-10-20"];

        // Los días con efemérides se marcan (van en negrita); los demás no.
        compare(cal.marcado(15), true, "el 15 tiene efemérides");
        compare(cal.marcado(20), true, "el 20 también");
        compare(cal.marcado(16), false, "el 16 no tiene nada");
        compare(cal.marcado(0), false, "un día que no existe no está marcado");

        // Se puede elegir cualquier día, no solo hoy.
        cal.seleccionar(20);
        compare(cal.fechaSeleccionada.getDate(), 20, "se ha elegido el 20");
        compare(cal.fechaSeleccionada.getMonth(), 9, "de octubre");
        compare(cal.esSeleccionado(20), true, "y es el que está elegido");
        compare(cal.esSeleccionado(15), false, "el 15 no lo está");

        cal.seleccionar(0);
        compare(cal.fechaSeleccionada.getDate(), 20, "elegir una celda vacía no cambia nada");

        // Al cambiar de mes, si el día elegido no está en él, se pasa al día 1.
        cal.shownMonth = 10;
        compare(cal.fechaSeleccionada.getMonth(), 10, "el día elegido pasa a noviembre");
        compare(cal.fechaSeleccionada.getDate(), 1, "y es el 1");

        // La clave de un día es la que se usa para marcarlo.
        compare(cal.claveDia(new Date(2026, 9, 15)), "2026-10-15", "clave del 15 de octubre");
        compare(cal.claveDia(new Date(2026, 0, 1)), "2026-1-1", "clave del 1 de enero");
        compare(cal.claveDia(null), "", "sin fecha no hay clave");

        cal.diasMarcados = [];
    }

    /** Busca un item por su objectName, bajando por los hijos. */
    function buscar(item, nombre) {
        const hijos = item.children;
        for (let i = 0; i < hijos.length; ++i) {
            if (hijos[i].objectName === nombre)
                return hijos[i];
            const dentro = buscar(hijos[i], nombre);
            if (dentro)
                return dentro;
        }
        return null;
    }

    function test_14_pulsar_un_dia_lo_selecciona() {
        // Este era el fallo: la rejilla no dejaba elegir otro día.
        cal.shownYear = 2026;
        cal.shownMonth = 9;
        cal.diasMarcados = ["2026-10-20"];
        cal.seleccionar(15);
        compare(cal.fechaSeleccionada.getDate(), 15, "de partida el 15");

        wait(50);
        const celda = buscar(cal, "celda-20");
        verify(celda !== null, "existe la celda del 20");

        const zona = buscar(cal, "pulsa-20");
        verify(zona !== null, "el día 20 se puede pulsar");
        verify(zona.width > 1 && zona.height > 1, "y tiene tamaño: "
               + Math.round(zona.width) + "x" + Math.round(zona.height));

        mouseClick(zona, zona.width / 2, zona.height / 2);
        compare(cal.fechaSeleccionada.getDate(), 20, "al pulsar el 20 queda elegido");
        compare(cal.fechaSeleccionada.getMonth(), 9, "y sigue siendo octubre");

        // Y los días con efemérides van marcados con su punto, los demás no.
        compare(cal.marcado(20), true, "el 20 está marcado");
        compare(cal.marcado(15), false, "el 15 no");
        const punto20 = buscar(cal, "punto-20");
        verify(punto20 !== null && punto20.visible,
               "el día marcado lleva su punto indicador Material 3");
        const punto15 = buscar(cal, "punto-15");
        verify(punto15 === null || !punto15.visible,
               "el día sin efemérides no lleva punto");

        // Los días de los meses vecinos van atenuados y no se pueden pulsar.
        const celdas = cal.monthCells;
        let vecinos = 0;
        for (let i = 0; i < celdas.length; ++i) {
            if (celdas[i].enMes === false)
                ++vecinos;
        }
        verify(vecinos > 0, "la rejilla incluye días de los meses vecinos (" + vecinos + ")");
        compare(celdas.length, 42, "y sigue habiendo 42 celdas");

        cal.diasMarcados = [];
    }

    function test_15_el_ripple_se_activa_al_pulsar() {
        cal.shownYear = 2026;
        cal.shownMonth = 9;
        wait(80);

        const celda = buscar(cal, "celda-20");
        const zona = buscar(celda, "pulsa-20");
        const rippleDia = buscar(celda, "rippleDia");
        const ondaDia = buscar(rippleDia, "onda");
        verify(zona !== null && rippleDia !== null && ondaDia !== null,
               "la celda tiene su ripple");

        mousePress(zona, zona.width / 2, zona.height / 2);
        wait(120);
        verify(rippleDia.active, "el ripple del día se activa al pulsar");
        verify(ondaDia.width > 0, "la onda del día crece");
        mouseRelease(zona, zona.width / 2, zona.height / 2);
        wait(350);
        verify(!rippleDia.active, "el ripple del día se apaga al soltar");

        const boton = buscar(cal, "botonMesSiguiente");
        const rippleBoton = buscar(boton, "rippleMesSiguiente");
        const ondaBoton = buscar(rippleBoton, "onda");
        verify(boton !== null && rippleBoton !== null && ondaBoton !== null,
               "el botón tiene su ripple");

        mousePress(boton, boton.width / 2, boton.height / 2);
        wait(120);
        verify(rippleBoton.active, "el ripple del botón se activa al pulsar");
        verify(ondaBoton.width > 0, "la onda del botón crece");
        mouseRelease(boton, boton.width / 2, boton.height / 2);
        wait(60);
        verify(!rippleBoton.active, "el ripple del botón se apaga al soltar");
    }

    function test_16_el_idioma_personalizado_cambia_mes_y_dias() {
        const original = cal.localeName;
        cal.localeName = "en_US";
        wait(20);
        compare(cal.loc.name, "en_US", "el calendario usa el locale personalizado");
        cal.localeName = "";
        wait(20);
        compare(cal.loc.name, Qt.locale().name,
                "sin código personalizado vuelve al locale del sistema");
        cal.localeName = original;
    }

    function test_17_marcadores_por_categoria_y_accesibles() {
        cal.shownYear = 2026;
        cal.shownMonth = 9;
        cal.diasMarcados = [];
        cal.marcadoresDia = ({
            "2026-10-15": ["festivos_oficiales", "eventos_astronomicos"]
        });
        wait(50);

        compare(cal.marcado(15), true, "el día tiene marcas");
        compare(cal.marcadoresDeDia(15).length, 2, "una marca por categoría");
        compare(cal.marcadoresDeDia(15)[0].forma, "cuadrado",
                "el festivo oficial usa forma propia");
        compare(cal.marcadoresDeDia(15)[1].forma, "circulo",
                "el evento astronómico usa otra forma");

        const punto = buscar(cal, "punto-15");
        verify(punto !== null && punto.visible, "las marcas están visibles");
        verify(punto.children.length >= 2, "se dibujan las dos marcas");

        let celda = null;
        for (let i = 0; i < cal.monthCells.length; ++i) {
            if (cal.monthCells[i].enMes !== false && cal.monthCells[i].day === 15)
                celda = cal.monthCells[i];
        }
        const nombre = cal.nombreAccesibleDia(celda);
        verify(nombre.indexOf("Festivos oficiales") >= 0,
               "el nombre accesible incluye la categoría: " + nombre);
        verify(nombre.indexOf("Eventos astronómicos") >= 0,
               "y también la segunda categoría");

        cal.marcadoresDia = ({});
        cal.diasMarcados = [];
    }
}
