# 5 · Sculta, une phrase devient un objet 3D

Un moteur de modélisation 3D en ligne de commande, fait pour être piloté par une IA : tu décris un objet, l'IA écrit
un petit script, Sculta le construit et l'exporte. Gratuit, licence GPL-3.0.

Lien officiel : https://github.com/wrong-nebula/sculta

## Installer

Testé sur Mac : le paquet npm `sculta-3d`, version 0.4.6 (la version WebAssembly).

```sh
npm install sculta-3d
npx sculta --version     # sculta 0.4.6
```

L'outil fait moins de 2 Mo.

## T'en servir

### Donner les règles à ton IA

Sculta a son propre langage. `sculta spec` affiche sa référence, et le dépôt contient un `SKILL.md` officiel pour les
assistants. J'ai donné les deux à Qwen 4 sur mon serveur, par un petit agent à moi qui renvoie l'erreur au modèle
quand un script échoue.

### Décrire l'objet

Ma demande : « Modélise une tasse à café avec une anse, en céramique bleue, environ 8 cm de haut. Unités en
centimètres. »

L'IA écrit un script, puis Sculta le vérifie et l'exporte :

```sh
sculta eval --strict --critique --out tasse.glb --render tasse.png --size 1024 --draw tasse.svg
```

- **Premier essai** : script reçu en 95,6 s, refusé en 0,45 s (« unexpected character 'é' » : le modèle avait mis des
  commentaires avec des accents).
- **Deuxième essai** : script corrigé en 42,8 s, accepté en 0,46 s. Une tasse étanche, avec le trou de l'anse :
  790 sommets, 1 580 faces, 114,114 cm³, 10,55 × 8,00 × 8,20 cm.

Total : 139,5 secondes. On récupère trois fichiers : `tasse.glb` (le modèle 3D, 40 Ko, pour l'impression ou un autre
logiciel), `tasse.png` (rendu en 4 vues) et `tasse.svg` (un plan avec les cotes).

![La tasse en 4 vues, rendue par Sculta](images/sculta-tasse-4-vues.jpg)

![Le deuxième essai accepté par sculta eval](images/sculta-eval-reussi.jpg)

### Faire tourner l'objet

`sculta render --view iso --size 1080` rend une vue. J'en ai fait 90 (une tous les 4°) pour une rotation complète :
21 secondes en tout, sur le Mac, sans carte graphique.

## Ce qui m'a piégé

- Les accents : demande à ton IA d'écrire ses commentaires sans accents, ou pas de commentaires du tout.

## En résumé

Tu décris un objet en une phrase, une IA gratuite sur ton ordinateur le dessine en 3D, prêt à exporter, avec un outil
de moins de 2 Mo. Il lui a fallu deux essais.
