# Tableau du Lab

Page qui affiche des modèles d’IA (données de démonstration) : vitesse, mémoire, note de la grille.

- `npm start` puis http://localhost:4173
- `npm test` : tests (node:test, aucune dépendance)

## Organisation

- `src/donnees.js` : les mesures
- `src/format.js` : mise en forme des nombres (vitesse, mémoire, note)
- `src/tri.js` : tri et filtre génériques
- `src/carte.js` : HTML d'une carte de modèle
- `src/app.js` : assemble la page
