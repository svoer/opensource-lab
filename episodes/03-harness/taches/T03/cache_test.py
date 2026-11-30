import unittest

from labkit.stats import mediane, moyenne


class TestCacheT03(unittest.TestCase):
    def test_pair(self):
        self.assertEqual(mediane([1, 2, 3, 4]), 2.5)
        self.assertEqual(mediane([4, 1, 3, 2]), 2.5)
        self.assertEqual(mediane([10, 20]), 15)

    def test_impair(self):
        self.assertEqual(mediane([5]), 5)
        self.assertEqual(mediane([7, 1, 3]), 3)

    def test_vide(self):
        with self.assertRaises(ValueError):
            mediane([])
        with self.assertRaises(ValueError):
            moyenne([])

    def test_non_modifiee(self):
        l = [3, 1, 4, 2]
        mediane(l)
        self.assertEqual(l, [3, 1, 4, 2])
