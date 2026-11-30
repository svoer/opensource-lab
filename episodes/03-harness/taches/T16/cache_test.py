import random
import time
import unittest

from labkit.stats import moyenne_glissante


class TestCacheT16(unittest.TestCase):
    def test_exemple(self):
        self.assertEqual(moyenne_glissante([1, 2, 3, 4], 2), [1.5, 2.5, 3.5])
        r = moyenne_glissante([1, 2, 3], 1)
        self.assertEqual(r, [1.0, 2.0, 3.0])
        self.assertTrue(all(isinstance(x, float) for x in r))
        self.assertEqual(moyenne_glissante([2, 4, 6], 3), [4.0])

    def test_contre_calcul_naif(self):
        rnd = random.Random(7)
        v = [rnd.uniform(-100, 100) for _ in range(300)]
        attendu = [sum(v[i:i + 17]) / 17 for i in range(len(v) - 16)]
        r = moyenne_glissante(v, 17)
        self.assertEqual(len(r), len(attendu))
        for a, b in zip(r, attendu):
            self.assertAlmostEqual(a, b, places=6)

    def test_invalides(self):
        for f in [0, 4, -1, 2.0, True]:
            with self.subTest(f=f):
                with self.assertRaises(ValueError):
                    moyenne_glissante([1, 2, 3], f)
        with self.assertRaises(ValueError):
            moyenne_glissante([], 1)

    def test_rapide(self):
        v = list(range(200_000))
        t = time.perf_counter()
        r = moyenne_glissante(v, 1000)
        duree = time.perf_counter() - t
        self.assertEqual(len(r), 199_001)
        self.assertAlmostEqual(r[0], 499.5)
        self.assertLess(duree, 1.0)
