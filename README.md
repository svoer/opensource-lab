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
| 14 | [Qwen 4 sur une carte 8 Go : de 12 à 38 tokens/s, mes réglages](https://youtu.be/fhqjDRwgNAI) | [14-qwen4-petite-config](episodes/14-qwen4-petite-config/) | l'installation en un clic et les mesures sur une carte de 8 Go |
| 15 | [Mistral 5 sur une RTX 3060 à 320 € : 40 tokens/s, mes réglages](https://youtu.be/GGO3o00cTaE) | [15-mistral5-nano](episodes/15-mistral5-nano/) | les scripts Windows et Linux, le moteur NInfer et toutes les mesures |
| 16 | [Votre site est-il piratable ? J'ai testé le mien avec ARTEX](https://youtu.be/MZUyYYxR4h0) | [16-artex-securite](episodes/16-artex-securite/) | la méthode, les deux missions, les résultats chiffrés et les précautions (sans outil ni détail des failles) |
| 17 | [150 tokens/s sur une RTX 3060 ? Ce LLM de 30B défie Qwen4 !](https://youtu.be/0DqxR_xnRvc) | [17-glimmer-3060](episodes/17-glimmer-3060/) | les résultats du duel Muse Glimmer 1.5 contre Qwen 4, les demandes envoyées mot pour mot et les mesures de chaque essai |
| 18 | [Cette IA de 4,4 Go code en 3D sur ma vieille RTX 2060 Super](https://youtu.be/1IerO8d5xik) | [18-dory-2060](episodes/18-dory-2060/) | les fiches (skills) données à Dory 2.0, les demandes mot pour mot et les cinq scènes 3D à ouvrir chez vous |
| 19 | [IA locale : équipe-toi avant de devoir louer ta carte](https://youtu.be/9-p4mSyflkk) | [19-louer-ou-posseder](episodes/19-louer-ou-posseder/) | quels modèles copier chez toi, où les trouver et quelle carte d'occasion regarder |
| 20 | [26 milliards de paramètres sur une carte de 8 Go : ça vaut quoi ?](https://youtu.be/opyiu0iHCes) | [20-neutrino2-2060](episodes/20-neutrino2-2060/) | les fiches, les plans mot pour mot et les scènes 3D codées par Neutrino-2, avec ses réponses et celles de Qwen 4 |
| 21 | [Qwen 4 débridé (Heretic v3) à 164 tokens/s sur une RTX 3060](https://youtu.be/5CvNIfOfqtE) | [21-qwen4-rapide-3060](episodes/21-qwen4-rapide-3060/) | l'installation de Qwen 4 avec Strata et le MTP sous Windows et Linux, les trois réglages et les mesures |
| 22 | [N'achète pas de carte graphique : 32 Go gratuits pour ton IA](https://youtu.be/PpCKPGDITbI) | [22-kaggle-32go](episodes/22-kaggle-32go/) | le notebook Kaggle pour Qwen 4 ou Muse Glimmer sur deux cartes T4, et les lanceurs Windows et Mac pour OpenCode et Pi |
| 23 | [Carte graphique de 8 Go : l'IA gratuite que je te conseille](https://youtu.be/_8ZkoCU-lz4) | [23-petites-ia-8go](episodes/23-petites-ia-8go/) | Marlin-4B, Qwen3.5-4B et Gemma 4 E4B sur une RTX 2060 SUPER : réglages, mesures, recettes 3D et neuf scènes à ouvrir chez toi |

Hors série, sans dossier : [J'ai cloné mon visage et ma voix avec une IA locale (sans caméra, sur mon PC)](https://youtu.be/YBPsf3WLYgY).

Chaque dossier de vidéo garde les réponses brutes du modèle, pour comparer avec les tiennes.
