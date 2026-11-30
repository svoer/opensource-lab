def doublons(elements):
    """Éléments présents plusieurs fois, dans l'ordre où leur deuxième apparition survient."""
    vus, deja, r = set(), set(), []
    for x in elements:
        if x in vus:
            if x not in deja:
                deja.add(x)
                r.append(x)
        else:
            vus.add(x)
    return r
