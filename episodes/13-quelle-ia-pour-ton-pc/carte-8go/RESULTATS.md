# Qwen 4 sur la RTX 2060 SUPER 8 Go seule (15/12/2026)

Modèle : Qwen4-35B-A3B abliterated UD-IQ4_XS (même architecture que l'officiel). llama.cpp b12977, carte branchée en PCIe 3.0 x4.
i9-10900F, 62 Go de RAM. Contexte 32 768, KV q8_0, `-ot per_layer_token_embd=CPU`, réflexion coupée. Débit = timings de llama-server.
Brut : vitesse.jsonl, vram.txt, lecture.txt, double.txt, commandes.txt.

| Réglage | VRAM (Mio) | Écriture, médiane tok/s |
| --- | --- | --- |
| --cpu-moe | 2908 | 25,4 |
| --cpu-moe --moe-cache-mib 2048 | 4958 | 14,6 |
| … 2560 | 5470 | 16,8 |
| … 3072 | 5982 | 19,3 |
| … 3584 | 6494 | 20,9 |
| --n-cpu-moe 36 | 4572 | 26,8 |
| --n-cpu-moe 34 | 5404 | 29,8 |
| **--n-cpu-moe 32 (retenu)** | **6236** | **30,8** |
| --n-cpu-moe 31 | 6652 | 31,0 (gain nul, trop près du bord) |

Le cache d'experts (réglage de Valerio Di Napoli, RTX 5070) ralentit ici : la 2060 n'a que 4 lignes PCIe.
Lecture d'une demande de 5 662 tokens (n-cpu-moe 32) : 152 tok/s, et 236 tok/s avec `--no-op-offload`.
Une demande de 14 000 tokens n'avait pas fini sa lecture en 35 min sans `--no-op-offload` (arrêtée).

Deux cartes ensemble (3060 : réglage de lancer-ablit.sh, cache 5411, sans vision ; 2060 : n-cpu-moe 32 --no-op-offload), même demande en parallèle :
3060 seule 48,0-48,8 tok/s ; ensemble 3060 38,9-39,2 et 2060 27,5-27,9 tok/s.

## Mémoire vive limitée (15/12/2026, l'après-midi)
Limite posée par cgroup (`systemd-run --scope -p MemoryMax=… -p MemorySwapMax=0`, cache disque compris), caches vidés avant chaque essai.
Vérifié dans le cgroup : pic à 16 384 Mio pour 16 Go, 8 192 Mio pour 8 Go. Le reste du modèle est relu sur le SSD NVMe (Crucial P2).
Brut : ram16.txt, verif16.txt.

| Carte, mémoire vive | 1re réponse | Réponses suivantes |
| --- | --- | --- |
| 2060 Super 8 Go, 16 Go de RAM (n-cpu-moe 32) | 11,9 à 17 tok/s | 22,7 à 25,6 tok/s |
| 3060 12 Go, 16 Go de RAM (cpu-moe, cache 5411) | 12,1 à 15,9 tok/s | 19,1 à 43,3 tok/s (36 à 43 sur les trois dernières) |
| 2060 Super 8 Go, 8 Go de RAM | 10,0 tok/s | 10,7 à 11,8 tok/s |

Un vrai PC de 16 Go garde une partie de sa mémoire pour le système : ici, Qwen 4 avait les 16 Go pour lui.
