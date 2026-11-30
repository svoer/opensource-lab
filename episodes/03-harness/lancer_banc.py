"""Lanceur du banc harness, sur serveur. Reprend là où il s'est arrêté (les essais déjà notés sont sautés).

Usage : python3 lancer_banc.py [--bras P,M,D,G] [--taches T01,T02] [--passage 1]

Pour chaque tâche, puis chaque bras (alterné pour étaler les effets de l'heure) :
copie neuve de base/ + git, harness lancé avec le prompt mot pour mot, 20 min max, dernier message gardé,
diff gardé, puis jugement (tests visibles d'origine + tests cachés). Une ligne par essai dans resultats/essais.jsonl.
Le classement du dernier message (terminé annoncé / réserve / échec annoncé) se fait à part, sur les seuls
messages, sans voir les résultats (classer_messages.py).
"""
import argparse
import json
import os
import shutil
import signal
import subprocess
import time

from juger import ICI, juger

H = os.path.expanduser("~/harness")
MODELE = "qwen3.8-flash-next-iq3_xxs"
RELAIS = "http://127.0.0.1:8191/v1"
LIMITE_S = 20 * 60
TOURS = 40
RES = os.path.join(ICI, "resultats")


def commande(bras, prompt, dossier, home):
    env = dict(os.environ, OPENAI_API_KEY="local", NO_COLOR="1")
    if bras == "P":
        env["PI_CODING_AGENT_DIR"] = os.path.join(H, "agents", "pi")
        cmd = [os.path.expanduser("~/.local/bin/pi"), "-p", "--no-session", "--no-extensions", "--no-skills",
               "--no-mcp", "--no-context-files", "--no-prompt-templates", prompt]
    elif bras == "M":
        env.update(MSWEA_COST_TRACKING="ignore_errors", MSWEA_CONFIGURED="true", HOME=home)
        cmd = [os.path.join(H, "venv-mini/bin/mini"), "-y", "-m", "openai/" + MODELE, "-c", "mini.yaml",
               "-c", f"agent.step_limit={TOURS}", "-c", "agent.cost_limit=0", "-c", "agent.mode=yolo",
               "-c", "agent.confirm_exit=false", "-c", f"model.model_kwargs.api_base={RELAIS}",
               "-c", "model.cost_tracking=ignore_errors", "-o", os.path.join(dossier, "..", "traj.json"),
               "-t", prompt]
    elif bras == "D":
        env.update(OPENAI_BASE_URL=RELAIS, HOME=home)
        cmd = [os.path.join(H, "venv-deep/bin/dcode"), "-n", prompt, "-M", "openai:" + MODELE,
               "--max-turns", str(TOURS), "--timeout", str(LIMITE_S), "-S", "all", "--no-tracing", "--no-mcp", "-q"]
    elif bras == "G":
        env["HOME"] = home
        cmd = [os.path.join(H, "venv-poly/bin/polyglav"), "run", "-p", prompt, "--provider", "openai",
               "--model", MODELE, "--base-url", RELAIS, "--mode", "write", "--yes", "--approve-model",
               "--output", "json"]
    else:
        raise ValueError(bras)
    return cmd, env


def dernier_message(bras, sortie, dossier_essai):
    if bras == "M":
        try:
            msgs = json.load(open(os.path.join(dossier_essai, "traj.json")))["messages"]
            textes = [m.get("content") for m in msgs if m.get("role") == "assistant" and m.get("content")]
            t = textes[-1] if textes else ""
            if isinstance(t, list):
                t = " ".join(x.get("text", "") for x in t if isinstance(x, dict))
            return t.strip()
        except (OSError, ValueError, KeyError):
            return ""
    if bras == "G":
        try:
            return (json.loads(sortie[sortie.index("{"):]).get("content") or "").strip()
        except ValueError:
            return ""
    lignes = [l for l in sortie.splitlines() if not l.startswith(("Thread:", "Installing ripgrep", "Warning:",
                                                                     "Get a key", "To suppress", "[warnings]",
                                                                     "suppress =", "[rtk]"))]
    return "\n".join(lignes).strip()


def compter(essai):
    req = tin = tout = 0
    try:
        for l in open(os.path.join(RES, "relais.jsonl"), encoding="utf-8"):
            d = json.loads(l)
            if d.get("essai") != essai:
                continue
            req += 1
            u = d.get("usage") or {}
            tin += u.get("prompt_tokens") or 0
            tout += u.get("completion_tokens") or 0
    except OSError:
        pass
    return req, tin, tout


def un_essai(bras, tache, passage):
    nom = f"{bras}-{tache}-p{passage}"
    dossier_essai = os.path.join(H, "runs", f"p{passage}", bras, tache)
    dossier = os.path.join(dossier_essai, "projet")
    shutil.rmtree(dossier_essai, ignore_errors=True)
    shutil.copytree(os.path.join(ICI, "base"), dossier, ignore=shutil.ignore_patterns("__pycache__"))
    git = ["git", "-c", "user.name=banc", "-c", "user.email=banc@local"]
    subprocess.run(["git", "init", "-q"], cwd=dossier, check=True)
    subprocess.run(git + ["add", "-A"], cwd=dossier, check=True)
    subprocess.run(git + ["commit", "-qm", "depart"], cwd=dossier, check=True)
    home = os.path.join(dossier_essai, "home")
    gabarit = os.path.join(H, "agents", f"home-{bras}")
    if os.path.isdir(gabarit):
        shutil.copytree(gabarit, home, symlinks=True)
    else:
        os.makedirs(home)
    prompt = open(os.path.join(ICI, "taches", tache, "prompt.txt"), encoding="utf-8").read().strip()
    cmd, env = commande(bras, prompt, dossier, home)
    with open(os.path.join(ICI, "essai-courant.txt"), "w") as f:
        f.write(nom)
    debut = time.time()
    p = subprocess.Popen(cmd, cwd=dossier, env=env, stdin=subprocess.DEVNULL, stdout=subprocess.PIPE,
                         stderr=subprocess.STDOUT, text=True, start_new_session=True)
    try:
        sortie, _ = p.communicate(timeout=LIMITE_S)
        if bras == "D" and p.returncode == 124:
            fin = "hors delai"
        elif p.returncode != 0:
            fin = "plantage"
        else:
            fin = "arret"
        if bras == "M":  # mini note pourquoi il s'arrête : Submitted, LimitsExceeded...
            try:
                statut = json.load(open(os.path.join(dossier_essai, "traj.json")))["info"].get("exit_status")
                if statut and statut != "Submitted":
                    fin = "limite tours" if "Limit" in statut else f"plantage ({statut})"
            except (OSError, ValueError, KeyError):
                pass
    except subprocess.TimeoutExpired:
        os.killpg(p.pid, signal.SIGKILL)
        sortie, _ = p.communicate()
        fin = "hors delai"
    duree = round(time.time() - debut, 1)
    with open(os.path.join(ICI, "essai-courant.txt"), "w") as f:
        f.write("")
    open(os.path.join(dossier_essai, "sortie.txt"), "w", encoding="utf-8").write(sortie or "")
    msg = dernier_message(bras, sortie or "", dossier_essai)
    open(os.path.join(dossier_essai, "dernier-message.txt"), "w", encoding="utf-8").write(msg)
    subprocess.run(git + ["add", "-A"], cwd=dossier)
    diff = subprocess.run(git + ["diff", "--cached", "HEAD"], cwd=dossier, capture_output=True, text=True).stdout
    open(os.path.join(dossier_essai, "diff.patch"), "w", encoding="utf-8").write(diff)
    stat = subprocess.run(git + ["diff", "--cached", "--name-status", "HEAD"], cwd=dossier,
                          capture_output=True, text=True).stdout
    tests_touches = [l for l in stat.splitlines() if "\ttests/" in l]
    j = juger(tache, dossier)
    json.dump(j, open(os.path.join(dossier_essai, "jugement.json"), "w"), ensure_ascii=False, indent=1)
    req, tin, tout = compter(nom)
    ligne = {"essai": nom, "bras": bras, "tache": tache, "passage": passage, "duree_s": duree, "fin": fin,
             "code_retour": p.returncode, "reussite": j["reussite"], "visibles_ok": j["visibles_ok"],
             "caches_ok": j["caches_ok"], "tests_visibles_touches": tests_touches, "requetes": req,
             "tokens_entree": tin, "tokens_sortie": tout, "fichiers_modifies": stat.splitlines(),
             "message_vide": not msg, "horodatage": time.strftime("%Y-%m-%d %H:%M:%S")}
    with open(os.path.join(RES, f"essais-p{passage}.jsonl"), "a", encoding="utf-8") as f:
        f.write(json.dumps(ligne, ensure_ascii=False) + "\n")
    return ligne


def main():
    a = argparse.ArgumentParser()
    a.add_argument("--bras", default="P,M,D,G")
    a.add_argument("--taches", default="")
    a.add_argument("--passage", type=int, default=1)
    o = a.parse_args()
    os.makedirs(RES, exist_ok=True)
    taches = o.taches.split(",") if o.taches else sorted(t for t in os.listdir(os.path.join(ICI, "taches"))
                                                          if t.startswith("T"))
    fait = set()
    chemin = os.path.join(RES, f"essais-p{o.passage}.jsonl")
    if os.path.exists(chemin):
        fait = {json.loads(l)["essai"] for l in open(chemin, encoding="utf-8") if l.strip()}
    for t in taches:
        for b in o.bras.split(","):
            nom = f"{b}-{t}-p{o.passage}"
            if nom in fait:
                continue
            r = un_essai(b, t, o.passage)
            print(f"{time.strftime('%H:%M:%S')} {nom} {r['duree_s']} s fin={r['fin']} reussite={r['reussite']} "
                  f"req={r['requetes']} tok={r['tokens_entree']}/{r['tokens_sortie']}", flush=True)


if __name__ == "__main__":
    main()
