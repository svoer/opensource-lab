# 8 · DeepTutor, à la place des abonnements de révision

Un tuteur IA : il explique un exercice pas à pas, fait des quiz, aide à réviser à partir de tes cours. Branché sur une
IA qui tourne chez toi, il ne coûte rien. Licence Apache 2.0.

Lien officiel : https://github.com/HKUDS/DeepTutor

## Ce qu'il te faut

DeepTutor ne contient pas d'IA : il se branche sur un modèle. Pour rester gratuit, il faut un serveur de modèle local
(llama.cpp, Ollama ou LM Studio) sur ta machine. Moi : Qwen 4 35B A3B servi par llama.cpp sur une RTX 3060 12 Go.

## Installer

- **Avec Docker** (ce que j'ai fait, sur Linux) :

  ```bash
  docker run -d --name deeptutor --network host \
    -e BACKEND_HOST=127.0.0.1 -e FRONTEND_HOST=127.0.0.1 \
    -v deeptutor-data:/app/data ghcr.io/hkuds/deeptutor:latest
  ```

  Puis ouvre http://127.0.0.1:3782. J'ai utilisé `--network host` : avec le réseau Docker par défaut, le conteneur
  n'arrivait pas à joindre le modèle qui tourne sur la même machine. La commande du README (`-p 127.0.0.1:3782:3782`
  sans `--network host`) suffit si ton modèle est ailleurs.
- **Appli de bureau « Open DeepTutor »** pour Mac, Windows et Linux (d'après la documentation, pas testé) : sur la page
  [Releases](https://github.com/HKUDS/DeepTutor/releases/latest), sans terminal ni Docker.

## Le brancher sur ton IA locale

1. **Settings › Providers** : choisis **llama.cpp** (ou Ollama, LM Studio).
2. Adresse : celle de ton serveur de modèle (par défaut `http://localhost:8080` pour llama.cpp).
3. **Language models** : indique le nom du modèle (moi : `qwen4-35b-a3b`). Aucune clé à mettre.

L'interface est en anglais par défaut.

## T'en servir : un exercice de maths de 4e

Colle l'exercice et dis ce que tu attends. Mon essai :

> Un vélo coûte 240 €. Pendant les soldes, son prix baisse de 15 %. Après les soldes, le magasin augmente le prix soldé
> de 10 %. 1. Quel est le prix pendant les soldes ? 2. Quel est le prix après les soldes ? 3. Est-ce le même prix que si
> on avait directement baissé le prix de départ de 5 % ? Justifie.
>
> Explique-lui pas à pas, avec des mots qu'une élève de 13 ans comprend. Montre la méthode, puis vérifie chaque calcul.

Résultat, en 1 min 4 s de réflexion : **juste** sur les trois questions (204 € ; 224,40 € ; et 228 € pour une baisse
directe de 5 %, donc pas le même prix, 3,60 € d'écart). Il a expliqué pourquoi (les deux pourcentages ne portent pas sur
le même prix de départ) et vérifié chaque calcul.

Demande-lui de **tutoyer** l'élève : sans consigne, il a vouvoyé (« retenez ça »).

## Ce qui m'a piégé

- Le réseau Docker (voir plus haut).
- Une petite faute de français dans la réponse (« Je enlève ») : relis avant de donner la fiche à ton enfant.

## En résumé

Pour expliquer un exercice pas à pas et vérifier les calculs, DeepTutor avec une IA locale tient la route, sans
abonnement. Il te faut une carte graphique correcte (ou un Mac avec assez de mémoire) pour le modèle.
