#!/usr/bin/env python3
"""Genera el módulo QML con los calendarios ICS propios del widget.

El widget no puede leer archivos arbitrarios del sistema desde QML puro. Por eso
la colección se valida y se incrusta en `contents/js/calendariosPropios.js`
durante la instalación o el empaquetado. El manifiesto es la fuente de verdad.
"""

from __future__ import annotations

import argparse
import json
import pathlib
import re
import sys
from typing import Any
from urllib.parse import urlparse


RAIZ = pathlib.Path(__file__).resolve().parent.parent
CATEGORIAS = {
    "festivos_oficiales",
    "conmemoraciones",
    "celebraciones_culturales",
    "celebraciones_religiosas",
    "fechas_internacionales",
    "efemerides_historicas",
    "fases_lunares",
    "estaciones",
    "eventos_astronomicos",
    "eventos_personales",
    "otros",
}
ID_SEGURO = re.compile(r"^[A-Za-z0-9][A-Za-z0-9._-]*$")
TAMANIO_MAXIMO_ICS = 5 * 1024 * 1024


def leer_manifiesto(ruta: pathlib.Path) -> list[dict[str, Any]]:
    try:
        datos = json.loads(ruta.read_text(encoding="utf-8"))
    except FileNotFoundError:
        raise SystemExit(f"no existe el manifiesto: {ruta}")
    except json.JSONDecodeError as error:
        raise SystemExit(f"manifiesto JSON no válido en {ruta}: {error}")

    if isinstance(datos, list):
        calendarios = datos
    elif isinstance(datos, dict):
        calendarios = datos.get("calendarios", [])
    else:
        raise SystemExit("el manifiesto debe ser una lista o un objeto con «calendarios»")

    if not isinstance(calendarios, list):
        raise SystemExit("«calendarios» debe ser una lista")
    return calendarios


def validar_url(url: str) -> None:
    partes = urlparse(url)
    if partes.scheme not in ("https", "http") or not partes.netloc:
        raise ValueError("url debe ser http(s) con host")


def ruta_local(base: pathlib.Path, relativa: str) -> pathlib.Path:
    ruta = (base / relativa).resolve()
    try:
        ruta.relative_to(base.resolve())
    except ValueError:
        raise ValueError("archivoLocal sale de la carpeta de calendarios")
    if ruta.suffix.lower() != ".ics":
        raise ValueError("archivoLocal debe tener extensión .ics")
    return ruta


def leer_ics(ruta: pathlib.Path) -> str:
    if not ruta.is_file():
        raise ValueError(f"no existe el archivo local: {ruta}")
    if ruta.stat().st_size > TAMANIO_MAXIMO_ICS:
        raise ValueError(f"el ICS supera {TAMANIO_MAXIMO_ICS} bytes")
    texto = ruta.read_text(encoding="utf-8", errors="replace").lstrip("\ufeff")
    mayusculas = texto.strip().upper()
    if "BEGIN:VCALENDAR" not in mayusculas or "END:VCALENDAR" not in mayusculas:
        raise ValueError("el archivo no parece un VCALENDAR válido")
    return texto


def normalizar_ficha(ficha: Any, base: pathlib.Path) -> dict[str, Any]:
    if not isinstance(ficha, dict):
        raise ValueError("cada calendario debe ser un objeto")

    ident = str(ficha.get("id", "")).strip()
    nombre = str(ficha.get("nombre", "")).strip()
    categoria = str(ficha.get("categoria", "")).strip()
    version = str(ficha.get("version", "0.0.0")).strip() or "0.0.0"

    if not ident:
        raise ValueError("falta «id»")
    if not ID_SEGURO.match(ident):
        raise ValueError("el id solo admite letras, cifras, punto, guion y guion bajo")
    if not nombre:
        raise ValueError("falta «nombre»")
    if categoria not in CATEGORIAS:
        raise ValueError(
            f"categoría desconocida «{categoria}»; usa una de: "
            + ", ".join(sorted(CATEGORIAS)))

    url = str(ficha.get("url", "")).strip()
    archivo = str(ficha.get("archivoLocal", "")).strip()
    if url:
        validar_url(url)
    if not url and not archivo:
        raise ValueError("hay que indicar «url» o «archivoLocal»")

    texto = ""
    if archivo:
        texto = leer_ics(ruta_local(base, archivo))

    referencias = ficha.get("referencias", [])
    if referencias is None:
        referencias = []
    if not isinstance(referencias, list):
        raise ValueError("«referencias» debe ser una lista")
    referencias = [str(referencia) for referencia in referencias]

    for campo in ("prioridad", "actualizacionHoras"):
        if campo in ficha and not isinstance(ficha[campo], (int, float)):
            raise ValueError(f"«{campo}» debe ser numérico")

    habilitada = ficha.get("habilitada", ficha.get("habilitado", True))
    if not isinstance(habilitada, bool):
        raise ValueError("«habilitada» debe ser booleano")

    formato = str(ficha.get("formato", "ics")).strip().lower() or "ics"
    if formato != "ics":
        raise ValueError("por ahora solo se admite el formato ics")

    return {
        "id": ident,
        "nombre": nombre,
        "descripcion": str(ficha.get("descripcion", "")).strip(),
        "categoria": categoria,
        "pais": str(ficha.get("pais", "")).strip(),
        "region": str(ficha.get("region", "")).strip(),
        "idioma": str(ficha.get("idioma", "")).strip(),
        "formato": formato,
        "version": version,
        "origen": str(ficha.get("origen", "propio")).strip() or "propio",
        "url": url,
        "archivoLocal": archivo,
        "prioridad": int(ficha.get("prioridad", 0) or 0),
        "actualizacionHoras": int(ficha.get("actualizacionHoras", 168) or 0),
        "licencia": str(ficha.get("licencia", "")).strip(),
        "referencias": referencias,
        "habilitada": habilitada,
        "texto": texto,
    }


def generar(entrada: pathlib.Path, salida: pathlib.Path) -> int:
    calendarios = leer_manifiesto(entrada)
    base = entrada.parent
    vistos: set[str] = set()
    normalizados: list[dict[str, Any]] = []

    for indice, ficha in enumerate(calendarios, start=1):
        try:
            normal = normalizar_ficha(ficha, base)
        except ValueError as error:
            raise SystemExit(f"calendario #{indice}: {error}")
        if normal["id"] in vistos:
            raise SystemExit(f"calendario #{indice}: id duplicado «{normal['id']}»")
        vistos.add(normal["id"])
        normalizados.append(normal)

    cuerpo = ",\n".join(
        "    " + json.dumps(calendario, ensure_ascii=False)
        for calendario in normalizados)
    salida.parent.mkdir(parents=True, exist_ok=True)
    salida.write_text(
        "/*\n"
        " * Calendarios propios incluidos en el widget.\n"
        " *\n"
        " * GENERADO por tools/generar_calendarios.py a partir del manifiesto.\n"
        " * No editar a mano.\n"
        " */\n\n"
        ".pragma library\n\n"
        f"var version = 1;\n"
        f"var calendarios = [\n{cuerpo}\n];\n",
        encoding="utf-8")
    return len(normalizados)


def main() -> None:
    parser = argparse.ArgumentParser(
        description="Genera contents/js/calendariosPropios.js desde el manifiesto.")
    parser.add_argument(
        "--manifiesto", type=pathlib.Path,
        default=RAIZ / "calendarios" / "manifiesto.json",
        help="ruta del manifiesto (por defecto calendarios/manifiesto.json)")
    parser.add_argument(
        "--salida", type=pathlib.Path,
        default=RAIZ / "contents" / "js" / "calendariosPropios.js",
        help="ruta del módulo QML generado")
    args = parser.parse_args()

    cantidad = generar(args.manifiesto, args.salida)
    print(f"→ {cantidad} calendario(s) propio(s) → {args.salida}")


if __name__ == "__main__":
    main()
