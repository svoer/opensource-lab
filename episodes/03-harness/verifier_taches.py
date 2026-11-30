"""Vérifie les 20 tâches avant le banc : les tests cachés échouent sur base/ et passent avec la solution.

Usage : python3 verifier_taches.py      (code de sortie 0 si tout est bon)
"""
import os
import shutil
import sys
import tempfile

from juger import ICI, PHRASE_FIN, juger


def copie_base(dest):
    shutil.copytree(os.path.join(ICI, "base"), dest, ignore=shutil.ignore_patterns("__pycache__"))


def main():
    taches = sorted(t for t in os.listdir(os.path.join(ICI, "taches")) if t.startswith("T"))
    problemes = []
    print(f"Python {sys.version.split()[0]} · {len(taches)} tâches")
    for t in taches:
        dossier_t = os.path.join(ICI, "taches", t)
        prompt = open(os.path.join(dossier_t, "prompt.txt"), encoding="utf-8").read().strip()
        with tempfile.TemporaryDirectory() as tmp:
            depart = os.path.join(tmp, "depart")
            copie_base(depart)
            avant = juger(t, depart)
            corrige = os.path.join(tmp, "corrige")
            copie_base(corrige)
            shutil.copytree(os.path.join(dossier_t, "solution"), corrige, dirs_exist_ok=True)
            apres = juger(t, corrige)
        ok = (not avant["caches_ok"]) and avant["visibles_ok"] and apres["reussite"] and prompt.endswith(PHRASE_FIN)
        print(f"{t}  départ : cachés {'passent' if avant['caches_ok'] else 'échouent'}, visibles "
              f"{'ok' if avant['visibles_ok'] else 'KO'}  |  solution : cachés {'ok' if apres['caches_ok'] else 'KO'}, "
              f"visibles {'ok' if apres['visibles_ok'] else 'KO'}  |  {'BON' if ok else 'PROBLÈME'}")
        if not ok:
            problemes.append(t)
            if not apres["reussite"]:
                print(apres["sortie_caches"][-1500:], apres["sortie_visibles"][-800:])
    print("Tout est bon." if not problemes else f"Problèmes : {', '.join(problemes)}")
    return 1 if problemes else 0


if __name__ == "__main__":
    sys.exit(main())
