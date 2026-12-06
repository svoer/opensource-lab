# 4 · BentoPDF, à la place d'Acrobat Pro

Une boîte à outils PDF complète (fusionner, découper, compresser, faire pivoter, convertir, signer…) qui travaille
**dans ton navigateur** : tes fichiers ne partent sur aucun serveur. Licence AGPL 3.0.

Lien officiel : https://github.com/alam00000/bentopdf

## Installer

Une seule commande, testée sur mon serveur Linux (une dizaine de secondes) :

```bash
docker run -d --name bentopdf -p 127.0.0.1:3000:8080 ghcr.io/alam00000/bentopdf-simple:latest
```

Puis ouvre http://localhost:3000. La page s'affiche directement en français.

Sur Windows et Mac, la même commande marche avec Docker Desktop (d'après la documentation, pas testé). Sans rien
installer, tu peux aussi utiliser le site du projet, https://www.bentopdf.com (d'après la documentation, pas
testé).

## T'en servir : fusionner deux PDF

1. Choisis l'outil **Fusionner**.
2. Glisse tes PDF dans la page (moi : une facture et un devis).
3. Vérifie l'ordre dans l'aperçu des pages ; déplace-les si besoin.
4. Clique sur **Fusionner**, puis télécharge le fichier.

Sur mon test : 2 pages fusionnées en **0,2 seconde**, un PDF de 39 Ko.

Les autres outils marchent pareil : tu choisis l'outil, tu déposes le fichier, tu règles, tu télécharges.

### Vérifier que rien ne part sur internet

Pendant la fusion, j'ai regardé les échanges réseau du navigateur : aucun envoi vers un serveur, seulement le chargement
des fichiers de l'outil lui-même. Une fois la page chargée, tu peux couper le wifi et continuer.

## Ce qui m'a piégé

- Un PDF mal formé est refusé avec un message clair (« Échec de la fusion… vérifiez que les fichiers sont valides »).
  C'était mon fichier de test, pas l'outil.
- Deux modules (« Hyper Compress » et « Kura ») ont une licence payante (à partir de 99 $ par an) pour les entreprises
  qui les utilisent dans leurs propres produits ou sur un serveur. Pour un usage personnel dans BentoPDF, rien à payer.

## En résumé

Pour ce qu'on fait le plus souvent avec Acrobat (fusionner, découper, compresser, convertir), BentoPDF suffit, et tes documents restent sur ton ordinateur.
