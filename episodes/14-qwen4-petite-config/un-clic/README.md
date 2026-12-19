# Qwen 4 sur une carte graphique de 8 Go, en double clic

Une IA comme ChatGPT, mais **chez toi** : gratuite, sans compte, et rien ne sort de ton PC.
Le modèle, c'est Qwen 4 (35 milliards de paramètres). Le réglage est fait pour les cartes NVIDIA de 8 Go.

Sur une RTX 2060 Super de 2019 avec 16 Go de RAM, il écrit **40 à 44 tokens par seconde** quand tu discutes
et **43 à 47 sur du code**. En clair : le texte s'affiche plus vite que tu ne le lis.

Tu n'as rien à taper. Tu fais des doubles clics sur des fichiers numérotés, dans l'ordre.

---

## 1. Est-ce que ça marche sur mon PC ?

Il te faut les quatre :

| | Ce qu'il faut | Comment vérifier |
| --- | --- | --- |
| Carte graphique | NVIDIA, **8 Go** de mémoire | `Ctrl` + `Maj` + `Échap`, onglet **Performance**, **GPU** : ligne « Mémoire GPU dédiée » |
| Mémoire vive (RAM) | **16 Go** ou plus | même fenêtre, **Mémoire** : le chiffre en haut à droite |
| Disque | **30 Go libres**, sur un SSD de préférence | Explorateur de fichiers, **Ce PC** |
| Windows | 10 ou 11 | |

Mesuré sur une RTX 2060 Super. Les autres cartes NVIDIA de 8 Go (RTX 2070, 3060 Ti, 3070, 4060, 4060 Ti 8 Go…)
devraient aller au moins aussi vite, mais je ne les ai pas essayées : dis-moi en commentaire ce que tu obtiens.

Ta carte n'a pas 8 Go ? Utilise `AUTRE-CARTE-QUE-8-GO.bat` à la place du fichier 1 : il choisit seul un réglage
pour 4, 6 ou 12 Go.

## 2. Télécharger

1. Dans le dossier `14-qwen4-petite-config` du dépôt, clique sur **`qwen4-carte-8-go.zip`**, puis sur la flèche de téléchargement
   (à droite, « Download raw file »).
2. Va dans ton dossier **Téléchargements**, clic droit sur le fichier, **Extraire tout**, puis **Extraire**.
3. Ouvre le dossier qui vient d'apparaître. Tu y vois les fichiers numérotés de 1 à 8.

## 3. Installer (une seule fois)

Double clic sur **`1-INSTALLER-QWEN4-CARTE-8-GO.bat`**.

- Windows peut afficher **« Windows a protégé votre ordinateur »** : clique sur **Informations complémentaires**,
  puis **Exécuter quand même**. C'est normal pour un fichier venu d'Internet.
- Le script regarde ta machine, télécharge le moteur (0,8 Go) et le modèle (24,5 Go), vérifie chaque fichier,
  pose le réglage pour 8 Go, puis lance Qwen 4 une première fois.
- Le téléchargement prend une demi-heure avec une connexion à 100 Mbit/s, beaucoup moins avec la fibre.
  Si ça coupe, relance le même fichier : il reprend où il en était.
- Le **tout premier démarrage** peut prendre jusqu'à 10 minutes : le modèle est lu sur le disque. Les suivants
  prennent moins d'une minute.

Aucun mot de passe, aucun compte, pas besoin d'être administrateur. Tout va dans le dossier `qwen4` de ton
dossier utilisateur.

## 4. S'en servir

| Fichier | Ce qu'il fait |
| --- | --- |
| `2-LANCER-QWEN4.bat` | Lance Qwen 4. À faire après chaque redémarrage du PC. |
| `3-OUVRIR-LA-DISCUSSION.bat` | Lance Qwen 4 si besoin et ouvre la page de discussion dans ton navigateur. **C'est celui que tu utiliseras le plus.** |
| `4-INSTALLER-PI.bat` | Installe Pi, un agent qui écrit du code avec Qwen 4, et le branche tout seul. Une seule fois. |
| `5-INSTALLER-OPENCODE.bat` | Pareil avec OpenCode, un autre agent de code. Une seule fois, si tu veux l'essayer. |
| `6-CODER-AVEC-PI.bat` | Lance Qwen 4 puis Pi. Tu écris ta demande en français, Pi crée les fichiers. |
| `7-CODER-AVEC-OPENCODE.bat` | Pareil avec OpenCode. |
| `8-ARRETER-QWEN4.bat` | Arrête Qwen 4 et libère la carte graphique, par exemple avant de lancer un jeu. |

**Pour discuter** : double clic sur `3`. Une page s'ouvre dans ton navigateur à l'adresse `http://127.0.0.1:8080`.
Elle est servie par ton propre PC : rien ne part sur Internet.

**Pour coder** : une fois `4`, puis `6` à chaque fois. Tout ce que l'IA écrit arrive dans `Documents\projets-qwen4`.
Exemple de demande : *crée un jeu du serpent dans un fichier index.html*. Pour quitter : `Ctrl` + `C` deux fois.

Pi ou OpenCode ? Dans mon essai, même demande (un jeu en 3D), même durée (21 minutes), mais seul le jeu de Pi
tournait du premier coup. Un seul essai chacun : commence par Pi.

Si Node.js manque (Pi et OpenCode en ont besoin), les fichiers `4` et `5` l'installent avec l'outil d'installation
de Windows. Si Windows demande « Voulez-vous autoriser… », réponds **Oui**.

## 5. Questions fréquentes

**Rien ne se passe au double clic, ou la fenêtre se ferme tout de suite.** Fais un clic droit sur le fichier,
**Propriétés**, coche **Débloquer** en bas, **OK**, puis refais un double clic.

**« Pas de carte graphique NVIDIA trouvée ».** Installe le pilote depuis nvidia.com/drivers, redémarre le PC,
relance le fichier 1.

**« Pas assez de place ».** Libère de la place sur le disque C:, puis relance le fichier 1.

**« Mo de ta carte sont déjà pris ».** Un jeu ou un logiciel occupe la carte. Ferme-le, puis relance.

**C'est lent.** Ferme les jeux et les vidéos, vérifie que le dossier `qwen4` est sur un SSD. La toute première
réponse est toujours plus lente : pose une deuxième question avant de juger.

**Ça s'est arrêté au milieu.** Relance le même fichier : ce qui est déjà téléchargé et vérifié est gardé.

**Est-ce que ça envoie mes conversations quelque part ?** Non. Le modèle répond seulement à ton propre PC
(adresse 127.0.0.1), rien n'est ouvert sur le réseau.

## 6. Pour les curieux

Le réglage posé pour 8 Go (llama.cpp b12973, CUDA 12.4, fichier Qwen4-35B-A3B UD-IQ2_XS d'Unsloth) :

```
llama-server.exe -m Qwen4-35B-A3B-UD-IQ2_XS-00001-of-00002.gguf --cpu-moe --moe-cache-mib 3500 --moe-cache-cpu-share 0.9 --spec-draft-n-max 2 -lm none -c 49152 -ub 256 -np 1 -fit off -ctk q8_0 -ctv q8_0 -t 6 --jinja --spec-type draft-mtp
```

- `--cpu-moe` : les experts du modèle restent dans la RAM, la carte garde le reste.
- `--moe-cache-mib` : une partie de la carte sert de cache aux experts les plus demandés. C'est ce qui fait passer
  de 12 à près de 40 tokens par seconde.
- `--spec-type draft-mtp` : le modèle devine les mots suivants et les vérifie d'un coup. Ça aide surtout sur le code.
- `-t 6` : ton nombre de cœurs. Le script le met tout seul.

Pourquoi 3 500 Mo de cache et pas plus ? Mesuré le 19/12 sur la même carte : 4 600 Mo ne gagne qu'un ou deux tokens par
seconde mais remplit la carte à 200 Mo près, et à 5 200 Mo elle déborde : la vitesse tombe à 9 tokens par seconde.
Avec 3 500, il reste 1,2 Go pour Windows et ton navigateur.

Toutes les mesures, essai par essai : [`mesures/mesures-brutes.md`](../mesures/mesures-brutes.md).
Les scripts sont lisibles dans ce dossier : `qwen4-petit-pc.ps1` installe, `outils.ps1` fait le reste.

Ce qui est téléchargé, et d'où :

| Quoi | Taille | Source |
| --- | --- | --- |
| llama.cpp b12973, CUDA 12.4 | 0,8 Go | github.com/ggml-org/llama.cpp, page des versions |
| Qwen4-35B-A3B UD-IQ2_XS (2 fichiers) | 24,5 Go | huggingface.co/unsloth/Qwen4-35B-A3B-GGUF |
| Pi (fichier 4) | petit | npm, `@earendil-works/pi-coding-agent` |
| OpenCode (fichier 5) | petit | npm, `opencode-ai` |
| Node.js, s'il manque (fichiers 4 et 5) | 30 Mo | winget, `OpenJS.NodeJS.LTS` |

Chaque fichier du moteur et du modèle est comparé à son empreinte SHA-256 avant d'être utilisé.

La vidéo qui explique tout : chaîne YouTube OPENSOURCE LAB.
