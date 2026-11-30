import re
import unicodedata


def slugify(s):
    """Transforme un titre en identifiant pour une URL."""
    s = unicodedata.normalize("NFKD", s)
    s = "".join(c for c in s if not unicodedata.combining(c))
    s = s.lower()
    s = re.sub(r"[^a-z0-9]+", "-", s)
    return s.strip("-")


def tronquer(s, n):
    """Raccourcit un texte trop long."""
    return s[:n] + "…"
