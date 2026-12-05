from pathlib import Path

from budget.releve import lire, total_par_mois

CSV = Path(__file__).parent / "exemple.csv"


def test_lire_montants():
    l = lire(CSV)
    assert len(l) == 3
    assert l[0]["montant"] == -12.5


def test_total_par_mois():
    t = total_par_mois(lire(CSV))
    assert round(t["07/2026"], 2) == 32.5
    assert round(t["08/2026"], 2) == 7.25
