# Banc Inkling 2 Mini en 3,5 bits · Le Lab (OPENSOURCE LAB)

Le banc de la vidéo [« Inkling 2 Mini en 3,5 bits sur 12 Go : j'ai testé, je garde l'ancien »](https://youtu.be/4lRI3c9RrU0).
Sur la même RTX 3060 12 Go, avec 128 000 tokens de contexte et une demande à la fois : mon installation actuelle
(bras A, Inkling 2 Mini SQ-10 servi par Strata) contre le nouveau fichier en 3,5 bits (bras B, servi par llama.cpp).

- Le fichier testé (ISTA-DASLab, Hugging Face) : https://huggingface.co/ISTA-DASLab/Inkling-2-Mini-GSQ-RCO-GGUF
- llama.cpp : https://github.com/ggml-org/llama.cpp

| Mesure | A · installation actuelle | B · nouveau fichier 3,5 bits |
| --- | --- | --- |
| Mémoire graphique | 10 783 Mio | 9 233 Mio |
| Vitesse | 39 tokens/s | 31 tokens/s (38 avec seulement 6 blocs laissés au processeur) |
| Scène spatiale | 3 min 16 | aucun fichier, deux fois |
| Tetris | 4 min 10 | 40 minutes, avec une correction |
| Phare dans la tempête | 3 min 28 | 20 minutes, plus soigné ; la mer absente chez les deux |

Les limites : un passage par épreuve (deux pour les ratées), deux moteurs différents, le niveau de réflexion du nouveau
fichier n'a pas été baissé, et les 99,2 % annoncés par le laboratoire n'ont pas été vérifiés.

## Ce qu'il y a ici

- `PROTOCOLE.md` : le protocole, écrit avant le premier essai, avec les empreintes des prompts.
- `prompts/` : les trois épreuves, mot pour mot (`vaisseau.txt`, `tetris.txt`, `phare.txt`).
- `base/three.min.js` : la bibliothèque 3D donnée au départ des deux scènes 3D.
- `lancer.py` : lance un essai (dossier neuf, 20 minutes au plus) ; `mesure.py` : la vitesse à 1 client.
- `resultats/` : les commandes de lancement des deux moteurs (`commandes.txt`, `brasB.sh`, `brasB-B6.sh`), les essais
  (`essais.jsonl`), les vitesses (`vitesse.jsonl`) et les parties de Tetris jouées touche par touche.
- `scenes/` : ce que chaque modèle a écrit, tel quel, avec sa première réponse (`sortie-premier.txt`). Ouvre `index.html`
  dans un navigateur.
- `tests-jeu/`, `tools/` : les Tetris instrumentés et les scripts qui les jouent et les filment.
- `planches/` : les images des essais.

Le Tetris du bras B : `scenes/B-tetris-p2/` est le premier jet du modèle, `scenes/B-tetris-p2-corrige/` la version après
le tour de correction permis par le protocole (l'erreur du navigateur renvoyée telle quelle, rien d'autre).
