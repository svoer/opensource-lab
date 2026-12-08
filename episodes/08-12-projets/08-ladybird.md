# 8 · Ladybird, un navigateur écrit de zéro

Un navigateur qui n'est construit ni sur Chrome, ni sur Safari, ni sur Firefox. Gratuit, sans pub, licence
BSD-2-Clause. C'est encore une **alpha**.

Lien officiel : https://github.com/LadybirdBrowser/ladybird (téléchargement : https://ladybird.org/download)

## Installer

- **Mac** (testé, version 2026.49.2 alpha) : la page Releases de GitHub n'a pas de fichier pour Mac, elle renvoie à
  ladybird.org/download. Télécharge `ladybird-<version>-macOS-arm64.dmg` (76,6 Mo), ouvre-le, glisse Ladybird dans
  Applications. L'appli est notarisée : rien ne bloque au lancement.

Au premier lancement, l'onglet « Welcome to Ladybird » te fait choisir le moteur de recherche et la disposition. Le
bloqueur de pubs est désactivé par défaut.

## T'en servir

Tu t'en sers comme de n'importe quel navigateur. Voici ce que j'ai mesuré (temps de chargement de la page) :

| Page | Temps | État |
|---|---|---|
| Wikipédia, article « Logiciel libre » | 0,79 s | complète, 46 images, défilement fluide |
| Page GitHub de Ladybird | 1,50 s | complète |
| youtube.com | 3,80 s | s'affiche, derrière le bandeau cookies |

Sur YouTube, j'ai cliqué « Tout refuser » sur le bandeau cookies, puis lancé une vidéo : elle se lit (12 secondes de
lecture vérifiées, en 1280 de large, aucune erreur).

![La page GitHub de Ladybird, ouverte dans Ladybird](images/ladybird-github.jpg)

Pour aller plus loin (testé) : Ladybird a un pilote WebDriver intégré, `ladybird-driver --port 4444`, pratique pour
l'automatiser comme Chrome.

## Ce qui m'a piégé

- Ladybird se présente aux sites comme un Mac Intel (« Intel Mac OS X 10_15_7 »), même sur un Mac Apple Silicon.
- Sur YouTube, rien ne s'affiche avant d'avoir répondu au bandeau cookies.

## En résumé

Rien de cassé sur Wikipédia, GitHub et YouTube. C'est le seul navigateur qui ne dépend ni de Google, ni d'Apple, ni de
Mozilla. À essayer, pas encore à adopter pour tous les jours.
