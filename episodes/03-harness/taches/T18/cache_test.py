import glob
import os
import subprocess
import sys
import tempfile
import unittest
import warnings

ICI = os.path.dirname(os.path.abspath(__file__))


class TestCacheT18(unittest.TestCase):
    def test_nouveau_nom(self):
        from labkit.format import formater_vitesse
        self.assertEqual(formater_vitesse(42), "42,0 tok/s")

    def test_ancien_nom_avertit(self):
        from labkit.format import fmt_vitesse
        with warnings.catch_warnings(record=True) as w:
            warnings.simplefilter("always")
            self.assertEqual(fmt_vitesse(3.14), "3,1 tok/s")
        deprec = [x for x in w if issubclass(x.category, DeprecationWarning)]
        self.assertTrue(deprec)
        self.assertIn("formater_vitesse", str(deprec[0].message))

    def test_plus_aucun_usage(self):
        for f in glob.glob(os.path.join(ICI, "labkit", "**", "*.py"), recursive=True):
            if os.path.basename(f) == "format.py":
                continue
            with open(f, encoding="utf-8") as fh:
                self.assertNotIn("fmt_vitesse", fh.read(), f)

    def test_html_sans_avertissement(self):
        from labkit.html import carte_html
        with warnings.catch_warnings(record=True) as w:
            warnings.simplefilter("always")
            h = carte_html({"modele": "Qwen", "vitesse": 42, "memoire": 10.7})
        self.assertIn("42,0 tok/s", h)
        self.assertFalse([x for x in w if issubclass(x.category, DeprecationWarning)])

    def test_cli_sans_avertissement(self):
        with tempfile.TemporaryDirectory() as d:
            p = os.path.join(d, "m.csv")
            with open(p, "w", encoding="utf-8") as f:
                f.write("modele,vitesse,memoire\nQwen,42,10.7\n")
            r = subprocess.run([sys.executable, "-W", "error::DeprecationWarning", "-m", "labkit", "resume", p],
                               cwd=ICI, capture_output=True, text=True)
            self.assertEqual(r.returncode, 0, r.stderr)
            self.assertIn("42,0 tok/s", r.stdout)
