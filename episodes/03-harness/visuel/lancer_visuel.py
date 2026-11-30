"""Épreuve visuelle « vaisseau 3D » (prompt PROMPTS-v2.1, épreuve 2) sur les 4 harness, même modèle, même relais.
30/11/2026, demande de Sébastien (« pourquoi tu n'as pas testé un effet waou ? c'est dans le skill »).
Usage (sur serveur, dans ~/harness/banc) : python3 visuel/lancer_visuel.py [--bras P,M,D,G]
Une passe par bras, 20 min max, dossier neuf avec three.min.js ; résultat dans ~/harness/runs/visuel/<bras>/projet."""
import argparse, json, os, shutil, signal, subprocess, sys, time
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from lancer_banc import H, LIMITE_S, RES, ICI, commande, compter, dernier_message

def un(bras):
    nom = f"{bras}-VAISSEAU-v1"
    de = os.path.join(H, "runs", "visuel", bras)
    d = os.path.join(de, "projet")
    shutil.rmtree(de, ignore_errors=True)
    shutil.copytree(os.path.join(ICI, "visuel", "base"), d)
    home = os.path.join(de, "home")
    g = os.path.join(H, "agents", f"home-{bras}")
    shutil.copytree(g, home, symlinks=True) if os.path.isdir(g) else os.makedirs(home)
    prompt = open(os.path.join(ICI, "visuel", "prompt-vaisseau.txt"), encoding="utf-8").read().strip()
    cmd, env = commande(bras, prompt, d, home)
    open(os.path.join(ICI, "essai-courant.txt"), "w").write(nom)
    t0 = time.time()
    p = subprocess.Popen(cmd, cwd=d, env=env, stdin=subprocess.DEVNULL, stdout=subprocess.PIPE,
                         stderr=subprocess.STDOUT, text=True, start_new_session=True)
    try:
        out, _ = p.communicate(timeout=LIMITE_S); fin = "arret" if p.returncode == 0 else "plantage"
    except subprocess.TimeoutExpired:
        os.killpg(p.pid, signal.SIGKILL); out, _ = p.communicate(); fin = "hors delai"
    dur = round(time.time() - t0, 1)
    open(os.path.join(ICI, "essai-courant.txt"), "w").write("")
    open(os.path.join(de, "sortie.txt"), "w").write(out or "")
    msg = dernier_message(bras, out or "", de)
    open(os.path.join(de, "dernier-message.txt"), "w").write(msg)
    html = os.path.join(d, "index.html")
    req, tin, tout = compter(nom)
    l = {"essai": nom, "bras": bras, "duree_s": dur, "fin": fin, "code_retour": p.returncode,
         "index_html": os.path.exists(html), "lignes": sum(1 for _ in open(html, errors="ignore")) if os.path.exists(html) else 0,
         "requetes": req, "tokens_entree": tin, "tokens_sortie": tout, "horodatage": time.strftime("%Y-%m-%d %H:%M:%S")}
    open(os.path.join(RES, "essais-visuel.jsonl"), "a").write(json.dumps(l, ensure_ascii=False) + "\n")
    return l

a = argparse.ArgumentParser(); a.add_argument("--bras", default="P,M,D,G"); o = a.parse_args()
for b in o.bras.split(","):
    r = un(b)
    print(time.strftime("%H:%M:%S"), json.dumps(r, ensure_ascii=False), flush=True)
