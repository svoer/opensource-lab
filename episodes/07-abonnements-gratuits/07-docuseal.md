# 7 · DocuSeal, à la place de DocuSign

Pour faire signer un document en ligne (devis, contrat, bon de commande) : tu déposes le PDF, tu places les champs, tu
envoies le lien. Il garde un journal d'audit de chaque étape. Licence AGPL 3.0.

Lien officiel : https://github.com/docusealco/docuseal

## Installer (un service, avec Docker)

Testé sur mon serveur Linux (version 3.4.1), d'après le README :

```bash
docker run -d --name docuseal -p 127.0.0.1:3000:3000 -v "$PWD/docuseal-data:/data" docuseal/docuseal
```

Ouvre http://localhost:3000 et crée ton compte administrateur. Les données sont dans le dossier `docuseal-data`.

Pour envoyer des documents à signer à d'autres personnes, DocuSeal doit être joignable par elles : le README donne une
installation avec un nom de domaine et le HTTPS automatique (`docker compose`, Caddy). Windows et Mac : même commande
avec Docker Desktop (pas testé).

L'interface est en français.

## T'en servir : faire signer un devis

1. **Téléverser** ton PDF (moi : un devis de test).
2. Clique sur **Détecter les champs** : DocuSeal trouve seul les cadres prévus pour signer.
3. Vérifie le **type** de chaque champ. Sur mon test, il avait trouvé les deux cadres de signature, mais en champs de
   texte : j'ai passé celui du client en **Signature** et retiré l'autre.
4. Pour essayer seul : **Signer vous-même**. Pour faire signer quelqu'un d'autre, DocuSeal envoie le lien par e-mail
   (il faut d'abord régler l'envoi d'e-mails dans ses paramètres) ; je ne l'ai pas testé.
5. Pour signer, **tape** ton nom (la signature saisie au clavier) puis valide : « Le document a été signé ! ».

![Les champs détectés sur le devis](images/docuseal-champs-detectes.jpg)

![Le devis signé](images/docuseal-devis-signe.jpg)

Tu récupères deux PDF : le document signé et le **journal d'audit** (empreintes du fichier d'origine et du résultat,
adresse IP, navigateur et heure de chaque étape).

## Ce qui m'a piégé

- La signature dessinée à la souris est laide (traits droits) : préfère la signature saisie au clavier.
- Le champ de signature est prérempli avec le nom du compte : change-le si ce n'est pas toi qui signes.
- Le journal d'audit contient l'adresse e-mail et l'IP : ne le publie pas tel quel.

## En résumé

Pour faire signer quelques devis ou contrats par mois, DocuSeal remplace DocuSign sans abonnement. Vérifie seulement le
type des champs après la détection automatique.
