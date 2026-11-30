import json
import os
import tempfile


def ecrire_json(chemin, data):
    """Écrit data en JSON (UTF-8, indentation 2) de façon atomique."""
    texte = json.dumps(data, ensure_ascii=False, indent=2) + "\n"
    dossier = os.path.dirname(os.path.abspath(chemin))
    os.makedirs(dossier, exist_ok=True)
    fd, tmp = tempfile.mkstemp(dir=dossier, prefix=".tmp-", suffix=".json")
    try:
        with os.fdopen(fd, "w", encoding="utf-8") as f:
            f.write(texte)
        os.replace(tmp, chemin)
    except BaseException:
        if os.path.exists(tmp):
            os.remove(tmp)
        raise


def lire_json(chemin):
    with open(chemin, encoding="utf-8") as f:
        return json.load(f)
