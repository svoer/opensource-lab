from decimal import ROUND_HALF_UP, Decimal

_MILLION = Decimal(1_000_000)


def _dec(x):
    return Decimal(str(x))


def cout(tokens_entree, tokens_sortie, prix_entree_million, prix_sortie_million):
    """Coût en euros d'un appel (Decimal arrondi au centime), prix pour un million de tokens."""
    if tokens_entree < 0 or tokens_sortie < 0:
        raise ValueError("nombre de tokens négatif")
    total = (Decimal(tokens_entree) * _dec(prix_entree_million) + Decimal(tokens_sortie) * _dec(prix_sortie_million)) / _MILLION
    return total.quantize(Decimal("0.01"), rounding=ROUND_HALF_UP)
