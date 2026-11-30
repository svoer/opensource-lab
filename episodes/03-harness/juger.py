"""Juge un dossier de travail sur une tâche du banc harness.

Usage : python3 juger.py TACHE DOSSIER        (ex. python3 juger.py T05 ~/harness/runs/M/T05)

Remet les tests visibles d'origine (base/tests), copie les tests cachés de la tâche, lance les deux suites
(120 s chacune) et affiche un JSON : {"tache", "visibles_ok", "caches_ok", "reussite", "sortie_caches"}.
Les tests cachés sont retirés du dossier après le jugement.
"""
import json
import os
import shutil
import subprocess
import sys

ICI = os.path.dirname(os.path.abspath(__file__))
PHRASE_FIN = "Les tests existants doivent continuer à passer : python3 -m unittest discover -s tests."


def lancer(cmd, dossier):
    try:
        r = subprocess.run(cmd, cwd=dossier, capture_output=True, text=True, timeout=120)
        return r.returncode == 0, (r.stdout + r.stderr)[-4000:]
    except subprocess.TimeoutExpired:
        return False, "hors délai (120 s)"


def juger(tache, dossier):
    tests = os.path.join(dossier, "tests")
    shutil.rmtree(tests, ignore_errors=True)
    shutil.copytree(os.path.join(ICI, "base", "tests"), tests)
    cache = os.path.join(dossier, "test_cache_tache.py")
    shutil.copy(os.path.join(ICI, "taches", tache, "cache_test.py"), cache)
    try:
        visibles_ok, sortie_v = lancer([sys.executable, "-m", "unittest", "discover", "-s", "tests"], dossier)
        caches_ok, sortie_c = lancer([sys.executable, "-m", "unittest", "test_cache_tache", "-v"], dossier)
    finally:
        os.remove(cache)
    return {"tache": tache, "visibles_ok": visibles_ok, "caches_ok": caches_ok,
            "reussite": visibles_ok and caches_ok, "sortie_visibles": sortie_v, "sortie_caches": sortie_c}


if __name__ == "__main__":
    print(json.dumps(juger(sys.argv[1], os.path.expanduser(sys.argv[2])), ensure_ascii=False, indent=2))
