"""Petits tests de code pour Gemma 4 E4B (08/12/2026).
Usage : python3 demander.py URL CONSIGNE.txt SORTIE.json [MODELE]
URL : l'adresse de ton serveur compatible OpenAI (par exemple http://127.0.0.1:8080 pour llama-server)."""
import json, sys, time, urllib.request
url, consigne, sortie = sys.argv[1:4]
c = open(consigne).read(); m = sys.argv[4] if len(sys.argv) > 4 else "gemma-4-e4b"
p = {"model": m, "messages": [{"role": "user", "content": c}]}
t = time.time()
r = json.load(urllib.request.urlopen(urllib.request.Request(url + "/v1/chat/completions", json.dumps(p).encode(), {"Content-Type": "application/json"}), timeout=1800))
dt = round(time.time() - t, 1); tm = r.get("timings", {})
json.dump({"consigne": c, "modele": m, "temps_reel_s": dt, "tokens": tm.get("predicted_n"), "tok_s": round(tm.get("predicted_per_second", 0), 1),
           "reponse": r["choices"][0]["message"]["content"]}, open(sortie, "w"), ensure_ascii=False, indent=1)
