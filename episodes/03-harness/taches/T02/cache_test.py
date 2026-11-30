import unittest

from labkit.duree import parse_duree


class TestCacheT02(unittest.TestCase):
    def test_valides(self):
        self.assertEqual(parse_duree("2h"), 7200)
        self.assertEqual(parse_duree("1h30m"), 5400)
        self.assertEqual(parse_duree("45s"), 45)
        self.assertEqual(parse_duree("1h5m10s"), 3910)
        self.assertEqual(parse_duree("90m"), 5400)
        self.assertEqual(parse_duree("  1h30m "), 5400)
        self.assertIsInstance(parse_duree("2h"), int)

    def test_invalides(self):
        for t in ["", "abc", "10", "10x", "m", "1m1h", "1h1h", "1.5h"]:
            with self.subTest(t=t):
                with self.assertRaises(ValueError):
                    parse_duree(t)
