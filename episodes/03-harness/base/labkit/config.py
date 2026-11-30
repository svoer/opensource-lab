def fusionner(defauts, surcharge):
    """Applique une surcharge à une configuration par défaut."""
    r = dict(defauts)
    r.update(surcharge)
    return r
