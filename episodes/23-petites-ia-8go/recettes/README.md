# Skills 3D pour petits modèles

Cinq fiches de travail à donner à une IA pour qu'elle construise des scènes 3D avec Three.js (WebGL 2). Les premières ont été écrites pour Dory 2.0 4B (épisode 18). `threejs-shaders` a été ajoutée pour cette vidéo. Elles sont en anglais, comme les demandes données aux trois modèles.

| Dossier | Contenu |
|---|---|
| `threejs-kit` | `kit.js`, un module testé (image, halo, rayons, vent, eau, neige, lampes, ciel), avec son mode d'emploi |
| `threejs-recipes` | Comment construire chaque objet : sapin, cadeau, île en cubes, saule, champ, fleurs, nuages, planète, anneaux |
| `threejs-shaders` | Recettes testées pour l'eau, l'aurore, les objets par milliers, les montagnes et la mer de nuages |
| `mise-en-scene-3d` | Composition, tailles, couleurs, lumière et caméra |
| `threejs-webgl` | Skill public repris tel quel de https://github.com/freshtechbro/claudedesignskills (licence MIT, fichier `LICENSE`) |

## La méthode

1. Copier `kit.js` dans le dossier de la scène.
2. Demander un seul fichier par objet, dans une conversation neuve à chaque fois.
3. Ouvrir la page, renvoyer au modèle l'erreur exacte, ou décrire ce qui ne va pas avec des mots simples.
4. Remettre en place les fichiers déjà validés s'il y a touché.

## À savoir

- Pour l'île, le blé, le sapin et la planète, le modèle assemble lui-même les briques.
- Pour le trou noir, l'exemple contient déjà la courbure de la lumière et un disque gris : le modèle part de cette recette.
