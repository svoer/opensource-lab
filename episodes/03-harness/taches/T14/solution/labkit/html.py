from html import escape

from labkit.format import fmt_vitesse


def _e(x):
    return escape(str(x), quote=True)


def carte_html(mesure):
    """Carte HTML d'une mesure {'modele', 'vitesse', 'memoire'}, valeurs échappées."""
    return (
        f'<div class="carte"><h3>{_e(mesure["modele"])}</h3>'
        f"<p>{_e(fmt_vitesse(mesure['vitesse']))}</p>"
        f"<p>{_e(mesure['memoire'])} Go</p></div>"
    )
