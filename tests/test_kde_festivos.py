#!/usr/bin/env python3
"""Pruebas de la traducción de categorías de kholidays."""

import sys
import unittest
from pathlib import Path


RAIZ = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(RAIZ / "tools"))

import kde_festivos  # noqa: E402


class ClasificacionKde(unittest.TestCase):
    def test_public_y_civil_son_civiles(self):
        self.assertEqual(kde_festivos.clasificar(["public"]), ("civil", "festivos"))
        self.assertEqual(kde_festivos.clasificar(["public", "school"]),
                         ("civil", "festivos"))
        self.assertEqual(kde_festivos.clasificar(["civil"]), ("civil", "festivos"))

    def test_commemorative_es_historico(self):
        self.assertEqual(kde_festivos.clasificar(["commemorative"]),
                         ("historico", "celebraciones"))

    def test_cultural_religioso_escolar_son_celebracion(self):
        for categoria in ("cultural", "religious", "school"):
            self.assertEqual(kde_festivos.clasificar([categoria]),
                             ("celebracion", "celebraciones"))

    def test_seasonal_solo_se_descarta(self):
        self.assertEqual(kde_festivos.clasificar(["seasonal"]), (None, None))
        self.assertEqual(kde_festivos.clasificar(["public", "seasonal"]),
                         ("civil", "festivos"))

    def test_desconocida_es_otra(self):
        self.assertEqual(kde_festivos.clasificar(["inventada"]),
                         ("otro", "celebraciones"))


if __name__ == "__main__":
    unittest.main()
