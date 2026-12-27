# Neutrino-2 sur une RTX 2060 Super de 8 Go

Neutrino-2 est un modèle de Fermion Research : 26,4 milliards de paramètres, compressés dans 4,8 Go. Je l'ai fait travailler sur une RTX 2060 Super de 8 Go, et j'ai donné les mêmes exercices à Qwen 4 sur une RTX 3060 de 12 Go.

La page officielle : https://huggingface.co/FermionResearch/Neutrino-2

## L'installer

Il faut une carte Nvidia RTX de la série 20 ou plus récente, avec au moins 6 Go de mémoire, sous Windows ou Linux. Il tourne aussi sur les Mac à puce Apple.

```bash
pip install -U fermion-research
```

```bash
fermion chat neutrino-2
```

La licence (Fermion Community 1.1) est gratuite pour un usage personnel. Une entreprise dont les revenus et les fonds levés restent sous un million de dollars doit s'inscrire avant de s'en servir. Le moteur n'est pas un logiciel libre.

## Le contenu du dossier

- `fiches/` : les fiches 3D données au modèle. `fiches/README.md` explique comment s'en servir.
- `plans/` : la demande de chaque scène, objet par objet, mot pour mot. `n2-tornade.json` est le plan de la tornade. `retouches.txt` contient ce que j'ai demandé de refaire après avoir regardé l'image.
- `scenes/` : la tornade, la planète, le trou noir, le dragon et le casse-briques, tels que Neutrino-2 les a écrits. `kit.js` vient de mes fiches.
- `reponses/` : les réponses des deux modèles aux exercices de texte.

## Ouvrir une scène

Les scènes chargent Three.js depuis internet et ont besoin d'un petit serveur local. Depuis ce dossier :

```bash
python3 -m http.server 8000
```

Puis ouvrir `http://localhost:8000/scenes/tornade/` dans un navigateur.

## Ce que j'ai mesuré

Un seul essai par exercice.

| Neutrino-2, RTX 2060 Super | Mesure |
| --- | --- |
| Écriture | 45 à 50 tokens/s |
| Mémoire occupée | 7,8 Go sur 8 |
| Cinq questions sur la licence | 5 bonnes réponses, 12 s |
| Cinq calculs | 5 bonnes réponses, 18 s |
| Casse-briques, première version | 4 min, mais injouable : trois vies perdues en 4 s |
| Casse-briques, après une remarque de joueur | corrigé en 2 min 10, jouable |
| Tornade, avec fiches (première version) | 4 fichiers, 6 essais, 338 s |
| Planète, avec fiches | 8 fichiers, 8 essais, 324 s |
| Planète, en une seule demande | deux écrans noirs, puis arrêt |

## Les limites

- J'ai mâché une partie du travail : le plan de la tornade donne la forme, les couleurs et plusieurs formules. Pour le trou noir, la courbure de la lumière vient d'une fiche.
- Dans son explication pour débutant, Neutrino-2 écrit 832 Go au lieu de 104 Go : il a confondu les bits et les octets.
- Je n'ai pas testé les très longs documents.
