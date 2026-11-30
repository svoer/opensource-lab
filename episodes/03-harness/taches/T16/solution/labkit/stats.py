def moyenne(valeurs):
    return sum(valeurs) / len(valeurs)


def mediane(valeurs):
    s = sorted(valeurs)
    return s[len(s) // 2]


def moyenne_glissante(valeurs, fenetre):
    """Moyennes de chaque groupe de `fenetre` valeurs consécutives."""
    if not valeurs:
        raise ValueError("liste vide")
    if isinstance(fenetre, bool) or not isinstance(fenetre, int) or not 1 <= fenetre <= len(valeurs):
        raise ValueError("fenêtre invalide")
    somme = float(sum(valeurs[:fenetre]))
    r = [somme / fenetre]
    for i in range(fenetre, len(valeurs)):
        somme += valeurs[i] - valeurs[i - fenetre]
        r.append(somme / fenetre)
    return r
