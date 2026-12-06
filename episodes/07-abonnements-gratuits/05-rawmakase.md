# 5 · RAWmakase, à la place de Lightroom

Un logiciel pour développer tes photos RAW (Canon, Nikon, Sony, Fujifilm…) : exposition, couleurs, balance des blancs,
préréglages, catalogue. Il peut aussi importer un catalogue Lightroom Classic sans toucher à l'original. Licence MIT.

Lien officiel : https://github.com/pch/rawmakase

## Installer

- **Mac** (testé, version 0.12.0, macOS 15 ou plus récent) : télécharge `rawmakase-v<version>-macos-arm64.dmg` (puce
  Apple) sur la page [Releases](https://github.com/pch/rawmakase/releases/latest) et glisse l'appli dans Applications.
  Avec Homebrew : `brew install --cask pch/tap/rawmakase`. Signée par Apple, rien ne bloque.
- **Windows 10 ou 11** (d'après la documentation, pas testé) : lance `rawmakase-v<version>-x86_64-pc-windows-msvc-setup.exe`.
  Il n'est pas encore signé : si Windows affiche un avertissement, choisis **Informations complémentaires › Exécuter
  quand même**.
- **Linux** (d'après la documentation, pas testé) : `.deb` (Ubuntu 24.04+, Debian 13+), `.rpm` (Fedora 43+) ou AppImage.

L'interface est en anglais.

## T'en servir : développer une photo

1. **Add Folder…** (colonne de gauche) et choisis le dossier de tes RAW : ils apparaissent dans la bande du bas.
2. Clique sur une photo et passe dans **Develop** (en haut à droite). Elle s'ouvre en un quart de seconde environ.
3. Dans **Tone**, clique sur **Auto** : RAWmakase règle l'exposition, le contraste, les hautes lumières et les ombres.
4. Ajuste à la main avec les curseurs si besoin, ou essaie un préréglage dans **Presets** (28 fournis).
5. Pour exporter : File › Export….

![Une lande dans la brume, développée avec Auto](images/rawmakase-lande-auto.jpg)

Sur mon test (une lande de bruyère dans la brume, RAW Canon) : Auto a mis l'exposition à +0,82, les hautes lumières à
−53 et les ombres à +50. La bruyère sort de l'ombre, le ciel ne brûle pas.

![Avant (brut) et après (Auto)](images/rawmakase-lande-avant-apres.jpg)

L'image se recalcule en quelques dizaines de millisecondes, sur la carte graphique.

### Le profil de ton appareil

Quand il reconnaît ton boîtier, RAWmakase propose un profil communautaire gratuit (encadré **Community**, bouton
**Download & Apply**) : les couleurs collent mieux à celles de ton appareil.

### Beaucoup de photos d'un coup

RAWmakase a aussi une ligne de commande (`rawmakase render`). Sur mon Mac mini M4, un RAW est rendu en JPEG de
2400 pixels en 0,7 à 3,2 secondes selon l'appareil.

## Ce qui m'a piégé

- Un double-clic sur un RAW dans le Finder ne l'ouvre pas (« ne peut pas ouvrir les fichiers Sony ARW ») : passe par
  **Add Folder…**.
- Je n'ai pas testé l'import d'un catalogue Lightroom (je n'en avais pas). Le projet le dit « proche, pas identique » à
  Lightroom.

## En résumé

Pour développer tes RAW avec un bouton Auto qui tient la route, des préréglages et des curseurs que tu connais déjà,
RAWmakase remplace Lightroom gratuitement.
