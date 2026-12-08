# 2 · MakeMyClip, monter une vidéo en parlant à une IA

Un monteur vidéo fait pour être piloté par un assistant IA : il coupe les silences et les prises ratées, monte à
partir de la transcription (whisper.cpp, en local) et exporte. Gratuit, licence MIT.

Lien officiel : https://github.com/MakeMyClip/editor

Le plus connu dans ce genre, c'est [video-use](https://github.com/browser-use/video-use) (licence MIT, 32 019 étoiles
le 08/12/2026). Je ne l'ai pas testé : son README demande une clé ElevenLabs (`ELEVENLABS_API_KEY`), un service payant
de transcription. MakeMyClip, lui, est tout jeune (83 étoiles) mais tout reste sur ton ordinateur.

## Installer

Testé sur Mac, version 0.7.1 du paquet npm `@makemyclip/editor`.

1. **Node 24 ou plus** : le Node 22 de mon Mac ne suffisait pas. Prends l'installateur officiel sur nodejs.org.
2. **whisper.cpp** compilé depuis ses sources, avec le modèle multilingue `ggml-base.bin` (148 Mo, sur
   huggingface.co/ggerganov/whisper.cpp).
3. L'éditeur et la vérification :

```sh
npm i @makemyclip/editor
export MAKEMYCLIP_WHISPER_PATH=<dossier de whisper.cpp>/build/bin/whisper-cli
export MAKEMYCLIP_WHISPER_MODEL=<dossier>/ggml-base.bin
export MAKEMYCLIP_WORKSPACE=<dossier de travail>
npx clip doctor        # doit répondre « Ready. Everything is set up. »
```

FFmpeg est fourni avec le paquet.

## T'en servir

### Brancher ton assistant

L'éditeur se pilote par un skill Claude Code ou par son serveur MCP (`clip mcp`, 9 outils : timeline_show,
timeline_check, timeline_edit, timeline_transcript, timeline_undo, timeline_redo, timeline_export, doctor, fonts).
Moi, j'ai branché ce serveur MCP sur Qwen 4 sur mon serveur, par un petit pont à moi.

### Couper les blancs et la phrase ratée

1. Mets ta prise dans le dossier de travail.
2. Dis à ton assistant, en une phrase : « Coupe les silences et le faux départ de prise.mp4, puis exporte montee.mp4 ».
3. Il enchaîne seul les outils : ajout du média, transcription, suppression des reprises (`remove_retakes`),
   suppression des silences, contrôle des coupes, export.

Ma prise de test : 43,2 secondes, avec 6 silences de plus d'une demi-seconde et un faux départ (une phrase commencée
puis redite).

| Essai | Durée totale | Avant → après |
|---|---|---|
| 1 | 117,3 s | 43,2 s → 30,0 s |
| 2 (filmé) | 122,6 s | 43,2 s → 30,0 s |

Le temps est surtout celui du modèle (41,5 s de réflexion avant la suppression du faux départ, à l'essai 2) ; les
outils eux-mêmes prennent moins de 0,2 s par coupe. J'ai vérifié le résultat : Whisper relancé sur la vidéo montée
retrouve les quatre phrases dans l'ordre, la phrase ratée une seule fois, et plus aucun silence.

![Formes d'onde avant et après le montage](images/makemyclip-avant-apres.jpg)

## Ce qui m'a piégé

- Node 24 obligatoire, et whisper.cpp à compiler soi-même : l'installation se fait à la main.
- Le modèle Whisper « base » écorche les noms propres dans la transcription. Sans effet sur les coupes, qui se font
  sur les temps des mots.

## En résumé

Tu dis « coupe mes blancs et ma phrase ratée », et ta vidéo est montée sur ton ordinateur, gratuitement, sans envoyer
ta voix sur internet. C'est l'un des trois que je garde.
