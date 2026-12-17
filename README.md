# OPENSOURCE LAB

Les fichiers de la chaîne YouTube **[OPENSOURCE LAB](https://www.youtube.com/@opensource-lab)** : logiciels libres, IA locale et auto-hébergement, installés chez soi, expliqués et testés pour de vrai.

Tout ce qui sert dans les vidéos est ici, en libre accès : scripts d'installation, réglages, fichiers de test, bancs de mesure et résultats bruts. Le but est que tu puisses refaire chaque test chez toi et comparer.

## Organisation du dépôt

| Dossier | Contenu |
| --- | --- |
| [bancs/](bancs/) | Les bancs de test réutilisables d'une vidéo à l'autre |
| [episodes/](episodes/) | Un dossier par vidéo : fichiers, réglages et résultats bruts |

## Les bancs de test

| Banc | Ce qu'il mesure | Passé dans |
| --- | --- | --- |
| [La journée](bancs/la-journee/) | 8 tâches de tous les jours, des mails au vrai bug, passées par l'agent Pi, avec des corrigés préparés à l'avance | épisode 1 (Inkling 2 Mini) |
| [La grille du Lab](bancs/grille-du-lab/) | 24 questions sur 2 niveaux, corrigées automatiquement | épisode 1 (Inkling 2 Mini) |
| [La mesure de débit](bancs/mesure-debit/) | tokens par seconde à 1, 2 et 4 personnes en même temps | épisodes 1 et 9 |

Depuis l'épisode 5, chaque vidéo part d'une vraie tâche (installer, coder un jeu, faire ses corvées, choisir un modèle) : ses consignes, ses mesures et ses résultats sont dans son dossier d'épisode, pas dans un banc commun.

Chaque banc se passe sur la machine où tourne ton modèle, derrière une API compatible OpenAI (llama.cpp, LM Studio, Ollama…). Tous les documents de test sont inventés.

## Les vidéos

| # | Vidéo | Fichiers | Sujet et machine |
| --- | --- | --- | --- |
| 1 | [Inkling 2 Mini en local : test complet sur RTX 3060 (6 épreuves sur 8)](https://youtu.be/LWlXptHarPE) | [01-inkling-2-mini](episodes/01-inkling-2-mini/) | Inkling 2 Mini SQ-10 sur RTX 3060 12 Go : 6 épreuves sur 8, 22/24 à la grille |
| 2 | [Ponytail : mon IA locale code 2 fois plus vite (pas toujours)](https://youtu.be/UpFUMmik624) | [02-ponytail](episodes/02-ponytail/) | Ponytail dans l'agent Pi, Qwen 3.8 Flash sur RTX 3060 : −60 % et −54 % de tokens générés |
| 3 | [IA locale : tu attends peut-être 2 fois trop longtemps (et ce n'est pas le modèle)](https://youtu.be/bFfme-KwVWY) | [03-harness](episodes/03-harness/) | 4 harness, Qwen 3.8 Flash sur RTX 3060 : Pi 20/20 en 2 min 11 en moyenne |
| 4 | [Inkling 2 Mini en 3,5 bits sur 12 Go : j'ai testé, je garde l'ancien](https://youtu.be/4lRI3c9RrU0) | [04-inkling-35-bits](episodes/04-inkling-35-bits/) | SQ-10 contre GSQ 3,5 bits sur RTX 3060 : 39 contre 31 tok/s |
| 5 | [Qwen 4 en local sur une carte 12 Go : installation en 1 clic](https://youtu.be/uHEq6xIOV_4) | [05-qwen4-en-1-clic](episodes/05-qwen4-en-1-clic/) | l'installateur Linux et Windows, ce que Qwen 4 a codé, les mesures |
| 6 | [Qwen 4 m'a fait ce jeu en 3 heures, et il fait mes corvées](https://youtu.be/xSo8u_mcciE) | [06-une-journee-avec-mon-ia](episodes/06-une-journee-avec-mon-ia/) | mails, factures, contrat, dépenses et un jeu, avec Qwen 4 et l'agent Pi |
| 7 | [10 logiciels gratuits pour remplacer Photoshop, Canva, ChatGPT](https://youtu.be/kBgXEt4D1r4) | [07-abonnements-gratuits](episodes/07-abonnements-gratuits/) | un tuto par logiciel, testé sur Mac mini M4 et sur Linux |
| 8 | [Linux et Doom dans un onglet : 12 projets open source à essayer](https://youtu.be/CJQdiZgfFo0) | [08-12-projets](episodes/08-12-projets/) | un tuto par projet, testé sur Mac mini M4 |
| 9 | [PC Vinted + RTX 3060 : l'IA chez moi, sans abonnement](https://youtu.be/LcMibfYQiQo) | [09-pc-vinted](episodes/09-pc-vinted/) | PC d'occasion à 720 € : bancs de vitesse, jeux écrits par Qwen 4 |
| 10 | pas encore en ligne | [10-ce-que-calcule-mon-ia](episodes/10-ce-que-calcule-mon-ia/) | ce que Qwen 4 calcule couche par couche (logit lens) |
| 11 | [Qwen, DeepSeek : une loi veut ton nom avant de télécharger](https://youtu.be/htFRyiosBJU) | [11-loi-trace-act](episodes/11-loi-trace-act/) | le texte du TRACE Act (H.R. 11301) et ce qu'il dit |
| 12 | [Qwen 4 me code un jeu spatial en 3D, sur ma carte de 12 Go](https://youtu.be/BxTd2ijEvgY) | [12-jeu-spatial](episodes/12-jeu-spatial/) | le jeu Godot, les modèles 3D et toutes les consignes |
| 13 | [TRACE Act : installe ton IA chez toi avant cette loi (PC et Mac)](https://youtu.be/3upgvuJ27ko) | [13-quelle-ia-pour-ton-pc](episodes/13-quelle-ia-pour-ton-pc/) | le script qui choisit et installe le bon modèle selon ta machine |

Hors série, sans dossier : [J'ai cloné mon visage et ma voix avec une IA locale (sans caméra, sur mon PC)](https://youtu.be/YBPsf3WLYgY).

Chaque dossier de vidéo garde les réponses brutes du modèle, pour comparer avec les tiennes.
