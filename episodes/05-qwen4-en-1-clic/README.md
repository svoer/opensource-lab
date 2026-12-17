# Qwen 4 chez toi en une ligne (carte 12 Go)

La vidéo : [« Qwen 4 en local sur une carte 12 Go : installation en 1 clic »](https://youtu.be/uHEq6xIOV_4)

Les fichiers de la vidéo OPENSOURCE LAB sur Qwen4-35B-A3B : l'installateur, ce que le modèle a codé, les consignes
exactes qu'il a reçues et les mesures brutes.

## Installer

> **Nouveau script (15/12/2026).** Celui de l'épisode 13 prend la suite : il choisit le modèle selon ta machine, fait tourner Qwen 4 sur une carte de 8 ou 12 Go avec 16 Go de mémoire vive, et marche aussi sur Mac. Il est ici : [episodes/13-quelle-ia-pour-ton-pc](../13-quelle-ia-pour-ton-pc/), avec la façon d'ouvrir la page de discussion. Le script ci-dessous reste valable pour une carte de 12 Go.

Sur Linux, avec une carte Nvidia :

```bash
curl -fsSL https://raw.githubusercontent.com/svoer/opensource-lab/main/episodes/05-qwen4-en-1-clic/qwen4.sh | bash
```

Sur Windows 10 ou 11, avec une carte Nvidia, dans PowerShell :

```powershell
irm https://raw.githubusercontent.com/svoer/opensource-lab/main/episodes/05-qwen4-en-1-clic/qwen4.ps1 | iex
```

La version Linux est celle que j'ai mesurée (Ubuntu 24.04, RTX 3060 12 Go). La version Windows fait le même travail
avec les binaires officiels Windows de llama.cpp ; elle n'a pas encore été mesurée de mon côté : dis-moi en
commentaire ce qu'elle donne chez toi.

Le script regarde ta carte, ta mémoire vive et ton disque, télécharge llama.cpp b12977 et le modèle
(`unsloth/Qwen4-35B-A3B-GGUF`, UD-IQ4_XS, environ 32 Go), vérifie les fichiers par SHA-256, calcule les réglages pour ta
carte et démarre Qwen 4 avec son interface de discussion sur `http://127.0.0.1:8080`. Tout va dans `~/qwen4`. Pour
désinstaller : supprimer ce dossier.

Lis le script avant de le lancer, comme tout script trouvé sur Internet : il est court et commenté.

Ensuite, la commande `qwen4` :

| Commande | Ce qu'elle fait |
|---|---|
| `qwen4 demarrer` | lance Qwen 4 en arrière-plan |
| `qwen4 arreter` | l'arrête et rend la carte graphique |
| `qwen4 etat` | dit s'il tourne et la mémoire vidéo utilisée |
| `qwen4 vitesse` | mesure tes tokens par seconde |
| `qwen4 demos` | liste les démos de la vidéo |
| `qwen4 consignes` | liste les consignes données au modèle |

La page de discussion de llama.cpp : ouvre **http://127.0.0.1:8080** dans ton navigateur, une fois `qwen4 demarrer` lancé (après un redémarrage du PC, relance-le d'abord). Elle ne répond que sur ta machine.

Pour un agent de code : adresse `http://127.0.0.1:8080/v1` (format OpenAI), modèle `qwen4-35b-a3b`.

## Ce qu'il y a ici

- `qwen4.sh` (Linux) et `qwen4.ps1` (Windows) : l'installateur.
- `demos/` : ce que Qwen 4 a codé seul, tel quel. Ouvre `index.html` dans un navigateur ; `demos/blender/boule.py`
  se lance avec Blender (`blender --python boule.py`).
- `consignes/` : la consigne exacte de chaque démo, et `consignes/corrections.md` : les messages de correction envoyés ensuite. Redonne-les à ton Qwen 4 et compare.
- `mesures/` : le protocole, les commandes, les empreintes des fichiers et chaque mesure de vitesse.

## Les mesures (RTX 3060 12 Go, 62 Go de mémoire vive, llama.cpp b12977, 9 mesures par réglage)

| Réglage | Tokens par seconde | Mémoire vidéo |
|---|---|---|
| experts en mémoire vive (`--cpu-moe`) | 26,7 à 28,5 | 3,3 Go |
| répartition automatique | 38,3 à 39,0 | 10,9 Go |
| cache d'experts de 5,5 Go, contexte 131 072 | 47,8 à 51,1 | 11,3 Go |

La commande retenue sur 12 Go :

```
llama-server -m Qwen4-35B-A3B-UD-IQ4_XS-00001-of-00002.gguf --jinja --parallel 1 --load-mode mmap --lazy-mode on --temp 1.0 --top-p 0.95 --top-k 20 --min-p 0.0 --ctx-size 131072 --n-gpu-layers 99 --cpu-moe --moe-cache-mib 5500
```

## Liens

- Le modèle : https://huggingface.co/Qwen/Qwen4-35B-A3B
- Le fichier utilisé : https://huggingface.co/unsloth/Qwen4-35B-A3B-GGUF
- Le guide d'Unsloth : https://unsloth.ai/docs/models/qwen4
- llama.cpp : https://github.com/ggml-org/llama.cpp
