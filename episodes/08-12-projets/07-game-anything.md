# 7 · Game-Anything, apprendre en jouant

Tu écris ce que tu veux comprendre, ton assistant IA en fait un petit jeu où il faut appliquer la règle pour gagner.
Gratuit, licence MIT.

Lien officiel : https://github.com/HKUDS/Game-Anything

Ce n'est pas une appli : c'est un « harnais » pour assistant de code (des skills, un outil `ga` et 31 gabarits de
jeux).

## Installer

Testé sur Mac, version 0.1.1.

```sh
git clone https://github.com/HKUDS/Game-Anything.git
cd Game-Anything
npm ci
```

Les vérifications complètes (`ga validate`, `ga verify`) demandent en plus `npx playwright install chromium` (d'après
la documentation, pas testé).

## T'en servir

### Demander un jeu

Le parcours complet du projet (9 étapes, questions au joueur, revues) est prévu pour Claude Code ou Codex. Moi, j'ai
fait plus court : un petit agent à moi donne à Qwen 4 sur mon serveur un gabarit existant (« timing-arcade » : agir au
bon moment d'un mouvement qui se répète), et le modèle écrit le thème et les règles du jeu.

Ma demande : « Je veux comprendre la résonance : pourquoi il faut tirer la corde d'une cloche d'église au bon moment
pour la faire sonner de plus en plus fort. »

Réponse en 313,6 secondes, acceptée par le gabarit du premier coup. La règle écrite par l'IA : tirer la corde dans le
sens où la cloche va déjà, quand elle passe au milieu de sa course.

### Vérifier et jouer

```sh
node harness/cli/ga.mjs spec-check <dossier du jeu> --lint      # « contract is well formed »
node harness/cli/ga.mjs serve <dossier du jeu>                  # ouvre le jeu dans le navigateur
node harness/cli/ga.mjs arena <dossier du jeu> --n 32 --policies informed,random
```

L'arène fait jouer des robots : celui qui applique la règle gagne 32 parties sur 32, celui qui joue au hasard 0 sur 32.
La règle décide donc bien de l'issue. Ma partie au clavier : gagnée, 20 tirs réussis, 2 en retard, 3 130 points.

![La victoire dans Bell Resonance](images/game-anything-victoire.jpg)

## Ce qui m'a piégé

- **Deux sources inventées.** L'IA a cité deux pages OpenStax qui n'existent pas (erreur 404). Le gabarit ne vérifie
  pas les liens : vérifie-les toi-même.
- **Le dessin ne suit pas** : le gabarit n'a que trois décors, la cloche est dessinée comme une lanterne.
- **Pas de français** : le gabarit n'accepte que l'anglais et le chinois simplifié.

## En résumé

L'idée est excellente et le jeu marche, mais l'IA peut inventer ses sources. Pas encore prêt pour apprendre sans
vérifier derrière.
