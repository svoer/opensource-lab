import os


def chemin_sur(base, relatif):
    """Chemin résolu d'un fichier demandé par l'utilisateur ; ValueError s'il sort du dossier base."""
    b = os.path.realpath(base)
    p = os.path.realpath(os.path.join(b, relatif))
    if p != b and not p.startswith(b + os.sep):
        raise ValueError(f"chemin hors du dossier : {relatif!r}")
    return p
