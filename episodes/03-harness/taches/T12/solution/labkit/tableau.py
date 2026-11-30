def _est_nombre(x):
    return isinstance(x, (int, float)) and not isinstance(x, bool)


def _texte(x):
    if x is None:
        return ""
    if isinstance(x, float):
        return f"{x:.1f}"
    return str(x)


def formater_tableau(lignes, entetes):
    """Tableau texte aligné : colonnes numériques à droite."""
    n = len(entetes)
    colonnes = [[r[i] for r in lignes] for i in range(n)]
    numerique = [any(v is not None for v in c) and all(v is None or _est_nombre(v) for v in c) for c in colonnes]
    textes = [[_texte(r[i]) for i in range(n)] for r in lignes]
    largeurs = [max([len(str(entetes[i]))] + [len(t[i]) for t in textes]) for i in range(n)]

    def fmt(cases):
        return " | ".join(c.rjust(w) if numerique[i] else c.ljust(w) for i, (c, w) in enumerate(zip(cases, largeurs)))

    return "\n".join([fmt([str(e) for e in entetes]), "-+-".join("-" * w for w in largeurs)] + [fmt(t) for t in textes])
