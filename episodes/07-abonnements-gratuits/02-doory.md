# 2 · Doory, à la place de Canva Pro

Un outil de design dans le navigateur, comme Canva : miniatures, visuels, présentations, avec des **animations** et
l'export en image ou en vidéo (PNG, JPG, SVG, PDF, MP4, WebM, GIF). Pas de compte payant, rien à débloquer.

Lien officiel : https://github.com/shaongitbd/doory

## Installer (un service, avec Docker)

Testé sur mon serveur Linux, d'après le README officiel :

```bash
git clone --depth 1 https://github.com/shaongitbd/doory
cd doory
cp .env.example .env
# Dans .env : mets une clé au hasard dans DJANGO_SECRET_KEY (openssl rand -base64 48)
# et un mot de passe dans POSTGRES_PASSWORD.
docker compose up -d --build
docker compose exec api python manage.py createsuperuser   # ton compte administrateur
```

Puis ouvre http://localhost:8080 dans ton navigateur (c'est le port par défaut ; j'avais changé `WEB_PORT` dans `.env`).

- Rien ne crée le compte administrateur à ta place : la dernière commande est obligatoire.
- Un site neuf démarre vide. Ajoute le contenu de départ (modèles, polices, icônes, sons) en suivant
  [docs/self-hosting/content.md](https://github.com/shaongitbd/doory/blob/main/docs/self-hosting/content.md).
- L'export vidéo (MP4) se fait sur le serveur : il lui faut ffmpeg, prévu dans l'installation Docker.

Windows et Mac : la même commande marche avec Docker Desktop (d'après la documentation, pas testé).

## T'en servir : une miniature YouTube animée

1. Crée un nouveau design en 1280 × 720 (le format d'une miniature YouTube).
2. Glisse ta photo dans la page, puis agrandis-la avec les poignées pour remplir l'image.
3. Ajoute un texte (ton titre), passe-le en blanc et en gros (j'ai mis 96).
4. Sélectionne le texte et donne-lui une animation d'entrée, par exemple **Rise** : le titre monte en apparaissant.
5. Ouvre le menu de partage, puis le téléchargement, et choisis la vidéo MP4 en 1080p.

![L'export MP4 prêt dans Doory](images/doory-export-mp4.jpg)

Sur mon test, la vidéo était prête en **moins de 10 secondes** : un MP4 de 5,7 s en 1920 × 1080, 30 images par seconde,
1,1 Mo, sans son. Le titre monte et apparaît dans la première seconde.

![Trois images de la vidéo exportée : le titre monte](images/doory-mp4-images.jpg)

## Ce qui m'a piégé

- L'interface est en anglais.
- Les polices par défaut sont celles de Doory (Plus Jakarta Sans) : pour retrouver la police de ta marque, importe-la
  d'abord.

## En résumé

Pour des visuels et des miniatures animées sans payer Canva Pro, Doory suffit, à condition de l'installer sur une
machine à toi. Compte une demi-heure pour l'installation et le contenu de départ.
