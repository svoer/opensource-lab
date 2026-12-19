# Mesures brutes · Mistral 5 Nano sur mon PC (banc du 19/12/2026)

Toutes les mesures de la vidéo viennent d'ici. Heures en UTC.

## Machine

Le PC : i9-10900F (10 cœurs), 62 Go DDR4 2 933 MT/s, RTX 3060 12 Go (device 0) + RTX 2060 SUPER 8 Go (device 1),
Ubuntu 24.04, pilote 595.112.07 (CUDA 13.2). Fichiers sur un disque dur de 2,7 To : lecture ≈ 153 Mio/s).
Rien d'autre ne tournait sur les cartes pendant le banc.

## Téléchargements (19/12, 15:31 → 15:49)

| Fichier | Octets | Empreinte SHA-256 vs Hugging Face |
| --- | --- | --- |
| `NemoChonk-Nano-95B-A7B-Preview-MXFP4.gguf` (ggml-org) | 53 382 640 032 | OK (`ddd9c24d…6347`) |
| `NemoChonk-Nano-95B-A7B-Preview-MXFP4-ninferall-v4.ninfer` (WaveCut) | 61 109 582 336 | `338618b4…4792`, identique (OK) |

Débit : ≈ 110 Mo/s au total pour les deux en parallèle ; le GGUF seul ≈ 100 Mo/s (12,5 Go en 2 min).

Moteurs : llama.cpp **b13517** (binaires officiels ubuntu-cuda-12.8, compilés le 19/12 ; support NemoChonk = PR #35028
fusionnée le 17/12, MTP = #35052 le 18/12). NInfer-all **2026-12-19.9** (linux-x64-cuda12.9-sm60-89, SHA256 OK).

## Architecture (fiche officielle)

72 sous-couches (`hybrid_layer_pattern`) : 28 avec experts (E), 32 d'attention linéaire GDP (M), 8 d'attention (*),
4 denses (-). 512 experts routés + 1 partagé, 10 par token. Le GGUF ggml-org les range en 40 blocs (dont 28 à experts).

## Vitesse (contexte 32 768, `reasoning_effort` low, prompts de `vitesse.py`)

Écriture = tokens comptés par le serveur (`usage.completion_tokens`, réflexion comprise) ÷ temps depuis le 1er token.

| Config | Commande (essentiel) | P1 court | P2 code (1 500 tok) | P3 long : lecture 22 414 tok | P3 écriture |
| --- | --- | --- | --- | --- | --- |
| L1 | llama.cpp, 3060 seule, `-ngl 999 -fa on --jinja --n-cpu-moe 999 -t 10` | 19,29 (1 passe) | 16,44 (4 000 tok, 1 passe) | 373 s | 19,42 |
| L2 | llama.cpp, 3060 + 2060 S, `-ts 12,7 --n-cpu-moe 52 -t 10` | 20,6 / 20,7 / 20,51 | 20,41 / 20,4 / 20,32 | 197,5 s | 19,98 |
| N1 | NInfer, 3060 seule, `--device 0 --expert-residency host --max-context 32768` | 39,26 / 44,63 / 37,39 | 39,27 / 40,42 / 40,62 | 22,2 s | 34,07 |
| N2 | NInfer, 3060 + 2060 S, `--devices 0,1 --tensor-parallel --expert-residency host --max-context 32768` | 24,58 / 29,17 / 27,14 | 27,45 / 27,83 / 28,72 | 20,0 s | 26,16 |
| N3 | NInfer, 3060 seule, N1 + `--spec mtp --draft-tokens 2` | 40,25 / 38,4 / 35,05 | 40,36 / 41,23 / 40,33 | 21,8 s | 36,83 |

Remarques :
- L2 : `--n-cpu-moe 52` ≥ 40 blocs, donc **aucun expert sur les cartes** (seulement le tronc) : réglage à reprendre.
- N1 : démarrage ≈ 6 min (16:31:48 → 16:37:50), surtout la lecture des 53,8 Gio depuis le disque dur (153 Mio/s).
  Au repos : 3060 = 11 395 Mio, RAM utilisée 59 Go sur 62 (experts épinglés + 8 Gio de KV hôte par défaut).
  Journal : `device profile nvidia-geforce-rtx-3060-sm86` intégré (pas de calibration).
- Les réponses commencent par un raisonnement en anglais même en `low` (« I should respond in French… »).

- N2 : journal « expert parallelism, routed experts by device 0-359, 360-511 », cache d'experts 6 992 Mio ; 3060 = 11 403 Mio,
  2060 S = 7 236 Mio. **Plus lent que la 3060 seule** (≈ 28 contre ≈ 40 tok/s). Démarrage 7 min 47 s (poids lus à 127 Mio/s).
- N3 : MTP sans gain mesurable en écriture (≈ 40, comme N1). Démarrage 2 min 38 s (fichier copié sur le SSD NVMe).
- **Réglage retenu : N1** (NInfer, une seule carte, experts en RAM).

## Épreuve Pi · jeu « Course dans la nébuleuse » (19/12/2026, 17:26 → 17:37 UTC)

Config NPI : NInfer sur la 3060 seule, `--device 0 --expert-residency host --max-context 65536`, Pi (outils read, edit, write), effort medium.
Consigne : `jeu/consigne.txt`.

| Requête | Tokens écrits | Durée | Vitesse d'écriture (serveur) |
| --- | --- | --- | --- |
| req#3 (réflexion + écriture d'index.html) | 22 729 | 9 min 15,7 s | 41,4 tok/s |
| req#4 (correction) | 2 183 | 54,6 s | — |
| req#5 | 69 | 4,8 s | 38,9 tok/s |
| req#6 (fin, « stop token ») | 1 908 | 47,9 s | 42 tok/s |

- Durée totale, du lancement de la consigne (req#3 17:26:08) à l'arrêt seul (req#6 17:37:11) : **11 min 03 s**. Environ **26 900 tokens** écrits.
- Fichier : `jeu/mistral5-nano/index.html`, 191 lignes, 21 524 octets.
- Filmé en `?demo=1` (horloge simulée, 20 s) : **aucune erreur JavaScript**.
- À l'œil : nébuleuse, soleil, planète à anneaux, vaisseau à deux réacteurs avec traînée, anneaux sarcelle, astéroïdes ; le score monte (300 → 700). La caméra suit le vaisseau d'assez loin, il sort parfois du centre.

## Prix d'occasion (Leboncoin, relevé le 19/12/2026 vers 17:50 UTC)

Recherche « carte graphique rtx 3060 12go », France entière : annonces de vente entre **320 €** et 550 € (390, 350, 400, 550, 320…). (Une annonce à 200 € est une recherche d'acheteur, écartée.)

## Duel · même consigne, même machine, Qwen 4 de production (19/12/2026, 17:42 → 17:46 UTC)

Qwen 4 35B A3B (IQ4_XS), même PC, même Pi 1.10.0 (aucun skill, effort medium, contexte 65 536) : seul le modèle change. Consigne identique (`jeu/consigne.txt`).

- Consigne envoyée 17:42:38 ; fichier écrit 17:45:53 (requête de 17 223 tokens en 194 s, **89,2 tok/s**) ; deux requêtes de fin (127 et 634 tokens, 79,8 et 80,3 tok/s) ; arrêt seul à 17:46:12 → **3 min 34 s**, environ **18 000 tokens**.
- Fichier : `jeu/qwen4/index.html`, 381 lignes, 14 633 octets. Filmé en `?demo=1` (20 s) : **aucune erreur JavaScript**.
- À l'œil : nébuleuse, soleil, planète à anneaux, vaisseau, anneaux, astéroïdes, score qui monte (19 → 84). **Défaut : en mode démo l'écran de départ (titre + « Appuie sur Espace pour décoller ») reste affiché par-dessus toute la partie** ; scène plus sombre, anneaux petits.
- Les autres requêtes du journal entre 17:41 et 17:42 viennent d'autres clients du serveur (routines), pas de Pi.

| | Mistral 5 Nano (NInfer, 3060) | Qwen 4 (Strata, 3060) |
| --- | --- | --- |
| Temps jusqu'à l'arrêt seul | 11 min 03 s | 3 min 34 s |
| Tokens écrits (environ) | 26 900 | 18 000 |
| Vitesse d'écriture | 41-42 tok/s | 80-89 tok/s |
| Lignes | 191 | 381 |
| Erreurs JS | 0 | 0 |
| À l'œil | complet, lumineux, aucun texte parasite | écran de départ resté affiché en démo |
