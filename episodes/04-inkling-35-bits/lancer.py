"""Banc Inkling 2 Mini 3,5 bits (01/12/2026). Tourne sur le serveur du Lab, dans ~/ink35/banc.

Usage : python3 lancer.py --bras A|B --epreuves vaisseau,tetris,phare --passage 1
        python3 lancer.py --bras B --epreuves phare --passage 1 --corriger "message d'erreur"

Bras A = Strata, inkling-2-mini-sq-10 (port 8080). Bras B = llama.cpp, fichier ISTA IQ3_S (port 8195).
Un essai = un dossier neuf (three.min.js seul), Pi lancé avec le prompt mot pour mot, 20 min au plus.
--corriger : le tour de correction permis, dans la même session Pi, 20 min au plus.
Une ligne par essai dans resultats/essais.jsonl ; les tokens sont lus dans la session Pi.
"""
import argparse
import glob
import json
import os
import shutil
import signal
import subprocess
import time

ICI = os.path.dirname(os.path.abspath(__file__))
RUNS = os.path.expanduser("~/ink35/runs")
AGENT = os.path.expanduser("~/pi-ink35")
MODELES = {"A": "strata/inkling-2-mini-sq-10", "B": "llamacpp/inkling-2-mini-gsq-iq3_s"}
LIMITE_S = 20 * 60


def usage(dossier_session):
    """Additionne les tokens des réponses de la session Pi (champ usage de chaque message assistant)."""
    tin = tout = lus = req = 0
    for f in glob.glob(os.path.join(dossier_session, "**", "*.jsonl"), recursive=True):
        for ligne in open(f, encoding="utf-8", errors="ignore"):
            try:
                o = json.loads(ligne)
            except ValueError:
                continue
            m = o.get("message") or {}
            u = m.get("usage") if isinstance(m, dict) else None
            if m.get("role") == "assistant" and isinstance(u, dict):
                req += 1
                tin += int(u.get("input") or 0)
                tout += int(u.get("output") or 0)
                lus += int(u.get("cacheRead") or 0)
    return req, tin, tout, lus


def un(bras, epreuve, passage, correction):
    nom = f"{bras}-{epreuve}-p{passage}"
    de = os.path.join(RUNS, nom)
    d = os.path.join(de, "projet")
    ses = os.path.join(de, "session")
    if correction is None:
        shutil.rmtree(de, ignore_errors=True)
        if epreuve == "tetris":
            os.makedirs(d)  # « aucune bibliothèque » : dossier vide
        else:
            shutil.copytree(os.path.join(ICI, "base"), d)
        prompt = open(os.path.join(ICI, "prompts", epreuve + ".txt"), encoding="utf-8").read().strip()
        suite = []
        etape = "premier"
    else:
        prompt = correction
        suite = ["--continue"]
        etape = "correction"
    env = dict(os.environ, PI_CODING_AGENT_DIR=AGENT, NO_COLOR="1")
    cmd = [os.path.expanduser("~/.local/bin/pi"), "-p", "--model", MODELES[bras], "--thinking", "medium",
           "--session-dir", ses, "--no-context-files", "--no-extensions", "--no-mcp", *suite, prompt]
    avant = usage(ses)
    t0 = time.time()
    p = subprocess.Popen(cmd, cwd=d, env=env, stdin=subprocess.DEVNULL, stdout=subprocess.PIPE,
                         stderr=subprocess.STDOUT, text=True, start_new_session=True)
    try:
        out, _ = p.communicate(timeout=LIMITE_S)
        fin = "arret" if p.returncode == 0 else "plantage"
    except subprocess.TimeoutExpired:
        os.killpg(p.pid, signal.SIGKILL)
        out, _ = p.communicate()
        fin = "hors delai"
    dur = round(time.time() - t0, 1)
    open(os.path.join(de, f"sortie-{etape}.txt"), "w", encoding="utf-8").write(out or "")
    html = os.path.join(d, "index.html")
    apres = usage(ses)
    l = {"essai": nom, "etape": etape, "bras": bras, "epreuve": epreuve, "passage": passage, "modele": MODELES[bras],
         "duree_s": dur, "fin": fin, "code_retour": p.returncode, "index_html": os.path.exists(html),
         "lignes": sum(1 for _ in open(html, errors="ignore")) if os.path.exists(html) else 0,
         "octets": os.path.getsize(html) if os.path.exists(html) else 0,
         "requetes": apres[0] - avant[0], "tokens_entree": apres[1] - avant[1], "tokens_sortie": apres[2] - avant[2],
         "tokens_cache": apres[3] - avant[3], "horodatage": time.strftime("%Y-%m-%d %H:%M:%S")}
    os.makedirs(os.path.join(ICI, "resultats"), exist_ok=True)
    open(os.path.join(ICI, "resultats", "essais.jsonl"), "a", encoding="utf-8").write(json.dumps(l, ensure_ascii=False) + "\n")
    return l


a = argparse.ArgumentParser()
a.add_argument("--bras", required=True, choices=["A", "B"])
a.add_argument("--epreuves", default="vaisseau,tetris,phare")
a.add_argument("--passage", type=int, default=1)
a.add_argument("--corriger")
o = a.parse_args()
for e in o.epreuves.split(","):
    print(time.strftime("%H:%M:%S"), json.dumps(un(o.bras, e, o.passage, o.corriger), ensure_ascii=False), flush=True)
