def fmt_vitesse(v):
    """42 -> '42,0 tok/s'."""
    return f"{v:.1f}".replace(".", ",") + " tok/s"
