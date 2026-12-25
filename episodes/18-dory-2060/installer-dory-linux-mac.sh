#!/usr/bin/env bash
# Dory 2.0 4B (NVIDIA) en un clic, pour Linux (carte NVIDIA) et Mac Apple Silicon · OPENSOURCE LAB
#
#   bash installer-dory-linux-mac.sh              installe ce qui manque, puis lance (2 passages)
#   bash installer-dory-linux-mac.sh 4            pareil avec 4 passages (1, 2, 3 ou 4)
#   bash installer-dory-linux-mac.sh --verifier   vérifie seulement la machine
#
# Il faut : une carte NVIDIA avec 5 Go de mémoire libre (ou un Mac M1 et plus récent avec 16 Go), 8 Go sur le disque.
# Dossier : ~/dory (DORY_DIR=/autre/dossier pour changer). Contexte forcé : DORY_CTX=32768. Autre carte : DORY_GPU=1. Autre port : DORY_PORT=8313.
# Pas de sudo, rien n'est ouvert sur le réseau, chaque téléchargement est vérifié par son empreinte SHA-256.
set -euo pipefail
DIR="${DORY_DIR:-$HOME/dory}"; PORT="${DORY_PORT:-8312}"; GPU="${DORY_GPU:-0}"; PASSAGES=2; VERIF=0
for a in "$@"; do case "$a" in [1-4]) PASSAGES=$a ;; --verifier) VERIF=1 ;; *) echo "Option inconnue : $a (1, 2, 3, 4 ou --verifier)"; exit 1 ;; esac; done
MODELE=NVIDIA-Nemotron-Labs-Dory2.0-4B-Q8_K_XL.gguf
MODELE_URL="https://huggingface.co/maternion/Nemotron-Labs-Dory2.0-4B-GGUF/resolve/main/$MODELE"
MODELE_SHA=c69ed92da3128cf3e72c180636a3531ed8c50d0f522e1a0f6ecbf7c3e5ff3910
VERSION=dory-moteur-1; RELEASE="https://github.com/svoer/opensource-lab/releases/download/$VERSION"
MOTEUR="$DIR/$VERSION"

stop() { echo; echo "ARRÊT : $*"; exit 1; }
sha() { if command -v sha256sum >/dev/null; then sha256sum "$1"; else shasum -a 256 "$1"; fi | awk '{ print $1 }'; }
prendre() { # adresse, fichier, empreinte : reprend après une coupure, vérifie, puis donne son vrai nom au fichier
  [ -f "$2" ] && return 0
  # Un fichier déjà complet fait échouer la reprise : on regarde alors son empreinte avant de s'arrêter.
  curl -fL --retry 5 -C - -o "$2.part" "$1" || { [ -f "$2.part" ] && [ "$(sha "$2.part")" = "$3" ]; } || stop "téléchargement coupé. Relance le script : il reprend où il s'est arrêté."
  [ "$(sha "$2.part")" = "$3" ] || { rm -f "$2.part"; stop "le fichier $(basename "$2") est abîmé. Relance le script pour le retélécharger."; }
  mv "$2.part" "$2"
}

echo "== 1/4 Vérification de la machine"
command -v curl >/dev/null || stop "il manque curl (Ubuntu : sudo apt install curl)."
case "$(uname -s)-$(uname -m)" in
  Linux-x86_64)
    PAQUET=dory-moteur-linux-cuda.tar.gz; PAQUET_SHA=2bdd426e451104d4979b7cebcd3e7b68fb812a8d34be56444eddf4cb01da70cb
    command -v nvidia-smi >/dev/null || stop "nvidia-smi introuvable : installe le pilote de ta carte NVIDIA."
    command -v python3 >/dev/null || stop "il manque python3."
    grep -qw avx2 /proc/cpuinfo || stop "ton processeur n'a pas les instructions AVX2, demandées par ce moteur."
    export CUDA_DEVICE_ORDER=PCI_BUS_ID CUDA_VISIBLE_DEVICES="$GPU"
    IFS=, read -r NOM TOTAL LIBRE PILOTE < <(nvidia-smi --query-gpu=name,memory.total,memory.free,driver_version --format=csv,noheader,nounits -i "$GPU") || stop "la carte $GPU ne répond pas."
    TOTAL=${TOTAL// /}; LIBRE=${LIBRE// /}; PILOTE=${PILOTE// /}
    [ "${PILOTE%%.*}" -ge 525 ] || stop "pilote NVIDIA $PILOTE trop ancien : il faut la version 525 ou plus récente."
    echo "   Carte $GPU : $NOM, $LIBRE Mio libres sur $TOTAL, pilote $PILOTE" ;;
  Darwin-arm64)
    PAQUET=dory-moteur-mac-arm64.tar.gz; PAQUET_SHA=754ed2f63e51c609dac5b7fb7fb5e2ef76e89598a99cd049838a55e1ce7c5e03
    TOTAL=$(($(sysctl -n hw.memsize) / 1048576)); LIBRE=$((TOTAL / 2))
    echo "   Mac Apple Silicon, $((TOTAL / 1024)) Go de mémoire partagée"
    [ "$TOTAL" -ge 15000 ] || stop "il faut un Mac avec 16 Go de mémoire." ;;
  *) stop "ce script est fait pour Linux 64 bits (Intel ou AMD) avec une carte NVIDIA, ou un Mac Apple Silicon." ;;
esac
# Mémoire mesurée avec 131 072 tokens et 2 passages : 7 290 Mio. Le contexte coûte environ 18 Mio pour 1 000 tokens.
if [ -n "${DORY_CTX:-}" ]; then CTX=$DORY_CTX
elif [ "$LIBRE" -ge 7600 ]; then CTX=131072
elif [ "$LIBRE" -ge 6400 ]; then CTX=65536
elif [ "$LIBRE" -ge 5800 ]; then CTX=32768
elif [ "$LIBRE" -ge 5400 ]; then CTX=16384
else stop "il reste $LIBRE Mio libres sur la carte, il en faut 5 400. Ferme les jeux et les autres IA, puis relance."; fi
echo "   Réglage retenu : $PASSAGES passage(s), contexte de $CTX tokens"
mkdir -p "$DIR"
if [ ! -f "$DIR/$MODELE" ]; then
  PLACE=$(df -Pk "$DIR" | awk 'NR == 2 { print int($4 / 1048576) }')
  [ "$PLACE" -ge 8 ] || stop "il faut 8 Go libres dans $DIR, il y en a $PLACE."
fi
[ "$VERIF" = 1 ] && { echo "   OK"; exit 0; }

echo "== 2/4 Moteur (llama.cpp avec Dory 2.0)"
if [ ! -f "$MOTEUR/.installe" ]; then
  rm -rf "$MOTEUR"; mkdir -p "$MOTEUR"
  prendre "$RELEASE/$PAQUET" "$DIR/$PAQUET" "$PAQUET_SHA"
  tar -xzf "$DIR/$PAQUET" -C "$MOTEUR"; rm -f "$DIR/$PAQUET"
  if [ "$(uname -s)" = Linux ]; then
    echo "   Bibliothèques CUDA de NVIDIA (600 Mo)"
    prendre https://files.pythonhosted.org/packages/dc/61/e24b560ab2e2eaeb3c839129175fb330dfcfc29e5203196e5541a4c44682/nvidia_cublas_cu12-12.8.4.1-py3-none-manylinux_2_27_x86_64.whl "$DIR/cublas.whl" 8ac4e771d5a348c551b2a426eda6193c19aa630236b418086020df5ba9667142
    prendre https://files.pythonhosted.org/packages/0d/9b/a997b638fcd068ad6e4d53b8551a7d30fe8b404d6f1804abf1df69838932/nvidia_cuda_runtime_cu12-12.8.90-py3-none-manylinux2014_x86_64.manylinux_2_17_x86_64.whl "$DIR/cudart.whl" adade8dcbd0edf427b7204d480d6066d33902cab2a4707dcfc48a2d0fd44ab90
    python3 - "$MOTEUR/cuda" "$DIR/cublas.whl" "$DIR/cudart.whl" <<'PY'
import os, shutil, sys, zipfile
os.makedirs(sys.argv[1], exist_ok=True)
for w in sys.argv[2:]:
    with zipfile.ZipFile(w) as z:
        for n in z.namelist():
            b = os.path.basename(n)
            if b in ("libcublas.so.12", "libcublasLt.so.12", "libcudart.so.12"):
                with z.open(n) as s, open(os.path.join(sys.argv[1], b), "wb") as d: shutil.copyfileobj(s, d)
PY
    rm -f "$DIR/cublas.whl" "$DIR/cudart.whl"
  fi
  "$MOTEUR/llama-server" --version >/dev/null 2>&1 || stop "le moteur ne démarre pas sur cette machine : $("$MOTEUR/llama-server" --version 2>&1 | tail -2)"
  touch "$MOTEUR/.installe"
fi
echo "   OK"

echo "== 3/4 Modèle Dory 2.0 4B en Q8 (4,4 Go)"
prendre "$MODELE_URL" "$DIR/$MODELE" "$MODELE_SHA"
echo "   OK"

echo "== 4/4 Lancement"
if curl -s -o /dev/null --max-time 2 "http://127.0.0.1:$PORT/"; then stop "le port $PORT est déjà pris (Dory tourne peut-être déjà : http://127.0.0.1:$PORT/). Autre port : DORY_PORT=8313."; fi
echo "   Discuter avec Dory : http://127.0.0.1:$PORT/"
echo "   Pour un outil de code (Pi, opencode, Open WebUI) : http://127.0.0.1:$PORT/v1, modèle dory2"
echo "   Ctrl + C pour l'arrêter."
( for _ in $(seq 600); do
    if curl -sf -o /dev/null "http://127.0.0.1:$PORT/health"; then
      if [ "$(uname -s)" = Darwin ]; then open "http://127.0.0.1:$PORT/"; elif [ -n "${DISPLAY:-}${WAYLAND_DISPLAY:-}" ]; then xdg-open "http://127.0.0.1:$PORT/" >/dev/null 2>&1; fi; break
    fi; sleep 1; done ) &
exec "$MOTEUR/llama-server" -m "$DIR/$MODELE" --alias dory2 --host 127.0.0.1 --port "$PORT" -ngl 999 -c "$CTX" -np 1 -b 512 -ub 512 \
  -fa on --fit off --no-context-shift --jinja --reasoning on --reasoning-budget 0 --temp 0.6 --top-p 0.95 --top-k 0 --min-p 0 --spec-type ngram-mod \
  --override-kv "dory2.num_loops=int:$PASSAGES,dory2.recurrent_kv_cache_mode=str:last_loop"
