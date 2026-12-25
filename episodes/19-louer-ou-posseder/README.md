# Garder son IA chez soi : quoi copier, et quelle carte regarder

Le patron de Nvidia a expliqué qu'il voulait louer ses puces les plus récentes à certains centres de données au lieu de les vendre. Aujourd'hui, aucune annonce n'oblige un joueur à louer sa carte. La vidéo part de là pour montrer ce que tu peux déjà mettre à l'abri chez toi. Ce dossier reprend la partie pratique.

Vidéo : https://youtu.be/9-p4mSyflkk

## 1. Copier le modèle

Commence par celui dont tu te sers vraiment. Les trois modèles de la vidéo prennent environ 51 Go :

| Modèle | Publié par | Taille du fichier que j'utilise | Licence | Où le trouver |
| --- | --- | --- | --- | --- |
| Qwen 4 35B | Alibaba | 32 Go | Apache 2.0 | [Qwen/Qwen4-35B-A3B](https://huggingface.co/Qwen/Qwen4-35B-A3B), version compressée chez [Unsloth](https://huggingface.co/unsloth/Qwen4-35B-A3B-GGUF) |
| Muse Glimmer 1.5 30B | Meta | 14,4 Go | Apache 2.0 | [version compressée de Betelgeuse](https://huggingface.co/Betelgeuse-AI/Muse-Glimmer-1.5-30B-Betelgeuse-GGUF) |
| Dory 2.0 4B | Nvidia | 4,4 Go | OpenMDW 1.1 | [nvidia/NVIDIA-Nemotron-Labs-Dory2.0-4B-GGUF](https://huggingface.co/nvidia/NVIDIA-Nemotron-Labs-Dory2.0-4B-GGUF) |

Il existe des versions plus petites de Qwen 4 : celle de [l'épisode 14](../14-qwen4-petite-config/), pour une carte de 8 Go, pèse 24,5 Go.

### Sur Mac ou Linux

[copier-et-verifier.sh](copier-et-verifier.sh) copie un fichier ou un dossier, relit la copie et compare les empreintes SHA-256. Il n'écrase jamais un fichier déjà présent.

```bash
bash copier-et-verifier.sh ~/modeles/mon-modele.gguf /Volumes/MonDisque
```

Pour revérifier la copie dans six mois, depuis le disque externe :

```bash
shasum -a 256 -c mon-modele.gguf.sha256
```

Sous Linux, `sha256sum -c` fait la même chose. J'ai testé le script sur un Mac mini avec de petits fichiers. Je ne l'ai pas essayé sous Linux.

### Sur Windows

Copie le fichier avec l'Explorateur, puis compare les deux empreintes dans PowerShell. Elles doivent être identiques.

```powershell
Get-FileHash C:\modeles\mon-modele.gguf
Get-FileHash E:\mon-modele.gguf
```

Je n'ai pas testé ces deux lignes pour cette vidéo.

## 2. Garder ce qui va avec

- **Le moteur** qui fait tourner le modèle, par exemple [llama.cpp](https://github.com/ggml-org/llama.cpp/releases). Garde la version qui marche chez toi : sans moteur, le fichier du modèle ne sert à rien.
- **La licence**, enregistrée à côté du modèle. C'est elle qui te donne le droit de t'en servir.
- **Ta commande de lancement**, dans un fichier texte.

## 3. Tester la copie

1. Branche le disque externe.
2. Coupe ta connexion.
3. Lance le modèle depuis la copie.

Si l'IA te répond, ta copie est bonne.

## 4. Choisir une carte d'occasion

Regarde d'abord la mémoire de la carte, la VRAM : c'est elle qui limite la taille des modèles que tu peux charger confortablement.

| VRAM | Ce que j'en pense |
| --- | --- |
| 8 Go | De quoi commencer. Dory 2.0 et Qwen 4 tournent sur ma RTX 2060 Super. |
| 12 Go | Ce que j'utilise tous les jours, avec une RTX 3060. |
| 24 Go | Intéressant si le prix est correct et si tu en as l'usage. |

Avant de payer :

- demande à voir la carte tourner un quart d'heure, avec un jeu ou une IA ;
- regarde si l'image reste propre ;
- vérifie que ton alimentation peut la supporter.

Si une carte dort déjà dans un placard, commence par elle. Personne ne sait si les prix vont encore monter.

## Refaire les tests de la vidéo

| Ce que tu as vu | Machine | Dossier |
| --- | --- | --- |
| Le sapin et le trou noir codés par Dory 2.0 | RTX 2060 Super 8 Go | [18-dory-2060](../18-dory-2060/) |
| La forêt de Glimmer, l'aurore boréale et le bug corrigé par Qwen 4 | RTX 3060 12 Go | [17-glimmer-3060](../17-glimmer-3060/) |
| Qwen 4 de 12 à 38 tokens par seconde | RTX 2060 Super 8 Go | [14-qwen4-petite-config](../14-qwen4-petite-config/) |
| Le PC acheté 720 € sur Vinted | RTX 3060 12 Go | [09-pc-vinted](../09-pc-vinted/) |

## Sources

Consultées entre le 22 et le 25 décembre 2026.

- Jensen Huang, podcast No Priors, la location à partir de 9 min : https://www.youtube.com/watch?v=RW2ExRs1U3o
- Audition au Sénat américain : https://www.youtube.com/watch?v=Uq_dCRWdypA
- Partage des revenus de location, d'après Bloomberg (sources anonymes, rien de signé) : https://www.trendforce.com/news/2026/12/23/news-nvidias-jensen-huang-sees-huge-recurring-revenue-potential-in-gpu-rentals-but-utilization-risks-remain/
- Heures de jeu de GeForce NOW : https://www.nvidia.com/en-us/geforce-now/faq/
- Résultats trimestriels de Nvidia : https://nvidianews.nvidia.com/news/nvidia-announces-financial-results-for-third-quarter-fiscal-2027
- Prix de la RTX 3090 d'occasion : https://gpusold.com/gpu/rtx-3090-24
- TRACE Act (H.R. 11301), pas encore voté lors de ma vérification : https://www.congress.gov/bill/119th-congress/house-bill/11301

Le passage de la vidéo sur 2032 est un futur que j'imagine. Je n'ai aucune preuve qu'il arrivera.
