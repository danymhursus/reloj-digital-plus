#!/usr/bin/env python3
"""
Extrae los festivos de la región de KDE del sistema y los deja como datos QML.

kholidays no instala sus ficheros de festivos: los lleva dentro de
libKF6Holidays.so como recursos de Qt, sin comprimir. Eso significa que el texto
está ahí y se puede leer, que es lo que hace este script.

Se hace así porque el calendario de KDE es el que trae los datos más completos
(festivos, conmemoraciones, religiosos y escolares) y su API QML **no permite**
consultarlos: solo expone regiones, fases lunares y amanecer/atardecer. Además,
el modelo de eventos de su plugin no se puede recorrer desde QML (devuelve filas,
pero no se crea ningún delegado).

La región se toma de la configuración de KDE del propio equipo (el fichero
`plasma_calendar_holiday_regions`), de modo que esto no está hecho para ningún
país: cada cual genera los suyos. Si no hay configuración, se usa el idioma del
sistema para adivinarla.

Uso:
    python3 tools/kde_festivos.py              # región de KDE del equipo
    python3 tools/kde_festivos.py mx_es        # una región concreta
    python3 tools/kde_festivos.py --salida RUTA

Escribe, por defecto, el festivosKde.js del widget instalado en el perfil
(~/.local/share/plasma/plasmoids/org.daniel.relojplus/...). El archivo que está
en el repositorio es una plantilla vacía: el instalador genera la de cada equipo.
"""

import argparse
import os
import re
import sys
import pathlib

SALIDA_INSTALADA = (pathlib.Path.home() / ".local/share/plasma/plasmoids"
                    / "org.daniel.relojplus/contents/js/festivosKde.js")
CONFIG_KDE = pathlib.Path.home() / ".config" / "plasma_calendar_holiday_regions"


def region_configurada():
    """Región que el usuario tiene puesta en KDE, si se puede saber."""
    try:
        texto = CONFIG_KDE.read_text(encoding="utf-8", errors="ignore")
    except OSError:
        return ""

    for linea in texto.splitlines():
        if linea.strip().startswith("selectedRegions="):
            regiones = linea.split("=", 1)[1].strip()
            if regiones:
                return regiones.split(",")[0].strip()
    return ""


def region_del_idioma():
    """Región a partir del idioma del sistema (es_MX → mx_es)."""
    nombre = os.environ.get("LANG", "") or os.environ.get("LC_ALL", "")
    partes = re.split(r"[._]", nombre)
    if len(partes) >= 2:
        return f"{partes[1].lower()}_{partes[0].lower()}"
    return ""


def biblioteca():
    candidatos = sorted(pathlib.Path("/usr/lib").glob("libKF6Holidays.so.6*"))
    if not candidatos:
        sys.exit("no encuentro libKF6Holidays.so.6: ¿está instalado kholidays?")
    return max(candidatos, key=lambda p: p.stat().st_size)


def bloque_de_region(texto, region):
    """
    Devuelve las líneas del bloque de esa región. Los ficheros están uno tras
    otro y cada uno empieza por su cabecera de país, así que se busca por el
    código (country/language) y se corta en la siguiente cabecera.
    """
    pais, _, idioma = region.partition("_")
    lineas = texto.split("\n")

    for i, linea in enumerate(lineas):
        if re.match(r"^country\s+\"" + re.escape(pais.upper()) + r"\"\s*$", linea):
            entorno = "\n".join(lineas[i:i + 8])
            # El idioma puede venir con país («en_US»), así que se compara el prefijo.
            if re.search(r"^language\s+\"" + re.escape(idioma) + r"(_[A-Za-z]+)?\"", entorno, re.M):
                fin = len(lineas)
                for j in range(i + 1, len(lineas)):
                    if re.match(r"^country\s+\"", lineas[j]):
                        fin = j
                        break
                return lineas[i:fin]

    sys.exit(f"no encuentro la región {region} en la biblioteca de kholidays")


def analizar(lineas):
    """Entradas: [{nombre, categorias, regla}]."""
    entradas = []
    patron = re.compile(r'^\s*"(?P<nombre>[^"]+)"\s+(?P<resto>.+?)\s*$')

    for linea in lineas:
        if linea.startswith("::"):
            continue
        m = patron.match(linea)
        if not m:
            continue
        partes = re.split(r"\s+on\s+", m.group("resto"), maxsplit=1)
        if len(partes) != 2:
            continue
        entradas.append({
            "nombre": m.group("nombre"),
            "categorias": partes[0].split(),
            "regla": partes[1].strip(),
        })
    return entradas


def clasificar(categorias, nombre=""):
    """Devuelve (categoria, tipo_legado) para el panel."""
    if "seasonal" in categorias and "public" not in categorias and "civil" not in categorias:
        return None, None  # cambio de horario: no es una efeméride
    nombre_min = nombre.lower()
    internacional = any(texto in nombre_min for texto in (
        "día internacional", "dia internacional", "jornada internacional",
        "international day", "día mundial", "dia mundial", "world day"))
    # El tipo legado se conserva como los públicos → festivos; el resto,
    # celebraciones. La categoría nueva es la que lleva el matiz.
    tipo = "festivos" if "public" in categorias else "celebraciones"
    if "public" in categorias:
        return "festivos_oficiales", tipo
    if "civil" in categorias:
        return ("fechas_internacionales" if internacional else "conmemoraciones"), tipo
    if "religious" in categorias:
        return "celebraciones_religiosas", tipo
    if "cultural" in categorias:
        return "celebraciones_culturales", tipo
    if "school" in categorias:
        return ("fechas_internacionales" if internacional else "conmemoraciones"), tipo
    if "commemorative" in categorias:
        return "efemerides_historicas", tipo
    if "seasonal" in categorias:
        return None, None
    return "otros", tipo


def escapar(texto):
    return texto.replace("\\", "\\\\").replace('"', '\\"')


def main():
    parser = argparse.ArgumentParser(description="Genera los festivos de KDE como datos QML.")
    parser.add_argument("region", nargs="?", default=None,
                        help="región de KDE (por ejemplo mx_es); por defecto, la del equipo")
    parser.add_argument("--salida", type=pathlib.Path, default=SALIDA_INSTALADA,
                        help="ruta del festivosKde.js que se escribe")
    args = parser.parse_args()

    region = args.region or region_configurada() or region_del_idioma()
    if not region:
        sys.exit("no he podido saber la región: pásala como argumento (por ejemplo mx_es)")

    texto = biblioteca().read_bytes().decode("utf-8", errors="ignore")
    entradas = analizar(bloque_de_region(texto, region))

    utiles = []
    for entrada in entradas:
        categoria, tipo = clasificar(entrada["categorias"], entrada["nombre"])
        if categoria is None:
            continue
        utiles.append((entrada["nombre"], categoria, tipo, entrada["regla"]))

    if not utiles:
        sys.exit(f"la región {region} no tiene entradas utilizables")

    cuerpo = "\n".join(
        f'    {{ nombre: "{escapar(n)}", categoria: "{c}", tipo: "{t}", regla: "{escapar(r)}" }},'
        for n, c, t, r in utiles)

    args.salida.parent.mkdir(parents=True, exist_ok=True)
    args.salida.write_text(f'''/*
 * Festivos y conmemoraciones de la región de KDE del equipo.
 *
 * GENERADO por tools/kde_festivos.py — no editar a mano.
 *
 * Región: {region}
 * Entradas: {len(utiles)} (las mismas que usa el calendario de KDE)
 *
 * La categoría del fichero se traduce a la taxonomía del reloj:
 *   public           → festivos_oficiales
 *   civil            → conmemoraciones / fechas_internacionales
 *   religious        → celebraciones_religiosas
 *   cultural         → celebraciones_culturales
 *   school           → conmemoraciones / fechas_internacionales
 *   commemorative    → efemerides_historicas
 *   seasonal         → se descartan (cambios de horario)
 *
 * Las reglas las interpreta FestivosKde.qml. Si cambias de región en KDE, vuelve
 * a ejecutar el instalador para regenerar este fichero.
 */

.pragma library

var region = "{region}";
var entradas = [
{cuerpo}
];
''', encoding="utf-8")

    print(f"escrito {args.salida}: {len(utiles)} entradas de la región {region}")
    for nombre, categoria, tipo, regla in utiles[:5]:
        print(f"   {categoria:14s} {regla:34s} {nombre}")


if __name__ == "__main__":
    main()
