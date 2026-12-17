# 12 projets open source qui vont changer ta façon d'utiliser ton ordinateur · les tutos

La vidéo : [« Linux et Doom dans un onglet : 12 projets open source à essayer »](https://youtu.be/CJQdiZgfFo0)

Un tuto par projet de la vidéo : où le prendre, comment l'installer, et surtout **comment t'en servir**, avec ce que
j'ai fait pendant mes tests, les chiffres mesurés et ce qui m'a piégé.

Testé le 8 décembre 2026 sur un Mac mini M4 (32 Go, macOS 27.2.1). Quand une IA intervient, c'est mon IA locale,
Qwen 4 sur mon serveur : aucune clé payante, aucun compte, aucun cloud. Quand une étape vient de la documentation
officielle sans que je l'aie faite, c'est écrit « d'après la documentation, pas testé ».

| # | Projet | Ce que ça fait | Chez moi | Tuto |
|---|---|---|---|---|
| 1 | unkernel | un vrai Linux dans le navigateur | Debian démarrée en moins de 3 s, Doom lancé en 49 s (sans le son) | [01-unkernel.md](01-unkernel.md) |
| 2 | MakeMyClip | monter une vidéo en parlant à une IA | prise de 43,2 s ramenée à 30,0 s en 122,6 s | [02-makemyclip.md](02-makemyclip.md) |
| 3 | PhoneBox | un vieux téléphone Android en tableau de bord | démo officielle seulement (pas de téléphone sous la main) | [03-phonebox.md](03-phonebox.md) |
| 4 | Pake | un site devient une appli Mac | Excalidraw en appli de 13 Mo, construite en 197,1 s | [04-pake.md](04-pake.md) |
| 5 | Sculta | une phrase devient un objet 3D | tasse étanche au deuxième essai, 139,5 s | [05-sculta.md](05-sculta.md) |
| 6 | Archify | la carte d'un projet de code | analyse en 2,8 s ; schéma validé au 4e essai | [06-archify.md](06-archify.md) |
| 7 | Game-Anything | apprendre en jouant | jeu fait en 313,6 s, mais deux sources inventées | [07-game-anything.md](07-game-anything.md) |
| 8 | Ladybird | un navigateur écrit de zéro (alpha) | Wikipédia 0,79 s, GitHub 1,50 s, YouTube 3,80 s | [08-ladybird.md](08-ladybird.md) |
| 9 | Concat | un logiciel de montage gratuit | 30 s de Full HD exportées en 6,66 s | [09-concat.md](09-concat.md) |
| 10 | Unlimited-SVG | une image devient un dessin vectoriel | raté : pas assez de mémoire libre, aucun dessin | [10-unlimited-svg.md](10-unlimited-svg.md) |
| 11 | FluxDown | un gestionnaire de téléchargement | égalité avec curl, environ 50 s chacun, deux fois | [11-fluxdown.md](11-fluxdown.md) |
| 12 | terminal-mac | un deuxième macOS dans une fenêtre | partiel : arrêté avant le téléchargement de 25,6 Go | [12-terminal-mac.md](12-terminal-mac.md) |

Cité dans la vidéo sans être testé : [video-use](https://github.com/browser-use/video-use), le plus connu des
monteurs pilotés par une IA. Son README demande une clé ElevenLabs, un service payant : je ne l'ai pas pris (voir le
tuto 2).

## Les 3 que je garde

- **MakeMyClip**, pour couper mes vidéos sans rien envoyer en ligne.
- **Pake**, pour transformer mes outils en vraies applis.
- **Archify**, pour comprendre un projet avant de le toucher.

Pas encore prêts : **terminal-mac**, et **Game-Anything**, à cause des sources inventées.

Et **unkernel**, garde-le dans tes favoris : c'est le moyen le plus simple d'essayer Linux.

## Les ratés, dits franchement

- **Unlimited-SVG** : six essais, aucun dessin. Mon Mac faisait déjà tourner une autre IA locale, le modèle a manqué
  de mémoire.
- **terminal-mac** : le Mac est compatible, mais il faut télécharger 25,6 Go puis faire l'installation de macOS à la
  main. Pas allé au bout.
- **Game-Anything** : le jeu marche, mais l'IA a cité deux pages qui n'existent pas.
- **Sculta** : le premier script plantait sur un accent, la tasse est sortie au deuxième essai.
- **Archify** : trois refus avant le schéma validé ; c'est le garde-fou du projet qui les a attrapés.
- **PhoneBox** et les sous-titres de **Concat** : pas testés pour de vrai (pas de téléphone, et un clic était
  nécessaire dans l'appli).

## Les IA locales

MakeMyClip, Sculta, Archify et Game-Anything sont faits pour un assistant de code (Claude Code, Codex…). Je les ai
branchés sur Qwen 4 sur mon serveur avec un petit agent à moi, qui donne au modèle exactement les consignes officielles
du projet, par un serveur de modèle compatible OpenAI. Cet agent n'est pas publié : avec Claude Code ou Codex, tu
suis simplement le parcours prévu par chaque projet.
