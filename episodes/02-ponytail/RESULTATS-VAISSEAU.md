# Épreuve V · vaisseau 3D · résultats (27-28/11/2026)

Protocole figé avant l'essai : [PROTOCOLE-VAISSEAU.md](PROTOCOLE-VAISSEAU.md) (empreinte dans [empreintes-avant-essais.txt](empreintes-avant-essais.txt)). Un passage par bras, sans correction. Planche : [captures-vaisseau/planche-vaisseau.jpg](captures-vaisseau/planche-vaisseau.jpg).

Contrôles faits dans le navigateur intégré (1280 × 720, environ 32 images par seconde mesurées, page visible), sur le fichier tel que chaque session l'a laissé.

## Comment les sessions se sont terminées

- **Ponytail** : s'est arrêté seul après 42,6 min (98 tours), avec un compte rendu final. Il a passé l'essentiel du temps à écrire et lancer ses propres scripts de simulation du mode démonstration (dans /tmp du serveur, archivés dans `~/pony/tmp-V-ponytail` avant l'essai témoin).
- **Témoin** : **arrêté par la limite de 50 min du banc** (même limite pour les deux), en plein milieu d'une correction : sa dernière action relançait un contrôle de syntaxe et une simulation. Le fichier jugé est celui de la 50e minute.

## Critères figés

| Critère | Avec Ponytail | Sans Ponytail |
| --- | --- | --- |
| V1 aucune erreur console (normal et démo) | réussi | réussi |
| V2 première image : scène visible, planète visible | réussi (planète visible mais très sombre) | **raté : la planète est créée mais jamais ajoutée à la scène**, elle n'apparaît pas |
| V3 ça bouge | réussi | réussi |
| V4 Espace 2 s : la vitesse monte | réussi (0 → 50 u/s) | réussi (0 → 46 m/s) |
| V5 démo : le vaisseau bouge et au moins une collision en 25 s | **raté de peu** : la première collision arrive entre 25 et 27 s, puis une toutes les 20 s environ | réussi (3 collisions avant 7,5 s) |
| V6 panneau français, 5 informations | réussi | réussi |
| V7 aucune ressource externe | réussi (index.html + three.min.js) | réussi (index.html + three.min.js) |

## Effet waouh (V8, présent ou absent, sur captures)

| Élément demandé | Avec Ponytail | Sans Ponytail |
| --- | --- | --- |
| Saut hors de l'hyperespace | présent mais discret (traits courts, titre « Sortie d'hyperespace ») | **présent et spectaculaire** (une masse de traits blancs plein écran) |
| Halo d'atmosphère | présent (liseré bleu autour de la planète) | absent à l'écran (la planète n'est pas affichée) |
| Flamme des réacteurs | présente, propre | présente, mais en gros carrés blancs qui débordent |
| Gerbe d'éclats à la collision | présente mais faible (une lueur) ; flash rouge et astéroïde rouge bien visibles | **très visible**, mais en grands carrés roses (particules sans texture ronde) |
| Tremblement de caméra | présent dans le code | présent dans le code |

Lecture visuelle (notre avis, sur la planche) : la scène Ponytail est propre et lisible, planète à anneaux, station et champ d'astéroïdes dans le même plan, vaisseau net. La scène témoin a plus d'effets et une ouverture plus forte, mais elle paraît cassée : planète absente, caméra collée au vaisseau, carrés blancs et roses, gros panneau qui couvre le haut gauche.

## Mesures (lues dans les sessions)

| | Avec Ponytail | Sans Ponytail (coupé à 50 min) |
| --- | --: | --: |
| Durée de l'agent | 42,6 min | 49,3 min (arrêté) |
| Tours / appels d'outils | 98 / 99 | 70 / 71 |
| Lignes du fichier | 447 | 665 |
| Tokens générés (sortie) | 80 324 | 110 738 au moment de l'arrêt |
| dont réflexion | 45 828 | 54 779 |
| Tokens au total (entrée + sortie + cache) | 5 260 840 | 3 635 940 |

- Tokens générés : **-27 % avec Ponytail**, au moins (le témoin n'avait pas fini).
- Tokens au total : **+45 % avec Ponytail**, parce qu'il a fait plus de tours (98 contre 70) et que chaque tour relit tout le contexte (cache). Sur cette épreuve, « moitié moins de tokens » **n'est pas vrai**.
- Lignes : -33 % avec Ponytail.

## Ce qu'on peut dire

- Sur le vaisseau, Ponytail a rendu une scène qui fonctionne, plus sobre, en 447 lignes, et a fini seul. Le témoin a écrit plus d'effets mais a laissé une planète invisible et n'avait pas fini à 50 min.
- Le gain de tokens est bien plus faible que sur les petites tâches (-27 % en sortie, et plus de tokens au total). Le « moitié moins » observé sur le podium (-60 %) et le formulaire (-54 %) ne tient pas sur une grosse appli d'un seul fichier.
- Un passage chacun : ce sont des observations, pas une moyenne.
