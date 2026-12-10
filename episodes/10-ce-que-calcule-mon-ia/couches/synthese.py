"""Synthèse des mesures logit lens : pour chaque question, le mot en tête à chaque couche.
Usage : python3 synthese.py > mesures/synthese.md"""
import json, pathlib
M = pathlib.Path(__file__).resolve().parent / "mesures"
Q1 = ["Australie", "Canada", "tour Eiffel", "chaud → ?"]
Q2 = ["grand → ?", "water → ?", "jour → ?", "ciel → ?"]
def lire(f): return [json.loads(l) for l in open(M / f, encoding="utf-8", errors="replace")]
print("# Synthèse logit lens · Qwen4-35B-A3B UD-IQ4_XS · 09/12/2026\n")
print("Source : mesures/couches-serie1.jsonl (couches 4-40) couches-serie2.jsonl (couches 20-40) et couches-serie3-jour.jsonl (jour, couches 4-19). Couche 40 = modèle complet.\n")
for f, noms in (("couches-serie1.jsonl", Q1), ("couches-serie3-jour.jsonl", ["jour → ? (couches 4-19)"]), ("couches-serie2.jsonl", Q2)):
    L = lire(f)
    for p, nom in enumerate(noms):
        print(f"## {nom}\n\n| couche | 1er mot | % | cibles (p, rang) |\n|---|---|---|---|")
        for d in sorted((d for d in L if d["prompt"] == p), key=lambda d: d["couches"]):
            t = d["top"][0]
            c = " · ".join(f"{x['jeton'].strip()} {x['p']*100:.1f} % (#{x['rang']})" for x in d["cibles"])
            print(f"| {d['couches']} | `{t['t'].strip() or '␣'}` | {t['p']*100:.1f} | {c} |")
        print()
