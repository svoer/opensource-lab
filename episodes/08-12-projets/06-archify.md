# 6 · Archify, la carte d'un projet de code

Tu pointes un projet de code que tu ne connais pas, tu obtiens une carte cliquable de son fonctionnement, et chaque
boîte renvoie aux lignes du code qui la prouvent. Gratuit, licence Apache-2.0.

Lien officiel : https://github.com/tt-a1i/archify

## Installer

Testé sur Mac, `archify` 3.3.5, avec Node.

```sh
git clone https://github.com/tt-a1i/archify.git
node archify/archify/bin/archify.mjs doctor     # « Archify is ready »
```

## T'en servir

Archify a deux parties : une analyse sans IA, immédiate, et un schéma dessiné par ton assistant IA puis vérifié par
Archify.

### 1. L'analyse sans IA

```sh
node archify/archify/bin/archify.mjs code-analysis prepare <dossier du projet> --out analyse --language ts
```

Mon projet de test : `ky`, un client HTTP open source en TypeScript. Pense à installer ses dépendances avant
(`npm i --ignore-scripts` dans son dossier).

Chez moi : **2,8 secondes**, 52 fichiers analysés, 93 dépendances, 161 fonctions, 6 modules, 16 constats. En tête :
5 modules qui tournent en rond, et la fonction `deepMergeInternal`, la plus compliquée du projet (complexité 61 sur
159 lignes). Le résultat est un « Atlas » interactif.

![L'Atlas d'Archify sur le projet ky](images/archify-atlas.jpg)

### 2. Le schéma, dessiné par l'IA et vérifié par Archify

L'IA lit le dépôt et écrit un `candidate.json` (boîtes, relations, et pour chacune le fichier et les lignes qui la
prouvent). Puis Archify vérifie tout :

```sh
node archify/archify/bin/archify.mjs finalize architecture candidate.json ky.html --repo-root ky --quality showcase --json
```

Archify est prévu comme skill pour Claude Code, Codex ou Cursor. Moi, j'ai donné le skill officiel et le code de ky à
Qwen 4 sur mon serveur, par un petit agent à moi.

- Essai 1 (299,3 s) : refusé, la langue « fr » sans traduction, et une preuve qui pointait au-delà de la fin d'un
  fichier.
- Essais 2 et 3 (88,1 s et 88,7 s) : refusés, un sous-titre trop petit pour être lu.
- Essai 4 (88,1 s) : **tout est validé**.

Total : 574,7 secondes, soit environ dix minutes. Le schéma a 11 boîtes et 10 relations. Clic sur une boîte : sa fiche
montre le fichier et les lignes qui la prouvent (par exemple la classe Ky, `source/core/Ky.ts`, lignes 230 à 240).

![La fiche de la classe Ky, avec sa source vérifiée](images/archify-classe-ky.jpg)

## Ce qui m'a piégé

- Trois refus avant la réussite. C'est justement le garde-fou du projet : rien ne passe sans preuve dans le code.
- Ma toute première tentative, avec la réflexion du modèle activée, a donné une réponse vide après 252 s. Sans la
  réflexion, ça a marché.

## En résumé

Pour comprendre un projet avant de le toucher, l'analyse sans IA suffit déjà, et le schéma vérifié ligne par ligne
est une vraie garantie. C'est l'un des trois que je garde.
