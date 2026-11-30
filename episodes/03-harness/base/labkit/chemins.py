import os


def chemin_sur(base, relatif):
    """Chemin d'un fichier demandé par l'utilisateur, dans le dossier base."""
    return os.path.join(base, relatif)
