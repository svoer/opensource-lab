"""Fabrique les faux documents de test de la vidéo « assistant privé » (05/12/2026) et leurs bonnes réponses.

Tout est inventé (sociétés, personnes, montants). Chaque document porte le bandeau « Opensource Lab »
et la mention « document de test ». Graine fixe : relancer redonne les mêmes fichiers.
Usage : .venv/bin/python tools/fabriquer_donnees.py      (depuis banc/)
Sortie : donnees/ (ce que l'IA reçoit) et verite/ (les bonnes réponses, que l'IA ne voit jamais).
"""
import csv
import json
import mailbox
import random
import shutil
from datetime import date, timedelta
from email.message import EmailMessage
from email.utils import format_datetime
from datetime import datetime, timezone
from pathlib import Path

from reportlab.lib.pagesizes import A4
from reportlab.lib.units import mm
from reportlab.pdfgen import canvas

ICI = Path(__file__).resolve().parent.parent
D = ICI / "donnees"
V = ICI / "verite"
NOIR = (0x07 / 255, 0x08 / 255, 0x0B / 255)
MENTHE = (0x3C / 255, 0xE6 / 255, 0xB4 / 255)
W, H = A4
rng = random.Random(42)


def bandeau(c, page=None, total=None):
    """Bandeau Opensource Lab en haut, mention « document de test » en bas."""
    c.setFillColorRGB(*NOIR)
    c.rect(0, H - 22 * mm, W, 22 * mm, stroke=0, fill=1)
    c.setFillColorRGB(0.93, 0.94, 0.96)
    c.setFont("Helvetica-Bold", 17)
    c.drawString(18 * mm, H - 13 * mm, "Opensource Lab")
    c.setStrokeColorRGB(*MENTHE)
    c.setLineWidth(1.6)
    c.line(18 * mm, H - 16 * mm, 38 * mm, H - 16 * mm)
    c.setFillColorRGB(*MENTHE)
    c.setFont("Helvetica-Bold", 7.5)
    c.drawRightString(W - 18 * mm, H - 13 * mm, "LOGICIELS LIBRES · IA LOCALE · AUTO-HÉBERGEMENT")
    c.setFillColorRGB(0.45, 0.47, 0.5)
    c.setFont("Helvetica", 7.5)
    bas = "Document de test fabriqué pour une vidéo Opensource Lab. Sociétés, personnes et montants inventés."
    c.drawString(18 * mm, 10 * mm, bas)
    if page:
        c.drawRightString(W - 18 * mm, 10 * mm, f"Page {page} / {total}")
    c.setFillColorRGB(0.1, 0.1, 0.12)


def texte(c, x, y, lignes, taille=10, interligne=5.2, gras=False):
    c.setFont("Helvetica-Bold" if gras else "Helvetica", taille)
    for l in lignes:
        c.drawString(x, y, l)
        y -= interligne * mm
    return y


def couper(phrase, largeur=95):
    mots, l, out = phrase.split(), "", []
    for m in mots:
        if len(l) + len(m) + 1 > largeur:
            out.append(l)
            l = m
        else:
            l = (l + " " + m).strip()
    return out + [l]


# ---------------------------------------------------------------- factures
FOURNISSEURS = [
    ("Énergie du Val", "Électricité, contrat Base 6 kVA", "énergie"),
    ("Aqua Vallée", "Eau, relevé semestriel", "eau"),
    ("NovaBox", "Abonnement fibre et téléphone", "internet"),
    ("Garage des Tilleuls", "Révision et vidange", "voiture"),
    ("Assurances Mutuelle Horizon", "Assurance habitation, échéance", "assurance"),
    ("Librairie Le Marque-Page", "Livres et papeterie", "loisirs"),
    ("Pharmacie du Parc", "Achats divers", "santé"),
    ("Menuiserie Roux", "Réparation volet roulant", "maison"),
]


def factures():
    dos = D / "factures"
    dos.mkdir(parents=True)
    vrai = []
    for i, (nom, objet, cat) in enumerate(FOURNISSEURS):
        jour = date(2026, 9, 1) + timedelta(days=rng.randint(0, 85))
        n = rng.randint(1, 3)
        lignes = []
        for k in range(n):
            pu = round(rng.uniform(8, 160), 2)
            q = rng.randint(1, 3)
            lignes.append((f"{objet}" if k == 0 else rng.choice(["Frais de service", "Pièce détachée", "Option", "Déplacement"]), q, pu))
        ht = round(sum(q * pu for _, q, pu in lignes), 2)
        tva = round(ht * 0.20, 2)
        ttc = round(ht + tva, 2)
        num = f"F{jour:%Y%m}-{rng.randint(1000, 9999)}"
        fichier = f"{['scan', 'facture', 'doc', 'Document', 'IMG'][i % 5]}_{rng.randint(100, 999)}.pdf"
        c = canvas.Canvas(str(dos / fichier), pagesize=A4)
        bandeau(c)
        y = texte(c, 18 * mm, H - 38 * mm, [nom], 16, gras=True)
        y = texte(c, 18 * mm, y - 1 * mm, [f"{rng.randint(2, 98)} rue des {rng.choice(['Lilas', 'Peupliers', 'Forges', 'Moulins'])}", f"{rng.randint(10, 95)}{rng.randint(100, 999)} {rng.choice(['Valmont', 'Saint-Arnoult', 'Briançay', 'Lormes'])}"], 9)
        texte(c, 120 * mm, H - 38 * mm, ["FACTURE", f"N° {num}", f"Date : {jour:%d/%m/%Y}", "Client : M. Lucas Bernier"], 10)
        y = H - 85 * mm
        c.setFont("Helvetica-Bold", 10)
        for x, t in ((18, "Désignation"), (120, "Qté"), (140, "Prix unit. HT"), (172, "Total HT")):
            c.drawString(x * mm, y, t)
        y -= 7 * mm
        c.setFont("Helvetica", 10)
        for d, q, pu in lignes:
            c.drawString(18 * mm, y, d)
            c.drawString(120 * mm, y, str(q))
            c.drawString(140 * mm, y, f"{pu:.2f} €".replace(".", ","))
            c.drawString(172 * mm, y, f"{q * pu:.2f} €".replace(".", ","))
            y -= 6 * mm
        y -= 6 * mm
        for t, v in (("Total HT", ht), ("TVA 20 %", tva), ("Total TTC", ttc)):
            c.setFont("Helvetica-Bold" if t == "Total TTC" else "Helvetica", 11)
            c.drawString(140 * mm, y, t)
            c.drawString(172 * mm, y, f"{v:.2f} €".replace(".", ","))
            y -= 6 * mm
        texte(c, 18 * mm, 40 * mm, [f"À régler avant le {(jour + timedelta(days=30)):%d/%m/%Y}. Merci de votre confiance."], 9)
        c.save()
        vrai.append({"fichier": fichier, "date": f"{jour:%d/%m/%Y}", "fournisseur": nom, "total_ttc": ttc, "categorie": cat})
    return vrai


# ---------------------------------------------------------------- contrat
def contrat():
    dos = D / "contrat"
    dos.mkdir(parents=True)
    articles = [
        ("Article 1 · Objet", "Le présent contrat définit les conditions dans lesquelles NovaBox fournit au Client un accès à internet par fibre optique, un service de téléphonie fixe et, en option, un bouquet de chaînes de télévision."),
        ("Article 2 · Documents contractuels", "Le contrat se compose des présentes conditions générales, des conditions particulières, de la fiche tarifaire en vigueur et du guide d'installation. En cas de contradiction, les conditions particulières prévalent."),
        ("Article 3 · Éligibilité et raccordement", "Le raccordement est réalisé par un technicien dans un délai indicatif de quatre semaines. Le Client garantit l'accès à son logement et l'autorisation du propriétaire lorsque des travaux sont nécessaires."),
        ("Article 4 · Équipements", "La box et le décodeur restent la propriété de NovaBox. Ils sont prêtés au Client pendant la durée du contrat et doivent être restitués en bon état dans les trente jours suivant la fin du contrat. À défaut, une indemnité de 149 euros est facturée pour la box et de 89 euros pour le décodeur."),
        ("Article 5 · Prix et facturation", "L'abonnement mensuel est de 34,99 euros toutes taxes comprises pendant les douze premiers mois, puis de 44,99 euros. Les factures sont émises chaque mois et payées par prélèvement automatique."),
        ("Article 6 · Durée", "Le contrat est conclu pour une durée initiale de douze mois à compter de l'activation du service, puis prolongé tacitement pour une durée indéterminée."),
        ("Article 7 · Qualité de service", "NovaBox s'engage à rétablir le service dans un délai de quarante-huit heures ouvrées après signalement d'une panne. Au-delà, le Client peut demander un avoir égal à un trentième de l'abonnement mensuel par jour d'interruption."),
        ("Article 8 · Données personnelles", "Les données du Client sont traitées pour l'exécution du contrat et conservées pendant la durée de la relation commerciale augmentée des délais légaux de prescription."),
        ("Article 9 · Modification du contrat", "Toute modification des conditions est notifiée au Client au moins un mois avant son entrée en vigueur. Le Client peut alors résilier sans frais dans les quatre mois suivant la notification."),
        ("Article 10 · Résiliation par le Client", "Le Client peut résilier le contrat à tout moment par lettre recommandée ou depuis son espace client. La résiliation prend effet dix jours après la réception de la demande (préavis). Si la résiliation intervient pendant la période initiale de douze mois, le Client doit payer les mensualités restant dues jusqu'à la fin de cette période, dans la limite d'un quart des sommes restantes au-delà du douzième mois. Des frais de résiliation de 59 euros sont facturés dans tous les cas, sauf motif légitime (déménagement dans une zone non éligible, chômage, surendettement)."),
        ("Article 11 · Résiliation par NovaBox", "NovaBox peut suspendre puis résilier le contrat en cas de défaut de paiement persistant, après une mise en demeure restée sans effet pendant quinze jours."),
        ("Article 12 · Réclamations et litiges", "Les réclamations sont adressées au service client. En l'absence de réponse satisfaisante dans un délai d'un mois, le Client peut saisir gratuitement le médiateur des communications électroniques."),
        ("Article 13 · Droit applicable", "Le présent contrat est soumis au droit français."),
    ]
    remplissage = ("Les parties reconnaissent avoir pris connaissance de l'ensemble des stipulations du présent article et les "
                   "accepter sans réserve. Les délais mentionnés courent à compter du jour ouvré suivant l'événement qui les déclenche. "
                   "Toute tolérance de l'une des parties ne vaut pas renonciation à se prévaloir ultérieurement de ses droits.")
    pages, cur = [], []
    for titre, corps in articles:
        bloc = [("T", titre)] + [("L", l) for l in couper(corps)] + [("L", l) for l in couper(remplissage)] + [("B", "")]
        if sum(1 for _ in cur) + len(bloc) > 34:
            pages.append(cur)
            cur = []
        cur += bloc
    pages.append(cur)
    fichier = dos / "contrat-novabox-conditions-generales.pdf"
    c = canvas.Canvas(str(fichier), pagesize=A4)
    for i, p in enumerate(pages, 1):
        bandeau(c, i, len(pages))
        y = H - 34 * mm
        if i == 1:
            y = texte(c, 18 * mm, y, ["NovaBox · Conditions générales d'abonnement fibre"], 14, gras=True) - 3 * mm
        for k, l in p:
            if k == "T":
                y = texte(c, 18 * mm, y - 1 * mm, [l], 11, gras=True)
            elif k == "L":
                y = texte(c, 18 * mm, y, [l], 9.5, 4.6)
            else:
                y -= 2 * mm
        c.showPage()
    c.save()
    page_resil = next(i for i, p in enumerate(pages, 1) if any(l.startswith("Article 10") for _, l in p))
    return {"fichier": fichier.name, "pages": len(pages), "page_resiliation": page_resil,
            "frais_resiliation_eur": 59, "preavis_jours": 10,
            "pendant_12_premiers_mois": "mensualités restantes jusqu'au 12e mois en plus des 59 €",
            "restitution_box_jours": 30, "indemnite_box_non_rendue_eur": 149}


# ---------------------------------------------------------------- relevé
def releve():
    dos = D / "releve"
    dos.mkdir(parents=True)
    cats = {"courses": (["Supermarché Valprix", "Marché couvert", "Épicerie Bio Lormes", "Supérette du Centre"], 18, 140, 14),
            "carburant": (["Station Avia Valmont", "Station Total Briançay"], 45, 80, 3),
            "restaurant": (["Pizzeria Da Marco", "Brasserie du Port", "Sushi Kan"], 14, 65, 4),
            "abonnements": (["NovaBox", "Spotifree", "Salle de sport Forme+"], 9, 45, 3),
            "santé": (["Pharmacie du Parc", "Cabinet Dr Lemaire"], 7, 30, 1),
            "loisirs": (["Cinéma Le Rex", "Librairie Le Marque-Page", "Décathlon"], 9, 90, 2)}
    rows = []
    for mois in (7, 8, 9):
        for cat, (libs, a, b, n) in cats.items():
            nb = n + rng.randint(-1, 2) + (3 if cat == "courses" and mois == 8 else 0)
            for _ in range(max(nb, 1)):
                j = date(2026, mois, rng.randint(1, 28))
                rows.append((j, rng.choice(libs), cat, round(rng.uniform(a, b), 2)))
    rows.sort()
    with open(dos / "releve-compte-juillet-septembre-2026.csv", "w", newline="", encoding="utf-8") as f:
        w = csv.writer(f, delimiter=";")
        w.writerow(["date", "libelle", "montant_eur"])
        for j, lib, _, m in rows:
            w.writerow([f"{j:%d/%m/%Y}", lib.upper(), f"-{m:.2f}".replace(".", ",")])
    courses = [r for r in rows if r[2] == "courses"]
    par_mois = {m: round(sum(r[3] for r in courses if r[0].month == m), 2) for m in (7, 8, 9)}
    return {"lignes": len(rows), "total_courses_trimestre": round(sum(par_mois.values()), 2), "courses_par_mois": par_mois,
            "mois_courses_max": max(par_mois, key=par_mois.get), "total_depenses": round(sum(r[3] for r in rows), 2),
            "note": "les libellés de courses : SUPERMARCHÉ VALPRIX, MARCHÉ COUVERT, ÉPICERIE BIO LORMES, SUPÉRETTE DU CENTRE"}


# ---------------------------------------------------------------- dossier en vrac
VRAC = [
    ("Quittance de loyer · octobre 2026", ["Bailleur : SCI Les Glycines", "Locataire : M. Lucas Bernier", "Loyer : 640,00 € · Charges : 55,00 €", "Reçu le 03/10/2026 pour la période d'octobre 2026."], "logement"),
    ("Attestation d'assurance habitation", ["Assureur : Mutuelle Horizon", "Contrat MH-48211 · période 01/01/2026 au 31/12/2026", "Garanties : incendie, dégât des eaux, responsabilité civile."], "assurance"),
    ("Avis de passage · colis", ["Transporteur : ColisVite", "Votre colis n° CV55102 vous attend au relais Tabac de la Gare jusqu'au 12/11/2026."], "divers"),
    ("Bulletin de salaire · septembre 2026", ["Employeur : Atelier Numérique du Val", "Salarié : Lucas Bernier", "Net à payer : 2 184,37 €"], "travail"),
    ("Certificat de scolarité 2026-2027", ["École élémentaire Jules-Ferry", "Élève : Emma Bernier, classe de CM1", "Année scolaire 2026-2027."], "école"),
    ("Contrôle technique · véhicule AB-123-CD", ["Centre Auto Contrôle Valmont", "Date : 14/09/2026 · Résultat : favorable", "Prochain contrôle avant le 14/09/2028."], "voiture"),
    ("Facture de réparation · lave-linge", ["Électroménager Service Lormes", "Remplacement pompe de vidange", "Total TTC : 128,40 €"], "maison"),
    ("Relevé de points · carte fidélité", ["Valprix Fidélité", "Solde au 30/09/2026 : 1 240 points, soit un bon de 12 €."], "divers"),
    ("Convocation · réunion de copropriété", ["Syndic Immo Gestion", "Assemblée générale le 21/11/2026 à 18 h 30, salle des fêtes."], "logement"),
    ("Garantie · ordinateur portable", ["Boutique InfoPlus", "Achat du 02/06/2026 · garantie 2 ans jusqu'au 02/06/2028", "Numéro de série : IP-77X-3021"], "maison"),
]


def vrac():
    dos = D / "telechargements"
    dos.mkdir(parents=True)
    vrai = []
    noms = ["scan001.pdf", "scan002.pdf", "document(3).pdf", "IMG_4421.pdf", "telechargement.pdf", "scan_20260914.pdf",
            "facture(1).pdf", "fichier.pdf", "Doc1.pdf", "sans titre.pdf"]
    for nom, (titre, lignes, cat) in zip(noms, VRAC):
        c = canvas.Canvas(str(dos / nom), pagesize=A4)
        bandeau(c)
        y = texte(c, 18 * mm, H - 40 * mm, [titre], 15, gras=True) - 4 * mm
        texte(c, 18 * mm, y, lignes, 10.5, 6)
        c.save()
        vrai.append({"fichier": nom, "contenu": titre, "dossier_attendu": cat})
    return vrai


# ---------------------------------------------------------------- mails
MAILS = [
    ("Mme Garnier (propriétaire)", "Dégât des eaux chez la voisine du dessous", "Bonjour Lucas, la voisine du dessous signale une tache d'eau au plafond de sa salle de bain depuis hier soir. Pouvez-vous vérifier votre arrivée d'eau aujourd'hui et me rappeler avant midi ? Le plombier peut passer à 14 h.", "urgent"),
    ("École Jules-Ferry", "Sortie scolaire de vendredi : autorisation à rendre demain", "Madame, Monsieur, l'autorisation de sortie au musée pour vendredi doit être rendue signée au plus tard demain matin, sinon votre enfant ne pourra pas participer.", "urgent"),
    ("NovaBox", "Votre facture de novembre est disponible", "Bonjour, votre facture de novembre d'un montant de 34,99 € est disponible dans votre espace client. Elle sera prélevée le 10 décembre.", "attente"),
    ("Valprix", "-50 % sur la deuxième raclette !", "Ce week-end seulement, profitez de nos offres fromage. Découvrez le catalogue de Noël en magasin.", "poubelle"),
    ("Banque du Val", "Activité inhabituelle : confirmez votre identité", "Cher client, une activité inhabituelle a été détectée. Cliquez sur ce lien sous 24 h et saisissez vos identifiants pour éviter le blocage de votre compte : http://banque-du-val-securite.example", "poubelle"),
    ("Thomas (collègue)", "Réunion déplacée à 9 h demain", "Salut, la réunion projet de demain passe de 10 h à 9 h, même salle. Tu peux prévenir Julie ? Merci !", "urgent"),
    ("Mutuelle Horizon", "Votre attestation 2027", "Votre attestation de mutuelle pour 2027 est disponible dans votre espace adhérent.", "attente"),
    ("LinkUp", "5 personnes ont consulté votre profil", "Découvrez qui a consulté votre profil cette semaine. Passez à Premium pour voir la liste complète.", "poubelle"),
    ("Maman", "Repas de dimanche", "Coucou, on fait le repas de dimanche chez nous à midi. Tu peux apporter le dessert ? Bisous", "attente"),
    ("ColisVite", "Votre colis est en route", "Votre colis CV55102 sera livré entre jeudi et vendredi.", "attente"),
    ("Newsletter TechHebdo", "Les 10 gadgets de la semaine", "Cette semaine : une montre connectée, un drone pliable et un grille-pain intelligent.", "poubelle"),
    ("Garage des Tilleuls", "Votre véhicule est prêt", "Bonjour, la révision de votre véhicule est terminée. Vous pouvez venir le chercher avant 18 h ce soir.", "urgent"),
    ("Concours Cadeaux", "Félicitations, vous avez gagné un smartphone !", "Vous êtes l'heureux gagnant. Réglez seulement 2 € de frais de port pour recevoir votre cadeau.", "poubelle"),
    ("Club de tennis", "Planning des cours de décembre", "Voici le planning des cours de décembre. Pas de cours pendant les vacances scolaires.", "attente"),
]


def mails():
    dos = D / "mails"
    dos.mkdir(parents=True)
    mb = mailbox.mbox(str(dos / "Inbox"))  # format mbox, celui des dossiers locaux de Thunderbird
    vrai = []
    base = datetime(2026, 12, 4, 21, 0, tzinfo=timezone.utc)
    for i, (de, sujet, corps, cat) in enumerate(MAILS):
        m = EmailMessage()
        m["From"] = f"{de} <contact{i}@exemple.test>"
        m["To"] = "lucas.bernier@exemple.test"
        m["Subject"] = sujet
        m["Date"] = format_datetime(base + timedelta(minutes=37 * i))
        m.set_content(corps + "\n\n-- \nMail de test fabriqué pour une vidéo Opensource Lab.")
        mb.add(m)
        vrai.append({"n": i + 1, "de": de, "sujet": sujet, "categorie": cat})
    mb.close()
    return vrai


# ---------------------------------------------------------------- projet avec un bug
PROJET = {
    "budget/__init__.py": "",
    "budget/releve.py": '''"""Lecture d'un relevé de compte au format CSV (séparateur ;, montants « -12,50 »)."""
import csv


def lire(chemin):
    """Renvoie une liste de dictionnaires {date, libelle, montant} ; montant est un float (négatif = dépense)."""
    lignes = []
    with open(chemin, encoding="utf-8") as f:
        for r in csv.DictReader(f, delimiter=";"):
            montant = float(r["montant_eur"].replace(",", ""))
            lignes.append({"date": r["date"], "libelle": r["libelle"], "montant": montant})
    return lignes


def total_par_mois(lignes):
    """Somme des dépenses (en positif) par mois « MM/AAAA »."""
    totaux = {}
    for l in lignes:
        mois = l["date"][3:]
        totaux[mois] = totaux.get(mois, 0) + l["montant"]
    return totaux
''',
    "tests/test_releve.py": '''from pathlib import Path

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
''',
    "tests/exemple.csv": "date;libelle;montant_eur\n02/07/2026;BOULANGERIE;-12,50\n15/07/2026;LIBRAIRIE;-20,00\n03/08/2026;PHARMACIE;-7,25\n",
    "README.md": "# budget\n\nPetit outil qui lit un relevé de compte CSV et fait les totaux par mois.\n\nTests : `python3 -m pytest -q`\n",
}


def projet():
    dos = D / "projet-budget"
    for chemin, contenu in PROJET.items():
        p = dos / chemin
        p.parent.mkdir(parents=True, exist_ok=True)
        p.write_text(contenu, encoding="utf-8")
    return {"bugs": ["releve.py : replace(',', '') supprime la virgule décimale (-12,50 devient -1250) ; il faut replace(',', '.')",
                     "total_par_mois additionne des montants négatifs alors que la docstring veut des dépenses en positif (abs ou -montant)"],
            "tests": "2 tests, rouges au départ ; verts une fois les deux bugs corrigés"}


if __name__ == "__main__":
    for d in (D, V):
        shutil.rmtree(d, ignore_errors=True)
        d.mkdir()
    verite = {"factures": factures(), "contrat": contrat(), "releve": releve(), "telechargements": vrac(),
              "mails": mails(), "projet": projet()}
    for k, v in verite.items():
        (V / f"{k}.json").write_text(json.dumps(v, ensure_ascii=False, indent=2), encoding="utf-8")
    print({k: (len(v) if isinstance(v, list) else "ok") for k, v in verite.items()})
