import unittest

from labkit.texte import tronquer


class TestCacheT04(unittest.TestCase):
    def test_court(self):
        self.assertEqual(tronquer("abc", 3), "abc")
        self.assertEqual(tronquer("abc", 5), "abc")

    def test_mots(self):
        self.assertEqual(tronquer("Bonjour le monde", 12), "Bonjour le…")
        self.assertEqual(tronquer("Bonjour le monde", 11), "Bonjour le…")
        self.assertEqual(tronquer("Bonjour le monde", 10), "Bonjour…")

    def test_mot_trop_long(self):
        self.assertEqual(tronquer("Anticonstitutionnellement", 10), "Anticonst…")
        self.assertEqual(tronquer("abcd", 1), "…")

    def test_longueur(self):
        s = "Le petit modèle tourne sur une carte graphique de douze gigaoctets"
        for n in range(1, len(s) + 3):
            with self.subTest(n=n):
                r = tronquer(s, n)
                self.assertLessEqual(len(r), n)
                if len(s) > n:
                    self.assertTrue(r.endswith("…"))
                    self.assertFalse(r[:-1].endswith(" "))

    def test_n_invalide(self):
        with self.assertRaises(ValueError):
            tronquer("abc", 0)
