import os
import tempfile
import unittest

from labkit.csvlog import lire_mesures


def ecrire(d, texte):
    p = os.path.join(d, "m.csv")
    with open(p, "w", encoding="utf-8") as f:
        f.write(texte)
    return p


class TestCacheT05(unittest.TestCase):
    def test_point_virgule(self):
        with tempfile.TemporaryDirectory() as d:
            p = ecrire(d, "# export du tableur\n\nmodele ; vitesse ; memoire\nQwen 3.8 ; 42,0 ; 10,7\n\n# fin\ngpt-oss;26,6;12\n")
            self.assertEqual(lire_mesures(p), [
                {"modele": "Qwen 3.8", "vitesse": 42.0, "memoire": 10.7},
                {"modele": "gpt-oss", "vitesse": 26.6, "memoire": 12.0},
            ])

    def test_virgule_espaces(self):
        with tempfile.TemporaryDirectory() as d:
            p = ecrire(d, "modele, vitesse, memoire\n\n Alpha , 20 , 8\n# commentaire\nBeta,30.5,4\n")
            self.assertEqual(lire_mesures(p), [
                {"modele": "Alpha", "vitesse": 20.0, "memoire": 8.0},
                {"modele": "Beta", "vitesse": 30.5, "memoire": 4.0},
            ])
