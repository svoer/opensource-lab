# Banc harness · Le Lab (OPENSOURCE LAB)

La vidéo : [« IA locale : tu attends peut-être 2 fois trop longtemps (et ce n'est pas le modèle) »](https://youtu.be/bFfme-KwVWY)

Le banc de la vidéo.
Même modèle local (Qwen 3.8 Flash, quantifié IQ3_XXS, sur une RTX 3060), quatre harness, les 20 mêmes exercices de code.

| Harness | Réussis /20 | Faux « terminé » | Durée moyenne | Tokens moyens | Scène 3D |
| --- | --- | --- | --- | --- | --- |
| Pi | 20 | 0 | 2 min 11 | 78 000 | la plus aboutie |
| mini-swe-agent | 20 | 0 | 5 min 17 | 247 000 | caméra perdue |
| Deep Agents | 18 | 0 | 1 min 21 | 101 000 | caméra perdue |
| Polyglav | 20 | 0 | 2 min 27 | 129 000 | aucun fichier écrit |

Un passage par exercice : ce sont des mesures d'un soir sur une machine, pas un classement définitif.

## Ce qu'il y a ici

- `PROTOCOLE.md` : le protocole, écrit avant le premier essai, et ses corrections datées.
- `taches/T01` à `taches/T20` : les 20 exercices (consigne + tests cachés que l'agent ne voit pas).
- `base/` : le petit projet Python sur lequel travaillent les exercices.
- `lancer_banc.py`, `relais_compteur.py`, `relais.sh` : lancement des essais et relais qui compte les tokens entre chaque harness et le modèle (serveur compatible OpenAI).
- `juger.py`, `extraire_messages.py`, `bilan.py`, `verifier_taches.py` : notation par les tests cachés, classement à l'aveugle du dernier message, bilan.
- `resultats/` : les mesures brutes (`essais-p1.jsonl`, `relais.jsonl`, `bilan-p1.*`, `classement-p1.json`, `messages-p1.json`).
- `visuel/` : l'épreuve bonus (même consigne pour les quatre : une scène spatiale en 3D, 20 minutes chacun).
- `scenes-3d/P`, `scenes-3d/M`, `scenes-3d/D` : les scènes écrites par Pi, mini-swe-agent et Deep Agents, telles quelles. Ouvre `index.html` dans un navigateur.

## Les harness testés

- Pi : https://github.com/earendil-works/pi
- mini-swe-agent : https://github.com/SWE-agent/mini-swe-agent
- Deep Agents : https://github.com/langchain-ai/deepagents
- Polyglav : https://github.com/polyglav/polyglav

Tu veux un exercice plus dur pour le prochain banc ? Ouvre une issue.
