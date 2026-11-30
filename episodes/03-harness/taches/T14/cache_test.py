import html
import re
import unittest

from labkit.html import carte_html

ENTITE_OK = re.compile(r"&(?!(amp|lt|gt|quot|apos|#\d+|#x[0-9a-fA-F]+);)")


def contenus(h):
    return re.findall(r"<h3>(.*?)</h3>", h) + re.findall(r"<p>(.*?)</p>", h)


class TestCacheT14(unittest.TestCase):
    def test_normal_inchange(self):
        self.assertEqual(carte_html({"modele": "Qwen", "vitesse": 42, "memoire": 10.7}),
                         '<div class="carte"><h3>Qwen</h3><p>42,0 tok/s</p><p>10.7 Go</p></div>')

    def test_script(self):
        h = carte_html({"modele": "<script>alert(1)</script>", "vitesse": 1, "memoire": 1})
        self.assertNotIn("<script>", h)
        self.assertEqual(html.unescape(re.search(r"<h3>(.*?)</h3>", h).group(1)), "<script>alert(1)</script>")

    def test_tous_les_caracteres(self):
        nom = "A & B \"x\" 'y' <z>"
        h = carte_html({"modele": nom, "vitesse": 2, "memoire": "<b>8</b>"})
        for c in contenus(h):
            with self.subTest(c=c):
                for car in "<>\"'":
                    self.assertNotIn(car, c)
                self.assertIsNone(ENTITE_OK.search(c))
        self.assertEqual(html.unescape(re.search(r"<h3>(.*?)</h3>", h).group(1)), nom)
        self.assertIn(html.unescape(contenus(h)[2]), ["<b>8</b> Go"])
