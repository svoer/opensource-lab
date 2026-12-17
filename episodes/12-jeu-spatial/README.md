# 12 · Qwen 4 code un jeu spatial en 3D, sur une carte de 12 Go

La vidéo : [« Qwen 4 me code un jeu spatial en 3D, sur ma carte de 12 Go »](https://youtu.be/BxTd2ijEvgY)

Le jeu, les modèles 3D, les consignes et les réglages de la vidéo. Le code et les objets 3D ont été écrits par Qwen 4,
en local, entre le 12 et le 13 décembre 2026.

| Dossier | Contenu |
| --- | --- |
| [consignes](consignes) | toutes les consignes envoyées à Qwen, y compris celles des essais ratés |
| [jeu](jeu) | le projet Godot 4.7, à ouvrir tel quel |
| [modeles](modeles) | les scripts Blender écrits par Qwen (cargo, peinture, station) |
| [dessins](dessins) | les dessins à suivre, faits par Nano Banana |
| [mesures.jsonl](mesures.jsonl) | durée et tokens des sessions menées à leur terme ou à leur limite de temps |

## Jouer

Ouvre le dossier `jeu` avec [Godot 4.7](https://godotengine.org), attends la fin de l'import, puis lance le projet.
Le cargo démarre devant la station, face à la planète.

| Touche | Action |
| --- | --- |
| W, S | pousser, freiner (position physique : Z et S sur un clavier français) |
| A, D | tonneau à gauche, à droite (Q et D sur un clavier français) |
| Souris | piloter |
| Maj | aller vite |
| E | se poser ou décoller |

Il n'y a pas d'amarrage automatique à la station. L'essai `--test` compte deux échecs connus : 764 triangles orientés
vers l'intérieur, sans effet visible, et un essai de gravité devenu trop strict depuis la correction du pilotage.

## Mes réglages

Matériel : RTX 3060 12 Go pour le modèle, RTX 2060 SUPER pour lire les images, et de la mémoire vive pour les experts.

```
llama-server -m Qwen4-35B-A3B-IQ4_XS.gguf --mmproj mmproj-F16.gguf \
  --jinja --parallel 1 --ctx-size 131072 --n-gpu-layers 99 \
  --cpu-moe --moe-cache-mib 5411 \
  --temp 1.0 --top-p 0.95 --top-k 20 --min-p 0.0
```

Les experts restent dans la mémoire vive (`--cpu-moe`), avec un cache de 5,4 Go sur la carte graphique
(`--moe-cache-mib`). L'agent est [Pi](https://github.com/earendil-works/pi), qui donne à Qwen le droit d'écrire des fichiers et de lancer
Blender et Godot. J'utilise une version « abliterated » du modèle, sans les refus. Le modèle d'origine convient aussi.

## Mes trois règles

1. Une seule pièce par session. Tout demandé d'un coup, Qwen a réfléchi 23 minutes sans écrire un fichier.
2. Un dessin avec des mesures. Sans modèle à suivre, il est content de tout ce qu'il fait.
3. Lancer soi-même, et montrer l'erreur exacte : le fichier, la ligne, ce qu'on voit.

## Le compte

31 sessions, environ 18 heures de calcul, sessions ratées comprises : 1,1 million de tokens lus, 26 millions relus depuis le cache et
0,95 million écrits. Au prix de l'API d'Astra 6.3 relevé le 12 décembre 2026, cela ferait environ 57 $. C'est un repère,
pas ce qu'Astra aurait coûté sur ce projet.

## Ce que Qwen n'a pas fait

Les dessins à suivre viennent de Nano Banana. Qwen n'a pas écrit non plus les prompts, les mesures relevées sur ces dessins,
la relecture du code et les caméras de tournage. Aucune comparaison avec Astra 6.3 n'a été lancée.
