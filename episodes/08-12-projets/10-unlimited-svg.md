# 10 · Unlimited-SVG, une image devient un dessin vectoriel

Un modèle d'IA de Baidu qui transforme une image (logo, illustration) en vrai dessin vectoriel SVG, qu'on agrandit
sans flou et dont on change les couleurs. Gratuit, licence MIT.

Lien officiel : https://github.com/baidu/Unlimited-SVG (modèle : https://huggingface.co/baidu/Unlimited-SVG)

**Chez moi, c'est raté : six essais, aucun dessin.** Mon Mac faisait déjà tourner une autre IA locale, et le modèle
a manqué de mémoire.

## Installer

Le README vise **Linux avec une carte graphique NVIDIA** (BF16), `uv` et Python 3.12 : cette voie-là est d'après la
documentation, pas testée.

Ce que j'ai fait sur le Mac (Python 3.11, environnement virtuel) :

```sh
git clone https://github.com/baidu/Unlimited-SVG.git
python3.11 -m venv venv
venv/bin/pip install torch==2.6.0 torchvision==0.21.0 transformers==4.46.3 tokenizers==0.20.3 \
  safetensors einops==0.8.2 addict==2.4.0 easydict==1.14 accelerate requests huggingface_hub==0.36.0 pillow
venv/bin/python -c "from huggingface_hub import snapshot_download; snapshot_download('baidu/Unlimited-SVG')"
```

Les poids font 6,7 Go (téléchargés en 1 min 41 s). Pour passer sur la puce du Mac, j'ai dû adapter le script
d'inférence du dépôt : `.cuda()` remplacé par `.to("mps")`, et lancement avec `PYTORCH_ENABLE_MPS_FALLBACK=1`, car un
opérateur (`_upsample_bicubic2d_aa`) n'existe pas encore sur MPS.

## T'en servir

J'avais préparé trois images d'épreuve : un logo, une illustration plate, une fausse photo de tasse.

![Les trois images d'épreuve](images/unlimited-svg-images-epreuve.jpg)

Ce qui s'est passé, sur le logo :

| Essai | Réglage | Résultat |
|---|---|---|
| 1 | puce du Mac (MPS) | plante : opérateur absent |
| 2 | MPS + repli CPU | aucun jeton en 9 min, arrêté |
| 3 | MPS + attention découpée | 2 « mots » en 5 min, arrêté |
| 4 | processeur seul | aucun jeton en 6 min 30, arrêté |
| 5 | MPS + autocast | moins de 50 jetons en 10 min, texte sans sens |
| 6 | MPS sans autocast | erreur Metal « Insufficient Memory » |

Le Mac a 32 Go de mémoire, mais environ 20 Go étaient déjà pris par l'autre IA. Le système a basculé sur le disque, et
Metal a fini par refuser la mémoire. Ces essais ne disent donc ni la qualité ni la vitesse du modèle sur Mac : rien n'a
pu être mesuré.

## Ce qui m'a piégé

- Lancer un deuxième gros modèle sur un Mac où une IA tourne déjà : il faut la mémoire libre.
- À 2048 pixels, l'encodeur d'image demande à lui seul plusieurs gigaoctets d'un coup.

## En résumé

Pour l'essayer, il te faut une carte graphique NVIDIA comme le prévoit le README, ou un Mac avec beaucoup de mémoire
libre et rien d'autre de lourd qui tourne.
