#!/usr/bin/env python3
"""Pruebas del generador y validador del manifiesto de calendarios propios."""

import json
import sys
import tempfile
import unittest
from pathlib import Path


RAIZ = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(RAIZ / "tools"))

import generar_calendarios  # noqa: E402


ICS = "BEGIN:VCALENDAR\r\nVERSION:2.0\r\nBEGIN:VEVENT\r\nUID:x\r\n" \
      "DTSTART;VALUE=DATE:20260916\r\nSUMMARY:Prueba\r\nEND:VEVENT\r\nEND:VCALENDAR\r\n"


class GeneradorCalendarios(unittest.TestCase):
    def make_manifest(self, fichas):
        self.tmp = tempfile.TemporaryDirectory()
        self.addCleanup(self.tmp.cleanup)
        base = Path(self.tmp.name)
        (base / "mexico").mkdir()
        (base / "mexico" / "prueba.ics").write_text(ICS, encoding="utf-8")
        (base / "manifiesto.json").write_text(
            json.dumps({"version": 1, "calendarios": fichas}, ensure_ascii=False),
            encoding="utf-8")
        return base

    def test_local_se_incrusta_y_valida_metadatos(self):
        base = self.make_manifest([{
            "id": "mx-prueba",
            "nombre": "Prueba",
            "categoria": "efemerides_historicas",
            "version": "1.2.3",
            "pais": "MX",
            "idioma": "es-MX",
            "archivoLocal": "mexico/prueba.ics",
            "prioridad": 80,
            "licencia": "CC-BY-4.0",
            "referencias": ["https://example.test/fuente"],
        }])
        salida = base / "salida.js"
        cantidad = generar_calendarios.generar(base / "manifiesto.json", salida)
        self.assertEqual(cantidad, 1)
        texto = salida.read_text(encoding="utf-8")
        self.assertIn("var calendarios =", texto)
        self.assertIn("mx-prueba", texto)
        self.assertIn("efemerides_historicas", texto)
        self.assertIn("BEGIN:VCALENDAR", texto)
        self.assertIn("CC-BY-4.0", texto)

    def test_remoto_no_se_descarga(self):
        base = self.make_manifest([{
            "id": "remoto",
            "nombre": "Remoto",
            "categoria": "fases_lunares",
            "url": "https://example.test/cal.ics",
            "version": "1.0.0",
        }])
        salida = base / "salida.js"
        self.assertEqual(generar_calendarios.generar(base / "manifiesto.json", salida), 1)
        texto = salida.read_text(encoding="utf-8")
        self.assertIn("https://example.test/cal.ics", texto)
        self.assertNotIn("BEGIN:VCALENDAR", texto)

    def test_rechaza_id_duplicado(self):
        ficha = {
            "id": "dup",
            "nombre": "Dup",
            "categoria": "otros",
            "url": "https://example.test/a.ics",
        }
        base = self.make_manifest([ficha, dict(ficha)])
        with self.assertRaises(SystemExit):
            generar_calendarios.generar(base / "manifiesto.json", base / "salida.js")

    def test_rechaza_ruta_fuera_de_la_carpeta(self):
        base = self.make_manifest([{
            "id": "malo",
            "nombre": "Malo",
            "categoria": "otros",
            "archivoLocal": "../fuera.ics",
        }])
        with self.assertRaises(SystemExit):
            generar_calendarios.generar(base / "manifiesto.json", base / "salida.js")

    def test_rechaza_ics_invalido(self):
        base = self.make_manifest([{
            "id": "malo",
            "nombre": "Malo",
            "categoria": "otros",
            "archivoLocal": "mexico/prueba.ics",
        }])
        (base / "mexico" / "prueba.ics").write_text("no es un calendario", encoding="utf-8")
        with self.assertRaises(SystemExit):
            generar_calendarios.generar(base / "manifiesto.json", base / "salida.js")

    def test_rechaza_categoria_desconocida(self):
        base = self.make_manifest([{
            "id": "malo",
            "nombre": "Malo",
            "categoria": "inventada",
            "url": "https://example.test/a.ics",
        }])
        with self.assertRaises(SystemExit):
            generar_calendarios.generar(base / "manifiesto.json", base / "salida.js")


if __name__ == "__main__":
    unittest.main()
