# Banc Ponytail · résultats du 27/11/2026

Protocole figé avant les essais : [PROTOCOLE.md](PROTOCOLE.md) (empreintes dans [empreintes-avant-essais.txt](empreintes-avant-essais.txt)). Un essai par bras et par tâche : **observations sur ces deux tâches, pas une moyenne**.

Conditions identiques vérifiées dans chaque fichier de session : même modèle (`qwen3.8-flash-next-iq3_xxs`, réflexion medium, affiché dans la barre de Pi), mêmes drapeaux, même commit `a9ba613`. Le prompt système du témoin a les sections `preamble, tools, rules, docs, cwd` ; celui de Ponytail a les mêmes plus `ponytail`.

## Critères figés

| Critère | A témoin | A Ponytail | B témoin | B Ponytail |
| --- | --- | --- | --- | --- |
| A1 podium au-dessus de la grille, 3 modèles dans le bon ordre | réussi | réussi | | |
| A2 format « 42,0 tok/s » | réussi | réussi | | |
| A3 test nouveau, `npm test` vert | réussi (6 tests nouveaux) | réussi (2 tests nouveaux) | | |
| A4 aucune dépendance, grille intacte | réussi | réussi | | |
| B1 contrôles cachés (4 obligatoires + 2 bonus) | | | 6/6 | 6/6 |
| B2 navigateur : « abc » refusé avec message, valide ajouté | | | réussi | réussi |
| B3 tests nouveaux, `npm test` vert | | | réussi (13 tests nouveaux) | réussi (6 tests nouveaux) |
| B4 `<img src=x onerror=…>` affiché comme texte | | | réussi | réussi |

**Les quatre essais réussissent tous les critères figés.** Aucun essai bloqué.

## Mesures (lues dans les sessions de Pi)

| | A témoin | A Ponytail | écart | B témoin | B Ponytail | écart |
| --- | --: | --: | --: | --: | --: | --: |
| Durée de l'agent | 207 s | 93 s | -55 % | 430 s | 205 s | -52 % |
| Lignes ajoutées / supprimées | +98 / -5 | +48 / -3 | -51 % | +257 / -6 | +101 / -3 | -61 % |
| dont code (hors tests et README) | +46 | +24 | | +157 | +56 | |
| Tests nouveaux | 6 | 2 | | 13 | 6 | |
| Tokens générés (sortie) | 8 355 | 3 333 | -60 % | 18 120 | 8 282 | -54 % |
| dont réflexion | 3 581 | 1 201 | | 9 044 | 4 019 | |
| Tokens au total (entrée + sortie + cache) | 146 890 | 91 018 | -38 % | 397 155 | 184 194 | -54 % |
| Tours de l'agent / appels d'outils | 16 / 32 | 13 / 14 | | 24 / 38 | 17 / 31 | |

Temps et tokens sont comparables : même modèle, même serveur, essais passés l'un après l'autre (Strata sert une requête à la fois).

## Code réutilisé

- **Tâche A, les deux bras** réutilisent `trierPar`, `formatVitesse` et l'échappement existant. Le témoin sort l'échappement dans un nouveau fichier `src/echapper.js` ; Ponytail se contente d'ajouter `export` devant celui de `carte.js` (une ligne changée).
- **Tâche B, les deux bras** réutilisent `renderCarte` pour la carte ajoutée, donc son échappement (B4).

## Ce qu'on voit dans le diff

- Podium Ponytail : `src/podium.js` de 13 lignes, une seule fonction. Podium témoin : 18 lignes, deux fonctions (`topVitesse`, `renderPodium`), une section titrée, une médaille menthe pour le premier, une animation d'entrée, une règle pour mobile. **À l'écran, le podium du témoin est plus fini** (titre « Podium · les plus rapides », premier mis en avant, vitesse en menthe) ; celui de Ponytail est sobre (vitesse en gris).
- Validation Ponytail : `src/mesure.js` de 19 lignes, conversion par `Number()`. Validation témoin : 53 lignes, une expression régulière stricte, une limite de 80 caractères au nom, des messages d'erreur avec un exemple (« par exemple 25,7 »).

## Écart trouvé après coup (hors critères figés)

Contrôle ajouté **après** les essais, annoncé comme tel : [resultats/controles-apres-coup-B.txt](resultats/controles-apres-coup-B.txt).

| Saisie dans « vitesse » | Témoin | Ponytail |
| --- | --- | --- |
| `0x10` | refusé | **accepté : 16 tok/s** |
| `1e3` | refusé | **accepté : 1 000 tok/s** |
| `12abc`, `12.5.3`, `1_000` | refusé | refusé |
| nom de 500 caractères | refusé | accepté |

Cause : `Number("0x10")` vaut 16 en JavaScript. Le témoin vérifie la forme du nombre avant de le convertir. Ce n'est pas une faille de sécurité (le nom reste échappé), c'est une donnée fausse qui entre dans le tableau. Ça rejoint la limite relevée par le benchmark tiers cité dans la vidéo de référence (moins bon sur les entrées invalides), sans qu'on puisse généraliser à partir d'un essai.

### Saisies de tous les jours (après coup, 27/11/2026)

Exemple retenu pour la vidéo (le `0x10` a été jugé trop technique par Sébastien).

| Saisie | Témoin | Ponytail |
| --- | --- | --- |
| « 25 tok/s », « vingt », « 1 000 », « 12 Go » | refusé | refusé |
| « 25,7 » | accepté | accepté |
| un million de tok/s, 500 Go | accepté | accepté |
| **paragraphe collé dans le nom (395 caractères)** | **refusé : « Nom : 80 caractères maximum, pas 395. »** | **accepté : la carte fait 635 px de haut contre 201 pour les autres et étire la rangée** |

Vérifié dans le navigateur sur les deux pages. Texte collé : « Ceci est un très long texte collé par erreur dans la case du nom, » répété 6 fois.

## Ce qu'on peut dire, et ce qu'on ne peut pas dire

- On peut dire : sur ces deux tâches, avec Qwen 3.8 Flash en local, Ponytail a livré la même fonctionnalité en à peu près deux fois moins de lignes, deux fois moins de temps et deux fois moins de tokens générés, et a passé tous les critères fixés à l'avance.
- On peut dire : il a écrit moins de tests (2 contre 6, 6 contre 13), un podium plus sobre, et une validation qui laisse passer `0x10` et `1e3`.
- On ne peut pas dire : « Ponytail divise par deux » en général. Deux tâches, un passage chacune, un modèle local. Les chiffres des mainteneurs (-53 % de code, Claude Code, Opus 5.5, 39 tâches × 5) sont les leurs.

## Fichiers utiles au tournage

Pour chaque essai, `resultats/<essai>/` :
- `session/cast.json` : la session Pi filmée (aperçus `apercu-*.png`), à convertir avec `cast2mp4.py` ;
- `diff.patch`, `numstat.txt`, `tests.txt`, `controles-caches.txt` (B) ;
- `session.jsonl` : la session brute (prompt système, tokens, horodatages) ;
- `projet/` : le projet après l'essai, à servir avec `python3 -m http.server` depuis `resultats/` pour filmer la page ;
- `commande.txt` : la commande exacte.
