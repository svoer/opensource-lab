# Qwen 4 sur les deux cartes gratuites de Kaggle, branché à OpenCode ou Pi

Les fichiers de la vidéo « N'achète pas de carte graphique : 32 Go gratuits pour ton IA ».
Le notebook fait tourner Qwen 4 (ou Muse Glimmer 1.5) sur les deux cartes T4 que Kaggle prête, 32 Go en tout. Les lanceurs branchent ensuite OpenCode ou Pi, sur ton ordinateur, à ce modèle.

## À lire avant de te lancer

- Le règlement de Kaggle interdit les fermes de serveurs. Un employé a écrit que s'en servir seulement pour héberger une IA peut valoir un **bannissement** : [la discussion](https://www.kaggle.com/discussions/product-feedback/766456). Brancher OpenCode ou Pi entre dans ce que Kaggle vise : c'est ton compte et ta décision.
- Tu n'as droit qu'à un seul compte : [les conditions](https://www.kaggle.com/terms).
- Tes demandes et tes fichiers partent sur un ordinateur de Kaggle. N'envoie rien de confidentiel.
- Le lien « VSCode Compatible URL » donne accès à ta session. Ne le montre à personne. Les lanceurs le lisent dans le presse-papiers, ne l'affichent pas et le vident ensuite.

## 1. Le notebook dans Kaggle

1. Sur kaggle.com : **Create > New Notebook**, puis **File > Import Notebook** et choisis `kaggle-32go.ipynb`.
2. **Settings > Accelerator > GPU T4 x2**, et Internet activé (il faut un compte vérifié par téléphone).
3. Dans la première cellule, `MODELE = "qwen4"` ou `"glimmer"`.
4. **Run All**, puis attends le mot **PRÊT**.
5. La cellule 4 fait un essai dans Kaggle : change la demande et relance-la.
6. À la fin, éteins la session.

## 2. Brancher OpenCode ou Pi (facultatif, à tes risques)

Dans Kaggle : **Run > Kaggle Jupyter Server**, copie **VSCode Compatible URL**.

**Windows** : télécharge `kaggle-32go.zip`, clic droit, **Extraire tout**.

| Fichier | Ce qu'il fait |
| --- | --- |
| `1-INSTALLER.bat` | Installe Node.js si besoin, puis OpenCode et Pi (une seule fois) |
| `2-CODER-AVEC-OPENCODE.bat` | Branche OpenCode au modèle de Kaggle |
| `3-CODER-AVEC-PI.bat` | Branche Pi au modèle de Kaggle |

Si Windows affiche « Windows a protégé votre ordinateur » : **Informations complémentaires**, puis **Exécuter quand même**.

**Mac** : `KAGGLE-MAC.command` dans le même zip, puis 1, 2 ou 3. Il faut Node.js ([nodejs.org](https://nodejs.org)). Si macOS bloque le fichier : clic droit, **Ouvrir**.

Tout ce que l'IA écrit arrive dans `Documents/projets-kaggle`. Ton `opencode.json` habituel n'est pas modifié.

Les lanceurs Windows n'ont pas été essayés sur un vrai PC Windows : la vidéo a été tournée sur Mac.

## Ce que j'ai mesuré (Kaggle, deux T4, décembre 2026)

- De Run All au mot PRÊT : environ 8 minutes
- Qwen 4 : de 49 à 58 tokens par seconde sur quatre essais
- Muse Glimmer 1.5 : 47 tokens par seconde
- Consignes envoyées au départ : presque 8 000 tokens pour OpenCode, moins de 2 000 pour Pi

Kaggle coupe la session au bout de 40 minutes sans modification de la page (« Are you still there? »), même si ton IA travaille : reviens la voir de temps en temps.

## Les modèles

- [Qwen4-35B-A3B, fichier UD-Q4_K_M](https://huggingface.co/unsloth/Qwen4-35B-A3B-GGUF)
- [Muse Glimmer 1.5 30B](https://huggingface.co/meta-models/Muse-Glimmer-1.5-30B-GGUF)
- Moteur : [llama.cpp b13710](https://github.com/ggml-org/llama.cpp/releases/tag/b13710), vérifié par empreinte au téléchargement
