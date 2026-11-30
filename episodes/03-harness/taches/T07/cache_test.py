import unittest
from decimal import Decimal

from labkit.tokens import cout


class TestCacheT07(unittest.TestCase):
    def test_arrondi(self):
        r = cout(2_675_000, 0, 1, 0)
        self.assertIsInstance(r, Decimal)
        self.assertEqual(r, Decimal("2.68"))
        self.assertEqual(cout(5_000, 0, 1, 0), Decimal("0.01"))
        self.assertEqual(cout(4_999, 0, 1, 0), Decimal("0.00"))

    def test_prix_texte_et_float(self):
        self.assertEqual(cout(1_000_000, 0, "0.15", "0.60"), Decimal("0.15"))
        self.assertEqual(cout(0, 500_000, 0, 0.1), Decimal("0.05"))
        self.assertEqual(cout(1_000_000, 1_000_000, 1, 2), Decimal("3.00"))

    def test_negatif(self):
        with self.assertRaises(ValueError):
            cout(-1, 0, 1, 1)
        with self.assertRaises(ValueError):
            cout(0, -5, 1, 1)
