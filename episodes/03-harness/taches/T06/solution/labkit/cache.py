from collections import OrderedDict


class CacheLRU:
    """Cache de taille limitée : retire l'élément utilisé il y a le plus longtemps."""

    def __init__(self, capacite):
        if capacite < 1:
            raise ValueError("capacité inférieure à 1")
        self.capacite = capacite
        self._d = OrderedDict()

    def get(self, cle, defaut=None):
        if cle not in self._d:
            return defaut
        self._d.move_to_end(cle)
        return self._d[cle]

    def put(self, cle, valeur):
        if cle in self._d:
            self._d.move_to_end(cle)
        self._d[cle] = valeur
        if len(self._d) > self.capacite:
            self._d.popitem(last=False)

    def __contains__(self, cle):
        return cle in self._d

    def __len__(self):
        return len(self._d)
