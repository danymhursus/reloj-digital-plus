# Reloj Digital+ (`org.daniel.relojplus`)

Plasmoid de panel para **KDE Plasma**: hora y fecha digitales.

- **Repositorio**: <https://github.com/danymhursus/reloj-digital-plus>
- **Verificado en**: Plasma 6.8.4, Qt 6.12.1, CachyOS (Arch), sesión Wayland.

---

## Cambios recientes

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

Clic derecho sobre el reloj en el panel → **Configurar Reloj Digital+**.
Los cambios se aplican **en vivo**, así que el propio panel es la vista previa.

### Pestaña «Tipografía»

| Ajuste | Para qué sirve |
|---|---|
| Usar tipografía distinta a la del tema | Desactiva el uso de la fuente del tema |
| Elegir tipografía… | Abre el selector de fuentes del sistema (familia + tamaño) |
| Ajustar el tamaño automáticamente al grosor del panel | El reloj escala solo; ideal si cambias el grosor del panel |
| Tamaño (pt) | Tamaño manual de la hora cuando el ajuste automático está desactivado |
| **Tamaño de la fecha** | Independiente del de la hora: *igual que la hora*, *proporción* de ella (útil con el ajuste automático) o *tamaño fijo* en pt |
| **Tipografía de la fecha** | Propia para la fecha: familia y estilo (normal, negrita, cursiva o ambas), independientes de la hora |
| Negrita / Cursiva | Énfasis del texto |
| Espaciado entre letras | Separación entre caracteres (0 = normal) |

### Pestaña «Hora y fecha»

| Ajuste | Para qué sirve |
|---|---|
| Mostrar segundos | Si se desactiva, solo se refresca cada minuto |
| Formato de hora | Automático (idioma del sistema) o presets `HH:mm`, `HH:mm:ss`, `hh:mm AP`… |
| Hora personalizada | Cualquier formato de Qt |
| **Modo compacto** | **Una sola línea: la hora en reposo y la fecha al pasar el cursor** |
| **Si la fecha no cabe** | **Desplazarla**, **encogerla** para que quepa o **repartirla en dos líneas** |
| Mostrar la fecha | Oculta la segunda línea (no se aplica en modo compacto) |
| Formato de fecha | Automático o presets en español (en modo compacto es el formato de la fecha del hover) |
| Fecha personalizada | Cualquier formato de Qt |
| Usar el idioma del sistema | Si está marcado, ignora el idioma personalizado |
| Idioma personalizado | Se usa si la casilla anterior está desmarcada, p. ej. `es_MX` (vacío = idioma del sistema). Afecta a hora, fecha, tooltip y rejilla propia del calendario; los festivos siguen el país del sistema |

#### Modo compacto (fecha al pasar el cursor)

Con esta casilla activada el reloj ocupa **una sola línea**: muestra la hora y,
mientras el cursor está encima, la sustituye por la fecha. Al salir el cursor
vuelve la hora.

- La fecha del hover usa el **formato de fecha** configurado abajo (por defecto,
  el formato largo del idioma: `miércoles 15 de octubre`).
- La casilla «Mostrar la fecha» se ignora en este modo (queda deshabilitada).
- **En modo compacto el ancho lo fija solo la hora**, porque la fecha únicamente
  aparece al pasar el cursor y no debe reservar sitio ni dejar huecos en blanco.
- **Con «Mostrar la fecha» (dos líneas) el ancho pasa a ser el de la línea más
  larga**, ya que la fecha está siempre a la vista: así se ve entera, sin recortes
  ni desplazamientos.
- Salvo que elijas que la fecha se adapte: ajuste **«Si la fecha no cabe»** →
  *encogerla* (mínimo 5 pt, con un 5 % de margen porque el ancho de una fuente no
  escala de forma perfectamente lineal) o *repartirla en dos líneas*. En esos dos
  casos el ancho lo sigue fijando la hora y la fecha se ajusta a él.
- La fecha se **centra verticalmente** en su línea: al encogerse, la fuente es más
  pequeña que el alto reservado y antes quedaba pegada arriba.
- **La hora y la fecha tienen tamaños independientes**: la fecha puede usar el
  mismo tamaño, una proporción de la hora (por ejemplo el 80 %) o un tamaño fijo
  en puntos. Con el ajuste automático al panel, el reparto del alto tiene en
  cuenta la proporción elegida para que las dos líneas quepan.
- Dentro de una misma tipografía y formato la reserva de ancho **nunca encoge**:
  el panel no oscila al cambiar un número ni el nombre del día.
- El formato de hora **automático** no incluye la zona horaria (algunos idiomas la
  añaden al formato largo: `hh:mm:ss t` mostraba `12:01:30 p.m. hora estándar
  central`). Un formato personalizado se respeta tal cual.
- El seguimiento del cursor y el clic usan un `MouseArea`: el clic izquierdo solo
  se consume con el panel bloqueado, y el botón derecho nunca, de modo que el
  menú contextual (y con él la configuración) sigue funcionando.

### Pestaña «Estilo»

| Ajuste | Para qué sirve |
|---|---|
| Usar el color de texto del tema | Por defecto respeta el color del tema |
| Color de texto | Color propio si desactivas lo anterior |
| Contorno | Borde alrededor del texto; mejora la lectura sobre cualquier fondo |
| Alineación | Izquierda / Centro / Derecha |
| Fondo | Rectángulo detrás del reloj, con color, opacidad y redondeo |

### Códigos de formato (Qt)

| Código | Significado | Código | Significado |
|---|---|---|---|
| `HH` / `hh` | hora 24 h / 12 h | `dddd` | día de la semana completo |
| `mm` | minutos | `d` | día del mes |
| `ss` | segundos | `MMMM` / `MMM` | mes completo / abreviado |
| `AP` | AM/PM | `yyyy` | año |

El texto literal va entre comillas simples: `dddd d 'de' MMMM`.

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
calendario nativo de KDE» en la pestaña *Calendarios*, se usa el **calendario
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

En *Calendarios* está la casilla **«Usar el calendario nativo de KDE»**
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
  añade también la fase calculada por el reloj.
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

Todo esto vive en la pestaña **Calendarios** de los ajustes del widget.

Se admiten **varios calendarios a la vez** (se combinan y se deduplican). En la
pestaña *Calendarios* hay una casilla para los festivos del país del sistema, otra
para las fases de la luna y un campo para añadir los que quieras, una URL por
línea:

| Fuente | Cómo se obtiene | Para qué |
|---|---|---|
| Festivos del país | Google Calendar y Apple (ICS), según el país del locale del sistema | Festivos oficiales y días como el Día de la Raza o los Fieles Difuntos |
| Fases de la luna | Google Calendar (ICS), independiente del país | Cuarto creciente, luna llena, luna nueva… con su hora |
| Los tuyos | Una URL por línea en la configuración | Cualquier ICS: otro país, efemérides astronómicas, tu calendario |

Los festivos del país y las fases de la luna vienen **activados por defecto**. Se
descargan con `curl` (viene con pacman) a través del motor `executable` de Plasma,
con **seis horas de caché** y sin bloquear el popup; sin conexión se sigue teniendo
lo calculado.

### Qué efemérides se despliegan

Una **lista de selección** decide qué tipos aparecen en los detalles del día:

| Tipo | Origen |
|---|---|
| Festivos de los calendarios | ICS, por su descripción o porque el calendario es de festivos; y festivos públicos de la región de KDE |
| Celebraciones y conmemoraciones (Día de la Raza, Fieles Difuntos…) | ICS, por su descripción («Celebración»); y conmemoraciones no públicas de la región de KDE |
| Fases lunares | Calendario de fases (y, opcionalmente, el cálculo propio) |
| **Estaciones: solsticios y equinoccios** | **Calculados** (Estaciones.qml) |
| Otras efemérides de los calendarios añadidos | ICS, sin clasificar |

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
  popup es la superficie base y la tarjeta de detalles usa **surfaceContainerHigh**;
  no lleva borde ni sombra.
- Capas de estado del 8 % al pasar el cursor y del 12 % al pulsar.

**Escala tipográfica**: `Material3.qml` define los roles Display, Headline,
Title, Body y Label (con `labelLarge` como variante de Label para números de día
y botones). Los tamaños se derivan de la fuente del tema para respetar el
escalado de KDE. El mes y la fecha del día usan Title, las efemérides Body y la
cabecera de días Label. Display y Headline quedan reservados para títulos
grandes y no se usan en un popup compacto.

**Cuadrícula de 8 dp**: los tokens `space4`, `space8`, `space16`, `space24` y
`space32` se usan en rellenos, separaciones y márgenes: 16 dp en la tarjeta de
detalles, 8 dp entre secciones y 40 dp (5 × 8) en los botones de la cabecera.
Los 4 dp quedan solo para ajustes finos, como el punto indicador.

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

El panel de detalles es una **tarjeta tonal** con esquinas redondeadas
(`CalendarDetails.qml`): superficie `surfaceContainerHigh`, título Title y una
lista Body con un punto de acento por efeméride. El texto y las efemérides los
sigue calculando `CalendarPopup`.

Este es un popup de calendario, no una aplicación con destinos: por eso no se
añade una Navigation Bar/Rail. La adaptación se resuelve con el panel lateral de
detalles y contenedores tonales. Tampoco se pueden usar las librerías oficiales
de Material 3 para Compose, Flutter, Android Views o Web en un plasmoid QML de
Plasma; se usan los controles nativos de QtQuick/Plasma y los estados de
Material 3 se implementan con capas de estado.

### Punto indicador en los días con efemérides

Los días que tienen algo —festivos, conmemoraciones, religiosos, fases lunares,
estaciones…— llevan un **punto** pequeño bajo el número, con el color primario,
como en Material 3. Los días sin nada no lo llevan.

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
  «<día> after <fecha>». La categoría del fichero se traduce al tipo del panel:
  `public` → festivos; el resto → celebraciones.

Así los detalles del día incluyen lo mismo que marca el calendario de KDE, con el
nombre completo.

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
y lo que venga repetido se deduplica. En *Calendarios* se puede desactivar el
automático, añadir los festivos de otro país del desplegable o pegar cualquier
URL.

Las casillas son **independientes**: desmarcar los festivos del país no quita las
fases lunares ni los calendarios añadidos a mano. Costó un arreglo, porque el
calendario de la luna estaba dentro de la misma casilla y al desmarcarla
desaparecía también (y si no había ningún calendario propio, no quedaba nada).

Los detalles del día se llenan **solo** con esos calendarios y con lo que calcula
el propio reloj; los plugins de KDE quedan aparte y **desactivados**, porque su
modelo de eventos no se puede leer desde QML (devuelve filas, pero no se crea
ningún delegado). Si aun así quieres que marquen los días del calendario, hay una
casilla para activarlos.

Las estaciones se calculan porque el plugin de KDE publica «fases lunares,
solsticios y equinoccios»: las fases ya llegaban por el calendario, pero los
solsticios y equinoccios no los mostraba nadie, y por eso el calendario marcaba
días que después no aparecían en los detalles. Se usa el algoritmo de Meeus
(polinomios, 24 términos periódicos y corrección ΔT), **comprobado contra el API
de estaciones del Observatorio Naval de Estados Unidos**: acierta dentro de dos
minutos en 2026 y 2027, incluido el caso de que el equinoccio de septiembre de
2026 cae en hora local el día 22 aunque en UTC sea el 23.

El panel deduplica por día y título, así que un festivo que venga en dos
calendarios sale una sola vez.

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
```

- Primera línea: la hora **con su zona horaria** (tomada del formato largo del
  idioma, que es donde Qt incluye el nombre de la zona).
- Segunda línea: la **fecha completa** más las pistas de los botones.
- Tiene su propio temporizador de un segundo, para que los segundos del tooltip
  avancen aunque el reloj del panel no los muestre.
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

### Con git y GitHub

El repositorio es <https://github.com/danymhursus/reloj-digital-plus>. 

### Estructura

```
org.daniel.relojplus/
├── .github/workflows/pruebas.yml      # CI: suites de QML en cada push
├── .gitignore
├── metadata.json                     # identidad del plasmoid (Plasma/Applet)
├── install.sh                        # instalación/actualización
├── empaquetar.sh                     # paquete para KDE Store
├── Messages.sh                       # extrae los textos traducibles
├── po/                               # plantilla .pot y traducciones .po
├── tools/kde_festivos.py             # genera los festivos de la región
├── tests/
│   ├── tst_hover.qml                 # reloj, modo compacto, tipografía, alineación
│   ├── tst_calendario.qml            # pruebas de la aritmética del calendario
│   ├── tst_calendarios_pais.qml      # calendarios que corresponden a cada país
│   ├── tst_festivos_kde.qml          # reglas de los festivos de KDE
│   ├── tst_config.qml                # carga de verdad las 5 páginas de configuración
│   ├── tst_tema.qml                  # los roles de Material 3 siguen el tema
│   ├── tst_estaciones.qml            # equinoccios y solsticios
│   ├── tst_luna.qml                  # fases lunares del calendario de Google
│   ├── tst_calendario_externo.qml    # análisis de iCalendar (ICS)
│   ├── check_autoajuste.qml          # comprueba que no hay ciclos de bindings
│   ├── check_tooltip.qml             # muestra los textos exactos del tooltip
│   ├── check_calendario.qml          # dice qué calendario usa el popup (nativo o propio)
│   ├── check_calendario_externo.qml  # analiza un ICS real de ejemplo
│   ├── check_popup.qml               # mide el popup real (necesita sesión gráfica)
│   ├── check_datos_calendario.qml    # qué etiquetas aportan los plugins de KDE
│   ├── render_calendario.qml         # herramienta: calendario a PNG sin abrir el panel
│   └── render_tooltip.qml            # herramienta: tooltip a PNG (comprobar el centrado)
└── contents/
    ├── config/
    │   ├── main.xml                  # esquema KConfigXT: los 37 ajustes
    │   └── config.qml                # declara las 5 pestañas del diálogo
    ├── js/
    │   └── festivosKde.js            # plantilla vacía; el instalador la rellena por región
    └── ui/
        ├── main.qml                  # PlasmoidItem: representaciones panel/popup
        ├── ClockView.qml             # reloj: refresco, tamaños, composición
        ├── ClockLabel.qml            # un Text con todo el estilo aplicado
        ├── CalendarPopup.qml         # popup: rejilla propia o MonthView de KDE
        ├── CalendarDetails.qml       # tarjeta Material 3 de detalles del día
        ├── MonthGrid.qml             # rejilla de mes propia
        ├── CalendarioExterno.qml     # descarga y análisis de calendarios ICS
        ├── CalendariosPais.qml       # calendarios que corresponden a cada país
        ├── FestivosKde.qml           # interpreta las reglas de festivos
        ├── Luna.qml                  # fases lunares del calendario de Google
        ├── Estaciones.qml            # equinoccios y solsticios
        ├── TooltipInfo.qml           # textos del tooltip (hora+zona, fecha, pistas)
        ├── TooltipBox.qml            # contenido visual del tooltip
        ├── lib/FontSelector.qml      # botón + FontDialog
        ├── lib/Material3.qml         # roles de color Material 3 del tema
        ├── lib/M3Ripple.qml          # onda animada para botones y celdas
        └── config/
            ├── Tipografia.qml
            ├── Formato.qml
            ├── Calendarios.qml
            ├── Estilo.qml
            └── Donaciones.qml
```
