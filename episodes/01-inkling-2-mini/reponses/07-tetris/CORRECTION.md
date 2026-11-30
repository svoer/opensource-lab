# Correction du Tetris (30/11/2026)

Signalé par un spectateur sous la vidéo : « quand tu tournes les pièces, elles s'inversent ». Il avait raison.

**Le bug** : la fonction `rotate()` écrite par Inkling 2 Mini transposait la grille de la pièce (`shape[j][i]`) au lieu de la tourner.
Une transposition retourne la pièce en miroir : un S devenait un Z, un J devenait un L, et le T n'avait que 2 positions sur 4.

**La correction** (une ligne) : `shape[n - 1 - j][i]`, un quart de tour dans le sens horaire.

**Vérifié dans Chrome** : sur les 7 pièces, chaque rotation donne une forme légale de la même pièce, T, J et L ont leurs 4 positions,
chaque pièce revient à sa forme de départ après 4 rotations, aucune erreur JavaScript.

- `index.html` : la version corrigée, à jouer.
- `index-original-modele.html` : le fichier tel que le modèle l'a écrit, gardé comme preuve.

Notre contrôle de l'époque ne regardait que l'absence d'erreur et une partie jouée par un joueur automatique : il n'a pas vu le miroir.
Dans la vidéo, cette épreuve aurait dû être classée « à reprendre » et non « réussie ».
