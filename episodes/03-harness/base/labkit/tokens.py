def cout(tokens_entree, tokens_sortie, prix_entree_million, prix_sortie_million):
    """Coût en euros d'un appel, les prix étant donnés pour un million de tokens."""
    total = tokens_entree * prix_entree_million / 1_000_000 + tokens_sortie * prix_sortie_million / 1_000_000
    return round(total, 2)
