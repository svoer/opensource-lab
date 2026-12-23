# 150 tokens/s sur une RTX 3060 ? Muse Glimmer 1.5 face à Qwen 4

Muse Glimmer 1.5 est un modèle de 30 milliards de paramètres. Avec le moteur Betelgeuse 0.10.1 et le modèle spéculatif DFlash-2, il annonce 150 tokens par seconde sur une RTX 3060. Je l'ai mesuré sur la mienne, face à Qwen 4, avec les mêmes demandes.

Vidéo : chaîne YouTube OPENSOURCE LAB (lien ajouté à la sortie).

## La machine

RTX 3060 12 Go, i9 de dixième génération, 64 Go de RAM. Les tests passent tous par opencode, une demande à la fois, sans retouche du résultat.

- Qwen 4 (35B, version Heretic) : llama.cpp, 200K de contexte.
- Muse Glimmer 1.5 30B INT4 : Betelgeuse 0.10.1, profil agent, 262 144 tokens de contexte, lot de 512, modèle spéculatif DFlash-mix.

Glimmer est déclaré à opencode comme un modèle texte seul : au premier essai de la démo 6, opencode lui a envoyé une capture d'écran et la session s'est arrêtée sur une erreur 500 (« image input is not supported »).

## Les quatre épreuves

| Épreuve | Qwen 4 | Glimmer |
| --- | --- | --- |
| 1 · Français | 18,5 s · 79 tokens/s | 191,9 s · 26 tokens/s |
| 2 · Code (cache LRU, 10 tests) | 64,6 s · 80 tokens/s · 10/10 | 272,9 s · 33 tokens/s |
| 3 · Calcul (contexte sur 12 Go) | 29,9 s · 80 tokens/s | 99,6 s · 29 tokens/s |
| 4 · Agent (vrai bug de pagination) | 52,2 s · 8 tests OK | 165,4 s · 8 tests OK |

Débit : moyenne du moteur pendant la génération (fichiers `mesures/`). Sur les trois premières épreuves, Glimmer tourne entre 26 et 33 tokens par seconde, Qwen 4 autour de 80.

Pourquoi l'écart avec les 150 annoncés : le décodage spéculatif paie sur du code très prévisible (les notes de Betelgeuse donnent 130 à 159 tokens/s dans ce cas, 45 à 62 pour un agent qui réfléchit), et opencode envoie 15 000 à 25 000 tokens de consignes avant chaque question : il faut d'abord les lire.

## Six démos, un fichier HTML chacune

Mêmes demandes pour les deux (dossier `prompts/`), fichier ouvert tel qu'il sort, sans correction.

| Démo | Qwen 4 | Glimmer |
| --- | --- | --- |
| Bac à éléments | 3 min 05 | 16 min 05 |
| Course rétro | 5 min 58 | 14 min 17 |
| Vol spatial | 3 min 08 | 24 min 44 |
| Jeu de tir | 8 min 05 | 16 min 06 |
| Rue au néon | 3 min 27 | 15 min 19 |
| Planète low poly | 3 min 17 | 22 min 46, puis 16 min 44 au deuxième essai |

Total : 27 min pour Qwen 4, 1 h 49 pour Glimmer.

## Cinq scènes en 3D (Three.js, WebGL 2, un seul fichier)

| Scène | Qwen 4 | Glimmer |
| --- | --- | --- |
| Trou noir | 16 min 44 · 48,0 tokens/s | 35 min 12 · 29,6 tokens/s |
| Tempête et phare | 48 min · 69,6 tokens/s | 34 min 50 · 29,0 tokens/s |
| Forêt de nuit | 55 min · 78,5 tokens/s | coupée à 40 min (erreur JS), puis 1 h 46 · 46,6 tokens/s |
| Aurore sur un lac | 5 min 42 · 74,2 tokens/s | coupée à 40 min (erreur JS), puis 1 h 05 · 32,3 tokens/s (la caméra regarde le sol) |
| Fractales | 8 min 34 · 72,9 tokens/s | moteur arrêté (« failed to allocate CUDA0 buffer »), puis 22 min · 32,0 tokens/s (aucune fractale visible) |

## Le contenu du dossier

- `prompts/` : les demandes envoyées, mot pour mot.
- `mesures/` : une mesure par essai (durée, tokens générés, débit du moteur, vérification).

## Sources

- Betelgeuse : https://github.com/Betelgeuse-AI/Betelgeuse
- Muse Glimmer 1.5 au format Betelgeuse : https://huggingface.co/Betelgeuse-AI/Muse-Glimmer-1.5-30B-Betelgeuse-GGUF
- Le test de Thomas Wilde sur une RTX 3060 : https://thomaswildetech.com/software-development/ai-agents/hardware-comparison/muse-glimmer-1-5-30b/
