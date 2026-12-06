# 9 · Hob, à la place de ChatGPT et Claude

Une appli de discussion avec une IA qui tourne **sur ton ordinateur**. Au premier lancement, Hob choisit tout seul le
meilleur modèle ouvert qui tient dans ta machine et l'installe. Il sait aussi écrire et lancer du code pour toi (par
exemple pour tracer un graphique à partir d'un tableau). Licence MIT.

Lien officiel : https://github.com/FrigadeHQ/hob

## Installer

Téléchargements officiels :
[Mac](https://github.com/FrigadeHQ/hob/releases/latest/download/Hob-mac-arm64.dmg) ·
[Windows](https://github.com/FrigadeHQ/hob/releases/latest/download/Hob-windows-x64.exe) ·
[Linux](https://github.com/FrigadeHQ/hob/releases/latest/download/Hob-linux-x86_64.AppImage)

- **Mac** (testé, version 0.2.6, Mac mini M4 32 Go) : ouvre le DMG, glisse Hob dans Applications. Signé par Apple.
- **Windows et Linux** : pas testés.

Au premier lancement, Hob a choisi **Gemma 4 26B** pour mon Mac et l'a téléchargé : prévois **plus de 20 Go** de place
libre (21 Go chez moi) et un peu de patience. Le modèle choisi dépend de ta mémoire : sur une machine plus modeste, il
en prendra un plus petit.

L'interface est en français.

## T'en servir : un graphique à partir d'un tableau

1. Colle ton tableau dans la discussion (moi : le coût annuel de mes abonnements, une ligne par service).
2. Demande précisément ce que tu veux, par exemple : « Fais un graphique en barres horizontales, trié, avec le total en
   titre, en sarcelle sur fond gris bleu. »
3. Hob écrit du code, le lance, et te donne l'image. Sur mon test : environ **45 secondes**, et le total était juste
   (1 577,52 €).
4. Si quelque chose ne va pas, dis-le simplement. J'ai demandé « la plus chère en haut, format français, marge à
   droite » : nouvelle version en 45 secondes, tri et marge corrigés.

![Le graphique corrigé par Hob](images/hob-graphique-corrige.png)

Les fichiers (image, données en CSV, graphique interactif) sont rangés dans ton dossier Documents, sous `Hob`.

## Ce qui m'a piégé

- Le premier graphique était trié à l'envers (le plus cher en bas).
- Les nombres de l'image restent au format anglais (« 1,577.52 € ») même après ma demande ; le graphique interactif,
  lui, était au bon format (« 1 577,52 € »).
- Je n'ai pas encore vérifié qu'il marche wifi coupé (c'est promis par le projet).

## En résumé

Pour discuter, résumer, et transformer un tableau en graphique sans abonnement ni envoi de tes données, Hob fait le
travail. Il lui faut de la place (plus de 20 Go) et de la mémoire.
