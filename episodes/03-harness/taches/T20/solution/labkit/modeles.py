import re

_TAILLE = re.compile(r"\d+(?:\.\d+)?[bB]")
_QUANT = re.compile(r"I?Q\d.*|F16|BF16|F32|MXFP4")


def analyser_nom_modele(nom_fichier):
    """'Qwen3-14B-Q4_K_M.gguf' -> {'famille': 'Qwen3', 'taille': '14B', 'variante': None, 'quant': 'Q4_K_M'}."""
    nom = nom_fichier[:-5] if nom_fichier.lower().endswith(".gguf") else nom_fichier
    morceaux = nom.split("-")
    i = next((k for k, m in enumerate(morceaux) if _TAILLE.fullmatch(m)), None)
    if i is None or i == 0:
        raise ValueError(f"taille introuvable : {nom_fichier!r}")
    reste = morceaux[i + 1:]
    quant = None
    if reste and _QUANT.fullmatch(reste[-1].upper()):
        quant = reste.pop().upper()
    return {
        "famille": "-".join(morceaux[:i]),
        "taille": morceaux[i][:-1] + "B",
        "variante": "-".join(reste) or None,
        "quant": quant,
    }
