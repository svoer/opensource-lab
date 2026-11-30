import re

_MOTIF = re.compile(r"(?:(\d+)h)?(?:(\d+)m)?(?:(\d+)s)?")


def parse_duree(texte):
    """'1h30m' -> 5400 secondes."""
    t = texte.strip()
    m = _MOTIF.fullmatch(t)
    if not t or not m or not any(m.groups()):
        raise ValueError(f"durée invalide : {texte!r}")
    h, mi, s = (int(g) if g else 0 for g in m.groups())
    return h * 3600 + mi * 60 + s
