import csv


def lire_mesures(chemin):
    """Lit un fichier CSV aux colonnes modele, vitesse, memoire."""
    with open(chemin, newline="", encoding="utf-8") as f:
        return [
            {"modele": r["modele"], "vitesse": float(r["vitesse"]), "memoire": float(r["memoire"])}
            for r in csv.DictReader(f)
        ]
