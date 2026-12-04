#!/usr/bin/env bash
# Qwen 4 35B A3B en local, en une commande · OPENSOURCE LAB (04/12/2026)
#
# Ce que fait ce script, dans l'ordre :
#   1. regarde ta carte NVIDIA, ta mémoire vive et ton disque ;
#   2. télécharge llama.cpp (binaire officiel, version épinglée) dans ~/qwen4 ;
#   3. télécharge le modèle Qwen4-35B-A3B en 4 bits (Unsloth, UD-IQ4_XS, 32 Go) et vérifie ses empreintes SHA-256 ;
#   4. choisit les réglages d'après ta mémoire vidéo libre ;
#   5. écrit ~/qwen4/lancer.sh et la commande qwen4 (demarrer, arreter, etat, vitesse, demos, consignes) ;
#   6. télécharge les démos de la vidéo et leurs consignes, puis démarre Qwen 4 sur http://127.0.0.1:8080
#      (interface de discussion incluse).
#
# Il n'installe rien en dehors de ~/qwen4, ne demande pas de mot de passe et n'ouvre rien sur le réseau.
# Mesuré sur : Ubuntu 24.04, RTX 3060 12 Go, 62 Go de mémoire vive. Les autres tailles de carte utilisent la même
# règle de calcul mais n'ont pas été mesurées par nous.
#
# Usage : bash qwen4.sh            (tout faire, puis démarrer)
#         bash qwen4.sh --sans-demarrer
#         QWEN4_DIR=/autre/dossier QWEN4_CTX=32768 QWEN4_PORT=8080 bash qwen4.sh
set -euo pipefail

DIR=${QWEN4_DIR:-$HOME/qwen4}
PORT=${QWEN4_PORT:-8080}
BUILD=b12977
GH=https://github.com/ggml-org/llama.cpp/releases/download/$BUILD
HF=https://huggingface.co/unsloth/Qwen4-35B-A3B-GGUF/resolve/main/UD-IQ4_XS
F1=Qwen4-35B-A3B-UD-IQ4_XS-00001-of-00002.gguf   # le modèle
F2=Qwen4-35B-A3B-UD-IQ4_XS-00002-of-00002.gguf   # la table engram, lue sur le disque
S1=513d029c8c267ee07c9d6742dd9958629bb73d4046604524ce3a6734b813120c
S2=419b93856e79a6f2338160d98d3b6b75042c57786af92c3010405b7b808dc4b4
T1=20516282464
T2=11520258240

dire() { printf '\033[1;32m==>\033[0m %s\n' "$*"; }
stop() { printf '\033[1;31mArrêt :\033[0m %s\n' "$*" >&2; exit 1; }

# 1. La machine -------------------------------------------------------------------------------------------------
[ "$(uname -s)" = Linux ] && [ "$(uname -m)" = x86_64 ] || stop "ce script est fait pour Linux x86_64."
for c in curl tar sha256sum nvidia-smi; do command -v $c >/dev/null || stop "il manque la commande « $c »."; done
GPU=${QWEN4_GPU:-$(nvidia-smi --query-gpu=index,memory.total --format=csv,noheader,nounits | sort -t, -k2 -n -r | head -1 | cut -d, -f1)}
NOM=$(nvidia-smi --query-gpu=name --format=csv,noheader -i "$GPU")
LIBRE=$(nvidia-smi --query-gpu=memory.free --format=csv,noheader,nounits -i "$GPU")
RAM=$(awk '/MemTotal/ {printf "%d", $2/1024/1024}' /proc/meminfo)
mkdir -p "$DIR/modele" "$DIR/telechargements"
DISQUE=$(df -BG --output=avail "$DIR" | tail -1 | tr -dc 0-9)
dire "Carte : $NOM, $LIBRE Mio libres. Mémoire vive : $RAM Go. Disque libre : $DISQUE Go."
[ "$RAM" -ge 30 ] || echo "    Attention : moins de 32 Go de mémoire vive. Le modèle (20,5 Go) se partage entre la carte et la mémoire vive ; ça peut être lent."

# 2. llama.cpp ---------------------------------------------------------------------------------------------------
BIN="$DIR/llama-$BUILD/llama-server"
if [ ! -x "$BIN" ]; then
  dire "Téléchargement de llama.cpp $BUILD (binaire officiel, environ 820 Mo)"
  for a in llama-$BUILD-bin-ubuntu-cuda-12.8-x64.tar.gz cudart-llama-$BUILD-bin-ubuntu-cuda-12.8-x64.tar.gz; do
    curl -fL --retry 5 -C - -o "$DIR/telechargements/$a" "$GH/$a"
    tar -xzf "$DIR/telechargements/$a" -C "$DIR"
  done
fi
CUDART="$DIR/cudart-llama-$BUILD-bin-ubuntu-cuda-12.8-x64"

# 3. Le modèle ---------------------------------------------------------------------------------------------------
plage() {  # numéro début fin fichier url · reprend une plage là où elle s'est arrêtée
  local p want have; p=$(printf '%s.part%03d' "$4" "$1"); want=$(( $3 - $2 + 1 ))
  for _ in $(seq 1 40); do
    have=$(stat -c %s "$p" 2>/dev/null || echo 0)
    [ "$have" = "$want" ] && return 0
    [ "$have" -gt "$want" ] && { rm -f "$p"; have=0; }
    # un flux qui tombe sous 3 Mo/s pendant 20 s est coupé et repris (certains flux sont bridés les jours de sortie)
    curl -fsL --speed-limit 3000000 --speed-time 20 -r "$(( $2 + have ))-$3" "$5" >> "$p" || true
  done
  [ "$(stat -c %s "$p" 2>/dev/null || echo 0)" = "$want" ]
}
export -f plage
telecharger() {  # fichier taille empreinte
  local f="$DIR/modele/$1" C=1000000000 n
  if [ -f "$f" ] && [ "$(stat -c %s "$f")" = "$2" ]; then dire "$1 est déjà là"; else
    BESOIN=$(( $2 / 1000000000 * 2 + 2 ))
    [ "$(df -BG --output=avail "$DIR" | tail -1 | tr -dc 0-9)" -ge "$BESOIN" ] || stop "pas assez de place : il faut environ $BESOIN Go libres pour $1."
    dire "Téléchargement de $1 ($(( $2 / 1000000000 )) Go, 8 flux en parallèle)"
    n=$(( ($2 + C - 1) / C ))
    for i in $(seq 0 $((n - 1))); do
      a=$(( i * C )); b=$(( a + C - 1 )); [ "$b" -ge "$2" ] && b=$(( $2 - 1 ))
      echo "$i $a $b $f $HF/$1"
    done | xargs -P 8 -L 1 bash -c 'plage "$@"' _ || stop "le téléchargement de $1 a échoué ; relance le script, il reprend où il en était."
    cat "$f".part* > "$f.tmp" && mv "$f.tmp" "$f" && rm -f "$f".part*
  fi
  if [ ! -f "$f.ok" ]; then
    dire "Contrôle de l'empreinte SHA-256 de $1"
    [ "$(sha256sum "$f" | cut -d' ' -f1)" = "$3" ] || stop "$1 n'a pas la bonne empreinte : supprime-le et relance."
    touch "$f.ok"
  fi
}
telecharger $F1 $T1 $S1
telecharger $F2 $T2 $S2

# 4. Les réglages ------------------------------------------------------------------------------------------------
# Mesuré sur RTX 3060 12 Go : hors cache d'experts, le modèle occupe environ 3,3 Go de carte à 32 768 tokens de
# contexte et 5,8 Go à 131 072. Tout ce qui reste (moins 700 Mio de marge) va au cache d'experts.
CTX=${QWEN4_CTX:-}
if [ -z "$CTX" ]; then if [ "$LIBRE" -ge 9500 ]; then CTX=131072; else CTX=32768; fi; fi
if [ "$CTX" -gt 32768 ]; then SOCLE=5800; else SOCLE=3300; fi
if [ "$LIBRE" -ge 23500 ]; then
  REGLAGE=""; RESUME="tout le modèle sur la carte"
else
  CACHE=$(( LIBRE - SOCLE - 700 )); [ "$CACHE" -lt 0 ] && CACHE=0
  REGLAGE="--n-gpu-layers 99 --cpu-moe"; RESUME="experts en mémoire vive"
  if [ "$CACHE" -ge 500 ]; then REGLAGE="$REGLAGE --moe-cache-mib $CACHE"; RESUME="$RESUME, cache d'experts de $CACHE Mio sur la carte"; fi
fi
dire "Réglages : contexte $CTX tokens, $RESUME."

# 5. Le lanceur --------------------------------------------------------------------------------------------------
cat > "$DIR/lancer.sh" <<EOF
#!/usr/bin/env bash
# Écrit par qwen4.sh le $(date '+%d/%m/%Y') pour : $NOM ($LIBRE Mio libres). Relance qwen4.sh pour recalculer.
export CUDA_VISIBLE_DEVICES=$GPU
export LD_LIBRARY_PATH="$DIR/llama-$BUILD:$CUDART"
exec "$BIN" --host 127.0.0.1 --port $PORT --alias qwen4-35b-a3b \\
  -m "$DIR/modele/$F1" --jinja --parallel 1 \\
  --load-mode mmap --lazy-mode on \\
  --temp 1.0 --top-p 0.95 --top-k 20 --min-p 0.0 \\
  --ctx-size $CTX $REGLAGE "\$@"
EOF
chmod +x "$DIR/lancer.sh"
# 6. La commande qwen4 et les démos de la vidéo ----------------------------------------------------------------
cat > "$DIR/qwen4" <<'EOQ'
#!/usr/bin/env bash
# Commande de tous les jours, écrite par qwen4.sh. Usage : qwen4 demarrer | arreter | etat | vitesse | demos | consignes
D=$(cd "$(dirname "$(readlink -f "$0")")" && pwd); PORT=__PORT__
en_marche() { curl -sf -m 3 "http://127.0.0.1:$PORT/health" >/dev/null 2>&1; }
case "${1:-etat}" in
  demarrer) en_marche && { echo "Qwen 4 tourne déjà : http://127.0.0.1:$PORT"; exit 0; }
            nohup "$D/lancer.sh" > "$D/serveur.log" 2>&1 & echo $! > "$D/serveur.pid"
            printf "Chargement"; for _ in $(seq 1 150); do en_marche && break; printf "."; sleep 2; done; echo
            en_marche && echo "Qwen 4 est prêt : ouvre http://127.0.0.1:$PORT" || { echo "Il ne démarre pas. Les dernières lignes du journal :"; tail -5 "$D/serveur.log"; exit 1; } ;;
  arreter)  [ -f "$D/serveur.pid" ] && kill "$(cat "$D/serveur.pid")" 2>/dev/null; rm -f "$D/serveur.pid"; echo "Qwen 4 est arrêté." ;;
  etat)     if en_marche; then echo "Qwen 4 tourne : http://127.0.0.1:$PORT"; else echo "Qwen 4 est arrêté (qwen4 demarrer)."; fi
            nvidia-smi --query-gpu=name,memory.used,memory.total --format=csv,noheader 2>/dev/null ;;
  vitesse)  en_marche || { echo "Lance d'abord : qwen4 demarrer"; exit 1; }
            curl -s -m 180 "http://127.0.0.1:$PORT/v1/chat/completions" -H "Content-Type: application/json" \
              -d '{"messages":[{"role":"user","content":"Écris en Python une fonction qui trie une liste par insertion, puis explique-la."}],"max_tokens":600}' \
              | python3 -c "import sys,json;d=json.load(sys.stdin);print(round(d['timings']['predicted_per_second'],1),'tokens par seconde sur',d['usage']['completion_tokens'],'tokens')" ;;
  demos)    ls -d "$D"/demos/*/ 2>/dev/null | sed "s#^#  #" || echo "Pas de démos installées."
            echo "Pour en ouvrir une : xdg-open $D/demos/vaisseau/index.html   (ajoute ?demo=1 à l'adresse pour le mode démonstration)" ;;
  consignes) ls "$D"/consignes/*.txt 2>/dev/null | sed "s#^#  #"; echo "Ce sont les consignes exactes données à Qwen 4 dans la vidéo : redonne-les au tien et compare." ;;
  *) echo "Usage : qwen4 demarrer | arreter | etat | vitesse | demos | consignes" ;;
esac
EOQ
sed -i "s/__PORT__/$PORT/" "$DIR/qwen4"; chmod +x "$DIR/qwen4"
case ":$PATH:" in *":$HOME/.local/bin:"*) mkdir -p "$HOME/.local/bin"; ln -sf "$DIR/qwen4" "$HOME/.local/bin/qwen4"; QW=qwen4 ;; *) QW="$DIR/qwen4" ;; esac
BRUT=${QWEN4_DEMOS:-https://raw.githubusercontent.com/svoer/opensource-lab/main/episodes/05-qwen4-en-1-clic}
if curl -fsL -m 20 "$BRUT/fichiers.txt" -o "$DIR/telechargements/fichiers.txt" 2>/dev/null; then
  dire "Téléchargement des démos de la vidéo et de leurs consignes (ce que Qwen 4 a codé, tel quel)"
  while read -r f; do [ -n "$f" ] || continue; mkdir -p "$DIR/$(dirname "$f")"; curl -fsL -m 60 "$BRUT/$f" -o "$DIR/$f" || echo "    non trouvé : $f"; done < "$DIR/telechargements/fichiers.txt"
else
  echo "    Les démos de la vidéo ne sont pas joignables pour l'instant : le reste fonctionne sans elles."
fi

dire "Lanceur écrit : $DIR/lancer.sh"
dire "Tout est en place dans $DIR :"
cat <<FIN
    le moteur llama.cpp $BUILD · le modèle Qwen 4 vérifié · tes réglages · l'interface de discussion
    $QW demarrer    lance Qwen 4 en arrière-plan, puis ouvre http://127.0.0.1:$PORT
    $QW vitesse     mesure tes tokens par seconde
    $QW demos       les démos de la vidéo, à ouvrir dans ton navigateur
    $QW consignes   les consignes exactes données à Qwen 4
    $QW arreter     rend la carte graphique
    Pour un agent de code : adresse http://127.0.0.1:$PORT/v1 (format OpenAI), modèle qwen4-35b-a3b
FIN
if [ "${1:-}" = "--sans-demarrer" ]; then exit 0; fi
exec "$DIR/qwen4" demarrer
