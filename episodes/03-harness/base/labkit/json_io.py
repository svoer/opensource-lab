import json


def ecrire_json(chemin, data):
    with open(chemin, "w") as f:
        json.dump(data, f)


def lire_json(chemin):
    with open(chemin, encoding="utf-8") as f:
        return json.load(f)
