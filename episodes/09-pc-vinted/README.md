# 09 · Mon PC Vinted à 720 € fait tourner une IA chez moi

La vidéo : [« PC Vinted + RTX 3060 : l'IA chez moi, sans abonnement »](https://youtu.be/LcMibfYQiQo)

Les fichiers de la vidéo : les bancs de vitesse, les consignes envoyées mot pour mot, les jeux écrits par Qwen 4 et les scripts pour refaire les mesures chez toi.
Toutes les mesures ont été faites le 08/12/2026, sur ce PC.

## Le PC

- Acheté d'occasion sur Vinted : 685 €, 720 € avec les frais.
- Processeur Intel i9-10900F, 64 Go de mémoire vive (4 × 16 Go), carte graphique RTX 3060 12 Go, SSD 500 Go, disque 3 To.
- Ajout : une vieille RTX 2060 SUPER 8 Go, qui fait tourner un petit modèle (Gemma 4 E4B) en permanence.
- Système : Ubuntu.

## Ce que je regarde dans une annonce

1. La mémoire de la carte graphique : ici 12 Go. Ce chiffre compte plus que le nom de la carte.
2. La mémoire vive : avec 64 Go, la partie du modèle qui ne tient pas dans la carte attend dans le PC.
3. Une capture de l'écran « À propos » de Windows, demandée au vendeur : processeur, mémoire et carte graphique, sans le croire sur parole.
4. Une photo de l'intérieur : la carte graphique, les barrettes de mémoire, le ventilateur du processeur.
5. Une question sur l'entretien (ici : pâte thermique du processeur changée il y a moins d'un an).
6. Payer par la plateforme, jamais en dehors, pour garder la protection en cas de problème.

## Installer Qwen 4

Le script le plus récent est celui de l'épisode 13 ([episodes/13-quelle-ia-pour-ton-pc](../13-quelle-ia-pour-ton-pc/)) : il choisit le modèle selon ta machine et fait tourner Qwen 4 aussi sur une carte de 8 Go avec 16 Go de mémoire vive. Ce PC a été installé avec celui de l'épisode 05, en une seule ligne dans un terminal :

```
curl -fsSL https://raw.githubusercontent.com/svoer/opensource-lab/main/episodes/05-qwen4-en-1-clic/qwen4.sh | bash
```

Il regarde ta carte et ta mémoire, télécharge le modèle, vérifie les fichiers et choisit les réglages. Sur ce PC, il a lancé
llama-server (llama.cpp b12977) avec le modèle `Qwen4-35B-A3B-UD-IQ4_XS` et ces réglages :

| Réglage | Ce qu'il fait |
| --- | --- |
| `--cpu-moe --moe-cache-mib 5411` | les parties du modèle qui servent le moins restent dans la mémoire vive ; la carte garde 5,4 Go pour celles qui servent le plus |
| `--ctx-size 131072` | il lit jusqu'à 131 000 tokens d'un coup |
| `--parallel 4 --kv-unified` | quatre emplacements : quatre personnes peuvent s'en servir en même temps |

Pour discuter avec lui, le plus simple : la page de discussion de llama.cpp, sur **http://127.0.0.1:8080** dans ton navigateur, une fois Qwen 4 lancé. Pour plus d'options : Open WebUI, une page qui ressemble à ChatGPT mais qui tourne chez toi.

## Les vitesses mesurées

Détails, conditions et mesures brutes : [bancs/qwen4-3060](bancs/qwen4-3060/RESULTATS.md) et [bancs/gemma4-e4b-2060](bancs/gemma4-e4b-2060/RESULTATS.md).

| Modèle, carte | Seul | Total à 4 personnes | Écriture avec un long texte |
| --- | ---: | ---: | ---: |
| Qwen 4 35B-A3B, RTX 3060 12 Go | 51,0 tok/s | 85,9 tok/s | 47,7 tok/s (91 000 tokens) |
| Gemma 4 E4B, RTX 2060 SUPER 8 Go | 79,6 tok/s | 129,4 tok/s | 64,1 tok/s (26 000 tokens) |

Texte de 90 843 tokens : lu en 2 min 42 (563 tokens par seconde) ; la deuxième fois, déjà en mémoire, première réponse en 0,19 s.

Gemma mesuré ici est une version débridée de Gemma 4 E4B (`Huihui-gemma-4-E4B-it-qat-q4_0-unquantized-abliterated-Q4_K.gguf`, 5,3 Go ;
même architecture que le Gemma officiel), réglée avec 2 emplacements de 32 768 tokens.

Refaire le banc chez toi (remplace l'adresse par celle de ton serveur) :

```
python3 -u bancs/qwen4-3060/bench2.py http://127.0.0.1:8080 short
python3 -u bancs/qwen4-3060/bench2.py http://127.0.0.1:8080 ctx 1 74000
```

## Le mini-golf écrit en direct

- [consigne.txt](mini-golf/consigne.txt) : la demande, mot pour mot.
- [minigolf-premier-jet.html](mini-golf/minigolf-premier-jet.html) : la première version, 16 998 tokens en 359,5 s (47,3 tok/s), 601 lignes. Le trou 1 était impossible.
- [correction-1.txt](mini-golf/correction-1.txt) : le message de correction.
- [minigolf-corrige.html](mini-golf/minigolf-corrige.html) : la version jouée dans la vidéo, 11 991 tokens en 289 s, 612 lignes.
- [generer.py](mini-golf/generer.py) : le script qui envoie la consigne et horodate chaque morceau de la réponse.

Ouvre le fichier HTML dans ton navigateur pour jouer (three.js se charge depuis internet).

## Quatre questions en même temps

[quatre.py](quatre-en-meme-temps/quatre.py) envoie quatre questions à la même seconde et horodate chaque réponse.
Premier mot affiché après 6,7 s, 10,6 s, 35,5 s et 65,6 s (Qwen 4 réfléchit avant d'écrire) ; les quatre réponses finies en 1 min 33 au plus.

```
python3 -u quatre-en-meme-temps/quatre.py http://127.0.0.1:8080 sortie.jsonl
```

## Gemma sur de petits programmes

- [consigne-minuteur.txt](gemma-petits-programmes/consigne-minuteur.txt) → [minuteur-gemma.html](gemma-petits-programmes/minuteur-gemma.html) : un minuteur de cuisine en 38 s, qui marche du premier coup.
- [consigne-photos.txt](gemma-petits-programmes/consigne-photos.txt) → [photos-gemma.py](gemma-petits-programmes/photos-gemma.py) : un script qui renomme les photos avec leur date, en 27 s (il prend la date du fichier, pas la date de prise de vue).
- [demander.py](gemma-petits-programmes/demander.py) : le script qui envoie une consigne et mesure le temps.

## Liens

- Le modèle officiel Qwen 4 35B-A3B : https://huggingface.co/Qwen/Qwen4-35B-A3B
- La vidéo de l'installation de Qwen 4 en un clic : https://youtu.be/uHEq6xIOV_4
- llama.cpp : https://github.com/ggml-org/llama.cpp
