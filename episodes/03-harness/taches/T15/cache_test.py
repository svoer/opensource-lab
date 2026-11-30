import datetime
import unittest

from labkit.dates import jours_ouvres

D = datetime.date


class TestCacheT15(unittest.TestCase):
    def test_semaine(self):
        self.assertEqual(jours_ouvres(D(2026, 11, 23), D(2026, 11, 29)), 5)

    def test_feries(self):
        self.assertEqual(jours_ouvres(D(2026, 11, 23), D(2026, 11, 29), [D(2026, 11, 25)]), 4)
        self.assertEqual(jours_ouvres(D(2026, 11, 23), D(2026, 11, 29),
                                      [D(2026, 11, 25), D(2026, 11, 25), D(2026, 11, 28)]), 4)
        self.assertEqual(jours_ouvres(D(2026, 11, 23), D(2026, 11, 29), (d for d in [D(2026, 11, 24)])), 4)

    def test_un_jour(self):
        self.assertEqual(jours_ouvres(D(2026, 11, 28), D(2026, 11, 28)), 0)
        self.assertEqual(jours_ouvres(D(2026, 11, 23), D(2026, 11, 23)), 1)

    def test_mois(self):
        self.assertEqual(jours_ouvres(D(2026, 11, 1), D(2026, 11, 30)), 21)

    def test_ordre(self):
        with self.assertRaises(ValueError):
            jours_ouvres(D(2026, 11, 30), D(2026, 11, 1))
