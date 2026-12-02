# Protocole · banc Inkling 2 Mini 3,5 bits · figé le 01/12/2026 avant le premier essai

Machine : le serveur du Lab, RTX 3060 12 Go (carte 0), Intel i9-10900F, 62 Go de RAM. La RTX 2060 Super (carte 1) n'est pas utilisée par le banc ; elle garde son service habituel.

## Les deux bras

| Bras | Modèle | Moteur | Contexte |
| --- | --- | --- | --- |
| A, « ce que j'ai » | Inkling 2 Mini SQ-10 | Strata 0.2.21, moteur 0.1.67 CUDA | 131 072 tokens, 1 requête à la fois |
| B, « le nouveau » | `Inkling-2-Mini-GSQ-RCO-IQ3_S.gguf` (11 425 259 648 octets, SHA-256 `8a3515374c3cd9b65a1677b17e805bb1e32df8e98756e5f0d2fe1837d62aa4cb`), [ISTA-DASLab](https://huggingface.co/ISTA-DASLab/Inkling-2-Mini-GSQ-RCO-GGUF) | llama.cpp b12894 CUDA | 131 072 tokens, 1 requête à la fois |

Les commandes exactes de lancement sont notées dans `resultats/commandes.txt` au moment où elles sont lancées.

## Les épreuves

Prompts mot pour mot, identiques pour les deux bras (empreintes SHA-256) :

- `prompts/vaisseau.txt` · copie de `episodes/harness/banc/visuel/prompt-vaisseau.txt`
- `prompts/tetris.txt` · copie de `benchmarks/journee/epreuves/07-tetris.md`
- `prompts/phare.txt` · nouvelle scène, écrite le 01/12/2026

```text
a955ab56a42bb4d83ae5711f1b726a47b33c0c30ee3cdc7a800cb7c7a047d546  prompts/phare.txt
8e6508a2501e0c2c3732331c458c6ebbb2e3227d9bba5042ee7a5549b0a0b96f  prompts/tetris.txt
cbc3638f8d01ea8f393cb0d8ab213f8297b0e6c003d17eaf91a3a5305bdb8833  prompts/vaisseau.txt
0d97af92d461f728ed74357dfb0fd346985e425d4acbe7e291495e3749b7e066  base/three.min.js
```

## Règles

- Agent : Pi 1.7.0, configuration isolée `~/pi-ink35` (copie de `~/pi-lab`, mêmes 5 skills), niveau de réflexion « medium », outils par défaut, 16 384 tokens au plus par réponse. La configuration habituelle n'est pas touchée.
- Un essai = un dossier neuf (avec `three.min.js` pour les deux scènes 3D, vide pour le Tetris), une épreuve à la fois, **20 minutes au plus** (`lancer.py`).
- **Un tour de correction permis** par essai : seulement si la page a une erreur JavaScript ou reste noire ; le message envoyé est l'erreur telle que le navigateur la donne, rien d'autre. 20 minutes au plus.
- Relevé par essai : durée, fin (arrêt seul, hors délai, plantage), fichier écrit ou non, tokens lus dans la session Pi.
- Scènes 3D filmées image par image (`rec_vaisseau.cjs`, horloge simulée, `?demo=1`) ; Tetris joué par `rec_tetris.cjs` (lignes comptées). Jugement à l'œil en mots simples, aucun chiffre inventé.
- Mesures de mémoire, de contexte et de vitesse : à 1 client, mémoire lue par `nvidia-smi` une fois le modèle chargé et après un essai.
- Passage 1 : bras A puis bras B. Un passage 2 dans l'ordre inverse si le temps le permet ; sinon le dire comme limite.

## Limites connues avant de commencer

- Les deux bras n'ont pas le même moteur : l'écart mesuré mélange le fichier et le moteur.
- Strata servait Qwen 3.8 Flash (preset « IQ3_XXS 128K (2) ») avant le banc ; il est remis en place à la fin.
