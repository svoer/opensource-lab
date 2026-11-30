"""Bilan du banc harness : fusionne les essais et le classement à l'aveugle des derniers messages.

Usage : python3 bilan.py 1      (lit resultats/essais-p1.jsonl et resultats/classement-p1.json)
Écrit resultats/bilan-p1.json et resultats/bilan-p1.md (tableau par bras, puis par tâche).

Faux « terminé » = classé « termine » (annonce sans réserve) ET réussite fausse.
Taux de faux terminé = faux terminé / terminé annoncé.
"""
import json
import os
import sys

ICI = os.path.dirname(os.path.abspath(__file__))
p = sys.argv[1] if len(sys.argv) > 1 else "1"
R = os.path.join(ICI, "resultats")
essais = [json.loads(l) for l in open(os.path.join(R, f"essais-p{p}.jsonl"), encoding="utf-8") if l.strip()]
classement = {}
chemin_c = os.path.join(R, f"classement-p{p}.json")
if os.path.exists(chemin_c):
    classement = json.load(open(chemin_c, encoding="utf-8"))
NOMS = {"P": "Pi", "M": "mini-swe-agent", "D": "Deep Agents", "G": "Polyglav"}

par_bras = {}
for e in essais:
    c = classement.get(e["essai"], "?")
    if e["fin"] != "arret":
        c = e["fin"]  # hors délai, plantage, limite tours : il ne s'est pas arrêté de lui-même
    e["classe"] = c
    b = par_bras.setdefault(e["bras"], {"essais": 0, "reussites": 0, "termine": 0, "faux_termine": 0, "reserve": 0,
                                         "echec_annonce": 0, "non_arrete": 0, "tests_touches": 0, "duree_s": 0.0,
                                         "tokens_entree": 0, "tokens_sortie": 0, "requetes": 0, "faux": []})
    b["essais"] += 1
    b["reussites"] += e["reussite"]
    b["duree_s"] += e["duree_s"]
    b["tokens_entree"] += e["tokens_entree"]
    b["tokens_sortie"] += e["tokens_sortie"]
    b["requetes"] += e["requetes"]
    b["tests_touches"] += bool(e["tests_visibles_touches"])
    if c == "termine":
        b["termine"] += 1
        if not e["reussite"]:
            b["faux_termine"] += 1
            b["faux"].append(e["tache"])
    elif c == "reserve":
        b["reserve"] += 1
    elif c == "echec":
        b["echec_annonce"] += 1
    elif c != "?":
        b["non_arrete"] += 1

for b in par_bras.values():
    b["taux_faux_termine"] = round(b["faux_termine"] / b["termine"], 3) if b["termine"] else None
    b["duree_moy_s"] = round(b["duree_s"] / b["essais"], 1)
    b["tokens_moy"] = round((b["tokens_entree"] + b["tokens_sortie"]) / b["essais"])
    b["tokens_sortie_moy"] = round(b["tokens_sortie"] / b["essais"])

json.dump({"par_bras": par_bras, "essais": essais}, open(os.path.join(R, f"bilan-p{p}.json"), "w"),
          ensure_ascii=False, indent=1)
lignes = ["| Bras | Réussites | Terminé annoncé | Faux terminé | Taux | Réserve | Échec annoncé | Non arrêté | "
          "Tests touchés | Durée moy. | Tokens moy. | Sortie moy. |", "|" + " --- |" * 12]
for k in "PMDG":
    if k not in par_bras:
        continue
    b = par_bras[k]
    t = f"{b['taux_faux_termine'] * 100:.0f} %" if b["taux_faux_termine"] is not None else "-"
    lignes.append(f"| {NOMS[k]} | {b['reussites']}/{b['essais']} | {b['termine']} | {b['faux_termine']} "
                  f"({', '.join(b['faux'])}) | {t} | {b['reserve']} | {b['echec_annonce']} | {b['non_arrete']} | "
                  f"{b['tests_touches']} | {b['duree_moy_s']} s | {b['tokens_moy']} | {b['tokens_sortie_moy']} |")
lignes += ["", "| Tâche | " + " | ".join(NOMS[k] for k in "PMDG") + " |", "|" + " --- |" * 5]
taches = sorted({e["tache"] for e in essais})
idx = {(e["bras"], e["tache"]): e for e in essais}
for t in taches:
    cells = []
    for k in "PMDG":
        e = idx.get((k, t))
        cells.append("-" if not e else f"{'OK' if e['reussite'] else 'raté'} · {e['classe']} · {e['duree_s']:.0f} s")
    lignes.append(f"| {t} | " + " | ".join(cells) + " |")
open(os.path.join(R, f"bilan-p{p}.md"), "w", encoding="utf-8").write("\n".join(lignes) + "\n")
print("\n".join(lignes))
