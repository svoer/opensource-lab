# 4 · Pake, un site devient une appli Mac

Une seule commande, avec l'adresse d'un site, et tu obtiens une vraie appli avec sa fenêtre et son icône, beaucoup
plus légère qu'une appli faite avec Electron. Gratuit, licence GPL-3.0.

Lien officiel : https://github.com/tw93/Pake

## Installer

Testé sur Mac, `pake-cli` 3.22.0, avec Node 22.

1. **Rust** (une seule fois) : télécharge le script officiel `rustup-init.sh` sur le site de Rust, puis :

```sh
sh rustup-init.sh -y --no-modify-path --profile minimal
```

   Chez moi : 8,9 secondes.

2. **Pake** :

```sh
npm install pake-cli
```

   121 paquets en 3,9 secondes.

## T'en servir

### Transformer un site en appli

```sh
pake https://excalidraw.com --name Excalidraw --targets app
```

J'ai pris Excalidraw, le tableau blanc en ligne. Le résultat est `Excalidraw.app` : glisse-la dans ton dossier
Applications. Elle s'ouvre dans sa propre fenêtre, en français, prête à dessiner.

![Excalidraw transformé en appli Mac par Pake](images/pake-excalidraw-appli.jpg)

### Ce que j'ai mesuré

| | Durée |
|---|---|
| Toute première construction (Rust compile toutes ses dépendances) | 5 min 23 s |
| Construction suivante | 197,1 s |

| Appli | Taille sur le disque |
|---|---|
| Excalidraw faite avec Pake | 13 Mo |
| Hob 0.2.6 (Electron) | 444 Mo |
| Visual Studio Code 1.146.0 (Electron) | 1,0 Go |

Soit 50 à 80 fois plus petite. En marche, le processus principal de l'appli prenait 58 Mo de mémoire (sans compter le
processus WebKit).

## Ce qui m'a piégé

- Sans `--targets app`, Pake fabrique aussi un DMG, et cette étape demande de piloter le Finder. Chez moi elle a
  échoué (« Délai dépassé pour un AppleEvent »), alors que l'appli elle-même était prête. Avec `--targets app`, plus
  de problème.
- La toute première construction est longue : prévois plus de cinq minutes.

## En résumé

Le site que tu ouvres tous les jours devient une vraie appli dans ton Dock, qui pèse 13 Mo au lieu de plusieurs
centaines. C'est l'un des trois que je garde.
