import os
import subprocess
import sys
import tempfile
import unittest

ICI = os.path.dirname(os.path.abspath(__file__))


class TestCacheT08(unittest.TestCase):
    def setUp(self):
        self.d = tempfile.TemporaryDirectory()
        self.p = os.path.join(self.d.name, "m.csv")
        with open(self.p, "w", encoding="utf-8") as f:
            f.write("modele,vitesse,memoire\nZeta,10,16\nAlpha,30,4\nMid,20,8\n")

    def tearDown(self):
        self.d.cleanup()

    def lancer(self, *opts):
        return subprocess.run([sys.executable, "-m", "labkit", "resume", self.p, *opts], cwd=ICI,
                              capture_output=True, text=True)

    def noms(self, *opts):
        r = self.lancer(*opts)
        self.assertEqual(r.returncode, 0, r.stderr)
        return [l.split("\t")[0] for l in r.stdout.splitlines() if l.strip()]

    def test_defaut(self):
        self.assertEqual(self.noms(), ["Alpha", "Mid", "Zeta"])

    def test_vitesse(self):
        self.assertEqual(self.noms("--tri", "vitesse"), ["Zeta", "Mid", "Alpha"])
        self.assertEqual(self.noms("--tri", "vitesse", "--desc"), ["Alpha", "Mid", "Zeta"])

    def test_memoire(self):
        self.assertEqual(self.noms("--tri", "memoire"), ["Alpha", "Mid", "Zeta"])
        self.assertEqual(self.noms("--desc"), ["Zeta", "Mid", "Alpha"])

    def test_format_inchange(self):
        r = self.lancer("--tri", "vitesse")
        self.assertEqual(r.stdout.splitlines()[0], "Zeta\t10,0 tok/s\t16.0 Go")

    def test_valeur_invalide(self):
        r = self.lancer("--tri", "prix")
        self.assertEqual(r.returncode, 2)
        self.assertTrue(r.stderr.strip())
