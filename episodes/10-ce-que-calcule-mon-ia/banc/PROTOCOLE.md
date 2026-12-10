# Protocole du banc · épisode « le cerveau de mon IA » (figé le 09/12/2026, avant les essais)

Modèle : Qwen4-35B-A3B UD-IQ4_XS (GGUF, 32 Go), servi par llama-server sur mon serveur (RTX 3060 12 Go + 2060 SUPER 8 Go,
llama-swap, port 8080, contexte 131072). Les chiffres de la vidéo viennent uniquement des fichiers `mesures/`.

| Chapitre | Mesure | Comment | Fichier |
|---|---|---|---|
| 1. Jetons | découpage et nombre de jetons, phrases FR / EN identiques | `POST /tokenize` avec `with_pieces` | `mesures/jetons.json` |
| 2. Mot suivant | 10 candidats et leurs probabilités, 8 mots de suite | `POST /completion`, `n_probs` 10, température 0 | `mesures/mot-suivant.json` |
| 3. Température | même question, 5 tirages à 0 puis 5 à 1 (graines 1-5) | `/v1/chat/completions`, réflexion coupée | `mesures/temperature.json` |
| bonus | combien de « r » dans « strawberry » et « arrière-grand-mère » | réflexion coupée (T 0 + 3 tirages à 1), puis réflexion active (1 tirage) | `mesures/lettres.json` |
| 5. Taille | vitesse de génération, mémoire des cartes ; taille du modèle d'origine et nombre d'experts (page officielle) | `timings` des réponses, `nvidia-smi` ; API Hugging Face | `mesures/vitesse.json`, `mesures/modele-officiel.json` |
| 4. Couches | logit lens (déjà fait) | `couches/` | `couches/mesures/synthese.md` |

Règle : un résultat qui ne sert pas (le piège des lettres réussi par exemple) est dit tel quel, jamais forcé.
