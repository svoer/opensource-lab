#!/usr/bin/env bash
# Mistral 5 Nano (95 milliards de paramètres) sur une carte NVIDIA de 12 Go, avec NInfer.
# Réglage de la vidéo : une carte, experts du modèle en RAM, contexte de 32 768 tokens.
#
#   bash installer-et-lancer-mistral5-linux.sh              installe ce qui manque, puis lance
#   bash installer-et-lancer-mistral5-linux.sh --verifier   vérifie seulement le PC
#
# Il faut : carte NVIDIA de 12 Go (pilote installé), 64 Go de RAM, 65 Go libres, curl, tar, zstd.
# Ubuntu / Debian : sudo apt install curl zstd
# Dossier d'installation : ~/mistral5 (change-le avec MISTRAL5_DIR=/autre/dossier).
# Testé sur Ubuntu 24.04, RTX 3060 12 Go, 62 Go de RAM : autour de 40 tokens par seconde.
set -euo pipefail

DIR="${MISTRAL5_DIR:-$HOME/mistral5}"
PORT="${MISTRAL5_PORT:-8302}"
# La carte 0 de nvidia-smi et la carte 0 de CUDA sont alors la même.
export CUDA_DEVICE_ORDER=PCI_BUS_ID
VERSION=2026-12-19.9
MODELE=NemoChonk-Nano-95B-A7B-Preview-MXFP4-ninferall-v4.ninfer
MODELES="$DIR/modeles"

stop() { echo; echo "ARRÊT : $*"; exit 1; }

echo "== 1/4 Vérification du PC"
for c in curl tar zstd sha256sum nvidia-smi; do
  command -v "$c" >/dev/null || stop "la commande « $c » manque (sudo apt install curl zstd ; nvidia-smi vient avec le pilote NVIDIA)."
done
vram=$(nvidia-smi --query-gpu=memory.total --format=csv,noheader,nounits -i 0 | tr -d ' ')
cc=$(nvidia-smi --query-gpu=compute_cap --format=csv,noheader -i 0 | tr -d ' ')
case "$cc" in [0-9]*.[0-9]*) ;; *) stop "pilote NVIDIA trop ancien : mets-le à jour." ;; esac
if [ "${cc%%.*}" -ge 12 ]; then
  # RTX 50 (Blackwell) : paquet CUDA 13.4
  PAQUET=ninfer-linux-x64-cuda13.4-sm75-80-86-89-120a-2a09a2a47c81
  PAQUET_SHA256=958edc08229a91aff3fb663168c380589577750b34d9e3371f4f6aca3f6077e9
else
  # RTX 20, 30, 40 et plus anciennes : paquet CUDA 12.9 (celui de la vidéo)
  PAQUET=ninfer-linux-x64-cuda12.9-sm60-61-70-75-80-86-89-2a09a2a47c81
  PAQUET_SHA256=88614addb8908752ae7cff67a8f503dcf7549723c817adf13c0f27dcb8978742
fi
PAQUET_URL="https://github.com/iamwavecut/ninfer-all/releases/download/$VERSION/$PAQUET.tar.zst.001"
MOTEUR="$DIR/$PAQUET"
ram=$(awk '/^MemTotal:/ { printf "%d", $2 / 1048576 }' /proc/meminfo)
mkdir -p "$DIR"
# Ce qui est déjà téléchargé (un .part après une coupure) compte comme de la place.
deja=0
[ -d "$MODELES" ] && deja=$(du -sk "$MODELES" | awk '{ print $1 }')
libre=$(df -Pk "$DIR" | awk -v d="$deja" 'NR == 2 { printf "%d", ($4 + d) / 1048576 }')
echo "   Carte 0 : $vram Mio de mémoire (architecture $cc) · RAM : $ram Gio · libre dans $DIR (avec le déjà téléchargé) : $libre Gio"
[ "$vram" -ge 11500 ] || stop "il faut une carte de 12 Go (la tienne a $vram Mio)."
[ "$ram" -ge 60 ] || stop "il faut 64 Go de RAM : les experts du modèle (44,6 Gio) sont gardés en mémoire vive. Tu as $ram Gio."
if [ ! -f "$MODELES/$MODELE" ] && [ "$libre" -lt 65 ]; then
  stop "il faut 65 Go libres dans $DIR (il y en a $libre). Choisis un autre disque avec MISTRAL5_DIR=…"
fi
echo "   OK"
[ "${1:-}" = "--verifier" ] && exit 0

echo "== 2/4 Moteur NInfer $VERSION"
if [ -f "$MOTEUR/.installe" ]; then
  echo "   déjà installé"
else
  curl -fL --retry 5 -o "$DIR/$PAQUET.tar.zst.001" "$PAQUET_URL"
  echo "$PAQUET_SHA256  $DIR/$PAQUET.tar.zst.001" | sha256sum -c - || stop "le moteur téléchargé est abîmé, relance le script."
  rm -rf "$MOTEUR"
  zstd -dc "$DIR/$PAQUET.tar.zst.001" | tar -x -C "$DIR" || { rm -rf "$MOTEUR"; stop "la décompression du moteur a échoué (place sur le disque ?), relance le script."; }
  rm -f "$DIR/$PAQUET.tar.zst.001"
  [ -x "$MOTEUR/ninfer-serve" ] || stop "le moteur décompressé est incomplet, relance le script."
  touch "$MOTEUR/.installe"
fi
"$MOTEUR/ninfer-serve" --version

echo "== 3/4 Modèle Mistral 5 Nano (61,1 Go, vérifié par son empreinte)"
if [ -f "$MODELES/$MODELE" ]; then
  echo "   déjà téléchargé"
else
  mkdir -p "$MODELES"
  NINFER_MODEL_DIR="$MODELES" "$MOTEUR/download-model.sh" nemochonk-nano
fi
[ -f "$MODELES/$MODELE" ] || stop "le modèle n'est pas arrivé dans $MODELES."

echo "== 4/4 Lancement (le chargement prend 2 à 6 minutes)"
echo "   Discute avec lui dans ton navigateur : http://127.0.0.1:$PORT/"
echo "   Pour une autre appli (Open WebUI, Pi…) : http://127.0.0.1:$PORT/v1, modèle « mistral5-nano »."
echo "   Ctrl + C pour l'arrêter."
exec "$MOTEUR/ninfer-serve" "$MODELES/$MODELE" \
  --host 127.0.0.1 --port "$PORT" --model-id mistral5-nano \
  --device 0 --expert-residency host --max-context 32768
