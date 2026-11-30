import re


def slugify(s):
    """Transforme un titre en identifiant pour une URL."""
    s = s.lower()
    s = re.sub(r"[^a-z0-9]+", "-", s)
    return s


def tronquer(s, n):
    """Raccourcit un texte trop long."""
    return s[:n] + "…"
