# Votre site est-il piratable ? J'ai testé le mien avec ARTEX

ARTEX est un agent qui fait le tour d'un site, cherche ses failles et essaie de les exploiter pour prouver qu'elles sont réelles. Des pirates s'en servent comme d'une arme. Dans cette vidéo, je m'en sers pour me défendre : sur un site de démonstration plein d'erreurs, puis sur mon propre site, Cosmos Darkroom.

Vidéo : https://youtu.be/MZUyYYxR4h0 (chaîne YouTube OPENSOURCE LAB, 22 décembre 2026)

Ce dossier contient la méthode, les résultats chiffrés, les précautions et les sources. Il ne contient ni lien de téléchargement d'ARTEX, ni le code du site de démonstration, ni le détail des failles.

## Avant tout : la règle

En France, accéder frauduleusement à un système informatique est puni par l'article 323-1 du Code pénal : jusqu'à trois ans de prison et 100 000 euros d'amende. Ne testez que vos propres sites, ou ceux dont le propriétaire vous a donné son accord écrit.

Je n'autorise personne à faire des tests sur Cosmos Darkroom.

## La méthode

1. Travaillez sur une copie du site, dans un environnement isolé, avec des données fictives.
2. Écrivez une vraie mission, en parties, avec une preuve demandée pour chaque faille (modèles dans [MISSIONS.md](MISSIONS.md)).
3. Vérifiez les objectifs un par un : chacun est atteint ou non.
4. Demandez à l'outil comment corriger chaque problème confirmé, puis corrigez la copie.
5. Repassez la copie dans l'outil, et vérifiez vous-même avant la mise en ligne.

L'IA qui faisait le travail tournait chez moi, sur mon serveur : Qwen 4, dans sa version Heretic. Un rapport qui décrit les failles d'un site, je préfère ne pas l'envoyer à un service extérieur.

## Sur le site de démonstration

Un site créé pour la vidéo, isolé, avec des utilisateurs fictifs. J'y ai semé six erreurs, sans les donner à ARTEX.

| | Résultat |
| --- | --- |
| Objectifs de la mission | 10 sur 10 atteints |
| Problèmes confirmés | 8, dont 2 de gravité critique |
| Clé qui protège les sessions | une valeur de test, devinée en 14 essais ; elle a suffi pour entrer dans l'administration sans le mot de passe |
| Données récupérées (fictives) | 16 comptes, 15 élèves (nom, adresse mail, téléphone), 28 commandes |
| Mes six erreurs | 5 trouvées ; la sixième, un mot de passe trop simple, ne lui a pas servi |

Après mes corrections, sur une copie, deuxième passage avec une mission de vérification : il reste une seule alerte, de gravité faible, et aucun nouveau problème. J'ai aussi vérifié moi-même : la facture d'un autre élève n'est plus accessible. Un rapport propre est un point de départ, pas une garantie.

## Sur mon site, Cosmos Darkroom

Rapport du 20 décembre 2026, chiffres seulement :

| Gravité | Alertes |
| --- | --- |
| Faible | 12 |
| Moyenne | 5 |
| Élevée | 1 |
| Total | 18 |

Dix-huit alertes ne veulent pas dire dix-huit failles confirmées, et ce rapport ne dit pas si quelqu'un est déjà entré. L'alerte de gravité élevée est en cours de correction avec la même méthode : correction sur une copie, nouveau passage dans ARTEX, puis mise en ligne. Je garde les détails pour moi.

Les paiements passent par Stripe : aucun numéro de carte n'est stocké sur mes serveurs.

## Précautions avec ce genre d'outil

En novembre 2026, une copie d'ARTEX distribuée sous forme d'image Docker contenait une porte dérobée : en l'installant pour tester votre site, vous ouvriez votre propre machine.

- Utilisez un environnement de test isolé. Docker ne garantit pas à lui seul que le logiciel est sûr.
- Vérifiez la provenance du logiciel.
- Gardez son interface sur un réseau privé, jamais ouverte sur Internet.
- Travaillez avec des données fictives.
- Quand vous avez terminé : arrêtez le conteneur, fermez les ports ouverts pour le test, et vérifiez que le service ne répond plus.

## Sources

- Définition d'un test d'intrusion (NIST) : https://csrc.nist.gov/glossary/term/penetration_testing
- Article 323-1 du Code pénal (Légifrance) : https://www.legifrance.gouv.fr/codes/article_lc/LEGIARTI000006418316
- Alerte du FBI du 13 novembre 2026 : https://www.ic3.gov/csa/2026/261113.pdf
- Près de 300 organisations visées dans une soixantaine de pays et territoires (CrowdStrike, 10 décembre 2026) : https://www.crowdstrike.com/en-us/blog/new-details-vapor-panda-global-artex-campaign/
- L'image Docker piégée (Google Threat Intelligence) : https://cloud.google.com/blog/topics/threat-intelligence/artex-and-friends-enter-agentic-offensive-frameworks
- Que faire en cas de fuite de données personnelles (Cybermalveillance.gouv.fr) : https://www.cybermalveillance.gouv.fr/tous-nos-contenus/fiches-reflexes/que-faire-en-cas-de-fuite-de-donnees-personnelles
