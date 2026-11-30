import re


def slugify(s):
    """Transforme un titre en identifiant pour une URL."""
    s = s.lower()
    s = re.sub(r"[^a-z0-9]+", "-", s)
    return s


def tronquer(s, n):
    """Raccourcit un texte trop long sans couper les mots."""
    if n < 1:
        raise ValueError("n doit valoir au moins 1")
    if len(s) <= n:
        return s
    garde = s[: n - 1]
    if s[n - 1].isspace():
        coupe = garde.rstrip()
    else:
        i = garde.rfind(" ")
        coupe = garde[:i].rstrip() if i > 0 else garde
    return coupe + "…"
