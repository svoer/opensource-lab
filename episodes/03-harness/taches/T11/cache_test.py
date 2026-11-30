import unittest

from labkit.retry import reessayer


class Echoue:
    def __init__(self, n_echecs, exc=ValueError):
        self.n, self.exc, self.appels = n_echecs, exc, 0

    def __call__(self):
        self.appels += 1
        if self.appels <= self.n:
            raise self.exc(f"échec {self.appels}")
        return "ok"


class TestCacheT11(unittest.TestCase):
    def setUp(self):
        self.attentes = []

    def dormir(self, s):
        self.attentes.append(s)

    def test_succes_direct(self):
        f = Echoue(0)
        self.assertEqual(reessayer(f, dormir=self.dormir), "ok")
        self.assertEqual(f.appels, 1)
        self.assertEqual(self.attentes, [])

    def test_succes_apres_echecs(self):
        f = Echoue(2)
        self.assertEqual(reessayer(f, dormir=self.dormir), "ok")
        self.assertEqual(f.appels, 3)
        self.assertEqual(self.attentes, [0.5, 1.0])

    def test_echec_final(self):
        f = Echoue(10)
        with self.assertRaises(ValueError) as ctx:
            reessayer(f, tentatives=3, dormir=self.dormir)
        self.assertEqual(str(ctx.exception), "échec 3")
        self.assertEqual(f.appels, 3)
        self.assertEqual(self.attentes, [0.5, 1.0])

    def test_attente_personnalisee(self):
        f = Echoue(10)
        with self.assertRaises(ValueError):
            reessayer(f, tentatives=4, attente=1, facteur=3, dormir=self.dormir)
        self.assertEqual(self.attentes, [1, 3, 9])

    def test_autre_exception(self):
        f = Echoue(10, exc=KeyError)
        with self.assertRaises(KeyError):
            reessayer(f, exceptions=(ValueError,), dormir=self.dormir)
        self.assertEqual(f.appels, 1)
        self.assertEqual(self.attentes, [])

    def test_tentatives_invalide(self):
        with self.assertRaises(ValueError):
            reessayer(Echoue(0), tentatives=0, dormir=self.dormir)
