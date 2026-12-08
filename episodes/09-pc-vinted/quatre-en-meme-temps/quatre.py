"""Quatre personnes posent une question à Qwen 4 à la même seconde (08/12/2026) : chaque flux est horodaté
pour être rejoué côte à côte à l'écran. Usage : python3 -u quatre.py URL SORTIE.jsonl"""
import json, sys, threading, time, urllib.request
url, out = sys.argv[1:3]
QUESTIONS = [
    "Donne-moi une recette de gratin dauphinois pour 4 personnes, avec les quantités.",
    "Explique simplement à un enfant de 10 ans pourquoi le ciel est bleu.",
    "Écris un petit script Python qui renomme toutes les photos d'un dossier avec leur date.",
    "Aide-moi à écrire un message poli pour décaler un rendez-vous chez le dentiste.",
]
barrier = threading.Barrier(4); lock = threading.Lock(); rows = []
def run(i):
    payload = {"model": "qwen4-35b-a3b", "messages": [{"role": "user", "content": QUESTIONS[i]}], "stream": True,
               "stream_options": {"include_usage": True}, "max_tokens": 16000}
    req = urllib.request.Request(url + "/v1/chat/completions", json.dumps(payload).encode(), {"Content-Type": "application/json"})
    barrier.wait(); t0 = time.monotonic()
    with urllib.request.urlopen(req, timeout=1800) as s:
        for line in s:
            if not line.startswith(b"data: "): continue
            item = line[6:].strip()
            if item == b"[DONE]": break
            ev = json.loads(item); row = {"p": i, "t": round(time.monotonic() - t0, 3)}
            for c in ev.get("choices", []):
                d = c.get("delta", {})
                if d.get("reasoning_content"): row["r"] = d["reasoning_content"]
                if d.get("content"): row["c"] = d["content"]
            if ev.get("usage"): row["usage"] = ev["usage"]
            if ev.get("timings"): row["timings"] = ev["timings"]
            if len(row) > 2:
                with lock: rows.append(row)
ths = [threading.Thread(target=run, args=(i,)) for i in range(4)]
[t.start() for t in ths]; [t.join() for t in ths]
with open(out, "w") as f:
    f.write(json.dumps({"debut": time.strftime("%d/%m/%Y %H:%M:%S"), "questions": QUESTIONS}, ensure_ascii=False) + "\n")
    for r in sorted(rows, key=lambda r: r["t"]): f.write(json.dumps(r, ensure_ascii=False) + "\n")
for i in range(4):
    u = [r for r in rows if r["p"] == i and "usage" in r][-1]["usage"]; fin = max(r["t"] for r in rows if r["p"] == i)
    print(i, u["completion_tokens"], "tokens en", fin, "s =", round(u["completion_tokens"] / fin, 1), "tok/s")
