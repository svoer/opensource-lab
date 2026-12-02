# Banc Ponytail · Le Lab (OPENSOURCE LAB)

Le banc de la vidéo [« −54 % de tokens avec Ponytail sur une IA locale ? Je l'ai mesuré »](https://youtu.be/UpFUMmik624).
Même demande, même modèle (Qwen 3.8 Flash servi par Strata sur une RTX 3060 12 Go, agent Pi 1.5.0), avec et sans Ponytail.

Ponytail (le projet testé) : https://github.com/DietrichGebert/ponytail

| Tâche | Tokens générés sans Ponytail | Avec Ponytail | Écart |
| --- | --: | --: | --: |
| A · ajouter un podium | 8 355 | 3 333 | −60 % |
| B · formulaire avec saisie invalide | 18 120 | 8 282 | −54 % |

Les quatre essais A et B réussissent tous les critères fixés avant les essais. Mais un paragraphe collé à la place d'un nom
passe avec Ponytail, pas sans (contrôle ajouté après coup, annoncé comme tel). Sur la scène 3D d'un seul fichier, c'est la
version Ponytail la plus complète, finie seule en 42 minutes ; sans Ponytail, la planète n'est jamais affichée.

Un passage par tâche : ce sont des observations sur trois tests, pas une moyenne.

## Ce qu'il y a ici

- `PROTOCOLE.md`, `PROTOCOLE-VAISSEAU.md` : les protocoles, écrits avant les essais (empreintes dans `empreintes-avant-essais.txt`).
- `RESULTATS.md`, `RESULTATS-VAISSEAU.md` : les résultats détaillés.
- `prompts/` : les demandes envoyées, mot pour mot.
- `projet-demo/` : la petite appli sur laquelle travaillent les tâches A et B ; `vaisseau-base/` : le dossier de départ de la scène 3D.
- `essai.py`, `lire-systeme.py`, `verifier-chargement.sh`, `drapeaux.sh` : lancement d'un essai et vérification que Ponytail
  est bien dans le prompt système d'un côté et absent de l'autre.
- `resultats/<essai>/` : pour chaque essai, la commande, le diff écrit par le modèle, les mesures, les tests et les contrôles cachés.
- `controles/`, `resultats/controles-apres-coup-B.txt` : les contrôles, dont ceux ajoutés après coup.
- `scenes/V-temoin`, `scenes/V-ponytail` : les deux scènes 3D telles qu'écrites. Ouvre `index.html` dans un navigateur.
- `captures-vaisseau/` : les images des deux scènes.

Les sessions brutes de Pi ne sont pas publiées : elles contiennent le prompt système complet de la machine du test.
Les chiffres de `RESULTATS.md` en sont tirés.

## Refaire le test

Les scripts appellent le serveur du test par `ssh serveur` : remplace ce nom par ta machine. Installe Ponytail dans une
configuration Pi isolée, pour ne pas toucher la tienne :

```bash
PI_CODING_AGENT_DIR=$HOME/pi-pony-ponytail pi install git:github.com/DietrichGebert/ponytail@ebd8654c2c627f721eb8f9c0d1bd4090a29f9e10
```
