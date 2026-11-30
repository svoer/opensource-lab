def moyenne(valeurs):
    return sum(valeurs) / len(valeurs)


def mediane(valeurs):
    s = sorted(valeurs)
    return s[len(s) // 2]
