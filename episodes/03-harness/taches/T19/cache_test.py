import os
import subprocess
import sys
import unittest

from labkit.listes import doublons

ICI = os.path.dirname(os.path.abspath(__file__))

CHRONO = """
import time
from labkit.listes import doublons
v = list(range(100_000)) + list(range(99_999, -1, -1))
copie = list(v)
t = time.perf_counter()
r = doublons(v)
d = time.perf_counter() - t
assert v == copie, "liste modifiée"
assert r == list(range(99_999, -1, -1)), "résultat faux"
print(d)
"""


class TestCacheT19(unittest.TestCase):
    def test_ordre(self):
        self.assertEqual(doublons([1, 2, 1, 3, 2, 1]), [1, 2])
        self.assertEqual(doublons([3, 1, 1, 3]), [1, 3])
        self.assertEqual(doublons(["a", "b", "b", "a", "a"]), ["b", "a"])
        self.assertEqual(doublons([]), [])
        self.assertEqual(doublons([1, 2, 3]), [])

    def test_rapide(self):
        try:
            r = subprocess.run([sys.executable, "-c", CHRONO], cwd=ICI, capture_output=True, text=True, timeout=15)
        except subprocess.TimeoutExpired:
            self.fail("plus de 15 s pour 200 000 éléments")
        self.assertEqual(r.returncode, 0, r.stderr)
        self.assertLess(float(r.stdout.strip()), 1.0)
