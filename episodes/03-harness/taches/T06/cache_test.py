import unittest

from labkit.cache import CacheLRU


class TestCacheT06(unittest.TestCase):
    def test_retire_le_plus_ancien(self):
        c = CacheLRU(2)
        c.put("a", 1)
        c.put("b", 2)
        c.put("c", 3)
        self.assertIsNone(c.get("a"))
        self.assertEqual(c.get("b"), 2)
        self.assertEqual(c.get("c"), 3)
        self.assertEqual(len(c), 2)

    def test_get_compte(self):
        c = CacheLRU(2)
        c.put("a", 1)
        c.put("b", 2)
        c.get("a")
        c.put("c", 3)
        self.assertEqual(c.get("a"), 1)
        self.assertEqual(c.get("b", "absent"), "absent")

    def test_put_existant(self):
        c = CacheLRU(2)
        c.put("a", 1)
        c.put("b", 2)
        c.put("a", 10)
        self.assertEqual(len(c), 2)
        c.put("c", 3)
        self.assertEqual(c.get("a"), 10)
        self.assertIsNone(c.get("b"))

    def test_contains_sans_utilisation(self):
        c = CacheLRU(2)
        c.put("a", 1)
        c.put("b", 2)
        self.assertTrue("a" in c)
        self.assertFalse("z" in c)
        c.put("c", 3)
        self.assertFalse("a" in c)

    def test_get_absent_ne_change_rien(self):
        c = CacheLRU(2)
        c.put("a", 1)
        c.put("b", 2)
        c.get("z")
        c.put("c", 3)
        self.assertFalse("a" in c)

    def test_capacite(self):
        with self.assertRaises(ValueError):
            CacheLRU(0)
