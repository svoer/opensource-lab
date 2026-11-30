import unittest

from labkit.modeles import analyser_nom_modele as a


def att(famille, taille, variante, quant):
    return {"famille": famille, "taille": taille, "variante": variante, "quant": quant}


class TestCacheT20(unittest.TestCase):
    def test_exemples_du_prompt(self):
        self.assertEqual(a("Qwen3-14B-Q4_K_M.gguf"), att("Qwen3", "14B", None, "Q4_K_M"))
        self.assertEqual(a("gpt-oss-20b-mxfp4.gguf"), att("gpt-oss", "20B", None, "MXFP4"))
        self.assertEqual(a("Llama-3.1-8B-Instruct-IQ3_XXS.gguf"), att("Llama-3.1", "8B", "Instruct", "IQ3_XXS"))

    def test_autres(self):
        self.assertEqual(a("Mistral-Small-3.2-24B-Instruct-2506-Q5_K_S.gguf"),
                         att("Mistral-Small-3.2", "24B", "Instruct-2506", "Q5_K_S"))
        self.assertEqual(a("Qwen3-0.6b-BF16.GGUF"), att("Qwen3", "0.6B", None, "BF16"))
        self.assertEqual(a("Qwen3-30B-A3B-Instruct"), att("Qwen3", "30B", "A3B-Instruct", None))
        self.assertEqual(a("gemma-3-4b-it-q8_0.gguf"), att("gemma-3", "4B", "it", "Q8_0"))
        self.assertEqual(a("phi-3.8B-f16.gguf"), att("phi", "3.8B", None, "F16"))

    def test_erreurs(self):
        for n in ["phi-4-mini.gguf", "14B-Q4_K_M.gguf", ""]:
            with self.subTest(n=n):
                with self.assertRaises(ValueError):
                    a(n)
