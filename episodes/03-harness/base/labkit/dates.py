def est_weekend(d):
    """Vrai pour un samedi ou un dimanche (d est un datetime.date)."""
    return d.weekday() >= 5
