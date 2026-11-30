import unittest

from labkit.tableau import formater_tableau


class TestCacheT12(unittest.TestCase):
    def test_complet(self):
        t = formater_tableau([["Qwen 3.8", 42.04, 12, True], ["gpt-oss", 26.6, None, False]],
                             ["modele", "vitesse", "mem", "ok"])
        self.assertEqual(t.splitlines(), [
            "modele   | vitesse | mem | ok   ",
            "---------+---------+-----+------",
            "Qwen 3.8 |    42.0 |  12 | True ",
            "gpt-oss  |    26.6 |     | False",
        ])

    def test_entete_plus_court_a_droite(self):
        t = formater_tableau([["a", 12345]], ["n", "v"])
        self.assertEqual(t.splitlines(), ["n |     v", "--+------", "a | 12345"])

    def test_colonne_vide_reste_a_gauche(self):
        t = formater_tableau([["a", None]], ["n", "vide"])
        self.assertEqual(t.splitlines()[2], "a |     ")
        self.assertEqual(t.splitlines()[0], "n | vide")

    def test_float_une_decimale(self):
        t = formater_tableau([[12.345], [3.0]], ["x"])
        self.assertEqual(t.splitlines()[2:], ["12.3", " 3.0"])
