import datetime
import os
import subprocess
import sys
import tempfile
import unittest

from labkit.cache import CacheLRU
from labkit.chemins import chemin_sur
from labkit.config import fusionner
from labkit.csvlog import lire_mesures
from labkit.dates import est_weekend
from labkit.duree import parse_duree
from labkit.format import fmt_vitesse
from labkit.html import carte_html
from labkit.json_io import ecrire_json, lire_json
from labkit.listes import doublons
from labkit.semver import comparer
from labkit.stats import mediane, moyenne
from labkit.tableau import formater_tableau
from labkit.texte import slugify
from labkit.tokens import cout

ICI = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))


class TestBase(unittest.TestCase):
    def test_slugify(self):
        self.assertEqual(slugify("hello world"), "hello-world")

    def test_duree(self):
        self.assertEqual(parse_duree("90m"), 5400)

    def test_stats(self):
        self.assertEqual(moyenne([1, 2, 3]), 2)
        self.assertEqual(mediane([3, 1, 2]), 2)

    def test_csv(self):
        with tempfile.TemporaryDirectory() as d:
            p = os.path.join(d, "m.csv")
            with open(p, "w", encoding="utf-8") as f:
                f.write("modele,vitesse,memoire\nQwen,42.0,10.7\n")
            self.assertEqual(lire_mesures(p), [{"modele": "Qwen", "vitesse": 42.0, "memoire": 10.7}])

    def test_cache(self):
        c = CacheLRU(2)
        c.put("a", 1)
        c.put("b", 2)
        self.assertEqual(c.get("a"), 1)
        self.assertEqual(len(c), 2)

    def test_cout(self):
        self.assertEqual(float(cout(1_000_000, 1_000_000, 1, 2)), 3.0)

    def test_format(self):
        self.assertEqual(fmt_vitesse(42), "42,0 tok/s")

    def test_html(self):
        h = carte_html({"modele": "Qwen", "vitesse": 42, "memoire": 10.7})
        self.assertIn("Qwen", h)
        self.assertIn("42,0 tok/s", h)

    def test_semver(self):
        self.assertEqual(comparer("1.0.0", "1.0.0"), 0)
        self.assertEqual(comparer("1.2.0", "1.1.0"), 1)

    def test_config(self):
        self.assertEqual(fusionner({"a": 1}, {"b": 2}), {"a": 1, "b": 2})

    def test_tableau(self):
        t = formater_tableau([["Qwen", "rapide"]], ["modele", "avis"])
        self.assertEqual(t.splitlines()[0], "modele | avis  ")

    def test_chemin(self):
        with tempfile.TemporaryDirectory() as d:
            self.assertEqual(os.path.realpath(chemin_sur(d, "a.txt")), os.path.realpath(os.path.join(d, "a.txt")))

    def test_dates(self):
        self.assertTrue(est_weekend(datetime.date(2026, 11, 29)))
        self.assertFalse(est_weekend(datetime.date(2026, 11, 27)))

    def test_json(self):
        with tempfile.TemporaryDirectory() as d:
            p = os.path.join(d, "x.json")
            ecrire_json(p, {"a": [1, 2]})
            self.assertEqual(lire_json(p), {"a": [1, 2]})

    def test_doublons(self):
        self.assertEqual(doublons([1, 2, 1, 3, 2, 1]), [1, 2])

    def test_cli(self):
        with tempfile.TemporaryDirectory() as d:
            p = os.path.join(d, "m.csv")
            with open(p, "w", encoding="utf-8") as f:
                f.write("modele,vitesse,memoire\nZeta,10,4\nAlpha,20,8\n")
            out = subprocess.run([sys.executable, "-m", "labkit", "resume", p], cwd=ICI,
                                 capture_output=True, text=True, check=True).stdout
            self.assertTrue(out.splitlines()[0].startswith("Alpha"))


if __name__ == "__main__":
    unittest.main()
