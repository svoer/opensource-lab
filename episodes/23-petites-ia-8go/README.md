# Trois petites IA sur une carte graphique de 8 Go

Les fichiers de la vidéo « Carte graphique de 8 Go : l'IA gratuite que je te conseille ».
Marlin-4B, Qwen3.5-4B et Gemma 4 E4B, essayés le 29/12/2026 sur une RTX 2060 SUPER de 8 Go.

## Laquelle prendre

**Gemma 4 E4B.** C'est la plus lente des trois, mais elle écrit 75 tokens par seconde et c'est elle qui s'est le moins trompée. Garde Marlin-4B pour les questions courtes. Avec les trois, vérifie le code avant de t'en servir.

| | Marlin-4B | Qwen3.5-4B | Gemma 4 E4B |
| --- | --- | --- | --- |
| Fichier Q4_K_M | [2,7 Go](https://huggingface.co/SimeronAI/Marlin-4B) | [2,7 Go](https://huggingface.co/unsloth/Qwen3.5-4B-GGUF) | [5 Go](https://huggingface.co/unsloth/gemma-4-E4B-it-GGUF) |
| Tokens par seconde | 90 | 89 | 75 |
| Mémoire occupée sur la carte | 3,5 Go | 3,5 Go | 3,6 Go |
| Logique, 4 problèmes posés 3 fois | 10 / 12 | 11 / 12 | **12 / 12** |
| Code, 8 exercices, 19 essais | 9 / 19 | 12 / 19 | **13 / 19** |
| Tokens écrits pour le même exercice (médiane) | 530 | 915 | 1 729 |

Vitesse : moyenne de 6 réponses de 700 tokens, une demande à la fois, contexte de 32 768 tokens. C'est un petit banc, sur une seule carte : il sert à choisir, pas à classer les modèles pour toujours.

## Mes réglages

Le moteur est [llama.cpp](https://github.com/ggml-org/llama.cpp), avec les mêmes options pour les trois modèles :

```
llama-server -m gemma-4-E4B-it-Q4_K_M.gguf -ngl 99 -c 32768 -np 1 -fa on -ctk q8_0 -ctv q8_0 --jinja --reasoning-format deepseek --reasoning-budget 512 --temp 0.3 --top-p 0.9 --seed 42 --chat-template-kwargs '{"enable_thinking":true}'
```

- `-ngl 99` met tout le modèle sur la carte graphique.
- `-c 32768` laisse la place d'une longue conversation.
- `-ctk q8_0 -ctv q8_0` compresse la mémoire de la conversation.
- `--reasoning-budget 512` limite le brouillon à 512 tokens, comme le recommande la fiche de Marlin.

Une fois lancé, ouvre http://127.0.0.1:8080 dans ton navigateur. Marlin a aussi reçu la consigne de sa fiche : « Think concisely and directly inside <think>. Give a clear final answer. »

## Les scènes 3D

Neuf scènes, trois par modèle, dans `scenes/`. Elles ont besoin d'Internet pour charger Three.js, et d'un petit serveur, parce qu'un navigateur refuse d'ouvrir ces fichiers en double clic :

```
cd scenes
python3 -m http.server 8000
```

Puis ouvre http://127.0.0.1:8000/marlin/aurore/, http://127.0.0.1:8000/gemma/lanternes/ ou http://127.0.0.1:8000/gemma/ile/.

### Mon aide

Seuls, les trois modèles ont raté les 800 lanternes. Voici ce que j'ai ajouté :

1. La scène est découpée : un seul fichier demandé à la fois (`demandes/`).
2. Des recettes déjà testées pour l'aurore, l'eau, les montagnes et les objets qui s'envolent (`recettes/`). La demande dit laquelle prendre et avec quelles couleurs.
3. Un vrai navigateur ouvre la page, et le modèle reçoit l'erreur exacte.
4. Deux fichiers ratés ont été relancés, un pour Marlin et un pour Gemma, et un programme a rajouté les lignes d'en-tête que Marlin oubliait.

Il a fallu entre 6 et 12 minutes à chaque modèle pour ses trois scènes. Le détail est dans chaque `mesures.json`.

## Le reste

- `demandes/` : les épreuves et les demandes, mot pour mot.
- `mesures/` : les vitesses, les réponses de chaque essai et les notes.
- `recettes/threejs-webgl` vient de https://github.com/freshtechbro/claudedesignskills (licence MIT, incluse).
