# 11 · Une loi américaine veut ton nom avant de télécharger Qwen : ce que dit le texte

La vidéo : [« Qwen, DeepSeek : une loi veut ton nom avant de télécharger »](https://youtu.be/htFRyiosBJU)

Les documents de la vidéo sur le TRACE Act (H.R. 11301), déposé le 9 décembre 2026 à la Chambre des représentants des
États-Unis. Tout a été lu et vérifié le 12 décembre 2026 : le texte était en commission, sans aucun vote.
Regarde son état du jour sur la [page officielle](https://www.congress.gov/bill/119th-congress/house-bill/11301).

Ce dossier résume un texte de loi. Il ne remplace pas l'avis d'un juriste.

| Fichier | Contenu |
| --- | --- |
| [TRACE_Act.pdf](TRACE_Act.pdf) | le texte déposé, 11 pages, en anglais |
| [TRACE_Act.txt](TRACE_Act.txt) | le même texte, pour chercher un mot |
| [garder-ton-modele.md](garder-ton-modele.md) | quoi copier sur un disque externe pour garder ton modèle |
| [dons_fec.py](dons_fec.py) | le programme qui interroge le registre officiel des dons politiques |

## Ce que dit le texte

| Question | Réponse | Article |
| --- | --- | --- |
| Que devrait demander le site avant un téléchargement ? | nom, pays, organisation, mail et téléphone vérifiés, moyen de paiement s'il y en a un | 2(a)(1) |
| À qui demande-t-on une pièce d'identité ? | à ceux qui publient un modèle | 2(a)(2) |
| Que garde le site ? | aussi la date, l'heure et l'adresse IP | 2(f)(13) |
| Combien risque le site ? | jusqu'à 50 000 dollars par infraction | 2(d)(1) |
| Combien risque un utilisateur ? | jusqu'à 10 000 dollars s'il donne de fausses informations en le sachant | 2(d)(2) |
| Et s'il télécharge sans s'enregistrer ? | aucune amende prévue pour lui | aucun article |
| Quelle taille de modèle ? | le ministère du Commerce la fixerait dans l'année, et pourrait ajouter un modèle à tout moment | 2(c) |
| Les versions compressées, fusionnées ou affinées ? | elles gardent l'origine du modèle de départ | 2(f)(8) |
| Les données peuvent-elles être vendues ? | non, ni servir à la publicité ; effacement 2 ans après la dernière connexion | 2(b) |
| Qui peut les consulter ? | les autorités, avec un mandat, une décision de tribunal ou une assignation | 2(b) |
| Les modèles déjà sur ton disque ? | le texte n'en parle pas | aucun article |

La définition des pays à risque passe par une autre loi,
[42 U.S.C. 18741(a)(5)](https://www.law.cornell.edu/uscode/text/42/18741) : Chine, Russie, Iran, Corée du Nord.

Trois points sont ma lecture du texte : le fait qu'Alibaba (Qwen) et DeepSeek y entrent, l'effet sur les utilisateurs en
France (le texte vise les sites américains ou qui servent des gens aux États-Unis, sans exception pour les étrangers), et
l'absence de seuil de taille pour les outils qui retirent les protections d'un modèle.

## Les autres sources

| Sujet | Source |
| --- | --- |
| La raison donnée par les deux élus | [communiqué du 9 décembre 2026](https://gottheimer.house.gov/posts/release-gottheimer-moolenaar-introduce-bipartisan-legislation-to-stop-cybercriminals-from-using-open-source-ai-hacking-tools) |
| La question de Raja Krishnamoorthi, 16 septembre 2026 | [Forbes Breaking News](https://www.youtube.com/watch?v=UYO3XX9Zaec), à 1:21 |
| Josh Gottheimer sur CNBC, 11 décembre 2026 | [CNBC](https://www.youtube.com/watch?v=fltPZ3UtpD0), à 6:04 |
| Mustafa Suleyman, Microsoft | [extrait publié par Deirdre Bosa](https://x.com/dee_bosa/status/2131025314449146235) |
| Clément Delangue : 17 000 actions en 4 jours et demi | [CNBC](https://www.youtube.com/watch?v=Y7XVEZZZ0bA), 3 août 2026 |
| Clément Delangue : la défense avec GLM 5.2 | Conseil de sécurité de l'ONU, C-SPAN, 23 septembre 2026 |
| David Sacks | [extrait du podcast All-In](https://x.com/DavidSacks/status/2131598592653807633) |

Suleyman et Sacks parlent des modèles ouverts en général, sans citer le TRACE Act.

## Les dons

Dans le registre de la FEC, pour le cycle 2026, les dons de personnes qui déclarent « Anthropic » comme employeur
s'élèvent à 14 000 dollars pour le comité de Josh Gottheimer (C00573949) et à 28 000 dollars pour celui de John Moolenaar
(C00561530). Je n'ai trouvé aucune preuve d'un lien avec ce texte. Pour refaire la recherche : `python3 dons_fec.py`.

Les recherches et ce dossier ont été préparés avec l'aide de Claude, une IA d'Anthropic, l'entreprise citée ici. Vérifie
ce chiffre toi-même sur [fec.gov](https://www.fec.gov/data/receipts/individual-contributions/).
