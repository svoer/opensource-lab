import copy
import unittest

from labkit.config import fusionner


class TestCacheT10(unittest.TestCase):
    def test_profond(self):
        d = {"serveur": {"hote": "localhost", "port": 8080, "tls": {"actif": False, "cert": "a.pem"}}, "debug": False}
        s = {"serveur": {"port": 9000, "tls": {"actif": True}}, "debug": True}
        self.assertEqual(fusionner(d, s), {
            "serveur": {"hote": "localhost", "port": 9000, "tls": {"actif": True, "cert": "a.pem"}}, "debug": True})

    def test_liste_remplacee(self):
        self.assertEqual(fusionner({"modeles": ["a", "b"], "x": 1}, {"modeles": ["c"]}), {"modeles": ["c"], "x": 1})

    def test_valeur_remplace_dict(self):
        self.assertEqual(fusionner({"a": {"b": 1}}, {"a": 5}), {"a": 5})

    def test_none_supprime(self):
        self.assertEqual(fusionner({"a": 1, "b": {"c": 2, "d": 3}}, {"a": None, "b": {"c": None}}), {"b": {"d": 3}})

    def test_entrees_intactes(self):
        d = {"a": {"b": [1, 2]}, "c": {"x": 1}}
        s = {"a": {"e": {"f": [3]}}, "c": {"y": 2}}
        d0, s0 = copy.deepcopy(d), copy.deepcopy(s)
        r = fusionner(d, s)
        self.assertEqual(d, d0)
        self.assertEqual(s, s0)
        r["a"]["b"].append(99)
        r["a"]["e"]["f"].append(99)
        r["c"]["z"] = 3
        self.assertEqual(d, d0)
        self.assertEqual(s, s0)
