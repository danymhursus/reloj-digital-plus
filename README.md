# Reloj Digital+ (`org.daniel.relojplus`)

[![Pruebas](https://github.com/danymhursus/reloj-digital-plus/actions/workflows/pruebas.yml/badge.svg)](https://github.com/danymhursus/reloj-digital-plus/actions/workflows/pruebas.yml)

Plasmoid de panel para **KDE Plasma 6**: hora y fecha digitales con control
sencillo de **tamaño, tipografía y estilo** desde el diálogo de configuración
del propio widget.

Es QML puro: no hay C++, no hay que compilar y no hace falta `cmake`.

- **Modo compacto**: solo la hora, y la fecha al pasar el cursor por encima.
- **Calendario**: al hacer clic en el reloj se despliega el mes completo con
  aspecto Material 3.

- **Repositorio**: <https://github.com/danymhursus/reloj-digital-plus>
- **Verificado en**: Plasma 6.8.4, Qt 6.12.1, CachyOS (Arch), sesión Wayland.
- **Instalado en**: `~/.local/share/plasma/plasmoids/org.daniel.relojplus/`

---

## Cambios recientes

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

## Instalación

> **Cómo reiniciar plasmashell en Plasma 6**: con
> `systemctl --user restart plasma-plasmashell.service`. El clásico
> `plasmashell --replace` ya **no** es fiable: le pide salir a la instancia que
> está en marcha y después tiene que coger el nombre de D-Bus, y si el viejo se
> entretiene en soltarlo el nuevo aborta con «Failed to register name
> 'org.kde.plasmashell'» y te quedas sin panel. Si pasa, se arregla matando el
> proceso que se quedó con el nombre y arrancando de nuevo
> (`plasmashell >/dev/null 2>&1 &`).

```bash
cd org.daniel.relojplus
./install.sh              # instala, o actualiza si ya existe
./install.sh --reload     # además reinicia plasmashell
```

Instalación manual equivalente:

```bash
kpackagetool6 -t Plasma/Applet -i .    # primera vez
kpackagetool6 -t Plasma/Applet -u .    # actualizaciones
```

> **Importante al actualizar**: el QML del widget se carga **una sola vez**, cuando
> el applet se añade al panel. Si actualizas el paquete con el reloj ya puesto,
> seguirás viendo el código viejo hasta recargar el shell:
>
> ```bash
> systemctl --user restart plasma-plasmashell.service
> ```
>
> (La página de configuración sí se lee del disco cada vez que la abres, por eso
> un ajuste nuevo puede aparecer en el diálogo antes que en el propio widget.)

Desinstalar:

```bash
kpackagetool6 -t Plasma/Applet -r org.daniel.relojplus
```

### Añadirlo al panel

Clic derecho en el panel → **Añadir widgets** → busca «Reloj Digital+» →
arrástralo o pulsa *Añadir*. Si no aparece, reinicia el shell:

```bash
systemctl --user restart plasma-plasmashell.service
```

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
| Idioma | Fuerza un locale, p. ej. `es_MX` (vacío = idioma del sistema) |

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
  un poco para conservar el contraste (texto de «Hoy», anillo de hoy y puntos).
- **Surface / surfaceText** = fondo y texto del tema.
- **surfaceVariantText** para etiquetas y días de otro mes;
- **surfaceContainerLow / High / Highest** para la jerarquía tonal. El fondo del
  popup es la superficie base y la tarjeta de detalles usa **surfaceContainerHigh**;
  no lleva borde ni sombra.
- Capas de estado del 8 % al pasar el cursor y del 12 % al pulsar.

**Escala tipográfica**: `Material3.qml` define los roles Display, Headline,
Title, Body y Label (con `labelLarge` como variante de Label para números de día
y botones). Los tamaños se derivan de la fuente del tema para respetar el
escalado de KDE. El mes usa Title, la fecha elegida Headline, las efemérides
Body y la cabecera de días Label. Display queda reservado para títulos grandes
y no se usa en un popup compacto.

**Cuadrícula de 8 dp**: los tokens `space4`, `space8`, `space16`, `space24` y
`space32` se usan en rellenos, separaciones y márgenes: 16 dp en la tarjeta de
detalles, 8 dp entre secciones y 40 dp (5 × 8) en los botones de la cabecera.
Los 4 dp quedan solo para ajustes finos, como el punto indicador.

La cabecera tiene botones circulares para mes anterior y siguiente, un botón de
texto «Hoy» (deshabilitado al 38 % cuando ya estás en el mes actual) y el mes con
más énfasis. Los días de la semana van en mayúsculas, con seminegrita y
espaciado. El día elegido llena el círculo con el color primario; el de hoy lleva
un anillo primario; los días de los meses vecinos se atenúan al 38 %; y al pasar
el cursor aparece un círculo de estado. Se mantienen las 6 semanas fijas para que
el popup no cambie de altura.

El panel de detalles es una **tarjeta tonal** con esquinas redondeadas
(`CalendarDetails.qml`): superficie `surfaceContainerHigh`, título Headline y una
lista Body con un punto primario por efeméride. El texto y las efemérides los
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

## Limitaciones y notas

1. **Dentro de un panel, el alto lo manda el grosor del panel.** Si pones 40 pt
   en un panel de 32 px, el texto se recorta o el panel crece. Soluciones:
   activar el ajuste automático, bajar el tamaño, o engrosar el panel. Un tamaño
   totalmente libre e independiente solo es posible como widget de escritorio
   (arrástralo fuera del panel) o en una ventana propia.
2. **Reinicio del shell**: los cambios de código necesitan recompilar la caché
   QML, es decir, `systemctl --user restart plasma-plasmashell.service`. Los cambios de *configuración* no.

---

## Traducciones

El widget está **preparado para traducirse**: sus 110 textos de interfaz están
envueltos en `i18n()` y no queda ningún literal visible sin envolver. Además, la
parte que depende del idioma ya se adapta sola:

- **Fechas, meses, días de la semana y el día en que empieza la semana** salen de
  `Qt.locale()`, así que funcionan en cualquier idioma sin traducir nada.
- **Los nombres de los festivos vienen en el idioma de la región** de KDE: en
  `de_de` salen *Neujahr* o *Karfreitag*, en `mx_es` en español.

Lo único que faltaba era el catálogo de traducciones, y ya está el andamiaje:

```bash
./Messages.sh     # extrae los textos a po/plasma_applet_org.daniel.relojplus.pot
```

Para añadir un idioma: `cp po/plasma_applet_org.daniel.relojplus.pot po/en.po`,
traducirlo (a mano, con un editor de `.po` o subiéndolo a Weblate) y volver a
lanzar `./install.sh`. El instalador compila los `.po` con `msgfmt` a
`contents/locale/<idioma>/LC_MESSAGES/plasma_applet_org.daniel.relojplus.mo`, que
es la ubicación y el dominio que Plasma busca en un widget de terceros. El
empaquetador también las incluye en el `.tar.gz` del Store.

**Estado actual**: hay **traducción al inglés completa** (`po/en.po`, 110 textos,
sin ninguno pendiente). El widget la usará cuando la sesión esté en inglés; si
prefieres verlo en inglés sin cambiar todo el sistema, se puede arrancar con
`LANGUAGE=en`. Para revisarla: el texto es una traducción inicial que agradecería
un repaso de alguien nativo. Faltan los demás idiomas: quien quiera añadir uno,
copia el `.pot`, traduce y vuelve a instalar.

## Pruebas

Hay una suite de comportamiento que verifica el modo compacto con **eventos de
mouse reales**, sin necesidad de Plasma (inyecta una configuración simulada,
porque fuera de Plasma `Plasmoid.configuration` no existe):

```bash
QT_QPA_PLATFORM=offscreen /usr/lib/qt6/bin/qmltestrunner -input tests/tst_hover.qml
QT_QPA_PLATFORM=offscreen /usr/lib/qt6/bin/qmltestrunner -input tests/tst_calendario.qml

# o todas las suites seguidas
for t in tests/tst_*.qml; do
    QT_QPA_PLATFORM=offscreen /usr/lib/qt6/bin/qmltestrunner -input "$t" || break
done
```

> ¡Ojo con usar `/usr/bin/qmltestrunner`! Es el de Qt5 y falla con
> «Library import requires a version». Igual que `/usr/bin/qmllint`.

Estas mismas suites se ejecutan en **GitHub Actions**
(`.github/workflows/pruebas.yml`) en cada push y pull request.

Cubre: solo hora en reposo, fecha al pasar el cursor, vuelta a la hora al salir,
ancho independiente del formato de fecha, desplazamiento horizontal de la fecha
larga, ausencia de zona horaria en el formato automático, regresión de las dos
líneas, el modo compacto ignorando «Mostrar la fecha», la fecha del hover
respetando el formato configurado, y la cadena del calendario (un clic izquierdo
emite `activated`, el botón derecho no, y en modo edición el clic **no** se
consume). En la revisión 1.2.1 se añadieron la alineación izquierda/centro/derecha
y la comprobación de que la reserva de ancho se recalcula al cambiar el estilo.

La suite de tema comprueba que los roles de Material 3 (texto, superficie y
acento) siguen los cambios del tema activo. Es la regresión del fallo de los
textos negros en temas oscuros de la versión 1.3.1.

La suite del calendario comprueba la aritmética de fechas sin depender del
idioma: 6 semanas siempre (42 celdas), 31 días en octubre de 2026 con el día 1
en jueves, ausencia de huecos intermedios, años bisiestos (2024, 2000) y no
bisiestos (2026), longitudes de los 12 meses, salto de año al cambiar de mes,
marcado del día actual solo en su mes, y la etiqueta del mes.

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

El repositorio es <https://github.com/danymhursus/reloj-digital-plus>. Para
actualizar el proyecto:

```bash
git pull
# editar, probar e instalar
./install.sh --reload
git add -A
git commit -m "descripción del cambio"
git push
```

Para publicar una versión: sube `Version` en `metadata.json`, ejecuta
`./empaquetar.sh`, crea la etiqueta (`git tag -a vX.Y.Z -m "..."` y
`git push --tags`) y adjunta el `.tar.gz` a la Release de GitHub. El flujo de
trabajo de pruebas se lanza solo con cada push.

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
    │   ├── main.xml                  # esquema KConfigXT: los 36 ajustes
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
        └── config/
            ├── Tipografia.qml
            ├── Formato.qml
            ├── Calendarios.qml
            ├── Estilo.qml
            └── Donaciones.qml
```

Para ver el calendario como imagen sin tocar el panel:

```bash
qml6 tests/render_calendario.qml     # genera calendario.png en el directorio actual
qml6 tests/render_tooltip.qml        # genera tooltip.png (centrado del tooltip)
```

Y para comprobar que no reaparece el ciclo de bindings del ajuste automático (no
debe imprimir nada):

```bash
QT_FORCE_STDERR_LOGGING=1 qml6 tests/check_autoajuste.qml 2>&1 | grep -i "binding loop"
```

Para ver los textos exactos del tooltip sin abrir el panel:

```bash
QT_FORCE_STDERR_LOGGING=1 qml6 tests/check_tooltip.qml
```

Para saber qué calendario acaba usando el popup (necesita una sesión gráfica
desbloqueada, porque el calendario de KDE necesita una escena real):

```bash
QT_FORCE_STDERR_LOGGING=1 qml6 tests/check_calendario.qml
```

### Detalles de implementación

- **Refresco auto-corregido**: en vez del motor de datos `time`, un `Timer` que
  se re-alinea al siguiente límite exacto de segundo (o minuto). Evita el
  desfase típico de los relojes que solo suman 1000 ms.
- **Ancho estable**: las métricas se calculan sustituyendo los dígitos por `8`,
  así el ancho no oscila cuando cambia un número y el panel no se re-ajusta.
- **`Plasmoid.constraintHints: CanFillArea`**: sin esto, el containment mete los
  márgenes del fondo del panel y el alto útil del reloj es menor que el panel.
- **`autoFit` solo en el panel**: la representación del popup lo desactiva para
  no crear dependencias circulares entre `implicitHeight` y el tamaño de fuente.

---

## Qué se verificó en las pruebas

- Carga del widget en una ventana real de Plasma (`plasmawindowed`) durante 12 s
  (revisión 1.4.0, Plasma 6.8.4):
  **cero errores de QML** y cero bucles de binding.
- Las 5 páginas de configuración + el selector de fuentes: instancian sin error.
- `qmllint` de Qt6 sin errores; quedan avisos de acceso no cualificado y de
  `i18n` (Plasma lo inyecta en tiempo de ejecución), normales en las páginas de
  configuración de Plasma.
- Formato automático en `es_MX`: hora con `:`, fecha con nombre de día/mes en
  español, y formatos personalizados válidos.
- **Suites de comportamiento: 83/83 pruebas en verde** (24 del reloj, modo
  compacto, anchos, desplazamiento, encogido, reparto en dos líneas, centrado,
  tamaños y tipografías independientes, alineación, reserva de ancho, clics y
  zona horaria; 16 del calendario, incluida la conversión a fecha lunar; 7 de
  los calendarios por país (idioma → región → calendarios); 3 de configuración;
  3 del tema Material 3 (roles que siguen al tema activo); 6 de las estaciones,
  comprobadas contra el Observatorio Naval de EE. UU.; 7 de los festivos de KDE;
  7 de las fases lunares; y 10 del análisis de iCalendar,
  probado contra dos feeds reales —369 eventos combinados— y con líneas vacías),
  con ratón sintetizado en las de hover y clics.
- **El tooltip se comprobó ejecutándolo**: `12:20:41 p.m. hora estándar central`
  y `jueves, 15 de octubre de 2026 · Clic: calendario`.
- **El calendario se renderizó a PNG** (`grabToImage`) y se revisó a ojo:
  octubre de 2026 con el 22 elegido con relleno primario, el 15 con anillo de
  hoy y puntos indicadores en los días marcados.
- **Consistencia del esquema**: las 36 claves de `main.xml` son exactamente las
  36 que lee el QML y las 36 que tienen control en la interfaz (sin claves
  huérfanas ni controles muertos).

Errores reales que aparecieron durante el desarrollo y quedaron corregidos:
`Locale` no es creable como objeto en QML (se usa `Qt.locale()`); en Qt 6.12 el
`SpinBox` solo acepta enteros y `ComboBox.model` no se puede leer de vuelta (el
espaciado usa `Slider` y las listas de presets viven en la página, no en el
combo); el componente en línea (`component X:`) no podía acceder de forma fiable
al `id` externo (se separó en `ClockLabel.qml`); `PlasmaComponents.ToolButton`
cuelga al instanciarse dentro de un `TestCase` (el calendario usa
`QtQuick.Controls`); el formato de hora automático arrastraba la zona horaria,
que además disparaba el ancho del reloj; y con el **ajuste automático** activo la
altura implícita entraba en un ciclo de bindings con la altura del applet
(`Binding loop detected for property "implicitHeight"`), porque el tamaño de
fuente se calcula desde el grosor del panel y el panel dimensiona el applet con
esa misma altura implícita.

**Pendiente de confirmación visual**: el aspecto Material 3 y los cambios de
1.2.1 en el panel real (alineación, anillo del día actual y refresco de la
reserva de ancho). El resto se validó con las suites, con ratón sintetizado, en
una ventana aislada y con el render del calendario.

---

## Publicación (KDE Store / Addons)

### Qué hay que rellenar antes de subirlo

1. **La URL de donaciones**: en `contents/ui/config/Donaciones.qml`, la constante
   `urlDonacion` tiene un valor de ejemplo (`TUUSUARIO`). Cámbialo por tu página
   de Buy Me a Coffee, Ko-fi, Liberapay o PayPal.
2. **Las capturas**: el Store pide imágenes del widget. La del calendario está en
   `vista_calendario.png`; falta una captura real del **panel** (una captura de
   pantalla del reloj en tu barra), que no se puede generar desde aquí.
3. **El correo de contacto**: en la ficha del Store, no en el paquete.

### El paquete

`metadata.json` ya lleva lo que pide el Store:

| Campo | Valor |
|---|---|
| `Id` | `org.daniel.relojplus` |
| `Name` | Reloj Digital+ |
| `Version` | 1.4.0 |
| `License` | `GPL-3.0-or-later` |
| `Authors` | Daniel Miranda |
| `Category` | Date and Time |
| `X-Plasma-API-Minimum-Version` | 6.0 |

Para generar el `.tar.gz` que se sube (con `metadata.json` y `contents/` en la
raíz, y **sin** las pruebas, herramientas ni capturas):

```bash
./empaquetar.sh
```

Deja el fichero en `../dist/` (fuera de la carpeta del widget, para que no se cuele en el paquete instalado). Ojo: en el paquete, `contents/js/festivosKde.js` va
**vacío**, porque los festivos de KDE se generan para la región de cada equipo
(con `tools/kde_festivos.py`, que ejecuta el instalador). El widget funciona sin
ellos: los festivos del país salen de los calendarios externos.

### Subirlo

1. Entrar en <https://store.kde.org> con una cuenta de KDE Identity.
2. *Add product* → tipo **Plasma 6 Applet** → categoría **Date and Time**.
3. Subir el `.tar.gz`, la descripción y las capturas.
4. La licencia y el autor de la ficha deben coincidir con los del `metadata.json`.

### Sobre monetizar con GPL-3

La GPL-3 **permite** pedir donaciones y hasta vender copias; lo que no permite es
impedir que quien reciba el programa lo redistribuya. Para un widget del Store,
el camino práctico es **donaciones** (Buy Me a Coffee, Ko-fi, Liberapay) y, si
algún día quieres otra cosa, se puede hablar de una licencia permisiva (MIT o
BSD), pero entonces cualquiera podría publicar una copia cerrada. La GPL-3 es lo
habitual en KDE y no impide nada de lo que quieres hacer.
