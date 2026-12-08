import os
import datetime

def renommer_photos_par_date(dossier_cible):
    """
    Parcourt un dossier et renomme chaque fichier image avec sa date de modification.
    
    :param dossier_cible: Le chemin du dossier où se trouvent les photos.
    """
    
    # Les extensions que nous considérons comme des photos
    extensions_photos = ('.jpg', '.jpeg', '.png', '.gif', '.bmp', '.heic')
    
    print(f"--- Début du processus dans le dossier : {dossier_cible} ---")
    
    # On parcourt chaque élément dans le dossier
    for nom_fichier in os.listdir(dossier_cible):
        chemin_ancien = os.path.join(dossier_cible, nom_fichier)
        
        # 1. Vérification : S'assurer que c'est un fichier et une photo
        if os.path.isfile(chemin_ancien) and nom_fichier.lower().endswith(extensions_photos):
            
            # 2. Obtention de la date de modification (timestamp)
            try:
                timestamp = os.path.getmtime(chemin_ancien)
                date_modifie = datetime.datetime.fromtimestamp(timestamp)
                
                # 3. Formatage de la date (AAAA-MM-JJ)
                # Nous utilisons le format AAAA-MM-JJ pour que les fichiers soient bien triés chronologiquement
                date_format = date_modifie.strftime('%Y-%m-%d')
                
                # 4. Construction du nouveau nom
                # On ajoute la date au début, suivie d'un tiret bas, puis le nom original.
                nouveau_nom = f"{date_format}_{nom_fichier}"
                
                # 5. Gestion des doublons potentiels
                chemin_nouveau = os.path.join(dossier_cible, nouveau_nom)
                
                # Si le fichier existe déjà (ex: si on exécute le script plusieurs fois), on ajoute un index
                if os.path.exists(chemin_nouveau):
                    base, extension = os.path.splitext(nom_fichier)
                    compteur = 1
                    while os.path.exists(os.path.join(dossier_cible, f"{date_format}_{base}_{compteur}{extension}")):
                        compteur += 1
                    nouveau_nom = f"{date_format}_{base}_{compteur}{extension}"
                    chemin_nouveau = os.path.join(dossier_cible, nouveau_nom)


                # 6. Renommage réel
                os.rename(chemin_ancien, chemin_nouveau)
                print(f"Renommé : '{nom_fichier}' -> '{nouveau_nom}'")

            except Exception as e:
                print(f"❌ Erreur lors du traitement de {nom_fichier}: {e}")
        
        # Si le fichier n'est pas une photo, on l'ignore
        # else:
        #     print(f"Ignoré : {nom_fichier}")


# =============================================================================
# 🚀 UTILISATION DU SCRIPT
# =============================================================================

# 💡 MODIFIEZ ce chemin pour pointer vers votre dossier de photos
CHEMIN_VERS_VOS_PHOTOS = "/chemin/vers/votre/dossier/de/photos" 

# Appel de la fonction
renommer_photos_par_date(CHEMIN_VERS_VOS_PHOTOS)

print("--- Processus terminé ---")
