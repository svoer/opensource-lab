# Qwen 4 35B-A3B sur la RTX 3060 12 Go (PC Vinted) · 08/12/2026

Même protocole que `benchmarks/inkling-sq10/` (`bench2.py` copié, seul le modèle change ; options `TAIL` et `MAXTOK` ajoutées pour l'essai d'écriture longue).(llama-server b12977, `Qwen4-35B-A3B-UD-IQ4_XS`, `--parallel 4 --kv-unified --ctx-size 131072 --cpu-moe --moe-cache-mib 5411`). Débits comptés raisonnement compris.

## Requêtes courtes · 1, 2 et 4 personnes (5 lots par niveau, ordre alterné)

| Personnes | Débit total, tok/s (médiane [min-max]) | Par personne, attente comprise | Vitesse d'écriture pure (llama.cpp) |
| ---: | ---: | ---: | ---: |
| 1 | 45,5 [41,7-49,4] | 45,5 | 51,0 |
| 2 | 63,3 [57,8-68,1] | 31,8 | 36,3 |
| 4 | **85,9** [83,0-90,6] | **21,5** | 25,1 |

À quatre, le PC sort 1,9 fois plus au total ; chacun garde 47 % de la vitesse d'une personne seule. Aucune erreur. Avec 192 tokens au plus, le raisonnement de Qwen 4 consomme souvent tout le budget avant le mot-clé demandé : ce lot mesure le débit, pas la réponse.

Fichier : [mesures/court-1-2-4.jsonl](mesures/court-1-2-4.jsonl)

## Texte long · 74 000 mots = 90 843 tokens

| Essai | Premier token | Lecture | Écriture | Réponse |
| --- | ---: | ---: | ---: | --- |
| À froid | 161,6 s (2 min 42) | 563 tok/s | 34,7 tok/s sur 22 tokens seulement | bon code |
| Même texte en cache | 0,19 s | — | 43,0 tok/s sur 22 tokens | bon code |
| En cache, réponse longue (1 024 tokens) | 1,55 s | — | **47,7 tok/s** | bon code |

À comparer avec Inkling 2 Mini SQ-10 sur la même carte : 7 tok/s en écriture avec 105 000 tokens. Qwen 4 garde presque sa vitesse (47,7 contre 51,0 avec un texte court).

Fichiers : [long-1x105k](mesures/long-1x105k.jsonl) · [cache](mesures/long-1x105k-cache.jsonl) · [écriture longue](mesures/long-1x105k-ecriture.jsonl)

## Place en mémoire

Fichiers du modèle : 32 036 540 704 octets (32 Go). Carte : 11 742 Mio occupés sur 12 288. Processus du serveur : 33,0 Go de RAM (VmRSS). Les experts du modèle restent dans la RAM (`--cpu-moe`), la carte en garde 5,4 Go en cache (`--moe-cache-mib 5411`).
