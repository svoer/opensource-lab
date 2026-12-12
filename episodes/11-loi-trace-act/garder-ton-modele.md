# Garder ton modèle chez toi

Choisis le modèle dont tu te sers vraiment, puis copie ces trois choses sur un disque externe.

1. **Les fichiers du modèle.** Pour Qwen 4 en version compressée, deux fichiers `.gguf`, 32 Go en tout.
2. **Le moteur.** [llama.cpp](https://github.com/ggml-org/llama.cpp), avec la version exacte qui fait tourner ton modèle.
   Garde le programme compilé et le code source.
3. **La licence.** Le fichier `LICENSE` de la page du modèle. Celle de Qwen 4 est Apache 2.0 : elle permet de l'utiliser,
   de le copier et de le modifier, sans date de fin.

Pour installer Qwen 4 en une ligne : [05-qwen4-en-1-clic](../05-qwen4-en-1-clic/). Le script met tout dans `~/qwen4`.

## Vérifier la copie

Dans le dossier du modèle, sur Linux :

```bash
find . -type f ! -name SHA256SUMS -exec sha256sum {} + > SHA256SUMS
```

Copie le dossier entier, puis dans la copie :

```bash
sha256sum -c SHA256SUMS
```

Chaque ligne doit finir par `OK` (ou `Réussi` sur un système en français).

## Partager le modèle à la maison

[Open WebUI](https://github.com/open-webui/open-webui) donne un compte à chacun dans le navigateur, avec un seul modèle qui
tourne sur une seule machine.
