# 11 · FluxDown, un gestionnaire de téléchargement

Un gestionnaire de téléchargements qui découpe les fichiers en morceaux téléchargés en parallèle, reprend un
téléchargement coupé et vérifie le fichier. Gratuit, licence AGPL-3.0.

Lien officiel : https://github.com/zerx-lab/FluxDown

## Installer

- **Mac** (testé, version 0.6.10) : sur la page [Releases](https://github.com/zerx-lab/FluxDown/releases),
  `FluxDown-<version>-macos-arm64.dmg` (80 Mo) pour l'appli, notarisée, en français. Il existe aussi une version en
  ligne de commande, `FluxDown-CLI-<version>-macos-arm64.tar.gz`, avec le même moteur.

## T'en servir

### Télécharger un fichier

Dans l'appli, tu ajoutes l'adresse du fichier (d'après la documentation, pas testé à la souris). En ligne de commande
(testé) :

```sh
fluxdown add --local -d <dossier> -o ubuntu.iso "<adresse du fichier>"
shasum -a 256 <dossier>/ubuntu.iso      # compare avec la somme publiée
```

FluxDown choisit seul le nombre de segments.

### La course contre curl

Le fichier : l'image officielle d'Ubuntu 26.04.1 live server, 2,93 Go, sur releases.ubuntu.com.

| Manche | curl | FluxDown |
|---|---|---|
| 1 (curl d'abord) | 49,8 s | 53,1 s |
| 2 (FluxDown d'abord) | 51,1 s | 50,9 s |

Les deux fichiers avaient la bonne empreinte SHA-256 dans les deux manches. **Égalité.** Une seule connexion curl
remplissait déjà ma ligne (environ 57 Mo/s) : découper en morceaux ne pouvait rien gagner.

![La course entre curl et FluxDown dans le terminal](images/fluxdown-course.jpg)

## Ce qui m'a piégé

- La course n'a pas pu passer par l'interface : le pilotage à distance de l'appli (Réglages › Local API Service) est
  coupé par défaut et s'allume au clic. J'ai donc couru avec la version en ligne de commande.
- Lancée depuis le dossier Documents sur Mac, la commande est restée figée 3 minutes, en attente d'une autorisation
  d'accès à ce dossier. Lance-la depuis un autre dossier.

## En résumé

Avec une bonne connexion, il ne va pas plus vite que le navigateur. Il t'aidera surtout si ta connexion ou le serveur
est lent, ou pour reprendre un téléchargement coupé.
