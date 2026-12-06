# 3 · Immich, à la place de Google Photos

Ta photothèque chez toi : sauvegarde depuis le téléphone, recherche par description (« lever de soleil »), visages
regroupés, albums, partage. Licence AGPL 3.0.

Lien officiel : https://github.com/immich-app/immich · documentation : https://docs.immich.app

## Installer (un service, avec Docker Compose)

Testé sur mon serveur Linux, en suivant la méthode officielle :

```bash
mkdir immich-app && cd immich-app
wget -O docker-compose.yml https://github.com/immich-app/immich/releases/latest/download/docker-compose.yml
wget -O .env https://github.com/immich-app/immich/releases/latest/download/example.env
# Dans .env : change DB_PASSWORD (lettres et chiffres seulement) et, si tu veux, UPLOAD_LOCATION
# (le dossier où iront tes photos).
docker compose up -d
```

Ouvre http://localhost:2283 (port par défaut) et crée le compte administrateur.

- Utilise `docker compose` (avec un espace), pas l'ancien `docker-compose`.
- Pour sauvegarder ton téléphone : installe l'appli **Immich** (Android ou iPhone), donne l'adresse de ton serveur, active
  la sauvegarde.
- Ne le mets pas sur internet tel quel : passe par un VPN (Tailscale, WireGuard) ou un reverse proxy, voir la
  documentation.

## T'en servir

### Importer des photos

1. Clique sur le bouton d'envoi (en haut à droite) et choisis tes photos, ou glisse-les dans la page.
2. L'analyse (recherche et visages) tourne toute seule. Sur mes 10 photos, elle était finie en 9 secondes environ.

### Chercher par description, en français

Tape ce que tu cherches dans la barre de recherche, en phrase normale. Mes essais :

| Ce que j'ai tapé | Première photo trouvée | Juste ? |
|---|---|---|
| lever de soleil | la lande dans la brume, puis au lever du soleil | oui |
| fleurs violettes | la lande de bruyère | oui |
| homme en pull blanc | un portrait au col roulé sombre (le pull clair arrive 2e) | non |
| jeu vidéo | la capture d'un jeu | oui |
| singe en peluche | la photo du singe en peluche | oui |
| arbres en hiver | des arbres nus | oui |

5 sur 6 justes. La première recherche prend 2 secondes (le modèle se charge), les suivantes moins d'un dixième de
seconde.

![Recherche « fleurs violettes » : la lande arrive en premier](images/immich-recherche-fleurs-violettes.jpg)

### Retrouver une personne

Dans la page **Explorer**, rubrique des personnes : Immich a regroupé les visages tout seul. Sur mon test, une personne, 5 photos, aucune
oubliée ni en trop. Clique sur le visage pour lui donner un nom ; ensuite, tape ce nom dans la recherche.

## Ce qui m'a piégé

- La recherche n'a pas de seuil : elle affiche toujours toutes les photos, triées de la plus proche à la moins proche.
  Regarde les premières, pas la fin de la liste.
- Les couleurs de vêtements se trompent parfois (« pull blanc »).

## En résumé

La partie qui compte de Google Photos (sauvegarde, recherche, visages) marche chez toi, sans abonnement de stockage :
il te faut seulement un disque et une machine allumée.
