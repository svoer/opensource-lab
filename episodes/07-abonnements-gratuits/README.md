# 10 logiciels gratuits qui remplacent tes abonnements · les tutos

La vidéo : [« 10 logiciels gratuits pour remplacer Photoshop, Canva, ChatGPT »](https://youtu.be/kBgXEt4D1r4)

Un tuto par logiciel de la vidéo : où le prendre, comment l'installer, et surtout **comment t'en servir**, avec ce que
j'ai fait pendant mes tests et ce qui m'a piégé.

Testé le 6 décembre 2026 sur un Mac mini M4 (32 Go) et sur mon serveur Linux (Ubuntu, carte graphique RTX 3060 12 Go).
Quand une étape Windows ou Linux vient de la documentation officielle sans que je l'aie faite, c'est écrit
« d'après la documentation, pas testé ».

| # | Logiciel | Remplace | Abonnement de base (relevé le 06/12/2026) | Tuto |
|---|---|---|---|---|
| 1 | PhotoCraft | Photoshop | forfait Photographie Adobe, 23,99 €/mois | [01-photocraft.md](01-photocraft.md) |
| 2 | Doory | Canva Pro | 12 €/mois | [02-doory.md](02-doory.md) |
| 3 | Immich | Google Photos (Google One 2 To) | 9,99 €/mois | [03-immich.md](03-immich.md) |
| 4 | BentoPDF | Acrobat Pro | 23,99 €/mois | [04-bentopdf.md](04-bentopdf.md) |
| 5 | RAWmakase | Lightroom | compris dans le forfait Photographie | [05-rawmakase.md](05-rawmakase.md) |
| 6 | AppFlowy | Notion Plus | 9,50 €/mois | [06-appflowy.md](06-appflowy.md) |
| 7 | DocuSeal | DocuSign Personal | 108 €/an | [07-docuseal.md](07-docuseal.md) |
| 8 | DeepTutor | soutien scolaire, révisions | non compté | [08-deeptutor.md](08-deeptutor.md) |
| 9 | Hob | ChatGPT Plus, Claude Pro | 22,99 €/mois | [09-hob.md](09-hob.md) |
| 10 | Pi | Cursor Pro, Claude Code | environ 20 $/mois | [10-pi.md](10-pi.md) |

Total, une ligne par besoin : **1 577,52 € par an** (Cursor compté 20 €). Les prix bougent : vérifie-les le jour où tu
lis.

## Les deux façons d'installer

- **Une appli** (PhotoCraft, RAWmakase, AppFlowy, Hob) : tu télécharges le fichier pour ton système sur la page
  « Releases » du dépôt GitHub, tu l'ouvres, c'est tout.
- **Un service** (Doory, Immich, BentoPDF, DocuSeal, DeepTutor) : il tourne sur un ordinateur toujours allumé (un vieux
  PC, un mini PC, un NAS) avec [Docker](https://docs.docker.com/get-started/get-docker/), et tu l'ouvres dans ton
  navigateur. Pour essayer, ton propre ordinateur suffit.

Dans les commandes, `127.0.0.1:` devant le port garde le service visible **uniquement depuis l'ordinateur qui le fait
tourner**. Retire-le seulement si tu veux l'ouvrir aux autres appareils de ta maison, et ne l'expose jamais tel quel sur
internet.

Pi et DeepTutor ont besoin d'une IA locale pour rester gratuits : un serveur de modèle (llama.cpp, Ollama ou LM Studio)
qui tourne sur ta machine. Les tutos 8 et 10 expliquent comment les brancher.
