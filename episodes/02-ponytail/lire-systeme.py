"""Affiche les sections du prompt système d'une sortie JSON de Pi, ou d'un fichier de session .jsonl."""
import json, sys
bras, fichier = sys.argv[1], sys.argv[2]
for ligne in open(fichier):
    try:
        e = json.loads(ligne)
    except ValueError:
        continue
    m = e.get("message") or {}
    if m.get("role") == "system":
        s = m.get("sections") or {}
        t = json.dumps(s).lower()
        print(f"{bras:18} modèle={e.get('model', '?')} sections={list(s)} mentions_ponytail={t.count('ponytail')} taille={len(t)} car.")
        break
else:
    print(f"{bras:18} aucun message système trouvé")
