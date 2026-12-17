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
import "../js/calendariosPropios.js" as Propios

Item {
    id: gestor

    visible: false
    width: 0
    height: 0

    /** URLs de calendarios ICS configuradas. */
    property var urls: []

    /** Calendarios propios generados desde calendarios/manifiesto.json. */
    property var fuentesPropias: Propios.calendarios

    /** Fuentes externas con metadatos del registro (URL, categoría, prioridad). */
    property var fuentesExternas: []

    /** URLs efectivas: las configuradas más los calendarios propios remotos. */
    property var urlsEfectivas: []

    /** Caducidad por URL (horas) para las fuentes con intervalo configurado. */
    property var caducidades: ({})

    /** Caché de los ICS propios incrustados, ya analizados y con su fuente. */
    property var propiosCache: []

    /**
     * Revisión de los datos combinados. Las vistas la leen al consultar el
     * gestor: así sus uniones se recalculan cuando cambian fuentes o filtros.
     */
    property int versionDatos: 0

    /** Cachés de intervalos y de marcadores; se vacían al invalidar. */
    property var _cacheRangos: []
    property var _cacheMarcadores: ({})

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
        tipo: "calculo",
        prioridades: {
            fases_lunares: 40,
            estaciones: 0,
            eventos_astronomicos: 0
        }
    })

    readonly property var fuenteCalculoEstaciones: ({
        id: "calculo:estaciones",
        nombre: "Cálculo local",
        origen: "calculo",
        tipo: "calculo",
        prioridades: {
            estaciones: 60,
            fases_lunares: 0,
            eventos_astronomicos: 0
        }
    })

    readonly property var fuenteKdeActual: ({
        id: "kde:" + String(festivosKde.region || ""),
        nombre: "KDE" + (String(festivosKde.region || "").length > 0
                         ? " (" + String(festivosKde.region) + ")" : ""),
        origen: "kde",
        tipo: "kde",
        prioridades: {
            festivos_oficiales: 100,
            conmemoraciones: 75,
            celebraciones_culturales: 75,
            celebraciones_religiosas: 75,
            fechas_internacionales: 70,
            efemerides_historicas: 75,
            fases_lunares: 0,
            estaciones: 0,
            eventos_astronomicos: 0,
            eventos_personales: 0,
            otros: 50
        }
    })

    CalendarioExterno {
        id: externo

        urls: gestor.urlsEfectivas
        caducidades: gestor.caducidades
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

    Connections {
        target: externo
        function onEventosChanged() { gestor._invalidarCache(); }
    }

    Connections {
        target: festivosKde
        function onEntradasChanged() { gestor._invalidarCache(); }
    }

    Component.onCompleted: {
        gestor._recalcularUrls();
        gestor._recalcularPropios();
    }
    onUrlsChanged: gestor._recalcularUrls()
    onFuentesPropiasChanged: {
        gestor._recalcularUrls();
        gestor._recalcularPropios();
    }
    onFuentesExternasChanged: {
        gestor._recalcularUrls();
        gestor._invalidarCache();
    }
    onCategoriasActivasChanged: gestor._invalidarCache()
    onMostrarFaseCalculadaChanged: gestor._invalidarCache()
    onOrigenesFestivosChanged: gestor._invalidarCache()

    function _invalidarCache() {
        gestor._cacheRangos = [];
        gestor._cacheMarcadores = ({});
        gestor.versionDatos += 1;
    }

    function _entradaHabilitada(entrada) {
        return !!entrada && entrada.habilitada !== false;
    }

    function _mismoMapa(a, b) {
        const clavesA = Object.keys(a || {});
        const clavesB = Object.keys(b || {});
        if (clavesA.length !== clavesB.length)
            return false;
        return clavesA.every(function (clave) {
            return Object.prototype.hasOwnProperty.call(b, clave) && a[clave] === b[clave];
        });
    }

    function _mismaLista(a, b) {
        if (!a || !b || a.length !== b.length)
            return false;
        for (let i = 0; i < a.length; ++i) {
            if (a[i] !== b[i])
                return false;
        }
        return true;
    }

    function _recalcularUrls() {
        const lista = [];
        function agregar(url) {
            const texto = String(url || "").trim();
            if (texto.length > 0 && lista.indexOf(texto) < 0)
                lista.push(texto);
        }
        for (let i = 0; gestor.urls && i < gestor.urls.length; ++i)
            agregar(gestor.urls[i]);
        for (let i = 0; gestor.fuentesPropias && i < gestor.fuentesPropias.length; ++i) {
            const entrada = gestor.fuentesPropias[i];
            if (!gestor._entradaHabilitada(entrada))
                continue;
            // Si el ICS local está incrustado, no se descarga también la URL.
            if (String(entrada.texto || "").length === 0)
                agregar(entrada.url);
        }
        for (let i = 0; gestor.fuentesExternas && i < gestor.fuentesExternas.length; ++i) {
            const entrada = gestor.fuentesExternas[i];
            if (gestor._entradaHabilitada(entrada))
                agregar(entrada.url);
        }
        if (!gestor._mismaLista(gestor.urlsEfectivas, lista)) {
            gestor.urlsEfectivas = lista;
            gestor._invalidarCache();
        }

        const caducidades = {};
        for (let i = 0; gestor.fuentesPropias && i < gestor.fuentesPropias.length; ++i) {
            const entrada = gestor.fuentesPropias[i];
            if (gestor._entradaHabilitada(entrada)
                    && String(entrada.texto || "").length === 0
                    && String(entrada.url || "").length > 0
                    && Number(entrada.actualizacionHoras) > 0)
                caducidades[String(entrada.url)] = Number(entrada.actualizacionHoras);
        }
        for (let i = 0; gestor.fuentesExternas && i < gestor.fuentesExternas.length; ++i) {
            const entrada = gestor.fuentesExternas[i];
            if (gestor._entradaHabilitada(entrada)
                    && String(entrada.url || "").length > 0
                    && Number(entrada.actualizacionHoras) > 0)
                caducidades[String(entrada.url)] = Number(entrada.actualizacionHoras);
        }
        if (!gestor._mismoMapa(gestor.caducidades, caducidades))
            gestor.caducidades = caducidades;
    }

    function _fuentePropia(entrada) {
        return {
            id: "propia:" + String(entrada.id || ""),
            nombre: String(entrada.nombre || entrada.id || "Calendario propio"),
            origen: String(entrada.origen || "propio"),
            tipo: "propia",
            categoria: String(entrada.categoria || ""),
            descripcion: String(entrada.descripcion || ""),
            pais: String(entrada.pais || ""),
            region: String(entrada.region || ""),
            idioma: String(entrada.idioma || ""),
            prioridad: Number(entrada.prioridad) || 0,
            prioridades: entrada.prioridades || {},
            version: String(entrada.version || ""),
            licencia: String(entrada.licencia || ""),
            actualizacionHoras: Number(entrada.actualizacionHoras) || 0,
            url: String(entrada.url || ""),
            archivoLocal: String(entrada.archivoLocal || ""),
            formato: String(entrada.formato || "ics"),
            referencias: Array.isArray(entrada.referencias)
                         ? entrada.referencias.slice(0) : [],
            habilitada: gestor._entradaHabilitada(entrada)
        };
    }

    function _fuenteExterna(entrada) {
        return {
            id: "externa:" + String(entrada.id || entrada.url || ""),
            nombre: String(entrada.nombre || entrada.url || "Calendario externo"),
            origen: String(entrada.url || ""),
            tipo: "ics",
            categoria: String(entrada.categoria || ""),
            prioridad: Number(entrada.prioridad) || 0,
            prioridades: entrada.prioridades || {},
            actualizacionHoras: Number(entrada.actualizacionHoras) || 0,
            url: String(entrada.url || ""),
            habilitada: gestor._entradaHabilitada(entrada)
        };
    }

    function _recalcularPropios() {
        const cache = [];
        for (let i = 0; gestor.fuentesPropias && i < gestor.fuentesPropias.length; ++i) {
            const entrada = gestor.fuentesPropias[i];
            if (!gestor._entradaHabilitada(entrada)
                    || String(entrada.texto || "").length === 0)
                continue;
            const fuente = gestor._fuentePropia(entrada);
            const categoria = Eventos.normalizarCategoria(entrada.categoria)
                              || Eventos.OTROS;
            const eventos = externo.analizar(entrada.texto);
            for (let j = 0; j < eventos.length; ++j) {
                const evento = eventos[j];
                if (!evento.categoria)
                    evento.categoria = categoria;
                evento.origen = String(entrada.id || "propio");
                evento.fuente = fuente;
                evento.fuentes = [fuente];
            }
            cache.push({ entrada: entrada, fuente: fuente, eventos: eventos });
        }
        gestor.propiosCache = cache;
        gestor._invalidarCache();
    }

    function _propioRemoto(evento) {
        const origen = String(evento && (evento.origen || evento.url) || "");
        if (origen.length === 0)
            return null;
        for (let i = 0; gestor.fuentesPropias && i < gestor.fuentesPropias.length; ++i) {
            const entrada = gestor.fuentesPropias[i];
            if (gestor._entradaHabilitada(entrada)
                    && String(entrada.url || "") === origen)
                return entrada;
        }
        return null;
    }

    function _fuenteExternaRegistrada(evento) {
        const origen = String(evento && (evento.origen || evento.url) || "");
        if (origen.length === 0)
            return null;
        for (let i = 0; gestor.fuentesExternas && i < gestor.fuentesExternas.length; ++i) {
            const entrada = gestor.fuentesExternas[i];
            if (gestor._entradaHabilitada(entrada)
                    && String(entrada.url || "") === origen)
                return entrada;
        }
        return null;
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

        const propio = gestor._propioRemoto(evento);
        const registrada = gestor._fuenteExternaRegistrada(evento);
        let base = evento;
        if (propio || registrada) {
            base = gestor._copiar(evento);
            if (!base.categoria) {
                if (propio && propio.categoria)
                    base.categoria = propio.categoria;
                else if (registrada && registrada.categoria)
                    base.categoria = registrada.categoria;
            }
        }

        const categoria = Eventos.categoriaExterna(base, gestor.origenesFestivos);
        const extra = {};
        if (propio) {
            const fuente = gestor._fuentePropia(propio);
            extra.fuente = fuente;
            extra.fuentes = [fuente];
        } else if (registrada) {
            const fuente = gestor._fuenteExterna(registrada);
            extra.fuente = fuente;
            extra.fuentes = [fuente];
        }

        // Las fases que traen los calendarios externos (por ejemplo Google)
        // también reciben la ficha semántica, para fusionarlas con las calculadas.
        if (categoria === Eventos.FASES_LUNARES) {
            const fase = luna.desglosar(base.titulo, base.inicio);
            if (fase.clave.length > 0) {
                extra.subtipo = "fase_lunar";
                extra.codigo = fase.clave;
                extra.momento = fase.momento;
                extra.claveSemantica = "fase|" + Eventos.claveDia(base.inicio)
                                        + "|" + fase.clave;
            }
        } else if (categoria === Eventos.ESTACIONES) {
            const codigo = Eventos.codigoEstacionExterna(base.titulo, base.inicio);
            if (codigo.length > 0) {
                extra.subtipo = "estacion";
                extra.codigo = codigo;
                extra.claveSemantica = "estacion|"
                                       + base.inicio.getFullYear() + "|" + codigo;
            }
        }

        return gestor._conCategoria(base, categoria, extra);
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

    function _eventosPropiosEnRango(desde, hasta) {
        const salida = [];
        for (let i = 0; i < gestor.propiosCache.length; ++i) {
            const eventos = gestor.propiosCache[i].eventos;
            const expandidos = Recurrencia.expandir(eventos || [], desde, hasta);
            for (let j = 0; j < expandidos.length; ++j) {
                const preparado = gestor._prepararExterno(expandidos[j]);
                if (preparado)
                    salida.push(preparado);
            }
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
                    categoria: Eventos.ESTACIONES,
                    categorias: [Eventos.ESTACIONES],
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
                categoria: Eventos.FASES_LUNARES,
                categorias: [Eventos.FASES_LUNARES],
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
        function coincide(evento) {
            if (!evento || !evento.inicio)
                return false;
            const fase = luna.desglosar(evento.titulo, evento.inicio);
            if (fase.clave !== codigo)
                return false;
            const otroDia = new Date(evento.inicio.getFullYear(),
                                     evento.inicio.getMonth(),
                                     evento.inicio.getDate()).getTime();
            return Math.abs(otroDia - referencia) <= 3 * 86400000;
        }
        for (let i = 0; externo.eventos && i < externo.eventos.length; ++i) {
            if (coincide(externo.eventos[i]))
                return true;
        }
        for (let i = 0; i < gestor.propiosCache.length; ++i) {
            const eventos = gestor.propiosCache[i].eventos || [];
            for (let j = 0; j < eventos.length; ++j) {
                if (coincide(eventos[j]))
                    return true;
            }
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

    function _esDiaCompleto(desde, hasta) {
        const dia = new Date(desde.getFullYear(), desde.getMonth(), desde.getDate());
        const siguiente = new Date(desde.getFullYear(), desde.getMonth(), desde.getDate() + 1);
        return desde.getTime() === dia.getTime() && hasta.getTime() === siguiente.getTime();
    }

    function _buscarCache(desde, hasta) {
        for (let i = 0; i < gestor._cacheRangos.length; ++i) {
            const entrada = gestor._cacheRangos[i];
            if (entrada.inicio.getTime() <= desde.getTime()
                    && entrada.hasta.getTime() >= hasta.getTime())
                return entrada;
        }
        return null;
    }

    function _guardarCache(inicio, hasta, eventos) {
        const restantes = [];
        for (let i = 0; i < gestor._cacheRangos.length; ++i) {
            const entrada = gestor._cacheRangos[i];
            const contenida = inicio.getTime() <= entrada.inicio.getTime()
                              && hasta.getTime() >= entrada.hasta.getTime();
            if (!contenida)
                restantes.push(entrada);
        }
        restantes.push({
            inicio: new Date(inicio.getTime()),
            hasta: new Date(hasta.getTime()),
            eventos: eventos
        });
        // Unos pocos intervalos bastan para la agenda, el mes y el tooltip.
        if (restantes.length > 8)
            restantes.splice(0, restantes.length - 8);
        // Se modifica el array en sitio: asignar la propiedad desde una unión
        // QML sería detectado como un ciclo de enlace.
        const cache = gestor._cacheRangos;
        cache.splice(0, cache.length);
        for (let i = 0; i < restantes.length; ++i)
            cache.push(restantes[i]);
    }

    function _filtrarRango(eventos, desde, hasta) {
        const salida = [];
        for (let i = 0; eventos && i < eventos.length; ++i) {
            if (Eventos.eventoEnRango(eventos[i], desde, hasta))
                salida.push(eventos[i]);
        }
        return salida;
    }

    /**
     * Eventos activos que se solapan con [desde, hasta), ya filtrados y
     * fusionados. El resultado se cachea por intervalo; una consulta de un día
     * completo calienta el mes y las consultas contenidas se filtran sin volver
     * a expandir recurrencias ni a fusionar fuentes.
     */
    function eventosEnRango(desde, hasta) {
        // Leer la versión forma parte de la dependencia de las uniones QML.
        const version = gestor.versionDatos;
        if (!desde || !hasta || isNaN(desde.getTime()) || isNaN(hasta.getTime())
                || hasta.getTime() <= desde.getTime())
            return [];

        const entrada = gestor._buscarCache(desde, hasta);
        if (entrada) {
            if (entrada.inicio.getTime() === desde.getTime()
                    && entrada.hasta.getTime() === hasta.getTime())
                return entrada.eventos;
            return gestor._filtrarRango(entrada.eventos, desde, hasta);
        }

        let inicio = desde;
        let fin = hasta;
        if (gestor._esDiaCompleto(desde, hasta)) {
            inicio = new Date(desde.getFullYear(), desde.getMonth(), 1);
            fin = new Date(desde.getFullYear(), desde.getMonth() + 1, 1);
        }

        const combinados = [];
        const externos = gestor._eventosExternosEnRango(inicio, fin);
        for (let i = 0; i < externos.length; ++i)
            combinados.push(externos[i]);

        const propios = gestor._eventosPropiosEnRango(inicio, fin);
        for (let i = 0; i < propios.length; ++i)
            combinados.push(propios[i]);

        const deKde = gestor._eventosKdeEnRango(inicio, fin);
        for (let i = 0; i < deKde.length; ++i)
            combinados.push(deKde[i]);

        const deEstaciones = gestor._eventosEstacionesEnRango(inicio, fin);
        for (let i = 0; i < deEstaciones.length; ++i)
            combinados.push(deEstaciones[i]);

        const deFases = gestor._eventosFasesEnRango(inicio, fin);
        for (let i = 0; i < deFases.length; ++i)
            combinados.push(deFases[i]);

        const resultado = gestor._ordenar(
                    gestor._filtrarCategorias(Eventos.fusionar(combinados)));
        gestor._guardarCache(inicio, fin, resultado);

        if (inicio.getTime() === desde.getTime() && fin.getTime() === hasta.getTime())
            return resultado;
        return gestor._filtrarRango(resultado, desde, hasta);
    }

    function eventosDelDia(fecha) {
        if (!fecha || isNaN(fecha.getTime()))
            return [];
        const inicio = Eventos.inicioDia(fecha);
        const fin = Eventos.siguienteDia(inicio);
        return gestor.eventosEnRango(inicio, fin);
    }

    /**
     * Mapa «año-mes-día» → categorías principales presentes ese día. Se usa
     * tanto para los marcadores del mes como para comprobar que un día marcado
     * tiene realmente eventos en los detalles.
     */
    function marcadoresDelMes(anio, mes) {
        const version = gestor.versionDatos;
        const claveMes = anio + "-" + mes;
        if (gestor._cacheMarcadores[claveMes])
            return gestor._cacheMarcadores[claveMes];

        const inicio = new Date(anio, mes, 1);
        const fin = new Date(anio, mes + 1, 1);
        const eventos = gestor.eventosEnRango(inicio, fin);
        const mapa = {};
        if (eventos.length === 0) {
            gestor._cacheMarcadores[claveMes] = mapa;
            return mapa;
        }

        const ultimo = new Date(anio, mes + 1, 0).getDate();
        for (let dia = 1; dia <= ultimo; ++dia) {
            const fecha = new Date(anio, mes, dia);
            const clave = Eventos.claveDia(fecha);
            const categorias = [];
            for (let i = 0; i < eventos.length; ++i) {
                if (!Eventos.eventoEnDia(eventos[i], fecha))
                    continue;
                const categoria = eventos[i].categoria || Eventos.OTROS;
                if (categorias.indexOf(categoria) < 0)
                    categorias.push(categoria);
            }
            if (categorias.length > 0)
                mapa[clave] = Eventos.ordenarCategorias(categorias);
        }
        gestor._cacheMarcadores[claveMes] = mapa;
        return mapa;
    }

    /** Claves «año-mes-día» de los días del mes que tienen algún evento activo. */
    function diasConEventos(anio, mes) {
        return Object.keys(gestor.marcadoresDelMes(anio, mes));
    }
}
