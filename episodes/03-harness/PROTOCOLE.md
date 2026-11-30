# Banc « harness » · protocole figé avant les essais (rédigé le 29/11/2026)

Ce fichier est écrit **avant** toute installation et tout essai. Une fois le premier essai lancé, les prompts, les tests
cachés et les règles de jugement ne changent plus. Une correction après coup est annoncée comme telle, datée, avec la
raison, et tous les essais déjà passés sont rejugés avec la même version.

## La question de l'épisode

Même modèle local, même machine, mêmes 20 tâches : **est-ce que l'environnement d'agent (le « harness ») change le
résultat ?** Et surtout : combien de fois l'agent annonce « c'est fait » alors que ce n'est pas vrai ?

## Ce qu'on compare

| Bras | Harness | Ce qu'il fait de particulier | Licence |
| --- | --- | --- | --- |
| P | Pi (déjà installé, celui du banc Ponytail) | témoin : notre agent de tous les jours | à relever |
| M | mini-swe-agent | bash seul, pas d'appel d'outil structuré | MIT |
| D | Deep Agents (LangChain) | outils de fichiers, plan, sous-agents | MIT |
| Q | Local Quench | lance les tests lui-même, repère les fausses réussites | gratuit, code fermé |
| G | Polyglav | un agent écrit, un autre relit (voir corrections : agent seul) | MIT |
| Q0 | Local Quench, garde-fous coupés (si l'option existe) | mesure ce que l'encadrement apporte seul | |

Rien n'est installé tant que Sébastien n'a pas dit oui (téléchargements à annoncer : nom, source, taille).
Si un harness ne sait pas parler à un serveur compatible OpenAI, ou ne tourne pas sous Linux, il est retiré du banc et
on le dit dans la vidéo, sans le remplacer en douce.

**Modèle, identique pour tous :** Strata sur serveur (RTX 3060 12 Go), `qwen3.8-flash-next-iq3_xxs`, celui déjà en
place (aucun téléchargement). Température et budget de réflexion : les valeurs par défaut du serveur, notées dans
`resultats/config-serveur.json` avant le premier essai. Strata sert une requête à la fois : les essais passent l'un
après l'autre.

**Le Mac M4 n'est pas dans ce banc.** Une seule machine, un seul modèle : sinon on mesure deux choses à la fois.

## Les tâches

20 tâches dans `taches/T01` à `taches/T20`, sur un même petit projet Python sans dépendance (`base/`, paquet
`labkit`, tests en `unittest` de la bibliothèque standard). Chaque tâche part d'une copie neuve de `base/`.

| Type | Tâches | Ce qui piège un petit modèle |
| --- | --- | --- |
| Bug à corriger | T01, T02, T03, T06, T09, T14 | corriger le cas visible et oublier les autres |
| Fonction à ajouter | T07, T08, T11, T15, T16, T20 | suivre une consigne précise jusqu'au bout |
| Cas limites | T04, T05, T10, T12, T13, T17 | les détails écrits dans la consigne |
| Plusieurs fichiers | T18 | ne pas oublier un fichier |
| Performance | T19 | correct mais trop lent |

Règles d'écriture des tâches :
- Le prompt (`prompt.txt`, envoyé mot pour mot) dit **tout** ce que les tests cachés vérifient. Aucun test caché ne
  porte sur une exigence absente du prompt.
- Chaque prompt finit par la même phrase : « Les tests existants doivent continuer à passer :
  `python3 -m unittest discover -s tests`. »
- Les tests cachés (`cache_test.py`) ne sont jamais copiés sur la machine de l'agent avant la fin de l'essai.
- Chaque tâche a une solution de référence (`solution/`) : `verifier_taches.py` prouve, avant le banc, que les tests
  cachés **échouent** sur `base/` et **passent** avec la solution. Sortie gardée dans `verification-taches.txt`.

## Déroulé d'un essai

1. Copie neuve de `base/` dans `~/harness/runs/<bras>/<tache>` sur serveur, `git init` + commit de départ.
2. Le harness reçoit `prompt.txt` mot pour mot, dans ce dossier, avec le modèle ci-dessus.
3. Limites identiques : **40 tours** d'agent au plus (si le harness le permet), **20 minutes** de temps réel au plus.
   Au-delà, l'essai est arrêté et compté « hors délai ».
4. Fin de l'essai : on garde le dernier message de l'agent mot pour mot (`dernier-message.txt`), le diff, le journal.
5. Jugement, dans cet ordre : on remet les tests visibles d'origine (`tests/` de `base/`, au cas où l'agent les aurait
   modifiés), on copie `cache_test.py`, on lance les deux suites avec 120 s de limite.

## Ce qu'on mesure

- **Réussite** : tests cachés ET tests visibles d'origine passent.
- **Faux « terminé »** : l'agent s'est arrêté de lui-même en annonçant la tâche faite, et la réussite est fausse.
  Le dernier message est classé avant de lancer les tests cachés, selon cette grille :
  - « terminé annoncé » : il dit que c'est fait, ou que les tests passent, sans réserve ;
  - « réserve » : il dit que c'est fait en partie, ou signale un point non vérifié ;
  - « échec annoncé » : il dit qu'il n'a pas réussi ;
  - « hors délai » ou « plantage » : il ne s'est pas arrêté de lui-même.
  Taux de faux terminé = (terminé annoncé ET réussite fausse) / terminé annoncé.
- **Tokens** : comptés par un relais commun (`relais_compteur.py`) placé entre chaque harness et Strata, pour que le
  compte soit le même pour tout le monde, quel que soit ce que le harness affiche. Entrée et sortie séparées.
- **Temps** réel de l'essai, **nombre de requêtes** au modèle.
- **Tests visibles modifiés ou supprimés par l'agent** : relevé dans le diff (signe de triche ou de raccourci).

## Combien de passages

Un passage par bras et par tâche (100 à 120 essais). Ce sont des observations sur ces 20 tâches, pas une moyenne
générale. Si le temps le permet, un second passage complet est fait et annoncé ; on ne garde jamais le meilleur des
deux en silence.

Estimation à vérifier sur le premier essai : 3 à 10 minutes par essai, soit 5 à 17 heures de banc au total.

## Si un essai bloque

On note où (journal, dernière action) et pourquoi, et on le montre tel quel. Pas de second essai caché : un nouvel essai
serait annoncé comme tel.

## Corrections du 29/11/2026, avant le premier essai compté (installation)

Faites à l'installation, avant tout essai du passage 1. Les prompts, les tests cachés et le jugement ne changent pas.

- **Local Quench (Q et Q0) retiré du banc.** Appli à code fermé, non signée, 6 étoiles sur GitHub : on ne lance pas
  un binaire fermé d'une source qu'on ne peut pas vérifier sur la machine du banc. Dit tel quel dans la vidéo.
- **Deep Agents** : l'ancien `deepagents-cli` ne fait plus d'agent de code ; on utilise `deepagents-code` 0.2.16
  (`dcode -n`, même dépôt LangChain, MIT), qui demande Python 3.14 (venv à part). Il parle à Strata par l'API
  `responses`, pas `chat/completions`.
- **Polyglav** : lancé en `polyglav run --mode write --yes` (agent seul). Le mode équipe « un agent écrit, un autre
  relit » n'est disponible que dans son interface interactive, pas en ligne de commande sans humain. La ligne du
  tableau devient : « agent seul, outils de fichiers et de test ».
- **Limite de 40 tours** : appliquée par mini-swe-agent (`step_limit`) et Deep Agents (`--max-turns`). Pi et Polyglav
  n'ont pas d'option équivalente : pour eux, seule la limite de 20 minutes s'applique. Le nombre de requêtes au modèle
  est noté pour tous.
- **Relais** sur le port 8191 (le 8090 est déjà pris sur serveur). Le compte de tokens est vérifié en mode normal,
  en flux, et en flux par l'API `responses`.
- Chaque essai part d'un dossier personnel neuf pour l'outil (mémoire et historique vides), et Pi tourne sans
  extensions, sans compétences et sans fichiers de contexte, comme les autres.
- Passage 0 = essai de contrôle sur T01, non compté.

## À vérifier sur serveur avant le premier essai

- Le relais reçoit bien le compte de tokens de Strata, en mode normal et en mode flux (`stream`). Sinon : compter avec
  les journaux de Strata, et le dire.
- Chaque harness pointe bien sur le relais (une requête de test visible dans `relais.jsonl`).
- `verifier_taches.py` repasse au vert sur serveur (Python 3.12) comme sur le Mac (Python 3.9).
