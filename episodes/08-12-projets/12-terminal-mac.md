# 12 · terminal-mac, un deuxième macOS dans une fenêtre

Un macOS virtuel, rangé dans une fenêtre de terminal, où ton IA peut cliquer et taper sans toucher à ta souris ni à
tes fichiers. Gratuit, licence MIT.

Lien officiel : https://github.com/govijr/terminal-mac

**Chez moi, c'est partiel** : l'outil s'installe et mon Mac est compatible, mais je me suis arrêté avant de créer le
macOS virtuel. Le README le dit lui-même : c'est un « early release candidate ».

## Installer

Testé sur Mac (Apple Silicon), version 0.2.0. Télécharge le zip de la dernière release, vérifie sa somme avec le
fichier `.sha256` publié, puis :

```sh
bash install.sh --prefix <dossier>
terminal-mac --version      # terminal-mac 0.2.0
terminal-mac doctor         # virtualizationSupported true
```

## T'en servir

### Voir ce qui va se passer

```sh
terminal-mac up --plan
terminal-mac image
```

Le plan a 5 étapes : télécharger l'image Apple, installer macOS, démarrer, installer l'aide invitée et ses
permissions, ouvrir la vue dans le terminal. L'image de restauration Apple pèse **25,6 Go**.

![Le plan de terminal-mac et la taille de l'image Apple](images/terminal-mac-plan.jpg)

### Créer le macOS virtuel (d'après la documentation, pas testé)

```sh
terminal-mac up
```

À lancer dans Ghostty, Kitty ou iTerm2 : la vue dans le terminal a besoin de leur protocole graphique. Il faut ensuite
faire l'assistant de réglage de macOS dans une fenêtre, y créer un compte, puis accorder deux permissions dans le Mac
virtuel. Le README parle d'une installation guidée, pas automatique.

### Le brancher sur ton IA

`terminal-mac mcp` ouvre un serveur MCP avec 8 outils : screenshot, click, move, drag, scroll, type, key, status. Testé
sans macOS virtuel, l'outil `status` répond qu'il n'existe pas encore et qu'il faut lancer `terminal-mac up`.

## Ce qui m'a piégé

- Les 25,6 Go à télécharger : il me restait 62 Go libres sur le disque.
- L'installation de macOS se fait à la main, dans une fenêtre : impossible pendant un test sans écran.

## En résumé

Prometteur, mais pas encore prêt. Prévois de la place sur le disque et un moment devant l'écran pour la première
installation.
