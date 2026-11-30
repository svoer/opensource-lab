from labkit.format import fmt_vitesse


def carte_html(mesure):
    """Carte HTML d'une mesure {'modele', 'vitesse', 'memoire'}."""
    return (
        f'<div class="carte"><h3>{mesure["modele"]}</h3>'
        f"<p>{fmt_vitesse(mesure['vitesse'])}</p>"
        f"<p>{mesure['memoire']} Go</p></div>"
    )
