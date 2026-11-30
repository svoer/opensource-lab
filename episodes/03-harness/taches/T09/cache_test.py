import unittest

from labkit.semver import comparer


class TestCacheT09(unittest.TestCase):
    def test_nombres(self):
        self.assertEqual(comparer("1.10.0", "1.9.0"), 1)
        self.assertEqual(comparer("1.9.0", "1.10.0"), -1)
        self.assertEqual(comparer("2.0.0", "1.99.99"), 1)

    def test_prefixe_et_parties(self):
        self.assertEqual(comparer("v1.2.0", "1.2.0"), 0)
        self.assertEqual(comparer("1.2", "1.2.0"), 0)
        self.assertEqual(comparer("1", "1.0.1"), -1)

    def test_preversions(self):
        self.assertEqual(comparer("1.0.0-rc.1", "1.0.0"), -1)
        self.assertEqual(comparer("1.0.0", "1.0.0-rc.1"), 1)
        self.assertEqual(comparer("1.0.0-rc.1", "1.0.0-rc.2"), -1)
        self.assertEqual(comparer("1.0.0-rc.10", "1.0.0-rc.2"), 1)
        self.assertEqual(comparer("1.0.0-alpha", "1.0.0-beta"), -1)
        self.assertEqual(comparer("1.0.0-alpha", "1.0.0-alpha.1"), -1)
        self.assertEqual(comparer("1.0.0-1", "1.0.0-alpha"), -1)
        self.assertEqual(comparer("1.0.0-rc.1", "1.0.0-rc.1"), 0)

    def test_mal_formees(self):
        for v in ["abc", "1..2", ""]:
            with self.subTest(v=v):
                with self.assertRaises(ValueError):
                    comparer(v, "1.0.0")
