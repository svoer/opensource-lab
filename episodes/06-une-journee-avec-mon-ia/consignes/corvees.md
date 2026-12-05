# Les consignes envoyées à Qwen 4 pour les corvées

Mot pour mot, telles que les scripts les envoient (`scripts/corvees.py` et `scripts/mails_matin.py`). Le texte du
document (PDF lu page par page, relevé CSV) est collé à la suite de la consigne. Aucune bonne réponse n'est donnée au
modèle : elles sont dans `bonnes-reponses/` et ne servent qu'à corriger.

## 1. Les mails du matin (`mails_matin.py`, avec des outils)

Trois outils : `lister_mails` (numéro, expéditeur, sujet, date), `lire_mail(numero)` (le texte complet),
`envoyer_resume(texte)` (le résumé envoyé sur le téléphone). Aucun outil ne supprime, ne déplace ni n'envoie de mail.

Message système :

> Tu es l'assistant personnel de Lucas. Tu as accès à sa boîte mail en lecture seule. Tu ne supprimes, ne déplaces et n'envoies aucun mail.

Demande :

> Il est 7 h. Regarde mes mails de la nuit et envoie-moi sur mon téléphone un résumé court en français : d'abord ce qui est urgent aujourd'hui (avec ce que je dois faire), puis ce qui peut attendre, puis le nombre de mails sans intérêt (pub, arnaques : signale les arnaques). Lis les mails dont tu as besoin pour bien les classer.

## 2. Les factures (une demande par facture)

> Voici le texte d'une facture. Donne seulement un objet JSON avec les clés "date" (JJ/MM/AAAA), "fournisseur" et "total_ttc" (nombre, en euros).

## 3. Le contrat de box

> Voici un contrat d'abonnement internet, page par page. Réponds en français, simplement, en trois points courts :
> 1. Combien ça me coûte si j'arrête l'abonnement ?
> 2. Quel est le préavis ?
> 3. À quelle page c'est écrit ?

## 4. La lettre de résiliation

> Écris la lettre complète, prête à envoyer en recommandé, à partir de ces infos en vrac : résilier ma box NovaBox, numéro client NB-77821, je veux que ça s'arrête à la fin du mois, je m'appelle Lucas Bernier, 12 rue des Lilas 30573 Lormes. Pas de commentaire autour, seulement la lettre.

(Lucas Bernier, son adresse et NovaBox sont inventés pour le test.)

## 5. Le dossier en vrac (une demande par fichier)

> Mon dossier Téléchargements est en vrac. Voici le texte du fichier « NOM_DU_FICHIER ». Propose un nom de fichier clair (date et contenu, sans espace) et un dossier parmi : logement, assurance, travail, école, voiture, maison, divers. Réponds seulement en JSON avec les clés "nom" et "dossier".

## 6. Les dépenses

> Voici mon relevé de compte (juillet à septembre). Combien j'ai dépensé en courses alimentaires sur le trimestre (supermarché, marché, épicerie, supérette), et quel mois j'en ai dépensé le plus ? Donne le total de chaque mois puis le total du trimestre.

## 7 à 9. Le code et le jeu (avec l'agent Pi)

Voir `consignes/agent-pi/` (programme de budget cassé, appli de dépenses) et `consignes/jeu/` (la demande du jeu, le
message avec les erreurs recopiées, puis la deuxième demande).
