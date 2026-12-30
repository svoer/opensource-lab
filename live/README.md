# Open Source Lab · Claude Code nous espionne ? On coupe la télémétrie en direct

**Mercredi 30 décembre 2026 à 19 h 30, heure de Paris** · [Chaîne YouTube Open Source Lab](https://www.youtube.com/@opensource-lab)

Quand tu lances Claude Code sans rien taper, vois-tu déjà une connexion ? On va faire deux essais, en gardant le même dossier, le même modèle et la même demande. Les débutants peuvent suivre à l’écran sans rien installer.

**[Télécharger le PDF interactif de 22 pages](https://github.com/svoer/opensource-lab/raw/refs/heads/main/live/Open-Source-Lab-Claude-Code-19h30.pdf)** · [Aperçu sur GitHub](./Open-Source-Lab-Claude-Code-19h30.pdf)

Enregistre le PDF et ouvre-le dans un lecteur qui prend en charge les formulaires. La page 10 contient les commandes et la page 12 le tableau à remplir. Les liens sont regroupés aux pages 18 et 19.

## Le test en cinq minutes

1. Crée un dossier vide, ouvre-le dans VS Code, puis crée un fichier vide `mot.txt`. Utilise uniquement des données fictives.
2. Ouvre un terminal et lance `claude`. Pendant 30 secondes, observe les connexions du processus Claude dans le moniteur réseau. Note ce que tu vois.
3. Écris deux mots et quatre chiffres inventés dans le fichier, puis enregistre-le. Demande à Claude de le lire avec la consigne ci-dessous. Note la réponse et les connexions visibles.
4. Tape `/exit` dans Claude. Vide le fichier de test et enregistre-le. Relance Claude depuis ton terminal avec la commande adaptée à ton système.
5. Attends à nouveau 30 secondes. Remets le même texte dans le fichier, enregistre-le et répète la même demande. Compare les deux essais.

> Lis uniquement le fichier mot.txt du dossier courant. Réponds avec son contenu exact, sans commentaire. Ne modifie rien.

### macOS ou Linux

```bash
DISABLE_TELEMETRY=1 DISABLE_ERROR_REPORTING=1 claude
```

Le réglage vaut pour ce lancement.

### Windows avec PowerShell

Dans un terminal dédié, saisis ces trois lignes l’une après l’autre.

```powershell
$env:DISABLE_TELEMETRY = "1"
$env:DISABLE_ERROR_REPORTING = "1"
claude
```

Ferme le terminal dédié après le test pour revenir à ton environnement habituel.

## Comment lire les résultats

Une même connexion peut transporter plusieurs requêtes chiffrées. Le moniteur ne montre pas le contenu des échanges. Ces deux variables visent les statistiques d’utilisation et les rapports d’erreur. Les demandes au modèle distant continuent de passer par Internet. Le contrôle à distance peut devenir indisponible.

## Outils et documentation

- Mac · [Netiquette](https://objective-see.org/products/netiquette.html) et [son code source](https://github.com/objective-see/Netiquette)
- Windows · [TCPView](https://learn.microsoft.com/en-us/sysinternals/downloads/tcpview) ou [System Informer](https://github.com/winsiderss/systeminformer)
- Linux · [OpenSnitch](https://github.com/evilsocket/opensnitch) si tu l’utilises déjà. Garde les mêmes règles pour les deux essais.
- Claude Code · [Démarrage](https://code.claude.com/docs/fr/quickstart), [données et confidentialité](https://code.claude.com/docs/fr/data-usage), [variables](https://code.claude.com/docs/fr/env-vars) et [réglages permanents](https://code.claude.com/docs/fr/settings)

Pour partager ton résultat, donne ton système, la version de Claude Code et ce qui a changé. Garde tes adresses IP, tes identifiants et tes journaux privés.
