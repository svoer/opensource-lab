"""Vitesse à 1 client (01/12/2026). Sur le serveur du Lab : python3 mesure.py A|B
Trois demandes (courte, moyenne, longue), 3 fois chacune, en flux. Débit = tokens de sortie / (fin - premier fragment).
La clé est lue dans ~/pi-ink35/models.json et n'est jamais affichée. Résultats bruts : resultats/vitesse.jsonl."""
import json
import os
import subprocess
import sys
import time
import urllib.request

ICI = os.path.dirname(os.path.abspath(__file__))
P = json.load(open(os.path.expanduser("~/pi-ink35/models.json")))["providers"]
BRAS = {"A": ("strata", "inkling-2-mini-sq-10"), "B": ("llamacpp", "inkling-2-mini-gsq-iq3_s"), "B6": ("llamacpp", "inkling-2-mini-gsq-iq3_s"), "B0": ("llamacpp", "inkling-2-mini-gsq-iq3_s")}
DEMANDES = {
    "courte": ("Explique en trois phrases ce qu'est la quantification d'un modèle de langage.", 300),
    "moyenne": ("Écris en Python une classe Pile avec empiler, depiler, sommet et est_vide, puis cinq tests avec assert.", 900),
    "longue": ("Écris une page HTML complète, avec CSS et JavaScript dans le même fichier, qui affiche une horloge analogique animée avec les trois aiguilles et la date du jour en français.", 2500),
}


def gpu():
    return subprocess.run(["nvidia-smi", "--query-gpu=memory.used", "--format=csv,noheader,nounits", "-i", "0"],
                          capture_output=True, text=True).stdout.strip()


def un(bras, nom, texte, maxi):
    prov, modele = BRAS[bras]
    corps = {"model": modele, "messages": [{"role": "user", "content": texte}], "max_tokens": maxi,
             "stream": True, "stream_options": {"include_usage": True}}
    r = urllib.request.Request(P[prov]["baseUrl"] + "/chat/completions", data=json.dumps(corps).encode(),
                               headers={"Content-Type": "application/json", "Authorization": "Bearer " + P[prov]["apiKey"]})
    t0 = time.time()
    t1 = None
    us = {}
    with urllib.request.urlopen(r, timeout=900) as f:
        for ligne in f:
            ligne = ligne.decode("utf-8", "ignore").strip()
            if not ligne.startswith("data:") or ligne.endswith("[DONE]"):
                continue
            o = json.loads(ligne[5:])
            if o.get("usage"):
                us = o["usage"]
            for c in o.get("choices") or []:
                d = c.get("delta") or {}
                if t1 is None and (d.get("content") or d.get("reasoning_content") or d.get("reasoning")):
                    t1 = time.time()
    t2 = time.time()
    sortie = us.get("completion_tokens") or 0
    return {"bras": bras, "modele": modele, "demande": nom, "tokens_entree": us.get("prompt_tokens"),
            "tokens_sortie": sortie, "premier_fragment_s": round((t1 or t2) - t0, 2), "total_s": round(t2 - t0, 2),
            "tok_s": round(sortie / max(t2 - (t1 or t0), 1e-6), 2), "gpu0_mio": gpu(),
            "horodatage": time.strftime("%Y-%m-%d %H:%M:%S")}


bras = sys.argv[1]
os.makedirs(os.path.join(ICI, "resultats"), exist_ok=True)
for tour in range(3):
    for nom, (texte, maxi) in DEMANDES.items():
        l = un(bras, nom, texte, maxi)
        l["tour"] = tour + 1
        open(os.path.join(ICI, "resultats", "vitesse.jsonl"), "a").write(json.dumps(l, ensure_ascii=False) + "\n")
        print(json.dumps(l, ensure_ascii=False), flush=True)
