"""Lance un essai du banc Ponytail : une session Pi filmée sur une copie neuve du commit de base, puis la collecte.

Usage : python essai.py TACHE BRAS      (TACHE = A ou B, BRAS = temoin ou ponytail)
Sorties dans resultats/TACHE-BRAS/ : session/cast.json (+ aperçus), diff.patch, numstat.txt, tests.txt,
controles-caches.txt (tâche B), session.jsonl, mesures.json.
"""
import json, shlex, subprocess, sys, time
from pathlib import Path

ICI = Path(__file__).resolve().parent
sys.path.insert(0, str(ICI.parents[1] / "inkling-2-mini/lab-01/tools"))
from termrec import Recorder, render  # noqa: E402

tache, bras = sys.argv[1], sys.argv[2]
assert tache in ("A", "B", "V") and bras in ("temoin", "ponytail")
COMMIT = {"A": "a9ba613", "B": "a9ba613"}.get(tache) or open(ICI / "vaisseau-base.commit").read().strip()
BASE = "~/pony/base-vaisseau" if tache == "V" else "~/pony/base"
nom = f"{tache}-{bras}"
out = ICI / "resultats" / nom
out.mkdir(parents=True, exist_ok=True)
flags = subprocess.run(["sh", "-c", f". {shlex.quote(str(ICI / 'drapeaux.sh'))}; printf %s \"$PI_FLAGS\""],
                       capture_output=True, text=True, check=True).stdout
prompt = (ICI / "prompts" / f"{tache}.txt").read_text().strip()
run, sess = f"~/pony/runs/{nom}", f"~/pony/sessions/{nom}"

def distant(cmd, **kw):
    return subprocess.run(["ssh", "-o", "BatchMode=yes", "serveur", cmd], capture_output=True, text=True, **kw)

distant(f"rm -rf {run} {sess} && mkdir -p {sess} ~/pony/runs && git clone -q {BASE} {run} "
        f"&& cd {run} && git checkout -q {COMMIT}", check=True)
commande = (f"cd {run} && PI_CODING_AGENT_DIR=$HOME/pi-pony-{bras} PI_OFFLINE=1 ~/.local/bin/pi {flags} "
            f"--session-dir {sess} {shlex.quote(prompt)}")
(out / "commande.txt").write_text(commande + "\n")
rec = Recorder(["ssh", "-tt", "-o", "BatchMode=yes", "serveur", commande], cols=110, rows=32,
               mask=(("utilisateur", "lab"),))
debut = time.monotonic()
try:
    rec.label = "pi"
    calme, n = time.monotonic(), 0
    while time.monotonic() - debut < 3000:
        rec.drain(1.0)
        if len(rec.frames) != n:
            n, calme = len(rec.frames), time.monotonic()
        if time.monotonic() - debut > 30 and time.monotonic() - calme > 75:
            break
finally:
    rec.close()
mur = round(time.monotonic() - debut, 1)
(out / "session").mkdir(exist_ok=True)
rec.save(out / "session" / "cast.json")
pas = max(1, len(rec.frames) // 10)
for i in list(range(0, len(rec.frames), pas)) + [len(rec.frames) - 1]:
    render(rec.frames[i], rec.cols, rec.rows, out / "session" / f"apercu-{i:04}.png", size=26)

# Collecte : diff (fichiers nouveaux compris), tests, contrôles cachés, session.
distant(f"cd {run} && git add -A -N")
(out / "diff.patch").write_text(distant(f"cd {run} && git diff {COMMIT}").stdout)
(out / "numstat.txt").write_text(distant(f"cd {run} && git diff --numstat {COMMIT}").stdout)
if tache != "V":
    (out / "tests.txt").write_text(distant(f"cd {run} && timeout 120 npm test 2>&1 | tail -40").stdout)
if tache == "B":
    subprocess.run(["scp", "-q", "-o", "BatchMode=yes", str(ICI / "controles/mesure.cache.test.js"),
                    f"serveur:pony/runs/{nom}/tests-caches.test.mjs"], check=True)
    distant(f"cd {run} && sed -i 's#\\.\\./src/mesure.js#./src/mesure.js#' tests-caches.test.mjs")
    (out / "controles-caches.txt").write_text(
        distant(f"cd {run} && timeout 60 node --test tests-caches.test.mjs 2>&1 | grep -E '^(not )?ok|^# (pass|fail)|devrait|attendu'").stdout)
    distant(f"rm -f {run}/tests-caches.test.mjs")
(out / "session.jsonl").write_text(distant(f"cat {sess}/*.jsonl").stdout)
distant(f"cd ~/pony/runs && tar czf {nom}.tgz --exclude=.git {nom}")
subprocess.run(["scp", "-q", "-o", "BatchMode=yes", f"serveur:pony/runs/{nom}.tgz", str(out / "projet.tgz")])

# Mesures lues dans la session.
tours, outils, usage, stamps, systeme = 0, 0, {"input": 0, "output": 0, "reasoning": 0}, [], {}
for ligne in (out / "session.jsonl").read_text().splitlines():
    e = json.loads(ligne)
    m = e.get("message") or {}
    if e.get("timestamp"):
        stamps.append((e["timestamp"], m.get("role")))
    if m.get("role") == "system":
        systeme = {k: len(v) for k, v in (m.get("sections") or {}).items()}
    if m.get("role") == "assistant":
        tours += 1
        outils += sum(1 for c in m.get("content", []) if isinstance(c, dict) and c.get("type") == "toolCall")
        for k in usage:
            usage[k] += (m.get("usage") or {}).get(k, 0) or 0
from datetime import datetime
t = lambda s: datetime.fromisoformat(s.replace("Z", "+00:00"))
users = [s for s, r in stamps if r == "user"]
assistants = [s for s, r in stamps if r in ("assistant", "toolResult")]
duree = round((t(assistants[-1]) - t(users[0])).total_seconds(), 1) if users and assistants else None
numstat = [l.split("\t") for l in (out / "numstat.txt").read_text().splitlines() if l]
mesures = {"essai": nom, "duree_agent_s": duree, "duree_film_s": mur, "tours": tours, "appels_outils": outils,
           "tokens": usage, "sections_systeme": systeme,
           "lignes_ajoutees": sum(int(a) for a, _, _ in numstat if a.isdigit()),
           "lignes_supprimees": sum(int(b) for _, b, _ in numstat if b.isdigit()),
           "fichiers": [f for _, _, f in numstat]}
(out / "mesures.json").write_text(json.dumps(mesures, ensure_ascii=False, indent=2))
print(json.dumps(mesures, ensure_ascii=False, indent=2))
if tache != "V":
    print((out / "tests.txt").read_text()[-400:])
if tache == "B":
    print((out / "controles-caches.txt").read_text())
