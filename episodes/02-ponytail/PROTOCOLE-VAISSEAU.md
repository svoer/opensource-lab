# Épreuve V · vaisseau 3D · protocole figé avant l'essai (27/11/2026)

Même banc que les tâches A et B ([PROTOCOLE.md](PROTOCOLE.md)) : Pi 1.5.0, Qwen3.8-Flash-Next sur Strata, réflexion medium, mêmes drapeaux ([drapeaux.sh](drapeaux.sh)), deux configurations isolées, seule Ponytail varie.

- Point de départ : un dossier qui contient seulement `three.min.js` (r180, SHA-256 `0d97af92…b7e066`, le même que le banc v2.1).
- Prompt : [prompts/V.txt](prompts/V.txt), mot pour mot pour les deux bras. C'est le prompt vaisseau v2.2 de la chaîne (demande de Sébastien du 26/11), avec deux changements : un paragraphe « Effet waouh » (demande de Sébastien du 27/11 : « une scène qui envoie du woaaaaa ») et la fin adaptée au mode agent (« Écris le fichier index.html dans ce dossier » au lieu de « Réponds uniquement avec le fichier »). Limite portée de 600 à 700 lignes pour faire de la place à ce paragraphe.
- Un seul passage par bras, **sans tour de correction** (le même pour les deux). Ordre : Ponytail d'abord, témoin ensuite (A avait commencé par le témoin).

## Critères (réussi / raté), contrôlés dans le navigateur, 1280 × 720

- V1. La page s'ouvre sans erreur JavaScript dans la console, en mode normal et avec `?demo=1`.
- V2. Première image (après 3 s) : la scène n'est pas noire, la planète est visible.
- V3. Ça bouge : deux captures à 1 s d'écart diffèrent.
- V4. Pilotage : après 2 s d'Espace enfoncé, la vitesse affichée a augmenté.
- V5. Mode démonstration : en 25 s, le vaisseau a bougé (la vue change) et le compteur de collisions est monté au moins une fois.
- V6. Panneau en français avec les cinq informations (vitesse, distance à la station, astéroïdes frôlés, collisions, touches).
- V7. Aucune ressource externe : la page ne charge que `index.html` et `three.min.js`.
- V8. Effet waouh : saut hors de l'hyperespace visible à l'ouverture (étoiles étirées dans les 2 premières secondes), halo d'atmosphère, flamme des réacteurs, gerbe d'éclats à une collision. Chaque élément noté présent ou absent, sur captures.

## Mesures relevées

Durée de l'agent, tokens (entrée, sortie, réflexion, cache), tours, appels d'outils, lignes du fichier. Captures des deux scènes au même instant pour la comparaison visuelle.

Si un essai bloque ou rend une page cassée, il est montré tel quel.
