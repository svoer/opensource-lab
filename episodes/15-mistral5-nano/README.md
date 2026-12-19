# Mistral 5 Nano sur une RTX 3060 de 12 Go : 40 tokens par seconde

Mistral 5 Nano, c'est l'IA de 95 milliards de paramètres sortie par Mistral le 17 décembre 2026.
Chez moi, sur une RTX 3060 de 12 Go achetée 320 euros d'occasion, elle écrit **autour de 40 tokens par seconde**.
Avec llama.cpp, elle en sortait 20. Ce qui a doublé la vitesse, c'est le moteur : NInfer.

**Pour l'installer : un script Windows (.bat) et un script Linux, plus bas.**

Vidéo : chaîne YouTube OPENSOURCE LAB.

- Fiche officielle : https://huggingface.co/mistralai/NemoChonk-Nano-95B-A7B-Preview
- L'annonce de Mistral : https://mistral.ai/news/mistral-5/

## Ce qu'il faut

| | Minimum | Mon PC de test |
| --- | --- | --- |
| Carte graphique | NVIDIA, 12 Go de mémoire | RTX 3060 12 Go |
| Mémoire vive | 64 Go (une fois chargé, il en prend 59) | 62 Go |
| Disque | 65 Go libres, un SSD de préférence | chargement : 6 min depuis un disque dur, 2 min 38 depuis le SSD |
| Système | Linux (Ubuntu, Debian) ou Windows 11 | Ubuntu 24.04 |

Le point qui compte, c'est la RAM : les experts du modèle (44,6 Go) restent en mémoire vive, seul le reste tient sur la carte.

## Installer et lancer

Les deux scripts font la même chose, dans l'ordre : ils vérifient ton PC (carte, RAM, place), téléchargent le moteur
NInfer (1 Go) et le modèle (61,1 Go) en vérifiant leur empreinte, puis lancent l'IA avec le réglage de la vidéo.
Relancés une deuxième fois, ils ne retéléchargent rien : ils démarrent directement. Si le téléchargement coupe, relance
le script, il reprend où il s'est arrêté.

### Windows : `INSTALLER-ET-LANCER-MISTRAL5-WINDOWS.bat`

1. Clique sur le fichier dans la liste au-dessus, puis sur la flèche de téléchargement (« Download raw file »).
2. Double clic sur le fichier téléchargé. Si Windows affiche « Windows a protégé votre ordinateur » : « Informations
   complémentaires », puis « Exécuter quand même ».
3. Si le runtime Visual C++ 2022 de Microsoft manque ou est trop ancien, il l'installe (accepte la fenêtre qui s'ouvre).
4. Quand le modèle est chargé, ton navigateur s'ouvre tout seul sur la page de discussion.

Tout s'installe dans `C:\Users\<toi>\mistral5`. Pour un autre disque, ouvre une invite de commandes, tape
`setx MISTRAL5_DIR D:\mistral5`, puis refais un double clic sur le fichier.

Je n'ai pas encore pu lancer ce .bat sur un PC Windows : les commandes et les fichiers viennent du paquet Windows
officiel de NInfer, avec les mêmes réglages que sous Linux. Dis-moi en commentaire si ça marche chez toi.

### Linux : `installer-et-lancer-mistral5-linux.sh`

```bash
sudo apt install curl zstd
bash installer-et-lancer-mistral5-linux.sh --verifier   # vérifie seulement ton PC
bash installer-et-lancer-mistral5-linux.sh              # installe et lance
```

Tout s'installe dans `~/mistral5` (autre dossier : `MISTRAL5_DIR=/autre/dossier bash installer-et-lancer-mistral5-linux.sh`).
Testé sur le PC de la vidéo (Ubuntu 24.04, RTX 3060).

### Une fois lancé

- Discute avec lui dans ton navigateur : http://127.0.0.1:8302/
- Pour une autre appli (Open WebUI, Pi…) : `http://127.0.0.1:8302/v1`, modèle `mistral5-nano`.

La commande que lancent les scripts, celle de la vidéo :

```bash
ninfer-serve NemoChonk-Nano-95B-A7B-Preview-MXFP4-ninferall-v4.ninfer \
  --host 127.0.0.1 --port 8302 --model-id mistral5-nano \
  --device 0 --expert-residency host --max-context 32768
```

Les fichiers, si tu préfères tout faire à la main :

- moteur NInfer 2026-12-19.9 : https://github.com/iamwavecut/ninfer-all/releases/tag/2026-12-19.9
  (paquet CUDA 12.9 pour les RTX 20, 30 et 40 ; CUDA 13.4 pour les RTX 50) ;
- modèle pour NInfer (61,1 Go) : https://huggingface.co/WaveCut/NemoChonk-Nano-95B-A7B-Preview-MXFP4-NInfer-all ;
- pour comparer, le GGUF pour llama.cpp (53,4 Go) : https://huggingface.co/ggml-org/NemoChonk-Nano-95B-A7B-Preview-GGUF

## Ce que j'ai mesuré

Le détail, avec toutes les commandes : [MESURES.md](MESURES.md).

| Réglage | Écriture (tokens/s) |
| --- | --- |
| llama.cpp b13517, une carte, experts en RAM | 19 à 20 |
| llama.cpp avec une 2060 Super en plus | 20 |
| **NInfer, une carte, experts en RAM** | **34 à 45** |
| NInfer sur les deux cartes | 25 à 29 (plus lent) |
| NInfer avec le MTP | 35 à 41 (aucun gain) |

## Refaire mes mesures

`vitesse.py` envoie les mêmes trois questions à n'importe quel serveur compatible OpenAI et note la vitesse :

```bash
python3 vitesse.py http://127.0.0.1:8302 N1 low 3
```

## Le jeu codé dans Pi

Même consigne pour les deux modèles ([jeu/consigne.txt](jeu/consigne.txt)), même PC, dans Pi :

- `jeu/mistral5-nano/` : fait par Mistral 5 Nano en 11 min 03 ;
- `jeu/qwen4/` : fait par Qwen 4 en 3 min 34.

Ouvre `index.html` dans un navigateur (ajoute `?demo=1` à l'adresse pour le voir voler tout seul).
