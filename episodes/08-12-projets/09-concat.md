# 9 · Concat, un logiciel de montage gratuit

Un monteur vidéo qui tourne entièrement sur ton ordinateur, sans compte ni filigrane, avec un serveur MCP intégré pour
le faire piloter par une IA. Gratuit, licence AGPL-3.0.

Lien officiel : https://github.com/jub0t/Concat

## Installer

- **Mac** (testé, version 0.2.13) : télécharge `Concat-<version>-macos-arm64.dmg` (87 Mo) sur la page
  [Releases](https://github.com/jub0t/Concat/releases), ouvre-le, glisse Concat dans Applications.
- **Attention** : l'appli n'est pas notarisée par Apple. Au premier lancement, macOS la bloque : clic droit › Ouvrir,
  ou Réglages › Confidentialité et sécurité.

![L'écran d'accueil de Concat](images/concat-accueil.jpg)

## T'en servir

### Monter et exporter

Dans la fenêtre : New project, Import pour ajouter ta vidéo, puis Export en haut à droite (boutons vus à l'écran ;
je n'ai pas pu cliquer pendant ce test, j'ai tout fait par le serveur MCP).

Mon test, par le serveur MCP intégré (sans fenêtre) :

```sh
Concat.app/Contents/MacOS/concat --mcp headless
```

Création du projet, import d'un extrait de 30 secondes, ajout sur la timeline, puis export en 1080p, 30 images par
seconde, H.264 : **6,66 secondes** pour les 30 secondes de vidéo (fichier de 10,8 Mo, durée exacte 30,000 s). Un aperçu
d'image se calcule en 0,16 s (1,63 s la première fois).

### Rouvrir un projet dans la fenêtre

```sh
Concat.app/Contents/MacOS/concat --project <dossier du projet>
```

Le projet monté par l'IA s'ouvre dans la vraie fenêtre, avec l'extrait dans le chutier.

## Ce qui m'a piégé

- **Les sous-titres automatiques : pas testés.** Ils se lancent seulement depuis la fenêtre (bouton « Generate
  captions »), et le modèle Whisper se télécharge depuis les Réglages. Il fallait cliquer dans l'appli, ce que je ne
  pouvais pas faire pendant ce test. L'outil MCP `captions_add` pose des sous-titres dont tu fournis le texte : il ne
  transcrit pas.
- Même chose pour l'isolation de la voix et le détourage : pas testés.
- Lancer `concat` avec le chemin du projet seul affiche une erreur : il faut l'option `--project`.

## En résumé

Un monteur gratuit, local, assez rapide pour sortir 30 secondes de vidéo HD en moins de 7 secondes. Les sous-titres
automatiques restent à vérifier.
