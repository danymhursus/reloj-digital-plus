#!/usr/bin/env python3
"""Pruebas de la traducción de categorías de kholidays."""

import sys
import unittest
from pathlib import Path


RAIZ = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(RAIZ / "tools"))

import kde_festivos  # noqa: E402


class ClasificacionKde(unittest.TestCase):
    def test_public_es_festivo_oficial(self):
        self.assertEqual(kde_festivos.clasificar(["public"]),
                         ("festivos_oficiales", "festivos"))
        self.assertEqual(kde_festivos.clasificar(["public", "school"]),
                         ("festivos_oficiales", "festivos"))

    def test_commemorative_es_historico(self):
        self.assertEqual(kde_festivos.clasificar(["commemorative"]),
                         ("efemerides_historicas", "celebraciones"))

    def test_civil_es_conmemoracion_o_fecha_internacional(self):
        self.assertEqual(kde_festivos.clasificar(["civil"]),
                         ("conmemoraciones", "celebraciones"))
        self.assertEqual(kde_festivos.clasificar(["civil"], "Día Internacional de Prueba"),
                         ("fechas_internacionales", "celebraciones"))

    def test_cultural_religioso_escolar(self):
        self.assertEqual(kde_festivos.clasificar(["cultural"]),
                         ("celebraciones_culturales", "celebraciones"))
        self.assertEqual(kde_festivos.clasificar(["religious"]),
                         ("celebraciones_religiosas", "celebraciones"))
        self.assertEqual(kde_festivos.clasificar(["school"]),
                         ("conmemoraciones", "celebraciones"))

    def test_seasonal_solo_se_descarta(self):
        self.assertEqual(kde_festivos.clasificar(["seasonal"]), (None, None))
        self.assertEqual(kde_festivos.clasificar(["public", "seasonal"]),
                         ("festivos_oficiales", "festivos"))

    def test_desconocida_es_otra(self):
        self.assertEqual(kde_festivos.clasificar(["inventada"]),
                         ("otros", "celebraciones"))


if __name__ == "__main__":
    unittest.main()
