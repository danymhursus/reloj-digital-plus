# Calendarios propios

Esta carpeta es la fuente de la colección de calendarios ICS mantenida por
Reloj Digital+. Todavía no contiene acontecimientos: el manifiesto está vacío
para no inventar fechas históricas o astronómicas.

## Estructura prevista

```text
calendarios/
    manifiesto.json
    mexico/
        festivos_oficiales.ics
        conmemoraciones.ics
        efemerides_historicas.ics
        celebraciones_culturales.ics
    internacionales/
        fechas_internacionales.ics
    astronomia/
        fases_lunares.ics
        equinoccios_solsticios.ics
        eventos_astronomicos.ics
```

La estructura es orientativa. Cada entrada del manifiesto declara un calendario
ICS local o remoto con su categoría, prioridad, versión y licencia.

## Añadir un calendario

1. Coloca el `.ics` dentro de esta carpeta (o de una subcarpeta) o usa una URL
   `https://` si el calendario se mantiene fuera.
2. Añade una ficha a `calendarios` en `manifiesto.json` con los campos `id`,
   `nombre`, `categoria`, `version`, `origen`, `prioridad`, `licencia` y
   `referencias`.
3. Ejecuta:

   ```bash
   python3 tools/generar_calendarios.py
   ```

   El generador valida el manifiesto y escribe
   `contents/js/calendariosPropios.js`. Ese módulo se incluye en la copia
   instalada; el widget no lee archivos locales en tiempo de ejecución.

Un calendario remoto usa `url`; uno local usa `archivoLocal` relativo a esta
carpeta. Si se indican ambos, se incrusta la copia local y no se descarga la
URL. Las categorías admitidas son las de la taxonomía granular del widget.

## Seguridad

El generador rechaza rutas fuera de esta carpeta, formatos que no sean ICS,
archivos sin `VCALENDAR` y manifiestos con identificadores duplicados. No
descarga URLs durante la generación.
