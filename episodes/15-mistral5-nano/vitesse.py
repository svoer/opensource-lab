"""Banc de vitesse Mistral 5 Nano (protocole du 19/12/2026).

python3 vitesse.py URL CONFIG [effort] [passes]
  URL    : http://127.0.0.1:PORT (serveur compatible OpenAI)
  CONFIG : nom de la configuration (L1, N2...) ; écrit mesures/CONFIG-effort.json
Mesures côté client (premier token, tokens/s d'écriture) + ce que le serveur renvoie (usage, timings).
"""
import json, os, sys, time, urllib.request

URL, CONFIG = sys.argv[1], sys.argv[2]
EFFORT = sys.argv[3] if len(sys.argv) > 3 else "low"
PASSES = int(sys.argv[4]) if len(sys.argv) > 4 else 3
ICI = os.path.dirname(os.path.abspath(__file__))

P1 = "Explique en 5 phrases ce qu'est la mémoire vidéo d'une carte graphique."
P2 = "Écris une page HTML complète avec un jeu de serpent jouable au clavier."
with open(os.path.join(ICI, "texte-20k.txt"), encoding="utf-8") as f:
    P3 = "Résume ce texte en 10 points.\n\n" + f.read()
PROMPTS = [("P1", P1, 400), ("P2", P2, 1500), ("P3", P3, 400)]


def demande(prompt, max_tokens):
    body = {"model": "mistral5-nano", "messages": [{"role": "user", "content": prompt}],
            "max_tokens": max_tokens, "stream": True, "reasoning_effort": EFFORT,
            "stream_options": {"include_usage": True}}
    req = urllib.request.Request(URL + "/v1/chat/completions", json.dumps(body).encode(),
                                 {"Content-Type": "application/json"})
    t0 = time.time(); premier = None; morceaux = 0; usage = timings = None; texte = []
    with urllib.request.urlopen(req, timeout=3600) as r:
        for ligne in r:
            ligne = ligne.strip()
            if not ligne.startswith(b"data:") or ligne == b"data: [DONE]":
                continue
            d = json.loads(ligne[5:])
            usage = d.get("usage") or usage
            timings = d.get("timings") or timings
            for c in d.get("choices", []):
                delta = c.get("delta", {})
                bout = (delta.get("content") or "") + (delta.get("reasoning_content") or delta.get("reasoning") or "")
                if bout:
                    if premier is None:
                        premier = time.time()
                    morceaux += 1
                    texte.append(bout)
    t1 = time.time()
    n_out = (usage or {}).get("completion_tokens") or morceaux
    return {"premier_token_s": round(premier - t0, 2) if premier else None,
            "duree_totale_s": round(t1 - t0, 2),
            "tokens_ecrits": n_out,
            "ecriture_tok_s": round(n_out / (t1 - premier), 2) if premier and t1 > premier else None,
            "prompt_tokens": (usage or {}).get("prompt_tokens"),
            "usage": usage, "timings": timings, "debut_reponse": "".join(texte)[:300]}


res = {"config": CONFIG, "effort": EFFORT, "url": URL, "date": time.strftime("%d/%m/%Y %H:%M:%S"), "mesures": []}
for nom, p, n in PROMPTS:
    for k in range(PASSES if nom != "P3" else 1):
        m = demande(p, n); m.update(prompt=nom, passe=k + 1); res["mesures"].append(m)
        print(f"{CONFIG} {EFFORT} {nom} #{k+1}: 1er token {m['premier_token_s']} s, "
              f"{m['ecriture_tok_s']} tok/s ({m['tokens_ecrits']} tokens, prompt {m['prompt_tokens']})", flush=True)
os.makedirs(os.path.join(ICI, "mesures"), exist_ok=True)
with open(os.path.join(ICI, "mesures", f"{CONFIG}-{EFFORT}.json"), "w", encoding="utf-8") as f:
    json.dump(res, f, ensure_ascii=False, indent=1)
