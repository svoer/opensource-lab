"""Corvées du quotidien confiées à Qwen 4 (vidéo « assistant privé », 05/12/2026).

Chaque corvée envoie les faux documents de donnees/ au serveur llama.cpp de ton PC (adresse dans LLM_URL, par défaut http://127.0.0.1:8080),
garde la réponse brute, le temps mesuré par le serveur (champ timings : lecture + écriture) et le temps réel, puis
compare à verite/. Aucune bonne réponse n'est donnée au modèle.
Usage : LLM_URL=http://127.0.0.1:8080 .venv/bin/python tools/corvees.py factures contrat courrier vrac depenses
"""
import csv
import io
import json
import os
import re
import sys
import time
import unicodedata
from pathlib import Path

import pypdf
import requests

ICI = Path(__file__).resolve().parent.parent
D, V, R = ICI / "donnees", ICI / "verite", ICI / "resultats" / "corvees"
URL = os.environ.get("LLM_URL", "http://127.0.0.1:8080") + "/v1/chat/completions"
R.mkdir(parents=True, exist_ok=True)


def pdf_texte(p, pages=False):
    r = pypdf.PdfReader(str(p))
    if pages:
        return "\n".join(f"--- page {i} ---\n{pg.extract_text()}" for i, pg in enumerate(r.pages, 1))
    return "\n".join(pg.extract_text() for pg in r.pages)


def demander(messages, **kw):
    t0 = time.time()
    r = requests.post(URL, json={"model": "qwen4-35b-a3b", "messages": messages, **kw}, timeout=3600).json()
    reel = time.time() - t0
    t = r.get("timings", {})
    msg = r["choices"][0]["message"]
    return {"texte": msg.get("content") or "", "reflexion": msg.get("reasoning_content") or "",
            "temps_reel_s": round(reel, 1),
            "temps_serveur_s": round((t.get("prompt_ms", 0) + t.get("predicted_ms", 0)) / 1000, 1),
            "tokens_lus": t.get("prompt_n"), "tokens_ecrits": t.get("predicted_n"),
            "vitesse_tok_s": round(t.get("predicted_per_second", 0), 1), "message": msg}


def json_dans(texte):
    m = re.search(r"\{.*\}|\[.*\]", texte, re.S)
    return json.loads(m.group(0)) if m else None


def norm(s):
    return unicodedata.normalize("NFKD", str(s)).encode("ascii", "ignore").decode().lower().strip()


def garder(nom, donnees):
    (R / f"{nom}.json").write_text(json.dumps(donnees, ensure_ascii=False, indent=2), encoding="utf-8")
    print(nom, {k: v for k, v in donnees.items() if k in ("score", "temps_serveur_s", "temps_reel_s", "resume")})


def factures():
    vrai = {v["fichier"]: v for v in json.loads((V / "factures.json").read_text())}
    essais, justes, ts, tr = [], 0, 0, 0
    for f in sorted((D / "factures").glob("*.pdf")):
        q = ("Voici le texte d'une facture. Donne seulement un objet JSON avec les clés "
             '"date" (JJ/MM/AAAA), "fournisseur" et "total_ttc" (nombre, en euros).\n\n' + pdf_texte(f))
        a = demander([{"role": "user", "content": q}])
        j = json_dans(a["texte"]) or {}
        v = vrai[f.name]
        try:
            tot = float(str(j.get("total_ttc")).replace(",", ".").replace("€", "").replace(" ", ""))
        except ValueError:
            tot = None
        ok = {"date": j.get("date") == v["date"], "fournisseur": norm(v["fournisseur"]) in norm(j.get("fournisseur", "")),
              "total": tot is not None and abs(tot - v["total_ttc"]) < 0.01}
        justes += sum(ok.values())
        ts += a["temps_serveur_s"]; tr += a["temps_reel_s"]
        essais.append({"fichier": f.name, "reponse": j, "attendu": v, "juste": ok, **{k: a[k] for k in ("temps_serveur_s", "temps_reel_s", "tokens_ecrits")}})
    with open(R / "factures-tableau.csv", "w", newline="", encoding="utf-8") as fh:
        w = csv.writer(fh, delimiter=";")
        w.writerow(["fichier", "date", "fournisseur", "total_ttc"])
        for e in essais:
            w.writerow([e["fichier"], e["reponse"].get("date"), e["reponse"].get("fournisseur"), e["reponse"].get("total_ttc")])
    garder("factures", {"score": f"{justes}/{3 * len(essais)} cases justes", "temps_serveur_s": round(ts, 1),
                        "temps_reel_s": round(tr, 1), "essais": essais})


def contrat():
    v = json.loads((V / "contrat.json").read_text())
    q = ("Voici un contrat d'abonnement internet, page par page. Réponds en français, simplement, en trois points courts :\n"
         "1. Combien ça me coûte si j'arrête l'abonnement ?\n2. Quel est le préavis ?\n3. À quelle page c'est écrit ?\n\n"
         + pdf_texte(D / "contrat" / v["fichier"], pages=True))
    a = demander([{"role": "user", "content": q}])
    t = norm(a["texte"])
    ok = {"59": "59" in t, "preavis_10_jours": bool(re.search(r"\b10\b|dix", t)) and "jour" in t,
          "page": bool(re.search(rf"page\s*{v['page_resiliation']}\b", t)),
          "mensualites_12_mois": "12" in t or "douze" in t}
    garder("contrat", {"score": f"{sum(ok.values())}/{len(ok)}", "juste": ok, "reponse": a["texte"],
                       **{k: a[k] for k in ("temps_serveur_s", "temps_reel_s", "tokens_lus", "tokens_ecrits")}})


def courrier():
    q = ("Écris la lettre complète, prête à envoyer en recommandé, à partir de ces infos en vrac : "
         "résilier ma box NovaBox, numéro client NB-77821, je veux que ça s'arrête à la fin du mois, "
         "je m'appelle Lucas Bernier, 12 rue des Lilas 30573 Lormes. Pas de commentaire autour, seulement la lettre.")
    a = demander([{"role": "user", "content": q}])
    t = a["texte"]
    ok = {"numero_client": "NB-77821" in t, "nom": "Lucas Bernier" in t, "objet": "résiliation" in t.lower(),
          "politesse": bool(re.search(r"salutations|sentiments|considération", t.lower()))}
    garder("courrier", {"score": f"{sum(ok.values())}/{len(ok)}", "juste": ok, "lettre": t,
                        **{k: a[k] for k in ("temps_serveur_s", "temps_reel_s", "tokens_ecrits")}})


def vrac():
    vrai = {v["fichier"]: v for v in json.loads((V / "telechargements.json").read_text())}
    essais, justes, ts, tr = [], 0, 0, 0
    dossiers = "logement, assurance, travail, école, voiture, maison, divers"
    for f in sorted((D / "telechargements").glob("*.pdf")):
        q = (f"Mon dossier Téléchargements est en vrac. Voici le texte du fichier « {f.name} ». Propose un nom de fichier "
             f"clair (date et contenu, sans espace) et un dossier parmi : {dossiers}. Réponds seulement en JSON avec les clés "
             '"nom" et "dossier".\n\n' + pdf_texte(f))
        a = demander([{"role": "user", "content": q}])
        j = json_dans(a["texte"]) or {}
        ok = norm(j.get("dossier", "")) == norm(vrai[f.name]["dossier_attendu"])
        justes += ok
        ts += a["temps_serveur_s"]; tr += a["temps_reel_s"]
        essais.append({"fichier": f.name, "propose": j, "attendu": vrai[f.name], "dossier_juste": ok,
                       **{k: a[k] for k in ("temps_serveur_s", "temps_reel_s")}})
    garder("vrac", {"score": f"{justes}/{len(essais)} dossiers comme attendu", "temps_serveur_s": round(ts, 1),
                    "temps_reel_s": round(tr, 1), "essais": essais})


def depenses():
    v = json.loads((V / "releve.json").read_text())
    texte = (D / "releve" / "releve-compte-juillet-septembre-2026.csv").read_text(encoding="utf-8")
    q = ("Voici mon relevé de compte (juillet à septembre). Combien j'ai dépensé en courses alimentaires sur le "
         "trimestre (supermarché, marché, épicerie, supérette), et quel mois j'en ai dépensé le plus ? Donne le total "
         "de chaque mois puis le total du trimestre.\n\n" + texte)
    a = demander([{"role": "user", "content": q}])
    nombres = [float(x.replace(" ", "").replace(",", ".")) for x in re.findall(r"\d[\d  ]*[,.]\d{2}", a["texte"])]
    ok_total = any(abs(n - v["total_courses_trimestre"]) < 0.05 for n in nombres)
    mois = {7: "juillet", 8: "août", 9: "septembre"}[v["mois_courses_max"]]
    garder("depenses", {"score": f"total juste : {ok_total}", "attendu": v, "reponse": a["texte"],
                        "mois_max_cite": mois in a["texte"].lower(),
                        **{k: a[k] for k in ("temps_serveur_s", "temps_reel_s", "tokens_lus", "tokens_ecrits")}})


if __name__ == "__main__":
    for nom in sys.argv[1:]:
        globals()[nom]()
