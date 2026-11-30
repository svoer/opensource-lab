import json
import os
import tempfile
import unittest

from labkit.json_io import ecrire_json


class TestCacheT17(unittest.TestCase):
    def test_dossiers_et_format(self):
        with tempfile.TemporaryDirectory() as d:
            p = os.path.join(d, "a", "b", "c.json")
            data = {"modèle": "Qwen été", "vitesses": [42.0, 26.6]}
            ecrire_json(p, data)
            with open(p, encoding="utf-8") as f:
                texte = f.read()
            self.assertEqual(texte, json.dumps(data, ensure_ascii=False, indent=2) + "\n")
            self.assertIn("été", texte)

    def test_echec_laisse_intact(self):
        with tempfile.TemporaryDirectory() as d:
            p = os.path.join(d, "c.json")
            ecrire_json(p, {"ok": 1})
            with open(p, "rb") as f:
                avant = f.read()
            with self.assertRaises(TypeError):
                ecrire_json(p, {"a": 1, "x": object()})
            with open(p, "rb") as f:
                self.assertEqual(f.read(), avant)
            self.assertEqual(os.listdir(d), ["c.json"])

    def test_echec_sans_fichier(self):
        with tempfile.TemporaryDirectory() as d:
            p = os.path.join(d, "neuf.json")
            with self.assertRaises(TypeError):
                ecrire_json(p, [object()])
            self.assertEqual(os.listdir(d), [])
