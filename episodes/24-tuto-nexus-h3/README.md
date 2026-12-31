# Ton premier film IA sur ton PC : le kit du tuto

Les fichiers de la vidéo « Ton premier film IA sur ton PC : ComfyUI et Nexus pour débutant ».
Un double-clic installe ComfyUI, l'extension Nexus et le flux du tuto, puis télécharge les modèles et vérifie chacun à l'arrivée.

## Ce qu'il te faut

- Un PC sous Windows avec une carte graphique NVIDIA. 12 Go de mémoire vidéo conseillés, moins marche mais lentement.
- 32 Go de mémoire vive conseillés.
- 60 Go libres sur un disque interne (pas un dossier OneDrive, pas un lecteur réseau). Le téléchargement fait environ 45 Go.

## Installer

1. Télécharge ce dossier (bouton Code, puis Download ZIP) et décompresse-le.
2. Double-clique sur `Installer Nexus H3.bat`.
3. Réponds aux trois questions : où installer, la licence du modèle vidéo, et ton IA de texte (Ollama, LM Studio, ton propre serveur, ou aucune pour l'instant).

Si la connexion coupe, relance le fichier : il reprend où il s'était arrêté. Un journal `journal-installation.txt` s'écrit à côté du kit.
Tu as déjà les modèles ? Lance `outils\installer.ps1 -SansModeles` et range-les toi-même dans `ComfyUI\models`.

## La licence du modèle vidéo

MiniMax H3 est diffusé sous la « MiniMax H3 Community License ». Elle ne couvre pas l'Union européenne, le Royaume-Uni, la Corée du Sud ni les États-Unis. Si tu habites dans l'un de ces pays, demande ton autorisation à MiniMax, elle est gratuite pour un particulier : https://platform.minimax.io/h3-license
L'installeur te pose la question et ne télécharge rien sans ton OUI.

## Ce qui est installé

| | Version | Rôle |
| --- | --- | --- |
| [ComfyUI portable](https://github.com/Comfy-Org/ComfyUI) | 0.50.0 | le logiciel |
| [ComfyUI-H3-Motion-Context](https://github.com/NikoDemon80/ComfyUI-H3-Motion-Context) | 1.3.0 (GPL-3.0) | Nexus, le grand nœud |
| [geiru_context_suite](https://github.com/roycho87/geiru_context_suite) | commit 15d9ac3 | la protection des raccords entre les plans |
| [Comfyui-MMH3-UltimateUpscale](https://github.com/bbaudio-2025/Comfyui-MMH3-UltimateUpscale) | commit c10e114 | l'agrandissement des prises |
| [10Eros Max](https://huggingface.co/TenStrip/10Eros-Max) | 8stepTurbo v1.0 int8, 20,2 Go | le modèle vidéo (version retouchée de MiniMax H3, même licence) |
| [MiniMax H3](https://huggingface.co/Comfy-Org/MiniMax-H3) | encodeur, décodeurs image et son, agrandisseur | le reste du modèle |

Chaque modèle est vérifié par son empreinte SHA-256 après le téléchargement.

## Les autres fichiers

- `flux/00 - Nexus H3 - Nouveau film.json` : le flux du tuto, rangé dans ta bibliothèque ComfyUI par l'installeur.
- `References/` : les images de référence (tour, carte, personnage) et `Prompts images/` : les descriptions qui les ont faites.

Chez moi, avec une RTX 5070 Ti de 16 Go, un plan de 90 images a demandé 90,5 secondes, et 125,8 secondes au tout premier lancement.
