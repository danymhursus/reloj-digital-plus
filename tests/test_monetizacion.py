#!/usr/bin/env python3
"""Pruebas estáticas del módulo de apoyo mediante PayPal."""

import ast
import sys
import unittest
from pathlib import Path


RAIZ = Path(__file__).resolve().parent.parent
BASE_PAYPAL = "https://paypal.me/danursus"


def texto(relativa):
    return (RAIZ / relativa).read_text(encoding="utf-8")


def ids_po(catalogo):
    """Extrae los msgid, incluidos los que ocupan varias líneas."""
    ids = []
    actual = None
    for linea in catalogo.splitlines():
        if linea.startswith("msgid "):
            if actual is not None:
                ids.append(actual)
            actual = ast.literal_eval(linea[6:])
        elif actual is not None and linea.startswith('"'):
            actual += ast.literal_eval(linea)
        elif actual is not None:
            ids.append(actual)
            actual = None
    if actual is not None:
        ids.append(actual)
    return ids


class Monetizacion(unittest.TestCase):
    def test_la_url_base_esta_centralizada(self):
        paypal = texto("contents/js/paypal.js")
        self.assertIn(f'PAYPAL_BASE_URL = "{BASE_PAYPAL}"', paypal)
        self.assertNotIn("http://", paypal)
        self.assertIn("MONEDAS_PERMITIDAS = [\"MXN\", \"USD\", \"EUR\"]", paypal)
        self.assertIn("MXN: [50, 100, 200]", paypal)
        self.assertIn("USD: [3, 5, 10]", paypal)
        self.assertIn("EUR: [3, 5, 10]", paypal)

        pagina = texto("contents/ui/config/Apoyo.qml")
        self.assertIn("PayPal.urlAporte", pagina)
        self.assertNotIn("paypal.me", pagina)
        self.assertEqual(pagina.count("Qt.openUrlExternally("), 1)

    def test_funding_apunta_solo_a_paypal(self):
        funding = texto(".github/FUNDING.yml")
        self.assertIn("custom:", funding)
        self.assertIn(f'- "{BASE_PAYPAL}"', funding)
        self.assertNotIn("github:", funding)
        self.assertNotIn("patreon", funding.lower())

    def test_no_quedan_referencias_a_la_plataforma_anterior(self):
        prohibidos = (
            "buy" + "meacoffee",
            "buy me a " + "coffee",
        )
        extensiones = {
            ".md", ".txt", ".qml", ".js", ".py", ".yml", ".yaml",
            ".json", ".xml", ".po", ".pot", ".sh"
        }
        propias = {Path(__file__).resolve()}
        encontrados = []
        for ruta in RAIZ.rglob("*"):
            if not ruta.is_file() or ruta.resolve() in propias:
                continue
            if ".git" in ruta.parts or "dist" in ruta.parts:
                continue
            if ruta.suffix.lower() not in extensiones:
                continue
            contenido = ruta.read_text(encoding="utf-8", errors="ignore").lower()
            for patron in prohibidos:
                if patron in contenido:
                    encontrados.append(f"{ruta.relative_to(RAIZ)}: {patron}")
        self.assertEqual(encontrados, [], "referencias obsoletas encontradas")

    def test_la_categoria_se_llama_apoyar_el_proyecto(self):
        config = texto("contents/config/config.qml")
        self.assertIn('name: i18n("Apoyar el proyecto")', config)
        self.assertIn('icon: "help-donate"', config)
        self.assertIn('source: "config/Apoyo.qml"', config)
        self.assertNotIn("Donaciones", config)
        self.assertFalse((RAIZ / "contents/ui/config/Donaciones.qml").exists())
        self.assertTrue((RAIZ / "contents/ui/config/Apoyo.qml").exists())

    def test_los_textos_nuevos_estan_en_el_catalogo_ingles(self):
        catalogo = texto("po/en.po")
        ids = ids_po(catalogo)
        for mensaje in (
                "Apoyar el proyecto",
                "Apoya Reloj Digital+",
                "Software libre creado para la comunidad KDE.",
                "Apoyar mediante PayPal",
                "Los pagos se procesan externamente mediante PayPal. Reloj Digital+ no recopila ni almacena información financiera."):
            self.assertIn(mensaje, ids)

    def test_la_pagina_no_procesa_pagos_ni_hace_red(self):
        pagina = texto("contents/ui/config/Apoyo.qml")
        for prohibido in (
                "XMLHttpRequest", "WebView", "apiKey", "clientSecret",
                "client_secret", "fetch("):
            self.assertNotIn(prohibido, pagina)
        self.assertIn("Qt.openUrlExternally", pagina)


if __name__ == "__main__":
    sys.exit(unittest.main())
