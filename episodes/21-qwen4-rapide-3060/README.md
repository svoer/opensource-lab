# Qwen 4 avec Strata et le MTP, en double clic

L'installation automatique de la vidéo « Qwen 4 débridé (Heretic v3) à 164 tokens/s sur une RTX 3060 ».
Le script regarde ta carte graphique et ta RAM, choisit la version du modèle qui va avec, installe Strata, active le MTP et démarre Qwen 4 sur ton PC. Aucun compte, pas de droits administrateur, rien d'ouvert sur le réseau.

## Ce qu'il te faut

- une carte **NVIDIA** avec 6 Go de mémoire ou plus, et son pilote à jour ;
- **16 Go de RAM** ou plus ;
- **36 à 49 Go libres** sur un SSD, selon la version choisie ;
- Windows 10 ou 11, ou Linux.

## Installer sous Windows

1. Télécharge **`qwen4-strata-mtp.zip`**, clic droit, **Extraire tout**.
2. Double clic sur **`1-INSTALLER-QWEN4.bat`**. Si Windows affiche « Windows a protégé votre ordinateur » : **Informations complémentaires**, puis **Exécuter quand même**.
3. Attends la fin : il télécharge 28 à 41 Go. Si ça coupe, relance le même fichier, il reprend.

| Fichier | Ce qu'il fait |
| --- | --- |
| `1-INSTALLER-QWEN4.bat` | Choisit, installe, démarre, puis mesure ta vitesse |
| `2-LANCER-QWEN4.bat` | Relance Qwen 4 après un redémarrage du PC |
| `3-OUVRIR-QWEN4.bat` | Ouvre la page de Qwen 4 dans ton navigateur |
| `4-MESURER-MA-VITESSE.bat` | Donne tes tokens par seconde |
| `5-ARRETER-QWEN4.bat` | Arrête Qwen 4 et libère la carte graphique |

## Installer sous Linux

```
bash un-clic/qwen4-linux.sh            # choisit, installe, démarre, puis mesure ta vitesse
bash un-clic/qwen4-linux.sh lancer     # relance Qwen 4 après un redémarrage
bash un-clic/qwen4-linux.sh vitesse    # donne tes tokens par seconde
bash un-clic/qwen4-linux.sh arreter    # arrête Qwen 4 et libère la carte graphique
```

## Ce qu'il choisit

| Mémoire de la carte | RAM | Version de Qwen4-35B-A3B | Téléchargement |
| --- | --- | --- | --- |
| 6 à 22 Go | 16 Go ou plus | Compact | 28 Go |
| **12 à 22 Go** | **64 Go** | **UD-IQ4_XS, le réglage de la vidéo** | 34 Go |
| 24 Go | 16 Go ou plus | Balanced | 38 Go |
| 32 Go | 16 Go ou plus | Ultra | 41 Go |

Compact, Balanced et Ultra suivent la règle de Strata. Je n'ai mesuré les 130 tokens par seconde que sur la ligne en gras.

**Carte de 8 Go ?** Sur ma RTX 2060 SUPER, llama.cpp allait deux à trois fois plus vite que Strata. Prends plutôt [le dossier fait pour les cartes de 8 Go](../14-qwen4-petite-config).

Pour voir le choix sans rien installer, `.\un-clic\strata-qwen4.ps1 -Simuler` dans PowerShell, ou `bash un-clic/qwen4-linux.sh simuler`. Pour ranger le modèle ailleurs : `.\un-clic\strata-qwen4.ps1 -Dossier D:\IA`, ou `DOSSIER=/mnt/ssd/ia bash un-clic/qwen4-linux.sh`.

## Quel modèle, exactement

Mes mesures ont été faites avec une version débridée de Qwen 4 : [Qwen4-35B-A3B Uncensored Heretic v3](https://huggingface.co/OS-Software/Qwen4-35B-A3B-Uncensored-Heretic-v3-GGUF), fichier `UD-IQ4_XS`. Le script, lui, installe le [Qwen 4 d'origine](https://huggingface.co/unsloth/Qwen4-35B-A3B-GGUF), dans la même taille sur la ligne en gras. Je n'ai pas mesuré la version d'origine avec ces réglages.

## Mes trois réglages

```
strata launch --family qwen4-35b-a3b --model UD-IQ4_XS --mtp on --draft-vocab latin --set mtp-q4=all
```

1. `--mtp on` : la petite couche qui propose les tokens suivants. Le gros modèle les vérifie.
2. `--draft-vocab latin` : elle ne propose que des mots en alphabet latin.
3. `--set mtp-q4=all` : elle est compressée en 4 bits, donc plus rapide à lire.

Mesures du 27/12/2026, RTX 3060 12 Go, Core i9-10900F, 64 Go de RAM, Linux, moteur Strata 0.1.94. Médianes en tokens par seconde :

| | Avant | MTP seul | Les trois réglages |
| --- | --- | --- | --- |
| Les 12 essais | 82,7 | 119,2 | **130,5** |
| Page web | 89,2 | 145,6 | 163,9 |
| Code | 83,5 | 136,5 | 149,8 |
| Français | 82,2 | 96,1 | 114,3 |
| Demandes d'outils réussies | 40 / 40 | 40 / 40 | 40 / 40 |
| Questions réussies | 18 / 18 | 18 / 18 | 18 / 18 |

Mon profil contient aussi `--spec 4`, `--spec-min-p 0.5` et un cache d'experts déjà entraîné sur mes usages : ton résultat peut être différent.

Pour vérifier que le MTP est actif, cherche `draft layer loaded` dans le journal du moteur.
