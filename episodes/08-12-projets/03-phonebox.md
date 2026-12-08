# 3 · PhoneBox, ton vieux téléphone en tableau de bord

Une appli Android plein écran et un petit agent sur l'ordinateur : ton vieux téléphone devient un écran posé à côté
du clavier, qui affiche ton ordinateur et tes IA de code. Gratuit, licence MIT.

Lien officiel : https://github.com/ersinkoc/phonebox

Je n'avais pas de vieux téléphone sous la main pendant mes tests : j'ai seulement utilisé la démo officielle en
ligne. Tout le reste est **d'après la documentation, pas testé**.

## Installer (d'après la documentation, pas testé)

- **Mac et Linux** :

```sh
curl -fsSL https://raw.githubusercontent.com/ersinkoc/phonebox/main/setup.sh | bash
```

- **Windows** : `irm …/setup.ps1 | iex` (la ligne complète est dans le README).

Le script télécharge la dernière version, vérifie sa somme SHA-256, propose ce qui manque (adb, `nowplaying-cli` sur
Mac) et le démarrage automatique, puis ouvre les réglages sur http://127.0.0.1:8765. Il peut installer l'appli sur le
téléphone par USB ; sinon, l'APK est sur la page des releases (pas sur le Play Store). Android 5 ou plus suffit.

Sur Mac, l'agent n'est pas notarié : macOS le bloque la première fois (Réglages › Confidentialité › Ouvrir quand même).

## T'en servir

### Essayer sans téléphone (testé)

Ouvre la démo officielle : https://ersinkoc.github.io/phonebox/. Elle fait tourner le vrai panneau (version 0.10.19)
dans le navigateur, avec des données inventées. Chez moi, elle s'est affichée en français.

1. « Next page » pour faire défiler les pages (j'en ai parcouru 4).
2. « Send a notification » pour voir une notification arriver.
3. « Claude asks for permission » : le panneau montre la demande de Claude Code avec les boutons Refuser / Autoriser.
4. « All pages » pour voir toutes les pages d'un coup.

![La demande de permission de Claude Code sur le panneau de démo](images/phonebox-permission-claude-code.jpg)

### Ce qu'il affiche (d'après la documentation)

Processeur, carte graphique, mémoire, disques, réseau ; les quotas et sessions des IA de code (Claude Code, Codex,
OpenCode, Cursor…) avec les boutons Autoriser / Refuser ; la musique, la météo, des raccourcis, OBS, Home Assistant.
Liaison par USB ou par Wi-Fi (appairage par QR code), sans compte ni cloud.

## Ce qui m'a piégé

- Le nombre de widgets n'est pas le même partout : la description GitHub dit 124, le README 155.

## En résumé

Ton téléphone du tiroir devient l'écran qui te dit quand ton IA attend ta permission, et tu réponds d'un doigt. À
confirmer avec un vrai téléphone : je ne l'ai vu que dans sa démo.
