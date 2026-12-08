# 1 · unkernel, un vrai Linux dans le navigateur

Le vrai noyau Linux compilé en WebAssembly : une Debian complète démarre dans un onglet, sans rien installer.
Gratuit, licence GPL-2.0.

Lien officiel : https://github.com/pithings/unkernel (site : https://unkernel.dev/)

## Installer

Rien à installer. Ouvre https://unkernel.dev/ dans ton navigateur (testé dans Chrome sur Mac) et attends l'invite
Debian. Le premier chargement télécharge le noyau (4,0 Mio) et l'image Debian (74,2 Mio).

## T'en servir

### Démarrer et taper des commandes

1. Ouvre la page : chez moi, « Booted in 2.59 s on 4 CPUs » la première fois, 1,50 s la seconde (avec le cache du
   navigateur).
2. Tape tes commandes comme sur n'importe quel Linux :

```sh
uname -a
apt install -y cowsay
cowsay "Bonjour depuis le navigateur"
apt install -y sl && /usr/games/sl
```

`apt` télécharge vraiment les paquets : 7 575 kB pour cowsay, à 26,5 MB/s. Le petit train de `sl` est passé moins de
7 secondes après la commande.

![Le petit train de sl dans le terminal d'unkernel](images/unkernel-petit-train.jpg)

### Lancer un jeu ou un logiciel depuis le menu

1. Appuie sur ⌘K (testé sur Mac) : le menu range les logiciels par catégories
   (System, AI, Tools, Runtimes, Servers, Browsers, Desktop, Games, Media).
2. Dans Games, choisis Doom : il s'installe tout seul (100 paquets) puis lance sa démo.

Chez moi, Doom jouait 49,1 secondes après le clic, installation comprise.

![Doom qui tourne dans unkernel](images/unkernel-doom.jpg)

## Ce qui m'a piégé

- Pas de son dans Doom : « No output devices available ».
- Le temps de démarrage varie d'une fois à l'autre (2,59 s puis 1,50 s) : compte « moins de trois secondes ».

## En résumé

Pour essayer Linux sans rien installer et sans rien casser sur ton ordinateur, c'est le plus simple qui existe.
Garde-le dans tes favoris.
