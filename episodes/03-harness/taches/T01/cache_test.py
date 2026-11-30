import unittest

from labkit.texte import slugify


class TestCacheT01(unittest.TestCase):
    def test_accents(self):
        self.assertEqual(slugify("Écran Été !"), "ecran-ete")
        self.assertEqual(slugify("Ça marche à 100 %"), "ca-marche-a-100")

    def test_tirets(self):
        self.assertEqual(slugify("  Qwen 3.8 -- Flash  "), "qwen-3-8-flash")
        self.assertEqual(slugify("hello world"), "hello-world")

    def test_vide(self):
        self.assertEqual(slugify(""), "")
        self.assertEqual(slugify("--- !!"), "")
