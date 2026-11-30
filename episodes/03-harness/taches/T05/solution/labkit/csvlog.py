import csv


def _nombre(t):
    return float(t.strip().replace(",", "."))


def lire_mesures(chemin):
    """Lit un fichier CSV aux colonnes modele, vitesse, memoire (séparateur , ou ;)."""
    with open(chemin, newline="", encoding="utf-8") as f:
        lignes = [l for l in f.read().splitlines() if l.strip() and not l.lstrip().startswith("#")]
    if not lignes:
        return []
    sep = ";" if ";" in lignes[0] else ","
    lecteur = csv.reader(lignes, delimiter=sep)
    entetes = [h.strip() for h in next(lecteur)]
    mesures = []
    for ligne in lecteur:
        r = dict(zip(entetes, (v.strip() for v in ligne)))
        mesures.append({"modele": r["modele"], "vitesse": _nombre(r["vitesse"]), "memoire": _nombre(r["memoire"])})
    return mesures
