"""Banc de l'épisode « le cerveau de mon IA ». Lancer sur la machine du serveur : python3 banc.py <dossier_sortie>"""
import json, sys, time, subprocess, urllib.request, pathlib
URL = "http://127.0.0.1:8080"
OUT = pathlib.Path(sys.argv[1]); OUT.mkdir(parents=True, exist_ok=True)

def post(path, body, timeout=900):
    r = urllib.request.Request(URL + path, json.dumps(body).encode(), {"Content-Type": "application/json"})
    with urllib.request.urlopen(r, timeout=timeout) as f:
        return json.loads(f.read())

def save(name, data):
    (OUT / name).write_text(json.dumps(data, ensure_ascii=False, indent=1))
    print("ecrit", name, flush=True)

def chat(msg, temperature, seed, think=False, max_tokens=60):
    t0 = time.time()
    r = post("/v1/chat/completions", {"model": "qwen4-35b-a3b", "messages": [{"role": "user", "content": msg}],
             "temperature": temperature, "seed": seed, "max_tokens": max_tokens,
             "chat_template_kwargs": {"enable_thinking": think}})
    m = r["choices"][0]["message"]
    return {"temperature": temperature, "seed": seed, "reflexion": think, "reponse": m.get("content"),
            "raisonnement": m.get("reasoning_content"), "timings": r.get("timings"), "duree_s": round(time.time() - t0, 2)}

# 1. jetons
paires = [("Le chat dort sur le canapé.", "The cat is sleeping on the couch."),
          ("Je voudrais réserver une table pour deux personnes ce soir.", "I would like to book a table for two people tonight."),
          ("L'intelligence artificielle tourne sur ma carte graphique.", "Artificial intelligence runs on my graphics card.")]
mots = ["bleu", "nuit", "anticonstitutionnellement", "strawberry", "fraise", "arrière-grand-mère", "ChatGPT", "chat", "chats"]
def tok(t):
    r = post("/tokenize", {"content": t, "with_pieces": True})
    return {"texte": t, "n": len(r["tokens"]), "morceaux": [p["piece"] if isinstance(p["piece"], str) else bytes(p["piece"]).decode("utf-8", "replace") for p in r["tokens"]]}
save("jetons.json", {"paires": [{"fr": tok(a), "en": tok(b)} for a, b in paires], "mots": [tok(m) for m in mots]})

# 2. mot suivant
suite = []
for prompt in ["Le chat dort sur le", "La capitale de la France est"]:
    r = post("/completion", {"prompt": prompt, "n_predict": 8, "n_probs": 10, "temperature": 0, "cache_prompt": False})
    suite.append({"prompt": prompt, "texte": r["content"], "pas": r.get("completion_probabilities")})
save("mot-suivant.json", suite)

# 3. temperature
q = "Invente un nom pour un chat roux. Réponds par le nom seul."
save("temperature.json", [chat(q, t, s) for t in (0, 1) for s in range(1, 6)])

# bonus lettres
lettres = []
for mot in ["strawberry", "arrière-grand-mère"]:
    qq = f"Combien de fois la lettre « r » apparaît-elle dans le mot « {mot} » ? Réponds par un nombre."
    lettres += [chat(qq, 0, 1)] + [chat(qq, 1, s) for s in (1, 2, 3)]
    lettres.append(chat(qq, 0.6, 1, think=True, max_tokens=4000))
save("lettres.json", lettres)

# 5. vitesse
def smi():
    return subprocess.run(["nvidia-smi", "--query-gpu=name,memory.total,memory.used,utilization.gpu", "--format=csv,noheader"], capture_output=True, text=True).stdout.strip().splitlines()
avant = smi()
v = chat("Explique en cinq phrases comment fonctionne un moteur de voiture.", 0, 1, max_tokens=400)
save("vitesse.json", {"nvidia_smi_avant": avant, "nvidia_smi_apres": smi(), "essai": v})
