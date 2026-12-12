"""Dons de personnes qui déclarent « Anthropic » comme employeur, aux deux élus du TRACE Act (registre de la FEC, cycle 2026).
Usage : python3 dons_fec.py  (clé publique de démonstration : attendre un peu si l'API répond 429)"""
import json
import urllib.parse
import urllib.request

for elu, comite in (("Josh Gottheimer", "C00573949"), ("John Moolenaar", "C00561530")):
    demande = urllib.parse.urlencode({
        "api_key": "DEMO_KEY", "committee_id": comite, "two_year_transaction_period": 2026,
        "contributor_employer": "anthropic", "per_page": 100})
    with urllib.request.urlopen("https://api.open.fec.gov/v1/schedules/schedule_a/?" + demande, timeout=40) as reponse:
        dons = [d for d in json.load(reponse)["results"] if d.get("memo_code") != "X"]
    dates = sorted(d["contribution_receipt_date"][:10] for d in dons)
    total = sum(d["contribution_receipt_amount"] for d in dons)
    print(f"{elu} : {len(dons)} dons, {total:.0f} dollars, du {dates[0]} au {dates[-1]}")
