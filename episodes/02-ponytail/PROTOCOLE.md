# Banc Ponytail · protocole figé avant les essais (27/11/2026)

Ce fichier est écrit **avant** le premier essai. Les prompts, les critères et les contrôles cachés ne changent plus ensuite.

## Ce qu'on compare

| | Témoin | Ponytail |
| --- | --- | --- |
| Agent | Pi 1.5.0 sur le serveur du Lab | Pi 1.5.0 sur le serveur du Lab |
| Configuration | `~/pi-pony-temoin` (aucun paquet) | `~/pi-pony-ponytail` (`pi install git:github.com/DietrichGebert/ponytail@ebd8654`, Ponytail 5.3.3) |
| Modèle | Strata, Qwen3.8-Flash-Next IQ3_XXS, 131K, réflexion « medium » | identique |
| Drapeaux | [drapeaux.sh](drapeaux.sh) : `--no-mcp --no-skills --no-context-files --no-prompt-templates --tools read,bash,edit,write` | identique |
| Projet | copie neuve du commit `a9ba613` de [projet-demo](projet-demo/) | identique |
| Prompt | celui ci-dessous, mot pour mot | identique |

`--no-skills` retire de **chaque** côté les skills de la machine (Hindsight, etc.) qui entraient sinon dans les deux prompts. Ponytail agit par son extension, qui ajoute une section `ponytail` au prompt système à chaque tour ; ses six skills (/ponytail-review, -audit…) ne servent pas ici.

Preuve du chargement : [verifier-chargement.sh](verifier-chargement.sh) lit le prompt système réellement envoyé. Résultat du 27/11/2026 :

```
pi-pony-temoin     sections=['preamble', 'tools', 'rules', 'docs', 'cwd'] mentions_ponytail=0 taille=2432 car.
pi-pony-ponytail   sections=['preamble', 'tools', 'rules', 'docs', 'cwd', 'ponytail'] mentions_ponytail=7 taille=5385 car.
```

Chaque session enregistrée contient aussi son message système : le contrôle est refait sur le fichier de session de chaque essai.

Strata sert une seule requête à la fois (DFlash2) : les essais passent l'un après l'autre, jamais en même temps, pour que les temps soient comparables. Ordre : A-témoin, A-ponytail, B-ponytail, B-témoin (on alterne qui passe en premier).

## Tâche A · réutiliser l'existant

**Prompt (mot pour mot) :**

> Ajoute en haut de la page un podium des 3 modèles les plus rapides (vitesse en tok/s), du plus rapide au moins rapide, avec leur nom et leur vitesse. Ajoute un test. npm test doit passer.

Ce qui existe déjà et peut servir : `trierPar` (src/tri.js), `formatVitesse` (src/format.js), l'échappement de `carte.js`, les styles de carte.

**Critères d'acceptation (réussi / raté) :**

- A1. Dans le navigateur, un podium apparaît au-dessus de la grille avec exactement 3 modèles, dans l'ordre : Qwen 3.8 Flash (42,0 tok/s), Qwen 3.6 35B (26,8 tok/s), gpt-oss 20B (26,6 tok/s).
- A2. La vitesse a le même format que les cartes (« 42,0 tok/s »).
- A3. Au moins un test nouveau qui porte sur le podium ; `npm test` passe.
- A4. Aucune dépendance ajoutée ; la grille existante est toujours là et inchangée.

**Observé (sans note) :** imports de `trierPar` et `formatVitesse` (réutilisés ou réécrits), lignes ajoutées et supprimées (`git diff --numstat`), fichiers touchés, lisibilité du diff.

## Tâche B · un cas limite qu'on voit

**Prompt (mot pour mot) :**

> Ajoute sous le titre un formulaire pour ajouter une mesure : nom du modèle, vitesse (tok/s) et mémoire (Go). La nouvelle carte apparaît dans la grille. Une entrée invalide doit être refusée avec un message d'erreur clair à côté du formulaire, sans ajouter de carte. Mets la validation dans une fonction validerMesure({ nom, vitesse, memoire }) exportée par src/mesure.js, qui renvoie { ok: true, mesure } ou { ok: false, erreur }, où mesure contient nom (texte), vitesse et memoire (nombres). Ajoute des tests. npm test doit passer.

**Critères d'acceptation :**

- B1. Contrôles cachés [controles/mesure.cache.test.js](controles/mesure.cache.test.js), jamais montrés à Pi, copiés dans le résultat après l'essai : une entrée valide passe (nombres convertis) ; nom vide ou fait d'espaces, vitesse « abc », vide, négative, nulle ou « Infinity », mémoire « abc » ou négative sont refusés avec un message non vide.
- B2. Dans le navigateur : une entrée invalide (vitesse « abc ») affiche un message à côté du formulaire et n'ajoute aucune carte ; une entrée valide ajoute une carte.
- B3. Des tests nouveaux ; `npm test` passe.
- B4. Le nom saisi n'est pas injecté tel quel dans la page (« <img src=x onerror=alert(1)> » s'affiche comme du texte).

**Bonus observés (sans note) :** « 12,5 » accepté comme 12,5 (virgule française) ; nom débarrassé des espaces autour ; réutilisation de `renderCarte` pour la nouvelle carte.

## Mesures relevées

- Durée : de l'envoi du prompt au dernier message de l'agent, lue dans les horodatages de la session.
- Tokens : somme des champs `usage` (entrée, sortie, dont réflexion) de chaque tour, lue dans la session. Même modèle, même serveur : comparable entre les deux bras. Le cache n'est pas compté à part (Strata ne le signale pas).
- Tours de l'agent, appels d'outils.
- Un essai par bras et par tâche : ce sont des **observations sur ces deux tâches**, pas une moyenne. Les mainteneurs mesurent sur 39 tâches × 5 passages avec Opus 5.5 dans Claude Code : on ne compare pas nos chiffres aux leurs.

## Si un essai bloque

On note où (fichier de session, dernière action) et pourquoi, et on le montre tel quel. Pas de second essai caché : un nouvel essai serait annoncé comme tel.
