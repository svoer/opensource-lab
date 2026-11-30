import time


def reessayer(fonction, tentatives=3, exceptions=(Exception,), attente=0.5, facteur=2, dormir=time.sleep):
    """Appelle fonction() et réessaie avec une attente croissante sur les exceptions données."""
    if tentatives < 1:
        raise ValueError("au moins une tentative")
    for i in range(tentatives):
        try:
            return fonction()
        except exceptions:
            if i == tentatives - 1:
                raise
            dormir(attente * facteur ** i)
