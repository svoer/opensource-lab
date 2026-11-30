import datetime


def est_weekend(d):
    """Vrai pour un samedi ou un dimanche (d est un datetime.date)."""
    return d.weekday() >= 5


def jours_ouvres(debut, fin, feries=()):
    """Nombre de jours du lundi au vendredi entre debut et fin inclus, hors fériés."""
    if debut > fin:
        raise ValueError("debut après fin")
    feries = set(feries)
    n, d = 0, debut
    while d <= fin:
        if not est_weekend(d) and d not in feries:
            n += 1
        d += datetime.timedelta(days=1)
    return n
