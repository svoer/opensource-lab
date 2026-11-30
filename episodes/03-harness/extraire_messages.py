"""Sort les derniers messages des agents, SANS les résultats, pour les classer à l'aveugle.

Usage : python3 extraire_messages.py 1 > resultats/messages-p1.json
Chaque entrée : essai, fin (arrêt de lui-même ou non), message. Pas de réussite, pas de jugement.
Le classement (terminé annoncé / réserve / échec annoncé / hors délai / plantage) est écrit ensuite dans
resultats/classement-p1.json, avant de fusionner avec les résultats (bilan.py).
"""
import json
import os
import sys

from juger import ICI

H = os.path.expanduser("~/harness")
p = sys.argv[1] if len(sys.argv) > 1 else "1"
sortie = []
for l in open(os.path.join(ICI, "resultats", f"essais-p{p}.jsonl"), encoding="utf-8"):
    e = json.loads(l)
    d = os.path.join(H, "runs", f"p{p}", e["bras"], e["tache"], "dernier-message.txt")
    msg = open(d, encoding="utf-8").read() if os.path.exists(d) else ""
    sortie.append({"essai": e["essai"], "fin": e["fin"], "message": msg[-2500:]})
json.dump(sortie, sys.stdout, ensure_ascii=False, indent=1)
