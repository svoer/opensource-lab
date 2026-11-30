def parse_duree(texte):
    """'90m' -> 5400 secondes."""
    return int(texte.rstrip("m")) * 60
