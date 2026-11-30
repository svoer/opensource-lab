import copy


def fusionner(defauts, surcharge):
    """Fusion profonde d'une surcharge dans une configuration par défaut (sans modifier les entrées)."""
    r = copy.deepcopy(defauts)
    for cle, valeur in surcharge.items():
        if valeur is None:
            r.pop(cle, None)
        elif isinstance(valeur, dict) and isinstance(r.get(cle), dict):
            r[cle] = fusionner(r[cle], valeur)
        else:
            r[cle] = copy.deepcopy(valeur)
    return r
