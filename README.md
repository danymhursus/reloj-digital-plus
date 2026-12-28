# Reloj Digital+ (`org.daniel.relojplus`)

Plasmoid de panel para **KDE Plasma**: hora, fecha y clima digitales.

- **Repositorio**: <https://github.com/danymhursus/reloj-digital-plus>
- **Verificado en**: Plasma 6.8.4, Qt 6.12.1, CachyOS (Arch), sesión Wayland.

---

## Apoyo al proyecto

Reloj Digital+ es un proyecto independiente, gratuito y de código abierto. Si
quieres apoyar voluntariamente su desarrollo, puedes usar la cuenta oficial de
PayPal.Me **danursus**:

- **$50 MXN — Invítame un café**: <https://paypal.me/danursus/50MXN>
- **$100 MXN — Apoya el desarrollo**: <https://paypal.me/danursus/100MXN>
- **$200 MXN — Impulsa el proyecto**: <https://paypal.me/danursus/200MXN>
- **Cantidad libre**: <https://paypal.me/danursus>

Los pagos se procesan externamente mediante PayPal; Reloj Digital+ no recopila
ni almacena información financiera. La página **Apoyar el proyecto** de la
configuración reúne estos enlaces, explica que la aportación es opcional y
ofrece otras formas de colaborar. No hay publicidad, suscripciones ni
funcionalidades exclusivas para quienes aportan.

![Página «Apoyar el proyecto»](vista_apoyo.png)

## Cambios recientes

### 2.1.1 — tooltip compacto

- **Tooltip del reloj**: hora destacada con segundos más pequeños, fecha completa
  en una línea y zona horaria compacta. El clima ocupa una sola fila con icono,
  temperatura, ciudad y condición; los acontecimientos conservan sus categorías.
- **Paquete actualizado**: incorpora el rediseño del tooltip de la rama principal,
  sin cambiar la configuración del usuario ni el proveedor meteorológico.

![Vista del tooltip compacto en tema claro (datos de ejemplo)](tooltip.png)

![Vista del tooltip compacto en tema oscuro (datos de ejemplo)](tooltip_oscuro.png)

### 2.1.0 — eventos, fuentes propias y pronóstico

- **Gestor central de acontecimientos**: calendarios ICS externos, festivos de
  KDE, estaciones, fases lunares y calendarios propios se reúnen en un solo
  modelo con taxonomía común, recurrencias (RRULE, excepciones y
  sobrescrituras), deduplicación y caché por intervalos.
- **Calendarios propios y fuentes**: manifiesto y registro de fuentes con
  prioridad, categoría e idioma; festivos de KDE como una fuente más;
  calendarios por país; generación e instalación de ICS propios. Las descargas
  externas se validan y se limitan a URLs HTTP/HTTPS.
- **Eventos personales**: la categoría está disponible para fuentes propias y
  externas, con marcador de anillo.
- **Calendario emergente**: marcadores de categoría por color y forma, tarjetas
  individuales de acontecimientos con tooltip y detalles desplegables; la fecha
  se muestra en una línea con día y número, sin encabezados de sección ni de
  grupo. La barra vertical reserva su propio canal y el pronóstico queda debajo
  del divisor. El popup vuelve a hoy al abrirse. La sección «Información del
  día» deja de mostrarse; la fase lunar y la estación se conservan en el modelo.
- **Pronóstico**: el proveedor compartido con el reloj solicita también cuatro
  días diarios de Open-Meteo; el calendario muestra los tres posteriores a hoy
  con icono, máxima y mínima. Se reutiliza la misma actualización, sin otra
  consulta ni caché; la ubicación se muestra solo como ciudad y el aviso de
  error aparece únicamente si los datos quedan desactualizados.
- **Configuración y apoyo**: nueve pestañas por dominio con páginas de eventos y
  fuentes, formularios y vistas previas unificados. La página de aportaciones
  usa PayPal.Me; no se procesan pagos ni se almacenan datos financieros.
- **Pruebas**: 208 pruebas QML (también a escala 2×) y 18 pruebas Python, con
  integración continua en cada push.

### 2.0.0 — clima y nuevo diálogo de configuración

- **Clima**: bloque junto al reloj con datos de **Open-Meteo**, búsqueda de
  ubicación, iconos del tema de KDE, temperatura, descripción, unidades,
  intervalo de actualización, tamaño, posición y estilo del icono, vista previa
  y estados de carga o error. El icono cambia según el código WMO y el día/noche;
  el tooltip incluye un resumen del tiempo.
- **Configuración reorganizada** en General, Apariencia, Clima, Distribución,
  Avanzado y Apoyar el proyecto, con cabeceras, descripciones y controles agrupados.
  Plasma conserva sus páginas nativas de Atajos de teclado y Acerca de. Los 37
  ajustes anteriores siguen disponibles y se añaden 13 de clima.
- **Diseño y accesibilidad**: espaciados y encabezados de Kirigami, etiquetas
  descriptivas, descripciones emergentes, foco nativo y mensajes de carga/error.
  Las páginas usan `Kirigami.FormLayout` y no duplican los botones Aplicar,
  Aceptar o Cancelar de Plasma. Cada página tiene su propia área de
  desplazamiento vertical con el margen exterior de la guía.
- **Panel adaptable**: clima a izquierda o derecha del reloj, giro del bloque en
  paneles verticales, descripción secundaria oculta en paneles, tamaño automático
  del icono y el ajuste automático del reloj de siempre.
- **Pruebas**: clasificación WMO, iconos, vista del clima, tooltip, interacción
  del contenedor y carga de las seis páginas de configuración. 97/97 pruebas en
  verde.
- **Proveedor**: se usa Open-Meteo, una API pública sin clave. Antes no había
  ningún proveedor meteorológico en el proyecto.

### 1.6.0 — flechas visibles e idioma del sistema/personalizado

- Las flechas de mes anterior/siguiente ya no usan iconos del tema: se dibujan
  como glifos de texto (`❮`/`❯`) con el color del texto del calendario, así que
  se ven en temas claros y oscuros.
- Nueva casilla **«Usar el idioma del sistema»** en *Hora y fecha*. El campo de
  idioma personalizado se deshabilita cuando está marcada.
- El idioma personalizado ahora se aplica también a los nombres de mes y día de
  la rejilla propia, a la fecha de la tarjeta de detalles y a las horas de las
  fases lunares. Los festivos siguen dependiendo del país del sistema.
- Pruebas de idioma personalizado en el reloj y en la rejilla del calendario.

### 1.5.0 — ripple animado y ajustes de lectura

- **Ripple animado** (`lib/M3Ripple.qml`) en los botones de navegación, «Hoy» y
  las celdas de día: el círculo crece desde el centro al pulsar y se desvanece
  al soltar.
- El color de los botones de la cabecera es ahora el mismo que el de los números
  del calendario (`surfaceText`), para mejorar su lectura. El acento queda para
  el día de hoy, el anillo y los puntos.
- El título de la fecha completa en la tarjeta de detalles baja de Headline a
  **Title**, un nivel menos, para no competir con el contenido.
- Nueva prueba del ripple de día y botón en `tst_calendario.qml`.

### 1.4.0 — jerarquía, tipografía y cuadrícula de Material 3

- **Jerarquía con contenedores**: la tarjeta de detalles usa
  `surfaceContainerHigh` y se separa de la superficie base por tono, sin borde ni
  sombra. Se definen los niveles Low, High y Highest.
- **Escala tipográfica M3**: Display, Headline, Title, Body y Label (con
  `labelLarge` para números y botones) se derivan de la fuente del tema; el mes
  usa Title, la fecha elegida Headline y las efemérides Body.
- **Cuadrícula de 8 dp**: márgenes, rellenos y separaciones usan los tokens
  `space8`, `space16`, `space24` y `space32`; `space4` queda solo para ajustes
  finos. Los botones de cabecera miden 40 dp (5 × 8).
- Se documenta por qué no aplica una Navigation Bar/Rail: el calendario no tiene
  destinos de navegación. Se usan los controles nativos de QtQuick/Plasma, no las
  librerías oficiales de Material 3 para Android, Flutter o Web.

### 1.3.1 — colores del calendario según el tema

- Corregido el conflicto de nombres con `onSurface` y `onPrimary` en
  `Material3.qml`: esos roles no seguían los cambios del tema y se quedaban en
  negro, así que el mes, los números de los días y el texto del día elegido se
  veían oscuros sobre fondos oscuros. Ahora los roles se llaman `surfaceText`,
  `primaryText` y `surfaceVariantText` y se actualizan con Kirigami.
- En temas oscuros, el acento de los textos, el anillo de hoy y los puntos
  (`accentText`) se aclara a partir del color de acento del tema para conservar
  el contraste, como hace Material 3 en modo oscuro.

### 1.3.0 — calendario Material 3

- La rejilla propia adopta el **aspecto del selector de fechas de Material 3**:
  botones circulares, títulos con más énfasis, días de la semana en mayúsculas,
  día elegido con relleno primario, día de hoy con anillo y capa de estado al
  pasar el cursor.
- Los colores se adaptan al **tema claro u oscuro de KDE** mediante los roles de
  `contents/ui/lib/Material3.qml`; no se impone una paleta fija de Google.
- El **panel de detalles** es ahora una tarjeta tonal con esquinas redondeadas,
  título con más énfasis y puntos de color primario en cada efeméride.
- El antiguo banderín de esquina se sustituye por un **punto indicador** bajo el
  número del día, como en Material 3.
- La opción del calendario nativo de KDE se mantiene, pero conserva el estilo
  propio de KDE; la rejilla propia es la que usa Material 3.

### 1.2.1 — revisión para Plasma 6.8

- La **alineación del texto** (izquierda / centro / derecha) ya se aplica de
  verdad a la hora y a la fecha; antes solo se centraba.
- La **reserva de ancho** se recalcula al cambiar tipografía, negrita, cursiva,
  espaciado o tamaño de la fecha. Antes solo crecía y el reloj podía quedarse
  más ancho de lo necesario.
- El **espaciado entre letras** se incluye al medir el texto, así que la hora y
  la fecha ya no se recortan cuando se separan las letras.
- La **rejilla propia** aparece de inmediato cuando no se usa el calendario
  nativo (antes el popup salía vacío 700 ms mientras decidía).
- El **día de hoy** se distingue del día elegido en la rejilla propia.
- Los **calendarios ICS con líneas vacías** ya no desalinean el origen de los
  eventos.

---

## Cómo se configura

Clic derecho sobre el reloj en el panel → **Configurar Reloj Digital+**. El diálogo
de Plasma organiza las opciones en **Hora y fecha**, **Tipografía**, **Apariencia**,
**Distribución**, **Clima**, **Calendario**, **Eventos y efemérides**, **Fuentes de
calendarios** y **Apoyar el proyecto**; Plasma añade por su cuenta las páginas nativas
**Atajos de teclado** y **Acerca de** (autoría, licencia y créditos).

Los cambios de una página son provisionales hasta pulsar **Aplicar** o
**Aceptar**; **Cancelar** los descarta. Hora y fecha, Tipografía, Apariencia,
Distribución y Clima incluyen vistas previas. Las del reloj reutilizan `ClockView`;
la del clima usa la última lectura guardada por el widget y aplica los valores
temporales de ubicación, unidad y aspecto sin consultar la red.

### Pestaña «Hora y fecha»

| Ajuste | Para qué sirve |
|---|---|
| Mostrar segundos | Si se desactiva, la hora solo se refresca cada minuto |
| Formato de hora | Automático (según el idioma activo) o preajustes `HH:mm`, `HH:mm:ss`, `hh:mm AP`… |
| Hora personalizada | Cualquier formato de Qt |
| Mostrar la fecha | Oculta la segunda línea; se deshabilita en modo compacto |
| Mostrar solo la hora y, al pasar el cursor, la fecha | Modo compacto: la fecha solo se muestra mientras el cursor está encima |
| Formato de fecha | Automático o preajustes; en modo compacto es el formato de la fecha del hover |
| Fecha personalizada | Cualquier formato de Qt |
| Usar el idioma del sistema | Si está marcado, ignora el idioma personalizado |
| Idioma personalizado | Se usa si la casilla anterior está desmarcada, p. ej. `es_MX` (vacío = idioma del sistema). Afecta a hora, fecha, tooltip y rejilla propia del calendario; los festivos siguen el país del sistema |

#### Modo compacto (fecha al pasar el cursor)

Con la casilla activada el reloj ocupa **una sola línea**: muestra la hora y,
mientras el cursor está encima, la sustituye por la fecha. Al salir el cursor
vuelve la hora.

- La fecha del hover usa el **formato de fecha** de esta misma página (por defecto,
  el formato largo del idioma: `miércoles 15 de octubre`).
- La casilla «Mostrar la fecha» se ignora en este modo y queda deshabilitada.
- **En modo compacto el ancho lo fija solo la hora**, porque la fecha únicamente
  aparece al pasar el cursor y no debe reservar sitio ni dejar huecos en blanco.
- **Con «Mostrar la fecha» (dos líneas) el ancho pasa a ser el de la línea más
  larga**, ya que la fecha está siempre a la vista: así se ve entera, sin recortes
  ni desplazamientos.
- Salvo que elijas que la fecha se adapte: ajuste **«Si la fecha no cabe»** de
  Distribución → *encogerla* (mínimo 5 pt) o *repartirla en dos líneas*. En esos
  dos casos el ancho lo sigue fijando la hora.
- **La hora y la fecha tienen tamaños independientes**: la fecha puede usar el
  mismo tamaño, una proporción de la hora o un tamaño fijo en puntos. Con el
  ajuste automático al panel, el reparto del alto tiene en cuenta la proporción.
- Dentro de una misma tipografía y formato la reserva de ancho **nunca encoge**:
  el panel no oscila al cambiar un número ni el nombre del día.
- El formato de hora **automático** no incluye la zona horaria. Un formato
  personalizado se respeta tal cual.
- En un panel vertical el bloque gira 90° y el ajuste automático sigue tomando
  como referencia el grosor del panel.

### Pestaña «Tipografía»

| Ajuste | Para qué sirve |
|---|---|
| Usar una tipografía distinta a la del tema | Desactiva el uso de la fuente del tema para la hora |
| Elegir tipografía… | Abre el selector de fuentes del sistema (familia + tamaño) |
| Ajustar el tamaño automáticamente al grosor del panel | El reloj escala solo; el tamaño manual queda deshabilitado |
| Tamaño (pt) | Tamaño manual de la hora cuando el ajuste automático está desactivado |
| Tamaño de la fecha | Independiente del de la hora: igual, proporción o tamaño fijo en pt |
| Tipografía de la fecha | Propia para la fecha: familia y estilo, independientes de la hora |
| Estilo de la fecha | Igual que la hora, normal, negrita, cursiva o ambas |
| Negrita / Cursiva | Énfasis del texto de la hora |
| Espaciado entre letras | Separación entre caracteres (0 = normal) |

El ajuste automático al panel y el tamaño manual de la hora están juntos en esta
página; la fecha conserva su propio tamaño relativo o fijo.

### Pestaña «Apariencia»

| Ajuste | Para qué sirve |
|---|---|
| Color de texto | Color propio si desactivas el color del tema |
| Contorno | Borde alrededor del texto; mejora la lectura sobre cualquier fondo |
| Fondo | Rectángulo detrás del reloj, con color, opacidad y redondeo |

### Pestaña «Distribución»

| Ajuste | Para qué sirve |
|---|---|
| Alineación del texto | Izquierda / Centro / Derecha |
| Si la fecha no cabe | Desplazarla, encogerla para que quepa o repartirla en dos líneas |
| Posición del bloque de clima | Izquierda o derecha del reloj; se aplica cuando el clima está activado en Clima |

El modo compacto está en **Hora y fecha** y el autoajuste tipográfico en
**Tipografía**. Esta página decide la alineación, el comportamiento de la fecha
cuando no cabe y la colocación relativa del clima.

### Pestaña «Clima»

| Ajuste | Para qué sirve |
|---|---|
| Activar información meteorológica | Muestra el bloque de clima junto al reloj |
| Ubicación | Búsqueda de ciudad, región o país; guarda nombre y coordenadas |
| Unidades | Celsius (°C) o Fahrenheit (°F) |
| Actualizar cada | Intervalo de actualización, de 5 a 180 minutos |
| Mostrar | Icono, temperatura y descripción por separado |
| Tamaño del icono | Automático, pequeño, mediano, grande o personalizado |
| Estilo del icono | Predeterminado, a color o monocromático |
| Vista previa | Última lectura guardada por el widget; refleja ubicación, unidad y aspecto temporales sin consultar la red |

Los datos los suministra **Open-Meteo**, un servicio público sin clave. La
ubicación se busca con el geocodificador de Open-Meteo. Se necesita conexión a
internet. La descripción se oculta automáticamente en los paneles cuando no cabe;
en el escritorio y en la vista previa se muestra.

### Pestaña «Calendario»

| Ajuste | Para qué sirve |
|---|---|
| Usar el calendario nativo de KDE | Sustituye la rejilla propia por el `MonthView` de Plasma |
| Marcar los días del calendario nativo con los plugins de KDE | Activa los plugins de festivos y efemérides en el calendario nativo; la rejilla propia usa sus propios datos de KDE |
| Usar el hemisferio sur para las estaciones | Invierte los nombres de la estación actual y de los inicios de estación; las fechas astronómicas no cambian |

El inicio de semana y los nombres de días/meses siguen la configuración regional.
La rejilla propia conserva su estilo Material 3 y sus marcadores; el calendario
nativo mantiene el estilo de KDE.

### Pestaña «Eventos y efemérides»

| Ajuste | Para qué sirve |
|---|---|
| Festivos oficiales | Días festivos oficiales de la región y de los calendarios que los declaran |
| Conmemoraciones nacionales | Días conmemorativos civiles y escolares |
| Celebraciones culturales | Celebraciones culturales y populares |
| Celebraciones religiosas | Celebraciones religiosas |
| Fechas internacionales | Días internacionales o mundiales |
| Fases lunares | Fases de los calendarios activos y cuartos calculados |
| Equinoccios y solsticios | Cambios de estación y fenómenos astronómicos puntuales |
| Eventos astronómicos | Eclipses, meteoros y otros eventos astronómicos puntuales |
| Efemérides históricas | Aniversarios y conmemoraciones históricas de las fuentes activas |
| Eventos personales | Calendarios propios o fuentes externas clasificadas como personales |
| Otras efemérides de los calendarios añadidos | Muestra el resto de acontecimientos de las fuentes externas |
| Añadir también la fase lunar calculada | Añade los cuartos lunares calculados a marcadores y detalles; no repite la fase si una fuente externa ya la trae |

La categoría **Eventos personales** está disponible para calendarios propios o
fuentes externas clasificadas como tales; no presenta datos ficticios y se puede
activar o desactivar como el resto. Todas las categorías alimentan tanto los
detalles como los marcadores.
Los valores antiguos de `tiposEfemerides` (`festivos`, `celebraciones`,
`lunares`, `estaciones`, `otras`) y los intermedios de la Fase 4 (`civil`,
`celebracion`, `astronomico`, `historico`, `personal`, `otro`) se siguen
leyendo: la página los muestra mapeados y, al tocar una casilla, guarda ya los
tokens canónicos granulares.

### Pestaña «Fuentes de calendarios»

| Ajuste | Para qué sirve |
|---|---|
| Fuentes del sistema | Información de los festivos regionales de KDE generados en la instalación |
| Usar los festivos del país del sistema | Descarga los calendarios de festivos de la región de KDE |
| Fases de la luna (Google Calendar) | Añade el calendario de fases lunares |
| Añadir los festivos de otro país | Añade los calendarios de festivos de ese país como fuentes externas |
| Calendarios externos | Lista con nombre, URL, categoría, prioridad, estado, última actualización y acciones para añadir, editar, actualizar, activar o eliminar |
| Calendarios propios | Lista de los ICS del manifiesto con su versión, licencia, categoría, activación y prioridad |

Las fuentes externas ya no se editan como un bloque de URLs. Se guardan en el
registro `fuentesCalendario` y cada una puede tener categoría, prioridad e
intervalo de actualización. La lista antigua `externalCalendarUrls` se migra de
forma idempotente la primera vez que se abre la página y se mantiene sincronizada
con las fuentes activas para no romper versiones anteriores. El estado y la fecha
de la última actualización se leen de la caché compartida.

### Pestaña «Apoyar el proyecto»

Reúne la aportación voluntaria mediante **PayPal.Me** y otras formas de
colaborar: repositorio, incidencias, propuestas de mejora, contribución al
código y dar una estrella. Ofrece tres cantidades sugeridas en MXN y una cantidad
libre que se indica directamente en PayPal.

La página no procesa pagos ni pide credenciales: construye una URL HTTPS
validada con `contents/js/paypal.js`, la entrega al navegador predeterminado y,
si no puede abrirse, muestra el error y permite copiar el enlace. No usa la API
de PayPal, claves, formularios de tarjeta, WebView ni almacenamiento de datos
financieros. La apertura del navegador no se presenta como confirmación de una
aportación.

La lógica admite MXN, USD y EUR y tiene importes sugeridos para las tres, pero
la interfaz mantiene MXN y la cantidad libre hasta confirmar el funcionamiento
de las otras monedas en la cuenta. La autoría, licencia y créditos siguen en la
página nativa **Acerca de**.

El módulo se prueba con `tests/tst_apoyo.qml` (construcción de URLs, selección,
cantidad libre, validación, fallo al abrir y copia del enlace, enlaces de GitHub,
adaptación al ancho, teclado y tema) y `tests/test_monetizacion.py` (FUNDING,
centralización de la URL y ausencia de referencias a la integración anterior).

### Códigos de formato (Qt)

| Código | Significado | Código | Significado |
|---|---|---|---|
| `HH` / `hh` | hora 24 h / 12 h | `dddd` | día de la semana completo |
| `mm` | minutos | `d` | día del mes |
| `ss` | segundos | `MMMM` / `MMM` | mes completo / abreviado |
| `AP` | AM/PM | `yyyy` | año |

El texto literal va entre comillas simples: `dddd d 'de' MMMM`.

---

## El clima

El bloque de clima se coloca junto al reloj cuando se activa en la pestaña
**Clima**. Los datos actuales los suministra **Open-Meteo**, una API pública sin
clave. La ubicación se busca con el geocodificador de Open-Meteo y se guarda como
nombre y coordenadas; no se envía ninguna petición si el clima está desactivado o
no hay ubicación. Se necesita conexión a internet.

El bloque compacto del panel sigue mostrando el tiempo actual. El calendario
emergente muestra el pronóstico de los próximos tres días con esta misma
instancia: icono, máxima y mínima. El proveedor solicita el tiempo actual y
cuatro días diarios y se usan los tres posteriores a hoy; no hay otra consulta,
otro temporizador ni otra caché. En el pronóstico, la ubicación se muestra solo
como ciudad, sin estado, región ni país.

### Estados e iconos

El código WMO que devuelve Open-Meteo se clasifica en una condición y se dibuja
con un icono del tema de KDE:

| Estado | Códigos WMO | Icono principal | Alternativa |
|---|---|---|---|
| Despejado de día | 0 | `weather-clear` | `weather-none-available` |
| Despejado de noche | 0 con `is_day = 0` | `weather-clear-night` | `weather-clear` |
| Parcialmente nublado | 1, 2 | `weather-few-clouds` | `weather-clouds` |
| Parcialmente nublado de noche | 1, 2 con `is_day = 0` | `weather-few-clouds-night` | `weather-few-clouds` |
| Nublado | 3 | `weather-overcast` | `weather-clouds` |
| Niebla | 45, 48 | `weather-fog` | `weather-none-available` |
| Lluvia ligera | 51–57, 61, 63, 66, 67, 80, 81 | `weather-showers-scattered` | `weather-showers` |
| Lluvia intensa | 65, 82 | `weather-showers` | `weather-showers-scattered` |
| Nieve | 71, 73, 75, 77, 85, 86 | `weather-snow` | `weather-none-available` |
| Tormenta eléctrica | 95, 96, 99 | `weather-storm` | `weather-showers` |
| Información no disponible | desconocido o sin datos | `weather-none-available` | `dialog-information` |

- Los iconos usan `Kirigami.Icon`. El estilo **monocromático** usa la variante
  `-symbolic`; los estilos **predeterminado** y **a color** usan la variante
  normal del tema (en Breeze ya es a color; si el tema no ofrece dos variantes,
  ambas se ven igual).
- Todos los nombres y sus alternativas se comprobaron en el tema instalado
  (Papirus-Dark hereda de Breeze y de hicolor).
- La temperatura se redondea y se muestra con °C o °F; el icono automático es
  más pequeño en el panel que en el escritorio.

### Panel, escritorio y tooltip

- El bloque incluye icono, temperatura y, si se activa, descripción. En los
  paneles la descripción se oculta automáticamente cuando no hay espacio; en el
  escritorio y en la vista previa se muestra.
- El bloque se coloca a la izquierda o a la derecha del reloj. En un panel
  vertical el contenido gira 90° y el reloj conserva su ajuste automático respecto
  al grosor.
- El tooltip añade una línea con el resumen del clima (por ejemplo «Clima: 22 °C,
  Parcialmente nublado»), además de la hora y la fecha. Si está cargando o no hay
  datos, lo indica; si falla una actualización, se conservan los últimos datos y
  el tooltip indica que no están actualizados.
- La vista previa de **Clima** usa la última lectura guardada por el widget y los
  valores temporales de la página; no crea consultas de red ni guarda nada.

### Límites

- El proveedor es fijo: Open-Meteo. No se selecciona el proveedor de KDE ni el
  plugin C++ del widget meteorológico oficial; así el widget sigue siendo QML
  puro. El pronóstico se limita a los tres días siguientes y se muestra en el
  calendario emergente; no hay pronóstico por horas.
- La ubicación se elige con el buscador; no hay entrada manual de coordenadas.
- El icono y la descripción dependen de las variantes que ofrezca el tema de
  iconos activo.
- La vista previa del clima muestra la última lectura guardada en el perfil
  local; si todavía no existe, lo indica y no inventa datos ni consulta la red.

---

## El calendario (clic en el reloj)

Al hacer clic en el reloj del panel se despliega un calendario del mes. La
activación la gestiona el propio widget (`activationTogglesExpanded: false` más un
`onActivated` que alterna `expanded`), igual que hacen los demás relojes en QML
puro: el mecanismo automático del containment no se puede verificar desde fuera y
podría provocar un doble toogle.

El clic izquierdo **se acepta siempre** (el widget lo consume y alterna `expanded`);
el botón derecho no se consume nunca, de modo que el menú contextual (y con él la
configuración) sigue funcionando.

Por defecto el popup usa la **rejilla propia** (`MonthGrid.qml`), con aspecto
Material 3, que permite marcar los días con efemérides y elegir cualquier día.
Si se activa «Usar el
calendario nativo de KDE» en la pestaña *Calendario*, se usa el **calendario
nativo de KDE** (`MonthView` de `org.kde.plasma.workspace.calendar`, el mismo
del reloj original) y, si su motor no arranca, cae de nuevo en la rejilla propia.

El motivo de que el nativo no arrancara es un fallo de una línea en el propio
`MonthView`: inicializa su motor de calendario con `today`, pero lo hace con un
alias que **se apunta a sí mismo** (`property alias today: calendarBackend.today`
dentro de un `Calendar` cuya `today: root.today`), así que el motor se queda sin
fecha, en el año 0, y su rejilla sale degenerada. `today` sí es escribible desde
fuera, de modo que el popup se la da al crearlo:

```qml
Component.onCompleted: {
    monthView.today = new Date();
    Qt.callLater(monthView.resetToToday);
}
```

En *Calendario* está la casilla **«Usar el calendario nativo de KDE»**
(desactivada por defecto): si la activas y su motor arranca, se usa el `MonthView`;
si no, se usa la rejilla propia.

A la izquierda del calendario se despliega un **panel con los detalles del día
seleccionado**: la fecha, las efemérides de los calendarios externos (con las
fases lunares traducidas), los festivos y conmemoraciones de la región de KDE,
el inicio de estación si cae ese día, la fase lunar calculada (si se ha activado)
y la etiqueta que publique el plugin nativo (si se usa el calendario de KDE con
sus marcas). El panel se muestra siempre que el día tenga una fecha válida.

Qué aportan los plugins de calendario (afecta igual al reloj stock):

| Plugin | Paquete | Qué aporta |
|---|---|---|
| `holidaysevents` | plasma-workspace | Festivos (usa las regiones ya configuradas, p. ej. `mx_es`) |
| `astronomicalevents` | kdeplasma-addons | Efemérides: fases lunares, solsticios… |
| `alternatecalendar` | kdeplasma-addons | Calendario alternativo. Va **deshabilitado a propósito**: publica números diminutos bajo cada día que a ese tamaño no se leen |

El gestor de plugins arranca **sin ninguno habilitado** (en el reloj stock lo
rellena su parte C++), así que el popup habilita los dos primeros por su cuenta.
Ojo con `populateEnabledPluginsList()`: fuera del reloj stock deja el gestor
bloqueado.

Efemérides que muestra el panel, calculadas o combinadas por el reloj:

- **Festivos y conmemoraciones de la región de KDE** (`FestivosKde.qml`, a partir
  de los datos generados de `libKF6Holidays.so`): las mismas entradas que el
  calendario de KDE, con su nombre en el idioma de la región.
- **Fases lunares**: se traducen y se explican (ver más abajo); opcionalmente se
  añaden los cuartos calculados por el reloj, con la misma fecha que use una
  fuente externa si ya está disponible.
- **Inicios de estación**: equinoccios y solsticios calculados con Meeus
  (`Estaciones.qml`).
- **Efemérides de los calendarios ICS**: festivos, celebraciones, etc., según su
  descripción y el calendario del que vengan.

La fecha lunar (`fechaLunar`, calendario islámico tabular) sigue calculada y
probada por si se quiere volver a mostrar, pero ya no aparece en el panel.

### Efemérides de un calendario externo

Los días que KDE marca en el calendario y no son festivos oficiales (Día de la
Raza, Día de los Fieles Difuntos…) **no se pueden leer desde QML**: su modelo de
eventos devuelve filas, pero ningún delegado de QML llega a crearse, y el API QML
de kholidays solo expone regiones, fases lunares y amanecer/atardecer. Por eso el
reloj puede leer un **calendario externo en formato ICS**, que es la forma de
tener todas las efemérides de un día.

Todo esto vive en la pestaña **Fuentes de calendarios** de los ajustes del widget.

Se admiten **varios calendarios a la vez** (se combinan y se deduplican). En la
pestaña *Fuentes de calendarios* hay una casilla para los festivos del país del sistema, otra
para las fases de la luna y una lista para administrar las fuentes externas:

| Fuente | Cómo se obtiene | Para qué |
|---|---|---|
| Festivos del país | Google Calendar y Apple (ICS), según el país del locale del sistema | Festivos oficiales y días como el Día de la Raza o los Fieles Difuntos |
| Fases de la luna | Google Calendar (ICS), independiente del país | Cuarto creciente, luna llena, luna nueva… con su hora |
| Los tuyos | Lista de fuentes externas del registro | Cualquier ICS: otro país, efemérides astronómicas, tu calendario |

Los festivos del país y las fases de la luna vienen **activados por defecto**. Se
descargan de forma asíncrona por HTTP/HTTPS, sin comandos de shell, con validación
de URL y de contenido y con **caché local por fuente** (seis horas por defecto,
configurable con el intervalo de cada fuente). Si una
fuente falla se conserva su último ICS válido y las demás siguen funcionando; sin
conexión se sigue teniendo lo calculado y lo que ya estaba en la caché.
Por seguridad, de momento solo se admiten URLs `http://` y `https://`; los
archivos ICS locales se incorporarán más adelante con un lector específico.

### Qué categorías se despliegan

Una lista de casillas decide qué categorías aparecen **a la vez** en los detalles
del día y en los marcadores del calendario:

| Categoría | Origen |
|---|---|
| Festivos oficiales | Entradas `public` de KDE; ICS con descripción de festivo oficial; categoría propia documentada |
| Conmemoraciones nacionales | Entradas civiles/escolares de KDE; ICS de calendarios de festivos sin indicación de festivo oficial |
| Celebraciones culturales | Entradas culturales de KDE; ICS con celebración sin indicios religiosos ni históricos |
| Celebraciones religiosas | Entradas religiosas de KDE; ICS con indicios religiosos en título o descripción |
| Fechas internacionales | Títulos «Día Internacional»/«Día Mundial»; entradas civiles o escolares con ese título |
| Efemérides históricas | Entradas `commemorative` de KDE; ICS con descripción histórica o aniversario |
| Fases lunares | Calendario de fases y cuartos calculados opcionales |
| Equinoccios y solsticios | Estaciones calculadas; ICS con equinoccio/solsticio en el título |
| Eventos astronómicos | ICS con eclipses, meteoros u otros fenómenos astronómicos puntuales |
| Eventos personales | Calendarios propios o fuentes externas con categoría personal |
| Otras efemérides | ICS que no encaja en ninguna de las categorías anteriores |

### Gestor central de acontecimientos

`GestorEventos.qml` es la única entrada para el calendario, los detalles y el
tooltip. Hay una sola instancia, creada en `main.qml`, y el popup y el tooltip la
comparten; las herramientas que instancian el popup por separado usan un respaldo
local. Combina:

- los calendarios ICS, con su procedencia por URL;
- los calendarios propios incrustados o remotos del manifiesto;
- las fuentes externas del registro, con su categoría, prioridad y caducidad;
- los festivos y conmemoraciones regionales de KDE;
- las estaciones calculadas;
- los cuatro cuartos lunares calculados, si se activa esa opción.

Cada ficha normalizada conserva UID, `RECURRENCE-ID`, regla, zona horaria,
duración, estado, país, región, idioma, evento original, fuente, prioridad,
metadatos `X-RELOJPLUS-*` y varias fuentes. La combinación usa
`contents/js/eventos.js` y `contents/js/recurrencia.js`:

- un mismo UID y `RECURRENCE-ID` identifican la misma ocurrencia;
- una fase o estación tiene una clave semántica propia;
- si no hay identidad fuerte se compara título, inicio, fin y carácter de todo el
  día. Dos fichas con descripciones no vacías distintas no se fusionan, para no
  esconder acontecimientos diferentes que solo comparten título y fecha;
- dos citas de la categoría personal con UID distintos no se fusionan por
  parecido, y dos `X-RELOJPLUS-EVENT-ID` distintos tampoco;
- las fuentes ganadoras se guardan en `fuentes` y no se pierde su procedencia;
- para elegir la ficha principal se evalúa la prioridad **de la categoría final**
  del grupo: KDE tiene prioridades propias por categoría (por ejemplo 100 en
  festivos oficiales), las fases calculadas ceden ante una fuente externa, las
  estaciones calculadas conservan su instante de Meeus frente a una fuente
  genérica, y las fuentes propias o registradas usan la prioridad del manifiesto
  o del registro. Si no hay prioridades se conserva el orden de llegada;
- los eventos de varios días alimentan todos los días que abarcan (`DTEND` es
  exclusivo, como en iCalendar);
- el analizador reconoce `DURATION`, `STATUS` (los cancelados no se publican),
  `SEQUENCE`, `LAST-MODIFIED`, `RDATE`, `RECURRENCE-ID`, `TZID`, `CATEGORIES`
  y metadatos `X-RELOJPLUS-*` (`CATEGORY`, `COUNTRY`, `REGION`, `EVENT-ID`,
  `HISTORICAL-YEAR`, `SUBCATEGORY`, `LANGUAGE`);
- las reglas anuales, mensuales, semanales y diarias con `COUNT`, `UNTIL`,
  `BYMONTH`, `BYMONTHDAY`, `BYDAY`, `EXDATE`, `RDATE` y sobrescrituras
  `RECURRENCE-ID` se expanden en el rango consultado. `BYSETPOS` no está
  implementado; `TZID`/`VTIMEZONE` se interpretan como hora local y solo `Z` se
  trata como UTC, porque QML no expone `QTimeZone`. `SEQUENCE` y
  `LAST-MODIFIED` se conservan, pero la resolución fina entre dos
  sobrescrituras del mismo evento queda pendiente.
- la caducidad de cada fuente se toma de `actualizacionHoras` cuando está
  indicada; si no, se mantienen las seis horas de la caché general.

Los calendarios ICS ya no se clasifican por el mero hecho de ser añadidos a
mano. Los calendarios públicos de Google y Apple tampoco convierten todo en
festivo oficial: una entrada sin descripción ni categoría propia cae en
conmemoraciones, y el resto se clasifica por título, descripción o categoría
propia. Un calendario personal sin descripción cae en «Otras».
La fase calculada se omite cuando una fuente externa ya trae esa misma fase
cerca de la fecha estimada, de modo que marcadores y detalles usan la misma
fecha. El texto diario de la fase (`Fase de la luna: …`) se conserva como
información adicional cuando no hay un cuarto concreto ese día.

### Rendimiento y caché

- Hay **un solo gestor** para el popup, los detalles y el tooltip; el tooltip ya
  no crea una segunda instancia de las fuentes.
- Las consultas por intervalo se guardan en una caché con versión. Una consulta
  de un día completo calienta el mes; los marcadores del mes y los detalles del
  día se derivan de la misma expansión. Las consultas contenidas se filtran sin
  volver a expandir recurrencias ni a fusionar fuentes.
- La invalidación ocurre al cambiar fuentes, filtros, datos descargados,
  calendarios propios, festivos de KDE o preferencias de cálculo. Una consulta
  normal no incrementa la versión ni invalida nada.
- Los ICS externos se analizan cuando cambia su texto y los propios cuando cambia
  el manifiesto; seleccionar una fecha no vuelve a analizar archivos.
- La lista de URLs efectivas solo reconstruye las fuentes si cambia de verdad;
  un cambio de prioridad, categoría o intervalo no reinicia las descargas.
- El resumen de acontecimientos del tooltip se recalcula una vez por minuto, no
  en cada segundo del reloj. El próximo evento se busca con la misma caché de
  intervalos.
- La caché de intervalos es de memoria y se reconstruye al iniciar la sesión; la
  caché persistente de los ICS sigue siendo la de cada fuente.

### Las fases lunares se traducen y se explican

El calendario de fases de Google titula sus eventos en inglés y **con la hora en
UTC** («First quarter 4:13pm»). El panel los traduce y les pone el icono de la
fase:

| En el calendario | En los detalles del día |
|---|---|
| `New moon 12:36pm` | 🌑 Luna nueva (06:36) |
| `First quarter 4:13pm` | 🌓 Cuarto creciente (10:13) |
| `Full moon 10:27pm` | 🌕 Luna llena (16:27) |
| `Last quarter 8:31pm` | 🌗 Cuarto menguante (14:31) |

Las horas son las de tu zona (el calendario las da en UTC, así que se convierten)
y, si la fase cae en otro día local, se indica entre paréntesis. Lo hace
`Luna.qml`, que no usa traducciones para poder probarse: reconoce las cuatro
fases, saca la hora del título, la convierte y da el icono (los glifos de luna de
Unicode, que se ven con Noto Color Emoji).

### Aspecto Material 3

La rejilla propia sigue el **selector de fechas de Material 3** y toma los
colores del tema de KDE (`contents/ui/lib/Material3.qml`):

- **Primary** = color de acento (`Kirigami.Theme.highlightColor`), con
  **primaryText** para el texto del día elegido.
- **accentText** = acento legible sobre la superficie; en temas oscuros se aclara
  un poco para conservar el contraste (número y anillo de hoy, y puntos).
- **Surface / surfaceText** = fondo y texto del tema.
- **surfaceVariantText** para etiquetas y días de otro mes;
- **surfaceContainerLow / High / Highest** para la jerarquía tonal. El fondo del
  popup es la superficie base; las tarjetas de acontecimientos usan
  **surfaceContainer** y el pronóstico queda sobre la superficie base, sin borde
  ni sombra.
- Capas de estado del 8 % al pasar el cursor y del 12 % al pulsar.

**Escala tipográfica**: `Material3.qml` define los roles Display, Headline,
Title, Body y Label (con `labelLarge` como variante de Label para números de día
y botones). Los tamaños se derivan de la fuente del tema para respetar el
escalado de KDE. El mes de la cuadrícula usa Title, la fecha de la cabecera (día
y número) Headline, las tarjetas de acontecimientos Body y la cabecera de días
Label. Display queda reservado para títulos grandes y no se usa en el popup.

**Cuadrícula de 8 dp**: los tokens `space4`, `space8`, `space16`, `space24` y
`space32` se usan en rellenos, separaciones y márgenes: 16 dp en los márgenes
exteriores y en la separación entre la fecha, la lista y el pronóstico; 10 dp en
el interior de las tarjetas; 8 dp entre tarjetas; 16 dp entre las tarjetas y la
barra de desplazamiento; y 40 dp (5 × 8) en los botones de la cabecera. Los 4 dp
quedan solo para ajustes finos, como los marcadores de categoría.

La cabecera tiene botones circulares para mes anterior y siguiente, un botón de
texto «Hoy» (deshabilitado al 38 % cuando ya estás en el mes actual) y el mes con
más énfasis. Los días de la semana van en mayúsculas, con seminegrita y
espaciado. El día elegido llena el círculo con el color primario; el de hoy lleva
un anillo de acento; los días de los meses vecinos se atenúan al 38 %; y al pasar
el cursor aparece un círculo de estado. Se mantienen las 6 semanas fijas para que
el popup no cambie de altura.

Las flechas de navegación son glifos de texto (`❮`/`❯`) con `surfaceText`, no
iconos del tema: así no dependen de que el tema de iconos tenga una variante
clara y se intercambian en idiomas de derecha a izquierda.

Los botones de la cabecera usan `surfaceText`, el mismo color que los números
normales del calendario. Tanto esos botones como las celdas de día tienen un
**ripple animado** (`lib/M3Ripple.qml`) que crece desde el centro al pulsar y se
desvanece al soltar; el color de la onda es el del contenido del control.

El panel izquierdo (`CalendarDetails.qml`) recibe los acontecimientos
estructurados. La fecha se muestra arriba en una sola línea con el día completo
y el número; las tarjetas individuales conservan el marcador de categoría, dos
líneas de texto, tooltip y botón de detalles. No se pintan encabezados de
sección ni de agrupación: la clasificación queda en el orden y en el marcador
(forma y color). La barra vertical reserva un canal propio de 8 dp más 16 dp de
seguridad, de modo que las tarjetas no cambian de ancho. Debajo, separado por un
divisor, se muestra el pronóstico de los próximos tres días. La información
contextual (fase lunar y estación) sigue en la propiedad `informacion`, pero ya
no se muestra en el panel. Los detalles ampliables —descripción, año original,
años transcurridos, lugar, fuentes y enlace— se despliegan por evento.

Este es un popup de calendario, no una aplicación con destinos: por eso no se
añade una Navigation Bar/Rail. La adaptación se resuelve con el panel lateral de
detalles y contenedores tonales. Tampoco se pueden usar las librerías oficiales
de Material 3 para Compose, Flutter, Android Views o Web en un plasmoid QML de
Plasma; se usan los controles nativos de QtQuick/Plasma y los estados de
Material 3 se implementan con capas de estado.

### Marcadores por categoría en los días con efemérides

Los días que tienen algo —festivos, conmemoraciones, religiosos, fases lunares,
estaciones…— llevan hasta **tres marcas** pequeñas bajo el número, una por
categoría principal, siempre que el día tenga espacio. El resto de categorías
queda enumerado en el nombre accesible de la celda. Los días sin nada no llevan
marcas.

Los festivos oficiales usan un cuadrado, las efemérides históricas un rombo y
los eventos personales un anillo; el resto son círculos. Los colores salen de
los roles del tema, pero la diferencia de forma permite distinguir los grupos
principales sin depender solo del color. El nombre accesible de cada celda
incluye la fecha completa y las categorías presentes.

Los marcadores y los detalles salen del **mismo modelo filtrado** del gestor
central: un día marcado en la rejilla Material 3 tiene su grupo correspondiente
en los detalles. Los eventos de varios días marcan todos los días que abarcan.

**¿Por qué salen dos días de la Revolución?** Porque son dos cosas distintas, y
las dos vienen del fichero de KDE: el **20 de noviembre** es la fecha histórica
(`"Día de la Revolución Mexicana" public on november 20`) y el **tercer lunes de
noviembre** —el 16 en 2026— es el **descanso oficial**, porque desde 2006 los
festivos se trasladan al lunes (`"Descanso por el día de la Revolución
Mexicana" public school on third monday in november`). Pasa igual con la
Constitución (5 de febrero y el primer lunes) y con Juárez (21 de marzo y el tercer
lunes).

### Los festivos de KDE, como una fuente más

El calendario de KDE es el que trae los datos más completos (festivos,
conmemoraciones civiles, culturales, religiosas y escolares), pero su API QML no
permite consultarlos. Sus ficheros, eso sí, **van dentro de
`libKF6Holidays.so` sin comprimir**, así que se pueden leer:

- `tools/kde_festivos.py` extrae la región configurada en KDE **de este equipo**
  (del fichero `plasma_calendar_holiday_regions`) y genera el
  `contents/js/festivosKde.js` de la **copia instalada**. El que está en el
  repositorio es una plantilla vacía; con `--salida RUTA` se puede escribir en
  otro sitio. No está hecho para ningún país: cada cual genera los suyos (probado
  con `mx_es` 34 entradas, `de_de` 24, `fr_fr` 31, `us_en` 38).
- El instalador lo ejecuta solo, en cada instalación o actualización. Si cambias
  de región en KDE, vuelve a lanzar `./install.sh`.
- `FestivosKde.qml` interpreta sus reglas: fechas fijas, enésimos días de la
  semana («tercer lunes de marzo»), relativas a la Pascua («easter minus 2») y
  «<día> after <fecha>». La categoría del fichero se traduce a la taxonomía del
  panel: `public` → festivos oficiales; `civil` → conmemoraciones o fechas
  internacionales; `religious` → celebraciones religiosas; `cultural` →
  celebraciones culturales; `school` → conmemoraciones o fechas internacionales;
  `commemorative` → efemérides históricas; `seasonal` se descarta por ser un
  cambio de horario. Cada entrada conserva también el tipo antiguo
  (`festivos`/`celebraciones`) para no romper consumidores anteriores.

Así los detalles del día incluyen lo mismo que marca el calendario de KDE, con el
nombre completo.

### Calendarios propios

La colección futura de ICS del proyecto vive fuera del código de representación,
en la carpeta `calendarios/`. El repositorio incluye un manifiesto **vacío** para
no inventar hechos históricos o astronómicos:

```text
calendarios/
    manifiesto.json
    (subcarpetas por país, tema o astronomía con sus .ics)
```

Cada entrada del manifiesto tiene `id`, `nombre`, `descripcion`, `categoria`,
`pais`, `idioma`, `formato`, `version`, `origen`, `url`, `archivoLocal`,
`prioridad`, `actualizacionHoras`, `licencia` y `referencias`. Una fuente local
usa `archivoLocal` relativo a `calendarios/`; una remota usa `url`. Si se indican
ambas, se incrusta la copia local y no se descarga la URL.

QML puro no puede leer archivos arbitrarios del sistema, así que
`tools/generar_calendarios.py` valida el manifiesto y los ICS y los incrusta en
`contents/js/calendariosPropios.js`. El instalador y `empaquetar.sh` ejecutan el
generador; el widget nunca lee el `.ics` en tiempo de ejecución. Para añadir un
calendario basta con colocar el archivo y su ficha en el manifiesto y volver a
instalar: no se toca `main.qml`.

```bash
python3 tools/generar_calendarios.py
```

El generador rechaza rutas fuera de `calendarios/`, extensiones distintas de
`.ics`, archivos sin `VCALENDAR`, categorías desconocidas, ids duplicados y URLs
que no sean `http(s)`. No descarga nada durante la generación.

Los metadatos propios opcionales de los eventos son
`X-RELOJPLUS-CATEGORY`, `X-RELOJPLUS-COUNTRY`, `X-RELOJPLUS-REGION`,
`X-RELOJPLUS-EVENT-ID`, `X-RELOJPLUS-HISTORICAL-YEAR`,
`X-RELOJPLUS-SUBCATEGORY` y `X-RELOJPLUS-LANGUAGE`. Un ICS estándar sigue
funcionando sin ellos. El año original se conserva aparte de la fecha de la
instancia visible, para poder mostrar «en 1810…» y calcular los años transcurridos
sin confundir el año histórico con el del calendario.

Los calendarios propios aparecen en *Fuentes de calendarios*, donde se pueden
activar y cambiar de prioridad; la categoría y el nombre se toman del manifiesto.

### El popup vuelve siempre al día de hoy

Plasma **no vuelve a crear** la representación del popup: la reutiliza. Por eso
el calendario se quedaba en el último día y mes seleccionados. Ahora el widget le
avisa cuando se abre (`abierto`) y el popup vuelve a hoy: pone al día la fecha de
referencia (por si ha pasado la medianoche), recoloca el calendario nativo y el
de respaldo, y con ellos los detalles del día.

### Los calendarios salen del país del sistema

El widget **no está hecho para ningún país**. Mira el idioma y el país de la
configuración regional (por ejemplo `es_MX`) y de ahí saca los festivos que
correspondan, así que quien lo instale en Alemania ve los alemanes sin tocar
nada. Se usan dos fuentes públicas, las dos en formato ICS:

| Fuente | Patrón | Cobertura |
|---|---|---|
| Google Calendar | Identificadores irregulares, así que van en una **tabla con 15 países comprobados uno a uno** | La más completa: incluye días que no son festivos oficiales |
| Apple (calendars.icloud.com) | **Sistemático**: `pais_idioma.ics`, el mismo código de región que usa KDE (`mx_es`) | Respaldo para cualquier país; si no existe, no aporta nada |

Se piden los dos y se combinan: si uno no existe o no trae eventos, no pasa nada,
y lo que venga repetido se deduplica. En *Fuentes de calendarios* se puede desactivar el
automático, añadir los festivos de otro país del desplegable o añadir cualquier
URL como fuente externa.

Las casillas son **independientes**: desmarcar los festivos del país no quita las
fases lunares ni los calendarios añadidos a mano. Costó un arreglo, porque el
calendario de la luna estaba dentro de la misma casilla y al desmarcarla
desaparecía también (y si no había ningún calendario propio, no quedaba nada).

Los detalles, el tooltip y los marcadores de la rejilla Material 3 los rellena el
**gestor central** con esos calendarios, los festivos regionales de KDE y lo que
calcula el propio reloj. La rejilla Material 3 **no usa nunca los plugins
nativos**, así que no puede duplicar sus marcadores con los del gestor.

El calendario nativo de KDE es un modo aparte. Sus plugins `holidaysevents` y
`astronomicalevents` quedan **desactivados** por defecto porque su modelo de
eventos no se puede leer desde QML (devuelve filas, pero no se crea ningún
delegado). Si se activan desde la casilla del calendario nativo, sus marcas
pertenecen a ese modo y sus etiquetas se incorporan a los detalles del día en el
grupo «Otras efemérides» solo si no coinciden con un evento del gestor. Las
limitaciones de esa integración son las del propio `MonthView`; no se usan APIs
privadas para forzar el gestor dentro del calendario nativo.

Las estaciones se calculan porque el plugin de KDE publica «fases lunares,
solsticios y equinoccios»: las fases ya llegaban por el calendario, pero los
solsticios y equinoccios no los mostraba nadie, y por eso el calendario marcaba
días que después no aparecían en los detalles. Se usa el algoritmo de Meeus
(polinomios, 24 términos periódicos y corrección ΔT), **comprobado contra el API
de estaciones del Observatorio Naval de Estados Unidos**: acierta dentro de dos
minutos en 2026 y 2027, incluido el caso de que el equinoccio de septiembre de
2026 cae en hora local el día 22 aunque en UTC sea el 23.

Los inicios de estación siguen siendo acontecimientos puntuales. La **estación
actual** se muestra como información del día, no como un evento; sus nombres y
los de los inicios se invierten si se activa el hemisferio sur, sin cambiar las
fechas astronómicas. Un equinoccio o solsticio que llegue en un ICS externo se
reconoce por su nombre o su mes y se fusiona con el calculado mediante el código
de estación.

El gestor central deduplica por UID/`RECURRENCE-ID`, por clave semántica o, si no
hay identidad fuerte, por título, inicio, fin y carácter de todo el día; dos
fichas con descripciones diferentes no se fusionan. Un festivo que venga en dos
calendarios sale una vez con ambas procedencias guardadas.

La lista completa de eventos con sus títulos **no se puede leer desde QML**: el
modelo los entrega en un contenedor C++ opaco. Para eso está el calendario del
reloj stock, o una app de calendario con el clic central.

La rejilla propia, que es el respaldo y también lo que se ve en las pruebas
automatizadas, incluye:

- Cabecera con el mes y el año en tu idioma, con flechas para mes anterior y
  siguiente (se intercambian automáticamente en idiomas de derecha a izquierda).
- Botón **Hoy** para volver al mes actual (se deshabilita si ya estás en él).
- Nombres de los días según el primer día de la semana de tu locale.
- Día elegido resaltado con el color de selección; el día actual se distingue
  además con un anillo si se ha elegido otro.
- **Siempre 6 semanas (42 celdas)**, para que el popup no cambie de tamaño al
  pasar de un mes de 5 semanas a uno de 6.

---

## Tooltip, clics y calendario (como el reloj de KDE)

**Tooltip** (al pasar el ratón, como el reloj digital de Plasma):

```
12:20:41 p.m. hora estándar central
jueves, 15 de octubre de 2026
Clic: calendario
Festivo: Día de la Independencia
Hoy: Luna llena · Conmemoración de ejemplo
Próximo: 16 oct · Otro acontecimiento
Clima: 22 °C, Parcialmente nublado
```

- Primera línea: la hora **con su zona horaria** (tomada del formato largo del
  idioma, que es donde Qt incluye el nombre de la zona).
- Segunda línea: la **fecha completa** más las pistas de los botones.
- Línea opcional de acontecimientos: el **festivo oficial** del día, hasta dos
  acontecimientos destacados (con prioridad para la fase, la estación o el
  evento astronómico) y el próximo evento posterior al día actual. El texto sale
  del mismo gestor central que el calendario y respeta los filtros de categorías.
- Última línea opcional: el resumen del clima, si está activado y tiene
  ubicación. Muestra carga o falta de datos cuando corresponde.
- Tiene su propio temporizador de un segundo, para que los segundos del tooltip
  avancen aunque el reloj del panel no los muestre. Los acontecimientos se
  recalculan una vez por minuto, no en cada segundo.
- La pista del clic central solo aparece si hay una aplicación de calendario
  instalada (`ApplicationIntegration.calendarInstalled`).

**Botones**:

| Botón | Qué hace |
|---|---|
| Izquierdo | Abre el calendario del mes (popup) |
| Central | Abre la aplicación de calendario/correo de KDE, si está instalada |
| Derecho | Menú contextual del panel (aquí está «Configurar») — nunca se consume |

El clic lo consume el propio widget y alterna `expanded`, con
`activationTogglesExpanded: false` para que el framework no lo haga también (sería
un doble toogle: abrir y cerrar de golpe). Es el mismo patrón que usa Panel
Colorizer. El clic izquierdo **se acepta siempre**: en modo edición eso implica
que el widget no se puede arrastrar agarrándolo del reloj (igual que los demás
relojes en QML puro).

La integración con la aplicación de calendario viene del módulo **privado**
`org.kde.plasma.private.digitalclock` (el mismo que usa el reloj de KDE) y se
carga de forma tolerante a fallos: si algún día desaparece, el reloj sigue
funcionando sin esa acción y sin la pista en el tooltip.

---

## Arquitectura, dependencias y límites

### Flujo de datos

`main.qml` resuelve la configuración con `registro.js` y el manifiesto de
`calendariosPropios.js`, y crea **una sola instancia de `GestorEventos`**. Esa
instancia alimenta el popup y el tooltip. El gestor combina, en este orden,
`CalendarioExterno` (con `FuenteCalendario`), `FestivosKde`, `Estaciones` y
`Luna`; después aplica la taxonomía de `eventos.js`, las recurrencias de
`recurrencia.js` y la deduplicación. La presentación se reparte entre
`CalendarPopup`, `MonthGrid`, `CalendarDetails`, `EventoTexto`,
`CategoriaEvento`, `TooltipInfo` y `TooltipBox`. Ningún componente visual
descarga, clasifica ni fusiona eventos por su cuenta.

### Configuración

`contents/config/main.xml` declara **52 claves** y `config.qml` las organiza en
9 categorías. `tests/check_config_keys.py` comprueba que cada clave tenga una
sola página dueña. Las preferencias antiguas se migran:

- `tiposEfemerides` acepta los tokens antiguos y los intermedios de la Fase 4.
- `externalCalendarUrls` se convierte de forma idempotente en la lista de fuentes
  del nuevo registro `fuentesCalendario`.
- La lista de URLs antigua se mantiene sincronizada con las fuentes activas.

### Modelo y deduplicación

El modelo común está documentado en la sección del gestor: UID, recurrencia,
título, descripción, categoría, fechas, zona horaria, país, región, idioma,
fuente, prioridad, estado, metadatos propios, año histórico y procedencias. La
deduplicación prioriza identidades fuertes (UID y `RECURRENCE-ID`, fase lunar o
estación) y solo después el parecido de título y fechas; dos descripciones
distintas o dos eventos personales con UID distinto impiden la fusión. La
prioridad se evalúa para la categoría final y la procedencia completa se
conserva en `fuentes`.

### ICS y calendarios propios

El analizador cubre los campos de la Fase 5, recurrencias, excepciones, eventos
cancelados y metadatos `X-RELOJPLUS-*`. Los calendarios propios se incorporan con
`calendarios/manifiesto.json` y `tools/generar_calendarios.py`; los ICS se
incrustan en la instalación y nunca se leen como archivos locales desde QML. Las
características no cubiertas están detalladas en la sección de compatibilidad y
en el apartado siguiente.

### Dependencias

- Plasma 6, Qt 6 / Qt Quick y KDE Frameworks 6 (Kirigami, Plasma Workspace).
- `kholidays`/`libKF6Holidays` para generar los festivos regionales de KDE.
- Python 3 para `tools/kde_festivos.py` y `tools/generar_calendarios.py`.
- `gettext` (`msgfmt`) para las traducciones.
- `qmltestrunner` y `qmllint` para las suites y la validación.
- Red para los calendarios ICS y Open-Meteo; el widget puede funcionar con la
  caché o sin esas fuentes.
- `org.kde.plasma.private.digitalclock` es una dependencia opcional y tolerante a
  fallos para abrir la aplicación de calendario.

No se ha añadido una biblioteca iCalendar externa; el analizador propio está
cubierto por pruebas y sus límites están documentados.

### Limitaciones conocidas

- `TZID`/`VTIMEZONE` no se convierten completamente: las fechas `Z` se tratan
  como UTC y el resto como hora local; no se implementan todos los cambios de
  horario de un VTIMEZONE.
- `BYSETPOS` no está implementado. `SEQUENCE` y `LAST-MODIFIED` se conservan,
  pero no resuelven aún dos sobrescrituras del mismo evento.
- La caché de intervalos es de memoria y se reconstruye al iniciar la sesión;
  no persiste entre sesiones. Los cambios de zona horaria del sistema no
  invalidan explícitamente esa caché.
- Los calendarios propios locales requieren regenerar e instalar; no se leen
  archivos locales arbitrarios en tiempo de ejecución.
- Los plugins nativos del calendario de KDE son un modo aparte y sus etiquetas
  solo se incorporan a los detalles como información adicional.
- La colección de calendarios propios está vacía a propósito para no inventar
  efemérides.

### Resultados de pruebas

Actualmente pasan **208 pruebas QML**, también con `QT_SCALE_FACTOR=2`, y
**18 pruebas Python**; `qmllint` no informa errores y las traducciones no tienen
cadenas pendientes. La integración continua ejecuta todo ello en cada push o
pull request.

---

## Desarrollo

```bash
# editar los .qml y volver a instalar
kpackagetool6 -t Plasma/Applet -u .
systemctl --user restart plasma-plasmashell.service

# probar en una ventana aislada, sin tocar el panel
plasmawindowed org.daniel.relojplus

# validar sintaxis y tipos (¡usa el de Qt6, no /usr/bin/qmllint que es Qt5!)
/usr/lib/qt6/bin/qmllint -I /usr/lib/qt6/qml contents/ui/main.qml

# ver los errores de QML de verdad (el logging de Qt está silenciado por defecto)
QT_FORCE_STDERR_LOGGING=1 plasmawindowed org.daniel.relojplus
```

La integración continua ejecuta las suites QML, las pruebas Python de los
generadores, la comprobación de claves de configuración y una segunda pasada de
toda la batería QML con `QT_SCALE_FACTOR=2` para cubrir el escalado HiDPI. Las
pruebas no usan servicios externos activos: los ICS se inyectan como texto y las
descargas se simulan con un transporte falso.

### Cobertura de los casos obligatorios

| Caso | Dónde está probado |
|---|---|
| Una misma fuente registrada dos veces | `tst_calendario_externo` 09; `tst_gestor_eventos` 27 |
| Festivo obtenido de tres proveedores | `tst_gestor_eventos` 26 |
| Dos acontecimientos con el mismo título | `tst_gestor_eventos` 02 |
| Dos citas personales a la misma hora | `tst_gestor_eventos` 12 |
| Fase lunar desde varias fuentes | `tst_gestor_eventos` 06 y 28 |
| Equinoccio duplicado | `tst_gestor_eventos` 25 |
| Acontecimiento de varios días | `tst_gestor_eventos` 03 |
| Acontecimiento de día completo | `tst_calendario_externo` 02; `tst_gestor_eventos` 03 |
| Recurrencia anual | `tst_gestor_eventos` 09; `tst_recurrencia` 01 |
| Excepción y sobrescritura de recurrencia | `tst_recurrencia` 04 y 09 |
| Cambio de zona horaria | `tst_calendario_externo` 15 para UTC/local; `TZID`/`VTIMEZONE` limitado |
| ICS malformado | `tst_calendario_externo` 04 y 13 |
| Fuente remota no disponible | `tst_calendario_externo` 10 y 14 |
| Actualización que conserva los últimos datos | `tst_calendario_externo` 10 y 12 |
| Fuente deshabilitada | `tst_gestor_eventos` 17 y 29 |
| Marcadores y detalles del día | `tst_gestor_eventos` 21 y 30; `tst_calendar_details` |
| Migración de preferencias anteriores | `tst_eventos_config`; `tst_fuentes_config` |
| Tema claro y oscuro | `tst_tema` 01 y 02 |
| Escalado HiDPI | pasada de CI con `QT_SCALE_FACTOR=2` |
| Funcionalidades meteorológicas | `tst_clima`; `tst_weather_forecast` |

### Con git y GitHub

El repositorio es <https://github.com/danymhursus/reloj-digital-plus>. 

### Estructura

```
org.daniel.relojplus/
├── .github/workflows/pruebas.yml      # CI: suites QML y comprobaciones Python
├── .github/FUNDING.yml               # apoyo oficial mediante PayPal
├── .gitignore
├── metadata.json                     # identidad del plasmoid (Plasma/Applet)
├── install.sh                        # instalación/actualización
├── empaquetar.sh                     # paquete para KDE Store
├── Messages.sh                       # extrae los textos traducibles
├── po/                               # plantilla .pot y traducciones .po
├── tools/kde_festivos.py             # genera los festivos de la región
├── calendarios/
│   ├── manifiesto.json               # manifiesto vacío de la colección futura
│   └── LEEME.md                      # estructura y proceso de incorporación
├── tools/generar_calendarios.py      # valida e incrusta los ICS propios
├── tests/
│   ├── tst_hover.qml                 # reloj, modo compacto, tipografía, alineación
│   ├── tst_clima.qml                 # WMO, iconos, vista, tooltip e interacción
│   ├── tst_calendario.qml            # pruebas de la aritmética del calendario
│   ├── tst_calendarios_pais.qml      # calendarios que corresponden a cada país
│   ├── tst_festivos_kde.qml          # reglas de los festivos de KDE
│   ├── tst_config.qml                # carga de verdad las 9 páginas de configuración
│   ├── check_config_keys.py          # cada clave cfg_ tiene una sola página dueña
│   ├── test_kde_festivos.py          # categorías del generador de KDE
│   ├── tst_config_vistas.qml         # vista previa del reloj y valores temporales
│   ├── tst_tema.qml                  # los roles de Material 3 siguen el tema
│   ├── tst_estaciones.qml            # equinoccios y solsticios
│   ├── tst_luna.qml                  # fases lunares del calendario de Google
│   ├── tst_calendario_externo.qml    # análisis ICS, estados de fuente y caché
│   ├── tst_gestor_eventos.qml        # gestor central, taxonomía y deduplicación
│   ├── tst_recurrencia.qml           # RRULE, EXDATE y sobrescrituras
│   ├── tst_eventos_config.qml        # migración de los filtros de categorías
│   ├── tst_weather_forecast.qml      # pronóstico, ciudad y estados del calendario
│   ├── tst_calendar_details.qml      # fecha, tarjetas y geometría del panel
│   ├── tst_evento_texto.qml          # formato común de eventos, fases y estaciones
│   ├── tst_tooltip_eventos.qml       # resumen de acontecimientos del tooltip
│   ├── tst_fuentes_config.qml        # registro de fuentes y migración de URLs
│   ├── tst_registro.qml              # módulo puro de registro de fuentes
│   ├── tst_apoyo.qml                 # enlaces, selección y fallback de PayPal
│   ├── test_monetizacion.py          # enlaces, FUNDING y ausencia de la integración anterior
│   ├── test_calendarios_propios.py   # validador y generador de calendarios
│   ├── check_autoajuste.qml          # comprueba que no hay ciclos de bindings
│   ├── check_tooltip.qml             # muestra los textos exactos del tooltip
│   ├── check_calendario.qml          # dice qué calendario usa el popup (nativo o propio)
│   ├── check_calendario_externo.qml  # analiza un ICS real de ejemplo
│   ├── check_popup.qml               # mide el popup real (necesita sesión gráfica)
│   ├── check_datos_calendario.qml    # qué etiquetas aportan los plugins de KDE
│   ├── render_calendario.qml         # herramienta: calendario a PNG sin abrir el panel
│   ├── render_apoyo.qml              # herramienta: página de apoyo a PNG con el tema actual
│   └── render_tooltip.qml            # herramienta: tooltip a PNG (comprobar el centrado)
└── contents/
    ├── config/
    │   ├── main.xml                  # esquema KConfigXT: los 52 ajustes
    │   └── config.qml                # declara las 9 pestañas del diálogo
    ├── js/
    │   ├── clima.js                  # clasificación de códigos WMO
    │   ├── eventos.js                # taxonomía, normalización y deduplicación
    │   ├── paypal.js                 # URL, monedas e importes de PayPal.Me
    │   ├── registro.js               # registro de fuentes y migración
    │   ├── calendariosPropios.js     # plantilla/generado de los ICS propios
    │   ├── fasesLunares.js           # cálculo local de los cuartos lunares
    │   ├── festivosKde.js            # plantilla vacía; el instalador la rellena por región
    │   ├── recurrencia.js            # expansión de RRULE
    │   └── urlCalendario.js          # validación y normalización de URLs de calendarios
    └── ui/
        ├── main.qml                  # PlasmoidItem: representaciones panel/popup
        ├── MainView.qml              # composición reloj + clima y giro del panel
        ├── ClockView.qml             # reloj: refresco, tamaños, composición
        ├── ClockLabel.qml            # un Text con todo el estilo aplicado
        ├── WeatherProvider.qml       # datos actuales y pronóstico diario de Open-Meteo
        ├── WeatherGeocoder.qml       # búsqueda de ubicaciones
        ├── WeatherView.qml           # icono, temperatura y descripción
        ├── WeatherForecast.qml       # pronóstico de tres días del calendario
        ├── CacheClima.qml            # última lectura meteorológica para la vista previa
        ├── CalendarPopup.qml         # popup: rejilla propia o MonthView de KDE
        ├── GestorEventos.qml         # fuente única: ICS, KDE, estaciones y fases
        ├── CalendarDetails.qml       # fecha y tarjetas de acontecimientos del día
        ├── EventoTexto.qml           # formato común de eventos, fases y estaciones
        ├── CategoriaEvento.qml       # etiquetas, colores y formas de categorías
        ├── MonthGrid.qml             # rejilla de mes propia
        ├── CalendarioExterno.qml     # coordinación de fuentes y análisis de calendarios ICS
        ├── FuenteCalendario.qml      # descarga asíncrona, estado y caché de una fuente
        ├── CacheCalendarios.qml      # caché local de los últimos ICS válidos
        ├── CalendariosPais.qml       # calendarios que corresponden a cada país
        ├── FestivosKde.qml           # interpreta las reglas de festivos
        ├── Luna.qml                  # fases lunares del calendario de Google
        ├── Estaciones.qml            # equinoccios y solsticios
        ├── TooltipInfo.qml           # textos del tooltip (hora, fecha y acontecimientos)
        ├── TooltipBox.qml            # contenido visual del tooltip (eventos y clima)
        ├── lib/ConfigStyle.qml       # métricas compartidas de configuración
        ├── lib/FontSelector.qml      # botón + FontDialog
        ├── lib/Material3.qml         # roles de color Material 3 del tema
        ├── lib/M3Ripple.qml          # onda animada para botones y celdas
        └── config/
            ├── ConfigPageIntro.qml   # descripción bajo la cabecera nativa
            ├── ConfigPageScroll.qml  # página Kirigami con desplazamiento y margen
            ├── ConfigSection.qml     # encabezado de sección con separación común
            ├── ConfigPreviewCard.qml # tarjeta reutilizable de vista previa
            ├── ConfigClockPreview.qml # vista previa del reloj con ClockView
            ├── HoraFecha.qml
            ├── Tipografia.qml
            ├── Apariencia.qml
            ├── Distribucion.qml
            ├── Clima.qml
            ├── Calendario.qml
            ├── Eventos.qml
            ├── Fuentes.qml
            ├── Apoyo.qml
            └── TarjetaAporte.qml
```
