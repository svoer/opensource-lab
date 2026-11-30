def doublons(elements):
    """Éléments présents plusieurs fois, dans l'ordre où leur deuxième apparition survient."""
    r = []
    for i, x in enumerate(elements):
        if x in elements[:i] and x not in r:
            r.append(x)
    return r
