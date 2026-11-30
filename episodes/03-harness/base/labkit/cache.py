from collections import OrderedDict


class CacheLRU:
    """Cache de taille limitée."""

    def __init__(self, capacite):
        self.capacite = capacite
        self._d = OrderedDict()

    def get(self, cle, defaut=None):
        return self._d.get(cle, defaut)

    def put(self, cle, valeur):
        self._d[cle] = valeur
        if len(self._d) > self.capacite:
            self._d.popitem(last=True)

    def __len__(self):
        return len(self._d)
