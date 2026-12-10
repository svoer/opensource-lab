# 10 · J'ai ouvert Qwen4 : voilà ce que mon IA calcule vraiment

Les fichiers de la vidéo : les questions posées mot pour mot, les mesures brutes et le programme qui arrête le modèle après
n'importe quelle couche pour lire ce qu'il dirait à cet endroit (logit lens).
Toutes les mesures ont été faites le 09/12/2026 sur mon serveur.

Modèle : [Qwen4-35B-A3B](https://huggingface.co/Qwen/Qwen4-35B-A3B), en version compressée `UD-IQ4_XS` (GGUF, 32 Go),
servi par [llama.cpp](https://github.com/ggml-org/llama.cpp) (llama-server, build b12977), sur une RTX 3060 12 Go et une
RTX 2060 SUPER 8 Go, avec 64 Go de mémoire vive.

## Le dossier

| Dossier | Ce qu'il contient |
| --- | --- |
| [banc/](banc/) | le protocole, écrit avant les essais, et `banc.py`, qui pose toutes les questions au serveur et enregistre les réponses |
| [mesures/](mesures/) | les réponses brutes du serveur : jetons, mot suivant, température, lettres, vitesse, réglages |
| [couches/](couches/) | le logit lens : le programme, la modification de llama.cpp, les phrases testées et les mesures couche par couche |

## Ce que disent les mesures

| Dans la vidéo | Mesure | Fichier |
| --- | --- | --- |
| vocabulaire de 248 320 jetons, 2 048 nombres par jeton, 40 couches | `vocab_size`, `hidden_size`, `num_hidden_layers` | `mesures/config-officielle.json` |
| 256 experts, 8 choisis + 1 partagé ; fichier d'origine 113,65 Go | page officielle du modèle | `mesures/modele-officiel.json` |
| « arrière-grand-mère » coupé en 4 jetons | découpage du serveur | `mesures/jetons.json` |
| « Le chat dort sur le » : canapé (jeton ` can`), puis lit | les 10 premiers candidats et leurs probabilités | `mesures/mot-suivant.json` |
| même nom 5 fois à température 0, noms différents à 1 | 5 tirages à 0, 5 à 1 | `mesures/temperature.json` |
| sans réflexion : « 4 » r en 0,43 s ; avec réflexion : « 5 » en 189 jetons et 3,83 s | réponses et temps | `mesures/lettres.json` |
| le mot écrit lettre par lettre devient 20 jetons | découpage du serveur | `mesures/epellation.json` |
| entre 37,7 et 57,5 jetons par seconde | 3 essais, serveur au calme | `mesures/vitesse-calme.json` |
| « jour » : *night* en tête dès la couche 29 (98,9 % à la couche 33), *nuit* seulement à partir de la couche 38 | logit lens | `couches/mesures/synthese.md` |
| Australie : Canberra passe de 12,5 % à 97,1 % entre les couches 33 et 34 ; Sydney ne dépasse jamais 1,4 % | logit lens | `couches/mesures/synthese.md` |

## Refaire les mesures chez toi

Avec un llama-server qui sert le modèle sur le port 8080 :

```
python3 banc/banc.py mes-mesures
```

## Le logit lens

Le modèle calcule 40 couches, puis sa table de sortie donne une note à chaque jeton. Le logit lens arrête le calcul après
`k` couches et applique directement la table de sortie : on lit ce qu'il dirait s'il devait répondre à cet endroit.
C'est une approximation : les couches du milieu ne sont pas faites pour être lues comme ça.

1. Récupère llama.cpp au commit `94c8dd3`, puis applique la modification (elle ajoute la variable `LENS_LAYERS`) :
   `python3 couches/patch.py llama.cpp/src/models/qwen4exp.cpp`
2. Compile llama.cpp, puis `couches/lens.cpp` en le liant à `libllama`.
3. Lance une couche à la fois : `LENS_LAYERS=34 ./lens Qwen4-35B-A3B-UD-IQ4_XS-00001-of-00002.gguf couches/prompts.tsv 8`
   (une ligne JSON par phrase : les 10 premiers jetons et le rang des mots attendus).
4. `python3 couches/synthese.py > couches/mesures/synthese.md` refait le tableau couche par couche.

`prompts.tsv` : Australie, Canada, tour Eiffel, chaud. `prompts2.tsv` : grand, water, jour, ciel.
