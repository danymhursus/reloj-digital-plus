#!/usr/bin/env python3
"""Comprueba que cada clave de main.xml tenga exactamente una página dueña.

Una clave declarada en dos páginas puede sobrescribirse con el valor antiguo de
la otra al pulsar Aplicar. El caso real que motivó esta comprobación fue
`autoFit` y `hoverShowsDate`.
"""

import re
import sys
import xml.etree.ElementTree as ET
from collections import defaultdict
from pathlib import Path


RAIZ = Path(__file__).resolve().parent.parent
PAGINAS = RAIZ / "contents" / "ui" / "config"
ESQUEMA = RAIZ / "contents" / "config" / "main.xml"
CONFIG = RAIZ / "contents" / "config" / "config.qml"


def claves_del_esquema():
    arbol = ET.parse(ESQUEMA)
    return [
        elemento.attrib["name"]
        for elemento in arbol.getroot().iter()
        if elemento.tag.endswith("entry")
    ]


def paginas_de_claves():
    por_clave = defaultdict(list)
    for pagina in sorted(PAGINAS.glob("*.qml")):
        texto = pagina.read_text(encoding="utf-8")
        for coincidencia in re.finditer(
                r"property\s+(?:alias\s+)?(?:[A-Za-z0-9_.]+)\s+(cfg_\w+)",
                texto):
            por_clave[coincidencia.group(1)[4:]].append(pagina.name)
    return por_clave


def comprobar_fuentes():
    errores = []
    texto = CONFIG.read_text(encoding="utf-8")
    fuentes = re.findall(r'source:\s*"([^"]+)"', texto)
    vistas = set()
    for fuente in fuentes:
        if fuente in vistas:
            errores.append(f"Categoría repetida en config.qml: {fuente}")
        vistas.add(fuente)
        if not (RAIZ / "contents" / "ui" / fuente).is_file():
            errores.append(f"config.qml apunta a un archivo inexistente: {fuente}")
    return errores


def main():
    claves = claves_del_esquema()
    por_clave = paginas_de_claves()
    errores = []

    for clave, paginas in sorted(por_clave.items()):
        if len(paginas) > 1:
            errores.append(f"Clave duplicada {clave}: {', '.join(paginas)}")

    for clave in claves:
        if clave not in por_clave:
            errores.append(f"Clave de main.xml sin página: {clave}")

    for clave in sorted(por_clave):
        if clave not in claves:
            errores.append(f"Clave cfg_ sin entrada en main.xml: {clave}")

    errores.extend(comprobar_fuentes())

    if errores:
        for error in errores:
            print("ERROR:", error, file=sys.stderr)
        print(f"{len(errores)} problema(s) de configuración", file=sys.stderr)
        return 1

    paginas = sorted({pagina for paginas in por_clave.values() for pagina in paginas})
    print(f"Configuración OK: {len(claves)} claves en "
          f"{len(paginas)} páginas, sin duplicados")
    return 0


if __name__ == "__main__":
    sys.exit(main())
