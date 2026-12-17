/*
 * Fuente única de acontecimientos del reloj.
 *
 * Combina los calendarios ICS, los festivos regionales de KDE y las efemérides
 * calculadas (estaciones y, opcionalmente, los cuartos lunares), normaliza la
 * taxonomía y deduplica conservando la procedencia. El calendario, los detalles
 * y cualquier futura integración (por ejemplo el tooltip) deben consultar a
 * este objeto para que marcadores y textos no sigan caminos distintos.
 */

import QtQuick
import "../js/eventos.js" as Eventos
import "../js/fasesLunares.js" as Fases
import "../js/recurrencia.js" as Recurrencia

Item {
    id: gestor

    visible: false
    width: 0
    height: 0

    /** URLs de calendarios ICS configuradas. */
    property var urls: []

    /** Fuentes que deben clasificarse como festivos aunque no lo digan sus eventos. */
    property var origenesFestivos: []

    /** Categorías activas. Admite también la cadena antigua de la configuración. */
    property var categoriasActivas: Eventos.CATEGORIAS_POR_DEFECTO

    /** Añadir los cuartos lunares calculados localmente. */
    property bool mostrarFaseCalculada: false

    /** Alias para pruebas y para futuras vistas de estado. */
    property alias fuenteExterna: externo
    property alias fuenteKde: festivosKde
    property alias fuenteEstaciones: estaciones

    readonly property var fuenteCalculoFases: ({
        id: "calculo:fases",
        nombre: "Cálculo local",
        origen: "calculo",
        tipo: "calculo"
    })

    readonly property var fuenteCalculoEstaciones: ({
        id: "calculo:estaciones",
        nombre: "Cálculo local",
        origen: "calculo",
        tipo: "calculo"
    })

    readonly property var fuenteKdeActual: ({
        id: "kde:" + String(festivosKde.region || ""),
        nombre: "KDE" + (String(festivosKde.region || "").length > 0
                         ? " (" + String(festivosKde.region) + ")" : ""),
        origen: "kde",
        tipo: "kde"
    })

    CalendarioExterno {
        id: externo

        urls: gestor.urls
    }

    FestivosKde {
        id: festivosKde
    }

    Estaciones {
        id: estaciones
    }

    Luna {
        id: luna
    }

    function cargarSiHaceFalta() {
        externo.cargarSiHaceFalta();
    }

    function forzarActualizacion() {
        externo.forzarActualizacion();
    }

    function estadoFuentes() {
        return externo.estadoFuentes();
    }

    function categoriaVisible(categoria) {
        return Eventos.categoriasDeFiltro(gestor.categoriasActivas)
                .indexOf(Eventos.normalizarCategoria(categoria)) >= 0;
    }

    function _copiar(evento) {
        const copia = {};
        for (const campo in evento) {
            if (Object.prototype.hasOwnProperty.call(evento, campo))
                copia[campo] = evento[campo];
        }
        return copia;
    }

    function _conCategoria(evento, categoria, extra) {
        const copia = gestor._copiar(evento);
        copia.categoria = categoria;
        copia.categorias = [categoria];
        if (extra) {
            for (const campo in extra) {
                if (Object.prototype.hasOwnProperty.call(extra, campo))
                    copia[campo] = extra[campo];
            }
        }
        return copia;
    }

    function _prepararExterno(evento) {
        if (!evento || !evento.inicio)
            return null;

        const categoria = Eventos.categoriaExterna(evento, gestor.origenesFestivos);
        const extra = {};

        // Las fases que traen los calendarios externos (por ejemplo Google)
        // también reciben la ficha semántica, para fusionarlas con las calculadas.
        if (categoria === Eventos.ASTRONOMICO) {
            const fase = luna.desglosar(evento.titulo, evento.inicio);
            if (fase.clave.length > 0) {
                extra.subtipo = "fase_lunar";
                extra.codigo = fase.clave;
                extra.momento = fase.momento;
                extra.claveSemantica = "fase|" + Eventos.claveDia(evento.inicio)
                                        + "|" + fase.clave;
            }
        }

        return gestor._conCategoria(evento, categoria, extra);
    }

    function _eventosExternosEnRango(desde, hasta) {
        const salida = [];
        const expandidos = Recurrencia.expandir(externo.eventos || [], desde, hasta);
        for (let i = 0; i < expandidos.length; ++i) {
            const evento = expandidos[i];
            if (!evento || !evento.inicio)
                continue;
            const preparado = gestor._prepararExterno(evento);
            if (preparado)
                salida.push(preparado);
        }
        return salida;
    }

    function _eventosKdeEnRango(desde, hasta) {
        const salida = [];
        let dia = new Date(desde.getFullYear(), desde.getMonth(), desde.getDate());

        while (dia.getTime() < hasta.getTime()) {
            const delDia = festivosKde.festivosDe(dia);
            for (let i = 0; i < delDia.length; ++i) {
                const entrada = delDia[i];
                if (!entrada || !entrada.categoria)
                    continue;
                salida.push({
                    titulo: entrada.nombre,
                    inicio: new Date(dia.getFullYear(), dia.getMonth(), dia.getDate()),
                    fin: new Date(dia.getFullYear(), dia.getMonth(), dia.getDate() + 1),
                    todoElDia: true,
                    categoria: entrada.categoria,
                    categorias: [entrada.categoria],
                    subtipo: "kde",
                    fuente: gestor.fuenteKdeActual,
                    fuentes: [gestor.fuenteKdeActual]
                });
            }
            dia = new Date(dia.getFullYear(), dia.getMonth(), dia.getDate() + 1);
        }
        return salida;
    }

    function _eventosEstacionesEnRango(desde, hasta) {
        const salida = [];
        const primerAnio = desde.getFullYear();
        const ultimoAnio = new Date(hasta.getTime() - 1).getFullYear();

        for (let anio = primerAnio; anio <= ultimoAnio; ++anio) {
            const delAnio = estaciones.estacionesDelAnio(anio);
            for (let i = 0; i < delAnio.length; ++i) {
                const estacion = delAnio[i];
                if (!estacion || !estacion.fecha
                        || !Eventos.eventoEnRango({
                               inicio: estacion.fecha,
                               fin: null,
                               todoElDia: false
                           }, desde, hasta))
                    continue;
                salida.push({
                    titulo: "estacion-" + estacion.codigo,
                    inicio: estacion.fecha,
                    todoElDia: false,
                    categoria: Eventos.ASTRONOMICO,
                    categorias: [Eventos.ASTRONOMICO],
                    subtipo: "estacion",
                    codigo: estacion.codigo,
                    claveSemantica: "estacion|" + anio + "|" + estacion.codigo,
                    fuente: gestor.fuenteCalculoEstaciones,
                    fuentes: [gestor.fuenteCalculoEstaciones]
                });
            }
        }
        return salida;
    }

    function _eventosFasesEnRango(desde, hasta) {
        const salida = [];
        if (!gestor.mostrarFaseCalculada)
            return salida;

        const cuartos = Fases.cuartosEnRango(desde, hasta);
        for (let i = 0; i < cuartos.length; ++i) {
            const cuarto = cuartos[i];
            if (!cuarto || !cuarto.momento)
                continue;
            const dia = Eventos.inicioDia(cuarto.momento);
            // Si un calendario externo ya trae esta misma fase, aunque sea con
            // un día de diferencia por su zona horaria, el cálculo local no la
            // repite: así marcadores y detalles usan la misma fecha externa.
            if (gestor._hayFaseExterna(cuarto.codigo, dia))
                continue;
            const claveDia = Eventos.claveDia(dia);
            salida.push({
                titulo: "fase-" + cuarto.codigo,
                inicio: dia,
                fin: Eventos.siguienteDia(dia),
                todoElDia: true,
                momento: cuarto.momento,
                categoria: Eventos.ASTRONOMICO,
                categorias: [Eventos.ASTRONOMICO],
                subtipo: "fase_lunar",
                codigo: cuarto.codigo,
                claveSemantica: "fase|" + claveDia + "|" + cuarto.codigo,
                fuente: gestor.fuenteCalculoFases,
                fuentes: [gestor.fuenteCalculoFases]
            });
        }
        return salida;
    }

    function _hayFaseExterna(codigo, dia) {
        const referencia = new Date(dia.getFullYear(), dia.getMonth(), dia.getDate()).getTime();
        for (let i = 0; externo.eventos && i < externo.eventos.length; ++i) {
            const evento = externo.eventos[i];
            if (!evento || !evento.inicio)
                continue;
            const fase = luna.desglosar(evento.titulo, evento.inicio);
            if (fase.clave !== codigo)
                continue;
            const otroDia = new Date(evento.inicio.getFullYear(),
                                     evento.inicio.getMonth(),
                                     evento.inicio.getDate()).getTime();
            if (Math.abs(otroDia - referencia) <= 3 * 86400000)
                return true;
        }
        return false;
    }

    function _filtrarCategorias(eventos) {
        const activas = Eventos.categoriasDeFiltro(gestor.categoriasActivas);
        const salida = [];
        for (let i = 0; eventos && i < eventos.length; ++i) {
            if (Eventos.categoriaActiva(eventos[i], activas))
                salida.push(eventos[i]);
        }
        return salida;
    }

    function _ordenar(eventos) {
        return eventos.sort(function (a, b) {
            const inicioA = a.inicio ? a.inicio.getTime() : 0;
            const inicioB = b.inicio ? b.inicio.getTime() : 0;
            if (inicioA !== inicioB)
                return inicioA - inicioB;
            if (a.todoElDia !== b.todoElDia)
                return a.todoElDia ? -1 : 1;
            return String(a.titulo || "").localeCompare(String(b.titulo || ""));
        });
    }

    /** Eventos activos que se solapan con [desde, hasta), ya filtrados y fusionados. */
    function eventosEnRango(desde, hasta) {
        if (!desde || !hasta || isNaN(desde.getTime()) || isNaN(hasta.getTime())
                || hasta.getTime() <= desde.getTime())
            return [];

        const combinados = [];
        const externos = gestor._eventosExternosEnRango(desde, hasta);
        for (let i = 0; i < externos.length; ++i)
            combinados.push(externos[i]);

        const deKde = gestor._eventosKdeEnRango(desde, hasta);
        for (let i = 0; i < deKde.length; ++i)
            combinados.push(deKde[i]);

        const deEstaciones = gestor._eventosEstacionesEnRango(desde, hasta);
        for (let i = 0; i < deEstaciones.length; ++i)
            combinados.push(deEstaciones[i]);

        const deFases = gestor._eventosFasesEnRango(desde, hasta);
        for (let i = 0; i < deFases.length; ++i)
            combinados.push(deFases[i]);

        return gestor._ordenar(gestor._filtrarCategorias(Eventos.fusionar(combinados)));
    }

    function eventosDelDia(fecha) {
        if (!fecha || isNaN(fecha.getTime()))
            return [];
        const inicio = Eventos.inicioDia(fecha);
        const fin = Eventos.siguienteDia(inicio);
        return gestor.eventosEnRango(inicio, fin);
    }

    /** Claves «año-mes-día» de los días del mes que tienen algún evento activo. */
    function diasConEventos(anio, mes) {
        const inicio = new Date(anio, mes, 1);
        const fin = new Date(anio, mes + 1, 1);
        const eventos = gestor.eventosEnRango(inicio, fin);
        if (eventos.length === 0)
            return [];

        const dias = [];
        const ultimo = new Date(anio, mes + 1, 0).getDate();
        for (let dia = 1; dia <= ultimo; ++dia) {
            const fecha = new Date(anio, mes, dia);
            for (let i = 0; i < eventos.length; ++i) {
                if (Eventos.eventoEnDia(eventos[i], fecha)) {
                    dias.push(Eventos.claveDia(fecha));
                    break;
                }
            }
        }
        return dias;
    }
}
