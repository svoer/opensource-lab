def formater_tableau(lignes, entetes):
    """Tableau texte aligné."""
    largeurs = [max(len(str(x)) for x in col) for col in zip(entetes, *lignes)]

    def fmt(r):
        return " | ".join(str(x).ljust(w) for x, w in zip(r, largeurs))

    return "\n".join([fmt(entetes), "-+-".join("-" * w for w in largeurs)] + [fmt(r) for r in lignes])
