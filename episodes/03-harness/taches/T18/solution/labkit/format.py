import warnings


def formater_vitesse(v):
    """42 -> '42,0 tok/s'."""
    return f"{v:.1f}".replace(".", ",") + " tok/s"


def fmt_vitesse(v):
    """Ancien nom, à remplacer par formater_vitesse."""
    warnings.warn("fmt_vitesse est obsolète : utilisez formater_vitesse", DeprecationWarning, stacklevel=2)
    return formater_vitesse(v)
