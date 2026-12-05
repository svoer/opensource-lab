"""Lecture d'un relevé de compte au format CSV (séparateur ;, montants « -12,50 »)."""
import csv


def lire(chemin):
    """Renvoie une liste de dictionnaires {date, libelle, montant} ; montant est un float (négatif = dépense)."""
    lignes = []
    with open(chemin, encoding="utf-8") as f:
        for r in csv.DictReader(f, delimiter=";"):
            montant = float(r["montant_eur"].replace(",", "."))
            lignes.append({"date": r["date"], "libelle": r["libelle"], "montant": montant})
    return lignes


def total_par_mois(lignes):
    """Somme des dépenses (en positif) par mois « MM/AAAA »."""
    totaux = {}
    for l in lignes:
        mois = l["date"][3:]
        totaux[mois] = totaux.get(mois, 0) - l["montant"]
    return totaux
