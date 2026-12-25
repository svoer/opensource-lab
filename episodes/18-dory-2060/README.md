# Dory 2.0 4B sur une RTX 2060 Super : des scènes 3D codées en local

Dory 2.0 est un modèle de NVIDIA de 4 milliards de paramètres. Avant d'écrire chaque mot, il peut faire repasser le texte de 1 à 4 fois dans ses propres couches : ce sont les « passages ». Je l'ai fait tourner sur une RTX 2060 Super de 8 Go, et je lui ai demandé cinq scènes en 3D avec Three.js.

Vidéo : chaîne YouTube OPENSOURCE LAB (lien ajouté à la sortie).

## Le contenu du dossier

- `skills/` : les fiches de travail données au modèle. `skills/README.md` explique comment s'en servir.
- `demandes/` : la demande de chaque scène, découpée objet par objet, mot pour mot.
- `scenes/` : les cinq scènes finales, après les retouches montrées dans la vidéo.

## Ouvrir une scène

Les scènes chargent Three.js depuis internet et ont besoin d'un petit serveur local. Depuis ce dossier :

```bash
python3 -m http.server 8000
```

Puis ouvrir `http://localhost:8000/scenes/e7-noel/` dans un navigateur.

## La commande

`dory2-Q8_0.gguf` est la version Q8 (4,4 Go). Il faut la version de llama.cpp qui charge Dory 2.0 : https://github.com/ggml-org/llama.cpp/pull/32766

```bash
llama-server -m dory2-Q8_0.gguf -ngl 999 -c 131072 -np 1 -b 512 -ub 512 -fa on --fit off --no-context-shift --jinja --reasoning on --reasoning-budget 0 --temp 0.6 --top-p 0.95 --top-k 0 --min-p 0 --spec-type ngram-mod --override-kv "dory2.num_loops=int:2,dory2.recurrent_kv_cache_mode=str:last_loop"
```

Pour quatre passages, remplacer `int:2` par `int:4`.

## Les mesures

Un seul essai par réglage, sur cinq scènes et 37 fichiers.

| Passages | Vitesse | Fichiers réussis |
| --- | --- | --- |
| 1 | 61 tokens/s | 30 sur 37 |
| 2 | 44 tokens/s | 36 sur 37 |
| 4 | 28 tokens/s | 36 sur 37 |

« Réussi » veut dire que le fichier se charge sans erreur et change l'image. Cela ne dit pas si la scène est belle : c'est ce que montre la vidéo.

## Les limites

- Les fiches ont été écrites pour Dory. Qwen 3.5 4B a reçu les mêmes, sans retouche de ses scènes : la comparaison avantage donc Dory.
- Pour le trou noir, la courbure de la lumière vient d'une fiche. Le modèle a ajouté le feu et la caméra.
- Dory ne lit pas les images.
