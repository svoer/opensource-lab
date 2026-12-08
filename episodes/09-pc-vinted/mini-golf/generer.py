"""Jeu créé en direct par Qwen 4 sur la RTX 3060 (08/12/2026) : chaque morceau du flux est horodaté,
pour rejouer l'écriture à l'écran avec le vrai compteur de tokens. Usage : python3 -u generer.py URL SORTIE.jsonl"""
import json, sys, time, urllib.request
url, out = sys.argv[1], sys.argv[2]
ARG = open(sys.argv[3]).read()
MESSAGES = json.loads(ARG) if sys.argv[3].endswith(".json") else [{"role": "user", "content": ARG}]
PROMPT = MESSAGES[-1]["content"]
payload = {"model": "qwen4-35b-a3b", "messages": MESSAGES, "stream": True,
           "stream_options": {"include_usage": True}, "max_tokens": 32000}
req = urllib.request.Request(url + "/v1/chat/completions", json.dumps(payload).encode(), {"Content-Type": "application/json"})
t0 = time.monotonic()
with open(out, "w") as f, urllib.request.urlopen(req, timeout=7200) as s:
    f.write(json.dumps({"debut": time.strftime("%d/%m/%Y %H:%M:%S"), "prompt": PROMPT}) + "\n")
    for line in s:
        if not line.startswith(b"data: "): continue
        item = line[6:].strip()
        if item == b"[DONE]": break
        ev = json.loads(item)
        row = {"t": round(time.monotonic() - t0, 3)}
        for c in ev.get("choices", []):
            d = c.get("delta", {})
            if d.get("reasoning_content"): row["r"] = d["reasoning_content"]
            if d.get("content"): row["c"] = d["content"]
        if ev.get("usage"): row["usage"] = ev["usage"]
        if ev.get("timings"): row["timings"] = ev["timings"]
        if len(row) > 1: f.write(json.dumps(row, ensure_ascii=False) + "\n"); f.flush()
print("fini", round(time.monotonic() - t0, 1), "s")
