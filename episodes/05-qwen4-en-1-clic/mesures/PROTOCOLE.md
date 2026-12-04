# Banc Qwen4-35B-A3B sur RTX 3060 12 Go · protocole (04/12/2026)

But : une vidéo qui aide. On cherche **le réglage qui marche sur une carte 12 Go** et on montre ce que le modèle code avec.
Ce n'est plus un duel : un seul modèle, plusieurs réglages.

## Machine

la machine de test : RTX 3060 12 Go (carte 0, seule utilisée), i9-10900F, 62 Go de mémoire vive, disque NVMe. La RTX 2060 Super
(carte 1) n'est pas utilisée. Strata est arrêté pendant le banc (accord de Sébastien du 04/12), relancé après.

## Fichiers (sources de confiance seulement)

| Fichier | Taille | SHA-256 officiel (Hugging Face) |
| --- | --- | --- |
| `unsloth/Qwen4-35B-A3B-GGUF` · `UD-IQ4_XS/…-00001-of-00002.gguf` (le modèle) | 20 516 282 464 o | `513d029c…b813120c` |
| `…-00002-of-00002.gguf` (la table engram, reste sur le disque) | 11 520 258 240 o | `419b9385…808dc4b4` |
| `MTP/mtp-Qwen4-35B-A3B-Q8_0.gguf` | 2 006 805 984 o | `397b01d2…3b571f89` |

Empreintes complètes : `resultats/sha256.txt`. Moteur : llama.cpp **b12977** (binaire officiel `ubuntu-cuda-12.8-x64`,
version affichée 1.1.1-dev). Modèle officiel : https://huggingface.co/Qwen/Qwen4-35B-A3B (Apache 2.0).

Pourquoi UD-IQ4_XS : c'est le 4 bits qu'Unsloth conseille pour démarrer (carte 24 Go). Sur 12 Go il ne tient pas en
entier sur la carte : les experts vont en mémoire vive. Le guide d'Unsloth ne donne aucun conseil ni aucun chiffre pour
12 Go ; c'est ce que ce banc mesure.

## Partie 1 · les réglages (`servir.sh`, `mesure.py`)

Même fichier, même échantillonnage (carte du modèle, mode réflexion : temp 1,0, top-p 0,95, top-k 20, min-p 0),
table engram sur le disque (`--load-mode mmap --lazy-mode on -ot per_layer_token_embd=CPU`), 1 requête à la fois.

| Réglage | Ce qui change |
| --- | --- |
| `fit` | la commande d'Unsloth telle quelle : llama.cpp répartit tout seul |
| `base` | `--n-gpu-layers 99 --cpu-moe` : experts en mémoire vive, le reste sur la carte |
| `cache` | `base` + `--moe-cache-mib N` : les experts les plus utilisés gardés sur la carte |
| `cache-mtp` | `cache` + `--spec-type draft-mtp --spec-draft-n-max 2` |
| `mtp` | `base` + MTP, sans cache |

Pour chaque réglage : mémoire vidéo utilisée une fois chargé, puis `mesure.py` (3 demandes, 3 tours, débit = tokens de
sortie / temps entre le premier fragment et la fin). Mesures brutes : `resultats/vitesse.jsonl`, commandes exactes :
`resultats/commandes.txt`. Un réglage qui ne démarre pas est noté tel quel, avec son message d'erreur.

## Partie 2 · ce qu'il code (`lancer.py`)

Avec le réglage retenu, contexte le plus grand qui tient. Agent Pi, config isolée `~/pi-qwen4`, réflexion `high`
(niveau par défaut de Qwen 4 ; `medium` n'existe pas), 32 768 tokens par réponse, 20 minutes au plus, un tour de
correction permis. Trois épreuves, prompts inchangés depuis le banc Caveling (`prompts/`) : **bac à matières**, Tetris,
phare. Vérification : capture filmée, erreurs de console, Tetris testé touche par touche (`tools/test_touches.cjs`).

## Règles

- Aucun chiffre dit ou affiché qui ne soit pas dans `resultats/`. Les chiffres d'Unsloth ou de Qwen sont cités comme
  les leurs, avec leurs conditions.
- Ce qui ne marche pas est dit en une phrase, sans en faire le sujet.
