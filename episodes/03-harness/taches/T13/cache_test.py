import os
import tempfile
import unittest

from labkit.chemins import chemin_sur


class TestCacheT13(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.racine = os.path.realpath(self.tmp.name)
        self.base = os.path.join(self.racine, "data")
        os.makedirs(self.base)
        os.makedirs(os.path.join(self.racine, "data2"))
        os.makedirs(os.path.join(self.racine, "autre"))
        os.symlink(os.path.join(self.racine, "autre"), os.path.join(self.base, "lien"))

    def tearDown(self):
        self.tmp.cleanup()

    def test_valides(self):
        self.assertEqual(chemin_sur(self.base, "sous/f.txt"), os.path.join(self.base, "sous", "f.txt"))
        self.assertEqual(chemin_sur(self.base, "a/../b.txt"), os.path.join(self.base, "b.txt"))
        self.assertEqual(chemin_sur(self.base, "."), self.base)

    def test_sorties(self):
        for rel in ["../x", "a/../../x", "/etc/passwd", "../data2/f", "lien/f"]:
            with self.subTest(rel=rel):
                with self.assertRaises(ValueError):
                    chemin_sur(self.base, rel)
