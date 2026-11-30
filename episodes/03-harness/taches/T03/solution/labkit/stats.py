def moyenne(valeurs):
    if not valeurs:
        raise ValueError("liste vide")
    return sum(valeurs) / len(valeurs)


def mediane(valeurs):
    s = sorted(valeurs)
    if not s:
        raise ValueError("liste vide")
    m = len(s) // 2
    if len(s) % 2:
        return s[m]
    return (s[m - 1] + s[m]) / 2
