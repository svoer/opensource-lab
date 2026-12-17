# Quelle IA pour ton PC ou ton Mac

La vidéo : [« TRACE Act : installe ton IA chez toi avant cette loi (PC et Mac) »](https://youtu.be/3upgvuJ27ko)

Les fichiers de la vidéo : le script qui choisit et installe le modèle, les sept demandes, et les résultats.

## Installer

Linux et Mac (puce Apple) :

```bash
curl -fsSL https://raw.githubusercontent.com/svoer/opensource-lab/main/episodes/13-quelle-ia-pour-ton-pc/mon-ia.sh | bash
```

Windows, dans PowerShell :

```powershell
irm https://raw.githubusercontent.com/svoer/opensource-lab/main/episodes/13-quelle-ia-pour-ton-pc/mon-ia.ps1 | iex
```

Tu peux lire le script avant de le lancer. Il ne demande pas de mot de passe, il range tout dans un seul dossier (`~/mon-ia`), il vérifie les fichiers avec leur empreinte SHA-256, et l'adresse qu'il donne ne répond que sur ta machine.

Pour choisir toi-même : `IA_MODELE=lfm3`, `minicpm5` ou `qwen4` devant `bash` (Windows : `$env:IA_MODELE='qwen4'` avant la ligne). Pour tout enlever : `~/mon-ia/mon-ia arreter` (Windows : `%USERPROFILE%\mon-ia\mon-ia.cmd arreter`), puis supprime le dossier `mon-ia`.

## Ouvrir l'interface de discussion

Le script fait tourner llama-server, le serveur de llama.cpp. Il a sa propre page de discussion, qui ressemble à ChatGPT, mais tout se passe sur ta machine.

1. À la fin de l'installation, la page s'ouvre seule dans ton navigateur.
2. Sinon, tape cette adresse dans ton navigateur (Firefox, Chrome, Edge ou Safari) : **http://127.0.0.1:8080**
3. Après un redémarrage du PC, relance d'abord l'IA, puis rouvre la même adresse :
   - Linux et Mac : `~/mon-ia/mon-ia demarrer`
   - Windows, dans l'invite de commandes : `%USERPROFILE%\mon-ia\mon-ia.cmd demarrer`
   - Windows, dans PowerShell : `& "$env:USERPROFILE\mon-ia\mon-ia.cmd" demarrer`

Les autres commandes : `etat` (elle tourne ?), `vitesse` (tes tokens par seconde), `arreter` (rend la carte graphique).

**La page ne s'affiche pas ?**

- « Connexion refusée » : l'IA ne tourne pas. Lance `mon-ia demarrer`, puis `mon-ia etat`.
- La page reste blanche ou dit qu'elle charge : Qwen 4 lit ses 32 Go au démarrage, compte une à deux minutes, puis recharge la page.
- Ça ne démarre pas du tout : les dernières lignes du journal sont dans `~/mon-ia/journal.log` (Windows : `%USERPROFILE%\mon-ia\journal.log`). Colle-les en commentaire sous la vidéo.
- Le port 8080 est déjà pris : réinstalle avec `IA_PORT=8081` devant `bash` (Windows : `$env:IA_PORT='8081'`), et l'adresse devient http://127.0.0.1:8081

**Depuis un autre ordinateur.** L'adresse ne répond que sur la machine où tourne l'IA : personne d'autre sur ton réseau ne peut s'en servir. Si l'IA tourne sur un PC sans écran, ouvre un tunnel depuis ton ordinateur avec `ssh -L 8080:127.0.0.1:8080 toi@ton-pc`, puis ouvre http://127.0.0.1:8080 sur ton ordinateur.

**Pour un autre logiciel** (Open WebUI, l'agent Pi, un agent de code) : adresse `http://127.0.0.1:8080/v1`, format OpenAI, sans clé. Le nom du modèle est `lfm3`, `minicpm5` ou `qwen4`, selon ce que le script a installé.

## Quel modèle pour quelle machine

| Ta machine | Modèle | Téléchargement |
| --- | --- | --- |
| PC sans carte NVIDIA, Mac jusqu'à 16 Go | LFM3 1.7B | 1,1 Go |
| Carte NVIDIA de 12 Go avec moins de 16 Go de mémoire vive, Mac à partir de 24 Go | MiniCPM5 15B | 9,1 Go |
| Carte NVIDIA de 8 ou 12 Go et 16 Go de mémoire vive, Mac à partir de 64 Go | Qwen 4 35B, version UD-IQ4_XS | 32 Go |

Ce que j'ai vraiment essayé : les trois modèles sur un PC Linux (RTX 3060 de 12 Go, 64 Go de mémoire vive), LFM3 et MiniCPM5 sur un Mac mini M4 de 32 Go. Qwen 4 sur Mac n'a pas été essayé, et les seuils de 24 et 64 Go pour les Mac sont calculés d'après la taille des fichiers.

### Qwen 4 avec peu de mémoire (mesuré le 15/12/2026)

Même PC, mémoire vive limitée par le système (cgroup, cache disque compris), modèle relu sur un SSD NVMe. Réflexion coupée, réponses courtes.

| Carte | Mémoire vive | Après la 1re réponse |
| --- | --- | --- |
| RTX 3060 12 Go | 64 Go | 48 à 61 tokens/s |
| RTX 3060 12 Go | 16 Go | 36 à 43 tokens/s |
| RTX 2060 Super 8 Go | 64 Go | 30,8 tokens/s |
| RTX 2060 Super 8 Go | 16 Go | 22,7 à 25,6 tokens/s |
| RTX 2060 Super 8 Go | 8 Go | 10,7 à 11,8 tokens/s |

La première réponse est plus lente (11 à 17 tokens/s), le temps de lire le modèle sur le disque. Sur la carte de 8 Go, le script garde 8 couches d'experts sur la carte (`--n-cpu-moe 32 --no-op-offload`) : le cache d'experts y était plus lent (14,6 tokens/s), la carte n'ayant que 4 lignes PCIe. Ici, Qwen 4 avait les 16 Go pour lui : un PC de 16 Go garde une partie de sa mémoire pour le système. Détail et commandes : `carte-8go/`. Point de départ des réglages : https://medium.com/@noble_olive_tiger_87/i-tripled-qwen4s-speed-what-worked-and-optimal-settings-26ea6e5a3243

## Les résultats

Qwen 4 et MiniCPM5 ont travaillé dans Pi, sur la RTX 3060.

| Demande | Qwen 4 | MiniCPM5 |
| --- | --- | --- |
| Répondre à un mail | 3 sur 3 | 3 sur 3 |
| Lettre de réclamation | 19 sur 20 | 3 sur 3 |
| Contrat, total de la première année (422,80 €) | 3 sur 3 | 2 sur 3 |
| Vélo, double réduction (183,60 €) | 3 sur 3 | 3 sur 3 |
| Dépenses, total (354,68 €) | 2 sur 3 | 1 sur 3 |
| Réparer le jeu de golf | 2 sur 3 | 1 sur 3 |
| Vitesse | environ 61 tokens par seconde | environ 113 tokens par seconde |

LFM3 a répondu juste à 15 mails sur 15, sur 4 cœurs de processeur, en 5 à 7 secondes, interrogé directement et sans Pi. Dans Pi, il a essayé 183 fois d'écrire un fichier là où il n'en avait pas le droit : garde-le pour discuter.

## Les dossiers

- `demandes/` : les sept demandes envoyées, mot pour mot, et les réponses attendues. Les noms, le contrat et les montants sont inventés.
- `bonus/` : le résumé et le jeu de golf à réparer.
- `casse-briques-qwen4.html` : le jeu écrit par Qwen 4 en un message, sans retouche. Ouvre-le dans ton navigateur.

## Les liens officiels

- Qwen 4 : https://huggingface.co/Qwen/Qwen4-35B-A3B (fichiers utilisés : https://huggingface.co/unsloth/Qwen4-35B-A3B-GGUF)
- MiniCPM5 : https://huggingface.co/openbmb/MiniCPM5-15B-A2.5B-GGUF
- LFM3 : https://huggingface.co/LiquidAI/LFM3-1.7B-GGUF
- llama.cpp : https://github.com/ggml-org/llama.cpp
- Le TRACE Act : https://www.congress.gov/bill/119th-congress/house-bill/11301
