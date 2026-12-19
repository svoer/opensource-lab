# Mesures brutes · Qwen 4 sur petite config (banc Windows)

Tout chiffre du script doit se retrouver ici. Heures = horloge de le serveur de test (UTC).

## Banc (18/12/2026)

- Hôte : le serveur de test, MSI MAG B460 TORPEDO, i9-10900F, 62 Go de RAM à 2 933 MT/s (XMP activé le 18/12), Ubuntu 24.04.5.
- Machine virtuelle `labwin` (KVM) : Windows 11 Professionnel, 12 processeurs virtuels (6 cœurs × 2), 16 384 Mo de RAM,
  disque virtuel 150 Go (fichier sur NVMe), écran QXL 1920×1080.
- Carte prêtée en direct (passthrough VT-d) : NVIDIA GeForce RTX 2060 SUPER, 8 192 Mio, pilote 621.47 (01/12/2026).
  `nvidia-smi` dans Windows : 54 Mio utilisés au repos.
- Limites à dire dans la vidéo : c'est une machine virtuelle (disque virtuel, 12 fils sur 20), Windows non activé.

## Installation de Strata (terminal)

- Version : Strata 0.2.34, Terminal 0.1.84 (61 Mo), sortie le 18/12/2026.
- Commande : `irm -TimeoutSec 120 https://github.com/Niko1221/Strata/releases/latest/download/install.ps1 | iex`
- Durée mesurée : 51 s entre le lancement et la présence de `strata.cmd` (pas de 3 s). Rush : `01-strata-install-terminal.mkv`.
- L'installateur reconnaît la carte : « graphics: NVIDIA GeForce RTX 2060 SUPER ».

## Ce que Strata propose sur 8 Go + 16 Go (`strata launch --plan`)

- Sans modèle nommé : **Inkling-2-Mini SQ-10** (10,5 Go), contexte 128K, 11,1 Go à télécharger.
  Texte exact : « 16 GB of RAM + 8 GB of VRAM: Inkling-2-Mini SQ-10 (10.5 GB) runs cleanly on 4+ GB GPUs with routed experts in RAM ».
- Avec `--model compact` : **Qwen4-35B-A3B Compact**, contexte 128K par défaut, 28,1 Go à télécharger,
  avertissement « Qwen Qwen4-35B-A3B Compact: may run slower ».
- Moteur CUDA 13 pour Windows : 539 093 894 octets, téléchargé en moins de 45 s.

## Premier lancement de Qwen 4 Compact · config A (2060 SUPER 8 Go + 16 Go de RAM)

- Commande : `strata launch --model compact --family qwen4-35b-a3b --yes --no-tui` (contexte 128K par défaut, images activées).
- Fichiers téléchargés (octets) : `Qwen4-35B-A3B-Compact.strata` 15 262 613 504 ; `Qwen4-35B-A3B-PLE-Q4.gguf` 11 520 226 288 ;
  `Qwen4-35B-A3B-Vision.strata` 893 190 144 ; `Qwen4-35B-A3B-MTP.strata` 375 226 368. Total ≈ 28,05 Go (annoncé : 28,1 Go).
- Durée du téléchargement : environ 45 min (débit mesuré entre 6 et 26 Mo/s selon le moment). Rush : `02-qwen4-compact-premier-lancement.mkv`.
- **Piège du banc, pas de Strata** : avec le disque virtuel en émulation SATA, la préparation du modèle lisait à 3-6 Mo/s
  (340 lectures/s) et n'avançait pas après 20 min. Disque passé en virtio : 441 Mo/s en lecture suivie, 2 315 lectures
  de 16 Ko par seconde. La prise 02 s'arrête donc avant le démarrage ; la préparation est dans la prise 03.
- Deuxième lancement (fichiers déjà là, disque virtio) : serveur prêt **676 s** après la commande (préparation du modèle
  + chargement, écran filmé). Rush : `03-qwen4-compact-preparation-et-demarrage.mkv`.
- Modèle chargé, au repos : **6 684 Mio** de mémoire vidéo sur 8 192 ; **229 Mo** de RAM libre sur 16 Go juste après le
  chargement (3 041 Mo après les essais) ; processus `strata` : 7 935 Mo de RAM.
- `/v1/models` : `qwen4-35b-a3b-compact`, `context_length` 131 072, entrée texte + image.

### Vitesse A · Compact 128K · P1 (question courte, 400 tokens demandés), enregistrement coupé

| Passe | Durée | Tokens de sortie | Vitesse (timings du serveur) |
| --- | --- | --- | --- |
| 1 (à froid) | 59,5 s | 400 | 7,7 tok/s |
| 2 | 35,6 s | 400 | 11,3 tok/s |
| 3 | 33,7 s | 400 | 11,9 tok/s |

Carte à 100 % pendant la génération. Fichiers bruts : `A-compact-128k-P1-{1,2,3}.json` (dans `banc\mesures` de la VM, à rapatrier).

### Vitesse A · Compact 128K · P2 (jeu de serpent en HTML, une passe)

- 1 491 tokens de sortie en 97,2 s : **15,3 tok/s** (durée totale 100,2 s). Brouillon MTP : 956 tokens acceptés sur 1 077 proposés.
- Fichier brut : `A-compact-128k-P2-1.json`.

### Vitesse A · Compact 32K · P1 (même question, `--context 32k --restart`)

| Passe | Durée | Vitesse (timings du serveur) |
| --- | --- | --- |
| 1 (à froid) | 42,6 s | 10,8 tok/s |
| 2 | 30,7 s | 13,1 tok/s |
| 3 | 30,0 s | 13,4 tok/s |

Mémoire vidéo : 6 687 Mio (128K : 6 684 à 6 686). RAM libre : 131 à 252 Mo. Processus `strata` : 8 341 Mo.
Lecture : passer de 128K à 32K ne libère ni mémoire vidéo ni RAM ici, et gagne environ 1,5 tok/s.

### Vitesse A · Compact 80K, lecture d'images coupée, `--tune quick` · P1

| Passe | Durée | Vitesse (timings du serveur) |
| --- | --- | --- |
| 1 (à froid) | 35,8 s | 12,8 tok/s |
| 2 | 25,3 s | 15,9 tok/s |
| 3 | 26,2 s | 15,3 tok/s |

Mémoire vidéo 6 578 Mio ; RAM libre 4 335 à 4 723 Mo (contre 131 à 252 Mo avec les images). Prêt 234 s après la commande, réglage compris.

### Pourquoi ça plafonne (journal du moteur, `compact-80k.engine.log`)

- Cache d'experts sur la carte : 2 260 emplacements sur 10 240 (22,1 %), 2,69 Gio de mémoire vidéo. Taux de réussite en génération : 34 à 36 %.
- Les experts absents de la carte sont calculés par le processeur (5 fils, AVX2) ou lus par la carte à travers le port PCIe.
- Lien PCIe mesuré par le moteur : 3,0 Go/s (la 2060 est sur le second port de la carte mère).
- RAM : « RAM pressure », 4,38 Gio d'experts verrouillés en RAM, 6,96 Gio hors de ce palier.
- Machine virtuelle : 6 cœurs / 12 fils d'un i9-10900F.

### Autres moteurs

- Basalt (github.com/jesdga95/basalt) : son README exige une carte NVIDIA Blackwell (RTX série 50). Ni la 2060 SUPER ni la 3060 ne peuvent le lancer : pas de mesure possible ici.
- Choix automatique de Strata pour 16 Go de RAM + 8 Go de mémoire vidéo : Inkling-2-Mini SQ-10 (10,5 Go).

## Démo A · jeu Three.js codé dans Pi (Qwen 4 Compact 80K, images coupées, 8 Go + 16 Go)

- Consigne : `demos/prompt-jeu-threejs.txt` (un seul message). Pi 1.10.0, modèle `strata/qwen4-35b-a3b-compact`, réflexion « medium ».
- Départ 22:45:47, dernier enregistrement du fichier 23:16:19 : **30 min 32 s** pour le fichier final. Compteur de Pi à la fin : environ 27 000 tokens de sortie.
- Déroulé : longue réflexion, premier appel d'écriture coupé par la limite de sortie (10 240 tokens, réglage écrit par `strata connect pi`), puis le fichier réécrit par morceaux (write + edit).
- Résultat : `demos/jeu-A-80k/index.html`, 418 lignes, 17 504 octets. Ouvert tel quel : aucune erreur dans la console, le mode `?demo=1` joue seul (score 100 puis 200 en 9 s).
- Commandes testées touche par touche (position du vaisseau lue dans la page) : gauche x -2,79 ; droite revient vers 0 ; haut y +2,79 ; bas redescend ; Q, D, Z, S identiques. Aucune inversion.
- Rush : `04-pi-jeu-threejs-80k.mkv` (655 622 144 octets, dans `banc\rushes` de la VM).

### Vitesse A · Inkling-2-Mini SQ-10 (choix automatique de Strata), 80K

- Commande : `strata launch --model sq-10 --family inkling-2-mini --context 80k --yes --no-tui --restart`. Prêt 1 095 s après la commande (téléchargement de 10,5 Go compris).
- Mémoire vidéo 6 362 à 6 370 Mio ; RAM libre 3 738 à 4 666 Mo. Aucun brouillon (`draft_n` 0).
- P1 (335 tokens) : 14,1 puis 13,9 et 13,9 tok/s. P2 (jeu de serpent, 1 807 tokens) : 11,7 tok/s en 154 s.
- Lecture : pas plus rapide que Qwen 4 Compact (15,3 à 15,9) sur cette machine.

## Référence · Strata du serveur (Linux natif, RTX 3060 12 Go seule, 62 Go de RAM, i9-10900F entier)

- Modèle en service : `qwen4-35b-a3b-abliterated`, contexte 262 144. Même question P1, 400 tokens, le 19/12 vers 00:45.
- 74,4 puis 77,4 et 77,5 tok/s (5,2 s par réponse). Mémoire vidéo 11 307 Mio.
- Écart avec la config A (VM Windows, 2060 SUPER 8 Go, 16 Go, 6 cœurs) : 77,5 contre 15,9 tok/s. Ce qui change entre les deux : mémoire vidéo (12 contre 8 Go), RAM (62 contre 16 Go), port PCIe, nombre de cœurs, Windows en machine virtuelle, variante du modèle. Pas encore isolé.

## llama.cpp b12973 (cuda 12.4) + GGUF Unsloth UD-IQ2_XS, config A (VM Windows, 2060 SUPER 8 Go, 16 Go RAM, 6 threads) · nuit du 18 au 19/12/2026

Mesures : `banc\vitesse.ps1`, 3 passes, 400 tokens demandés, champ `timings.predicted_per_second` de llama-server. Journaux : `banc\mesures\ll-*.log`, JSON `A-llama-*.json`.

| Réglage | Commande (hors `-m`, `--host`, `--port`) | Passe 1 | Passe 2 | Passe 3 | VRAM | RAM libre |
| --- | --- | --- | --- | --- | --- | --- |
| T1 « 37 couches d'experts au CPU » (commande NetworkCoder) | `-ngl 99 --n-cpu-moe 37 -ot per_layer_token_embd=CPU -c 49152 -ctk q8_0 -ctv q8_0 -fa on -np 1 -t 6 --jinja` | 9,9 (prompt 145 s : première lecture du disque) | 16,9 | 16,5 | 3 924 Mio | 2 856 Mo |
| T3 « 26 couches au CPU » | idem avec `--n-cpu-moe 26` | 20,7 | 24,0 | 22,7 | 6 944 Mio | 1 756 Mo |
| T2 « cache d'experts 3 500 Mio + MTP » | `--cpu-moe --moe-cache-mib 3500 --moe-cache-cpu-share 0.9 -lm none -c 49152 -ub 256 -np 1 -fit off -ctk q8_0 -ctv q8_0 -t 6 --jinja --spec-type draft-mtp --spec-draft-n-max 2` | (voir JSON) | 37,5 (mur) | 38,3 (mur) | 6 986 Mio | 1 700 Mo |

T2 : acceptation du brouillon MTP 51 % (185 acceptés / 362), longueur moyenne 2,02. Premier chargement de T1 : 548 s (lecture des 24,5 Go depuis le disque, RAM de 16 Go) ; T2 prêt en moins de 60 s une fois les fichiers en cache disque.
Rappel Strata Compact, même machine : 12,8 à 15,9 tok/s à 80K.

### Série 2 (01:32-01:45, même machine, même fichier UD-IQ2_XS) · base `--cpu-moe --moe-cache-cpu-share 0.9 -lm none -ub 256 -np 1 -fit off -ctk q8_0 -ctv q8_0 -t 6 --jinja`

« Code » = une passe de 1 500 tokens sur la consigne du jeu du serpent (`serie2.ps1`). Valeurs = `predicted_per_second` du serveur (JSON `A-llama-<nom>-*.json`).

| Nom | Cache | Contexte | MTP | Passe 1 | Passe 2 | Passe 3 | Code 1 500 tok | VRAM | RAM libre | Acceptation MTP (discussion / code) |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| iq2-cache3500-mtp-49k | 3 500 | 49 152 | oui | 22,5 (mur) | 39,6 (mur) | 39,4 (mur) | 48,3 (mur) | 7 014 Mio | 1 686 Mo | 55 % / 90 % |
| iq2-cache3500-sansmtp-49k | 3 500 | 49 152 | non | 22,6 (mur) | 38,5 | 39,0 | non mesuré | 6 592 Mio | 2 315 Mo | sans objet |
| iq2-cache4600-mtp-49k | 4 600 | 49 152 | oui | 34,9 | 39,4 | 41,5 | 51,0 | 7 974 Mio | 1 572 Mo | 54-55 % / 90 % |
| iq2-cache4600-mtp-80k | 4 600 | 81 920 | oui | 27,2 | 28,5 | 32,6 | non mesuré | 7 978 Mio | 910 Mo | 46-60 % |
| iq2-cache1000-mtp-16k-4go | 1 000 | 16 384 | oui | 27,4 | 30,6 | 30,3 | 42,6 | 3 924 Mio | 1 658 Mo | 50-53 % / 91 % |

Lecture : en discussion, MTP n'apporte presque rien (39 avec, 39 sans). Sur du code, le brouillon est accepté 9 fois sur 10 (longueur moyenne 2,8). Le réglage « 4 Go » occupe 3 924 Mio sur la carte de 8 Go : il n'a pas été essayé sur une vraie carte de 4 Go.

### Série 3 (01:45-01:52, même base que la série 2)

| Nom | Cache | Contexte | MTP | Passe 1 | Passe 2 | Passe 3 | Code 1 500 tok | VRAM | RAM libre | Acceptation MTP (discussion / code) |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| iq2-cache3500-sansmtp-49k-b | 3 500 | 49 152 | non | 30,4 | 41,0 | 41,8 | 38,5 | 6 600 Mio | 2 322 Mo | sans objet |
| iq2-cache4600-mtp4-49k | 4 600 | 49 152 | 4 tokens | 23,9 | 33,1 | 34,7 | 55,7 | 7 980 Mio | 1 557 Mo | 33 % / 81 % |
| iq2-cache5000-mtp-32k | 5 000 | 32 768 | 2 tokens | 28,4 | 42,5 | 40,1 | 49,5 | 7 980 Mio | 1 423 Mo | 55-58 % / 90 % |
| iq2-cache4600-mtp-49k-t12 (12 threads) | 4 600 | 49 152 | 2 tokens | 28,8 | 41,0 | 38,7 | 50,3 | 7 980 Mio | 1 597 Mo | 50-59 % / 90 % |
| iq2-cache600-mtp-16k-4go | 600 | 16 384 | 2 tokens | 25,4 | 28,8 | 28,3 | 38,2 | 3 498 Mio | 1 785 Mo | 53-55 % / 90 % |

(valeurs « mur » relevées dans la sortie de `vitesse.ps1` ; les JSON donnent `predicted_per_second`)

Lecture : MTP ne sert pas en discussion (41 sans, 39-41 avec) mais ajoute environ 30 % sur du code (38,5 sans, 48 à 51 avec 2 tokens, 55,7 avec 4 tokens au prix d'une discussion à 33-35). 12 threads n'apportent rien de plus que 6. Passer le cache de 3 500 à 4 600 ou 5 000 remplit la carte (7 980 Mio) pour 1 à 3 tok/s de plus.

### Série 4 (02:05-02:15, `predicted_per_second` des JSON `banc\mesures\A-llama-*.json`)

| Nom | Fichier | Cache | Contexte | MTP | Passe 1 | Passe 2 | Passe 3 | Code 1 500 tok |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| iq2-cache4600-mtp3-49k | UD-IQ2_XS | 4 600 | 49 152 | 3 tokens | 40,0 | 43,1 | 40,5 | 56,8 |
| q4km-cache3500-mtp-32k | UD-Q4_K_M (23,7 Go) | 3 500 | 32 768 | 2 tokens | 1,1 | 2,4 | 3,5 | non mesuré (arrêté) |

Lecture : avec 16 Go de RAM, le fichier 4 bits de 23,7 Go ne tient pas en mémoire vive (137 Mo libres pendant l'essai) : 1 à 3,5 tok/s, inutilisable. Le brouillon MTP de 3 tokens donne le meilleur résultat sur du code (56,8) sans perdre en discussion (40 à 43).

### Essai du script un clic (19/12, 02:17)

`un-clic/INSTALLER.bat -Oui` dans la VM : 0 erreur de syntaxe (analyseur PowerShell 5.1), carte reconnue (RTX 2060 SUPER, 8 Go, 7 946 Mio libres), 16 Go de RAM, 6 cœurs, profil `iq2-8go` choisi, moteur llama.cpp b12973 et cudart téléchargés, vérifiés et décompressés. Les fichiers du modèle étaient déjà sur le disque (liens vers `banc\gguf-iq2`) : le téléchargement des 24,5 Go par le script n'a pas été essayé. Vérification SHA-256 des fichiers : très lente sur cette VM (environ 10 Mo/s, hôte chargé).

### Prix d'occasion de la carte (leboncoin.fr, recherche « rtx 2060 super », 80 à 400 €, relevé le 19/12/2026 vers 03:00)

134 annonces. Premières cartes seules affichées : 200 €, 210 €, 230 €, 320 €, 210 €, 200 €, 180 € (plus un PC complet à 400 €). Ordre de grandeur retenu pour la vidéo : « autour de 200 euros ». Captures : `montage/assets/captures/leboncoin-2060-super.jpg` et `leboncoin-2060-super-haut.jpg`.

### Démo de code avec le réglage installé par le script (19/12, écran filmé pendant les deux essais)

Serveur lancé par `qwen4 demarrer` (cache 3 500, contexte 49 152, MTP). Même consigne que le premier jeu (`banc/demos/jeu-A-80k`, prompt identique), un seul essai par agent.

| Agent | Début | Fichier écrit | Durée | Lignes | Résultat en mode démonstration |
| --- | --- | --- | --- | --- | --- |
| Pi 1.10.0 (`qwen4-local/qwen4-35b-a3b`) | 01:51:29 | 02:12:19 | 20 min 50 s | 234 | tourne, 0 erreur JavaScript ; la traînée du vaisseau est une énorme bande blanche |
| OpenCode (`opencode run -m qwen4-local/qwen4-35b-a3b`) | 02:13:04 | 02:33:56 | 20 min 52 s | 369 | 0 erreur JavaScript, mais « Partie terminée » en moins de 5 s, écran de départ et écran de fin superposés |

Rappel : avec Strata Compact (80K), Pi avait mis 30 min 32 s. `qwen4 vitesse` pendant l'enregistrement d'écran : 20,6 puis 17,3 et 15,7 tok/s (l'hôte de la VM servait aussi un autre modèle à ce moment-là ; à remesurer sans enregistrement). Dossiers : `banc/demos/jeu-pi-cache/`, `banc/demos/jeu-opencode/` ; rushes `07-pi-jeu-cache.mkv`, `08-opencode-jeu.mkv`.

### Contrôle après installation par le script (19/12, 03:50-03:55, sans enregistrement d'écran)

`qwen4 vitesse` : 25,6 / 20,7 / 22,4 / 23,0 tok/s. `vitesse.ps1` (même mesure que les séries 1 à 4) : 25,9 / 14,1 / 15,5 tok/s (mur). Au même moment, l'hôte de la VM servait un autre modèle sur sa RTX 3060 (processus `strata-host` à 245 % de processeur, carte à 99 %, charge moyenne 11 à 15) : les 6 cœurs de la VM étaient partagés. Les séries 1 à 4 (38 à 43 tok/s) ont été prises avec l'hôte au repos. Les deux essais de code (Pi 20 min 50 s, OpenCode 20 min 52 s) ont tourné dans ces conditions dégradées : leur durée est un majorant. À refaire, hôte au repos, pour confirmer 38 tok/s avec l'installation du script.

### Banc carte 8 Go, hôte au repos (19/12, 11:44-11:56 heure de la VM, `banc8.ps1`)

Même modèle (UD-IQ2_XS), même VM, réglages lancés à la suite, contexte 49 152, `-t 6`, un tour de chauffe non compté puis 3 questions de discussion et 3 de code (400 tokens, `timings.predicted_per_second`). Serveur hôte au repos (Strata arrêté, vérifié par `top`).

| Réglage | Discussion | Code | Carte occupée |
| --- | --- | --- | --- |
| cache 3 500 Mo, MTP 2 (installeur) | 39,6 / 43,6 / 41,5 | 42,9 / 44,7 / 46,8 | 6 998 / 8 192 Mio |
| cache 4 600 Mo, MTP 3 | 36,8 / 40,9 / 37,7 | 45,6 / 48,8 / 45,0 | 7 980 / 8 192 Mio |
| cache 4 600 Mo, MTP 2 | 41,7 / 43,9 / 42,4 | 46,2 / 47,5 / 47,3 | 7 980 / 8 192 Mio |
| cache 5 200 Mo, MTP 3 | 9,4 / 9,3 / 9,4 | 11,6 / 12,3 / 11,4 | 7 978 / 8 192 Mio |

Choix gardé : 3 500 Mo et MTP 2. Le cache de 4 600 ne gagne qu'un à deux tokens par seconde mais laisse 212 Mio libres ; à 5 200 la carte déborde et la vitesse tombe à 9. Un navigateur ouvert (la page de discussion) prend de la mémoire de carte : 3 500 garde 1,2 Go de marge.
Même jour, `qwen4 vitesse` après installation par l'installeur, hôte au repos : 39,1 tokens/s.
Pi 1.10.0 et OpenCode 1.19.6 installés par `4-INSTALLER-PI.bat` et `5-INSTALLER-OPENCODE.bat`, branchés sur le modèle : chacun répond à une question courte.
