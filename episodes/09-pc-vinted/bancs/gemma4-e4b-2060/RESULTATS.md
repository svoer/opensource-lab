# Gemma 4 E4B sur la RTX 2060 SUPER 8 Go (PC Vinted) · 08/12/2026

Même protocole que `benchmarks/qwen4-3060/` (`bench2.py` copié, seul le nom du modèle change, variable `MODEL`).
Modèle mesuré : celui qui tourne en permanence sur la 2060, `Huihui-gemma-4-E4B-it-qat-q4_0-unquantized-abliterated-Q4_K.gguf`
(version débridée de Gemma 4 E4B, fichier de 5,3 Go ; le Gemma officiel fait 5,2 Go, même architecture), llama.cpp b12894,
`--ctx-size 65536 --parallel 2 --n-gpu-layers 99` : tout le modèle est dans la carte, **2 emplacements** de 32 768 tokens.
Mesuré par llama-swap, sans toucher à Qwen 4 sur la 3060.

## Requêtes courtes · 1, 2 et 4 personnes (5 lots par niveau, ordre alterné)

| Personnes | Débit total, tok/s (médiane [min-max]) | Par personne, attente comprise | Vitesse d'écriture pure |
| ---: | ---: | ---: | ---: |
| 1 | 78,0 [76,8-79,0] | 78,0 | 79,6 |
| 2 | 129,5 [127,7-131,3] | 64,9 | 66,3 |
| 4 | 129,4 [128,0-130,7] | 48,4 | 66,1 |

À quatre, le total ne monte plus : il n'y a que 2 emplacements, les deux autres attendent. Aucune erreur.

## Texte long · 23 000 mots = 25 899 tokens (la limite d'un emplacement est 32 768)

| Essai | Premier token | Lecture | Écriture | Réponse |
| --- | ---: | ---: | ---: | --- |
| À froid | 9,5 s | 2 753 tok/s | 65,2 tok/s (59 tokens) | bon code |
| En cache | 0,13 s | — | 65,3 tok/s | bon code |
| En cache, réponse longue (1 024 tokens) | 0,16 s | — | **64,1 tok/s** | bon code |

Fichiers : `mesures/court-1-2-4.jsonl`, `mesures/long-1x30k*.jsonl`.

## Comparaison sur le même PC

| Modèle, carte | Fichier | Seul | Total à 4 | Écriture avec un long texte |
| --- | ---: | ---: | ---: | ---: |
| Qwen 4 35B-A3B, RTX 3060 12 Go | 32 Go | 51,0 | 85,9 | 47,7 (91 000 tokens) |
| Inkling 2 Mini SQ-10, RTX 3060 12 Go (24/11) | — | 50,8 | 92,4 | 7 (105 000 tokens) |
| Gemma 4 E4B débridé, RTX 2060 SUPER 8 Go | 5,3 Go | 79,6 | 129,4 | 64,1 (26 000 tokens, limite 32 768) |

Vitesses d'écriture pure (llama.cpp) pour une personne seule. La qualité des réponses n'est pas comparée ici.
