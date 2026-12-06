# 1 · PhotoCraft, à la place de Photoshop

Un éditeur d'images qui ressemble à Photoshop et qui ouvre **les vrais fichiers PSD**, avec leurs calques. Gratuit,
licence Apache 2.0.

Lien officiel : https://github.com/storytold/photocraft

Attention : le projet se dit encore en « early alpha ». Garde une copie de tes fichiers importants.

## Installer

- **Mac** (testé, version 0.24.1) : télécharge `photocraft-<version>-macos-universal.dmg` sur la page
  [Releases](https://github.com/storytold/photocraft/releases), ouvre-le, glisse PhotoCraft dans Applications. L'appli est
  signée par Apple : rien ne bloque au premier lancement.
- **Windows** (d'après la documentation, pas testé) : l'installateur Windows est sur la même page Releases.
- **Linux** (d'après la documentation, pas testé) : AppImage, `.deb`, `.rpm` ou Flatpak sur la page Releases. L'AppImage
  ne s'installe pas : rends-la exécutable et lance-la. Sous Wayland, le glisser-déposer de fichiers ne marche pas encore :
  passe par Fichier › Ouvrir.

L'interface est en français.

## T'en servir

### Ouvrir un PSD et travailler ses calques

1. Fichier › Ouvrir, choisis ton `.psd`.
2. Le panneau **Calques** (en bas à droite) montre tous les calques avec leur nom et leur masque, comme dans Photoshop.
3. Clique sur l'œil d'un calque pour le cacher ou le montrer ; clique sur son nom pour le rendre actif avant de le
   modifier.
4. Fichier › Enregistrer garde le format PSD : je l'ai rouvert ensuite avec un autre outil, les calques étaient tous là.

![La miniature de la vidéo ouverte dans PhotoCraft, avec ses 4 calques](images/photocraft-miniature-facture-calques.jpg)

Sur mon test : une miniature YouTube en PSD à 4 calques (photo, voile, facture, tampon), ouverte avec tous ses calques
et leurs noms.

### Détourer une personne (suppression de l'arrière-plan par IA)

1. Rends actif le calque de la photo (clic sur son nom dans le panneau Calques).
2. Clique sur **Remove background** dans la petite barre sous l'image.
3. Le détourage arrive en moins de 8 secondes.

![Détourage réussi sur un pull clair](images/photocraft-detourage-pull-clair.jpg)

Ce qui marche : un sujet qui se détache bien du fond (pull clair sur fond sombre). Le détourage est net autour de la
personne, mais il a gardé aussi une tour de PC éclairée et grignoté un peu l'épaule.

![Détourage raté sur un pull sombre](images/photocraft-detourage-rate-pull-sombre.jpg)

Ce qui ne marche pas : sombre sur sombre. Avec un pull foncé sur un fond foncé, le pull a été pris pour du fond et
effacé.

## Ce qui m'a piégé

- Le détourage s'applique au **calque actif**. Mon premier essai a détouré la pastille de texte au lieu de la photo :
  vérifie le calque sélectionné avant de cliquer (Édition › Annuler rattrape l'erreur).
- Les accents dans les noms de calques : un calque nommé « Dégradé » s'est affiché « D?grad? ». Le fichier n'est pas
  abîmé, c'est seulement l'affichage du nom.

## En résumé

Pour ouvrir et retoucher des PSD, gérer des calques et détourer un sujet bien contrasté, PhotoCraft fait le travail
gratuitement. Pour du détourage difficile, attends les prochaines versions.
