# Une journée avec mon IA privée (Qwen 4, chez moi)

La vidéo : [« Qwen 4 m'a fait ce jeu en 3 heures, et il fait mes corvées »](https://youtu.be/xSo8u_mcciE)

Les fichiers de la vidéo « Une journée avec mon IA privée » de la chaîne OPENSOURCE LAB. Une IA qui tourne sur mon PC
(Qwen 4, carte graphique de 12 Go, rien ne part sur internet) fait mes corvées : mails, factures, contrat, lettre,
dossier en vrac, dépenses, puis du code et un jeu vidéo avec un agent.

Tous les documents sont des faux, fabriqués pour le test (sociétés, personnes, montants inventés), avec leurs bonnes
réponses. Le modèle ne voit jamais les bonnes réponses : elles servent seulement à corriger.

- Le modèle : https://huggingface.co/Qwen/Qwen4-35B-A3B
- Installer Qwen 4 chez toi en une ligne (Linux et Windows) : [../05-qwen4-en-1-clic](../05-qwen4-en-1-clic)
- L'agent qui code : Pi, https://github.com/earendil-works/pi
- Le moteur du jeu : Godot, https://godotengine.org
- Les modèles 3D du jeu (Kay Lousberg, licence CC0) : https://kaylousberg.itch.io/kaykit-medieval-hexagon et https://kaylousberg.itch.io/kaykit-skeletons

## Ce qu'il y a dans ce dossier

| Dossier | Contenu |
| --- | --- |
| `consignes/corvees.md` | les consignes des 6 corvées, mot pour mot |
| `consignes/agent-pi/` | les deux demandes faites à l'agent Pi : le programme de budget cassé (`bug.txt`), l'appli de dépenses (`appli.txt`) |
| `consignes/jeu/` | la demande du jeu (`1-demande.txt`), le message avec les erreurs recopiées (`2-correction-erreurs.txt`), la deuxième demande (`3-demande-tour2.txt`) |
| `tools/` | `corvees.py` (factures, contrat, lettre, dossier en vrac, dépenses), `mails_matin.py` (les mails avec des outils), `fabriquer_donnees.py` (refait tous les faux documents) |
| `donnees/` | les faux documents donnés à l'IA : 14 mails (`mails/Inbox`, format mbox), 8 factures, le contrat, 10 fichiers en vrac, le relevé de 3 mois, le programme de budget cassé |
| `verite/` | les bonnes réponses de chaque corvée |
| `resultats/` | les réponses de Qwen 4 telles quelles, avec les temps mesurés, et l'appli de dépenses qu'il a écrite (`resultats/code/appli/index.html`) |
| `config-pi/` | la configuration de Pi utilisée (sans aucun secret : le serveur est local, pas de clé) |

## Ce que montre la vidéo (mesuré)

| Corvée | Résultat | Source |
| --- | --- | --- |
| Mails du matin | 3 minutes, 12 appels d'outils, 10 mails ouverts sur 14, les 4 urgences et les 2 arnaques repérées | `resultats/corvees/mails.json` |
| Factures | 8 factures, 4 minutes, 24 cases justes sur 24 | `resultats/corvees/factures.json` |
| Contrat | 27 secondes : 59 € de frais, 10 jours de préavis, page 4 | `resultats/corvees/contrat.json` |
| Lettre de résiliation | lettre complète, 4 points sur 4 | `resultats/corvees/courrier.json` |
| Dossier en vrac | 9 fichiers sur 10 dans le bon dossier (la garantie d'ordinateur va dans « divers ») | `resultats/corvees/vrac.json` |
| Dépenses | total des courses juste au centime (3 397,02 €), mais une phrase fausse : « 370 € par semaine » au lieu d'environ 260 € (1 132 € par mois) | `resultats/corvees/depenses.json` |
| Programme de budget | 2 bugs trouvés, tests verts, en 8 minutes | `verite/projet.json` |
| Appli de dépenses | 38 minutes, 1 053 lignes, total des courses juste | `resultats/code/appli/index.html` |
| Le jeu | 40 minutes (le jeu ne se lance pas), 20 minutes de correction avec les erreurs recopiées, puis 2 heures de travail en plus ; près de 2 800 lignes de code, aucune écrite par moi | `consignes/jeu/` |

## Refaire les corvées chez toi

1. **Lance Qwen 4** avec la ligne à coller de l'épisode précédent ([../05-qwen4-en-1-clic](../05-qwen4-en-1-clic)) :
   le serveur répond sur `http://127.0.0.1:8080`.
2. **Prépare Python** (dans ce dossier) :
   ```
   python3 -m venv .venv
   .venv/bin/pip install pypdf requests reportlab pytest
   ```
3. **Les mails du matin** (bibliothèque standard seulement) :
   ```
   python3 tools/mails_matin.py donnees/mails/Inbox resultats/corvees/mails.json
   ```
   Pour recevoir le résumé sur ton téléphone, mets l'adresse d'un sujet ntfy dans `NTFY_URL`. Pour le lancer chaque
   matin à 7 h : `0 7 * * * python3 /chemin/vers/tools/mails_matin.py /chemin/vers/ta/boite`.
4. **Les autres corvées** :
   ```
   LLM_URL=http://127.0.0.1:8080 .venv/bin/python tools/corvees.py factures contrat courrier vrac depenses
   ```
   Chaque corvée écrit sa réponse et son score dans `resultats/corvees/`.
5. **Refaire les faux documents** (facultatif, graine fixe : mêmes fichiers) : `.venv/bin/python tools/fabriquer_donnees.py`.

## Refaire le code et le jeu avec l'agent Pi

1. Installe Pi (https://github.com/earendil-works/pi) et copie `config-pi/` dans un dossier à toi, par exemple `~/pi-qwen4`.
2. **Le programme de budget** : copie `donnees/projet-budget/` dans un dossier neuf, puis, dedans :
   ```
   PI_CODING_AGENT_DIR=~/pi-qwen4 pi -p --model llamacpp/qwen4-35b-a3b --thinking high --no-context-files "$(cat ../consignes/agent-pi/bug.txt)"
   ```
3. **L'appli de dépenses** : dossier neuf avec `donnees/releve/releve-compte-juillet-septembre-2026.csv` copié sous le
   nom `releve.csv`, puis la même commande avec `consignes/agent-pi/appli.txt`. Ouvre `index.html?demo=1`.
4. **Le jeu** : dossier neuf avec les deux packs KayKit (CC0, liens plus haut) dans `addons/`, Godot 4 installé, puis
   `consignes/jeu/1-demande.txt`. Les deux messages suivants s'envoient dans la même session, avec `--continue`.
   Dans `1-demande.txt`, seul le chemin de Godot a été remplacé par `godot` : mets le chemin de ton Godot.

Réglages utilisés : réflexion `high`, 32 768 tokens au plus par réponse, contexte de 131 072 tokens.
