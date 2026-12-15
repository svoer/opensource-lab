#!/usr/bin/env bash
# Une IA chez toi, en une commande, pour Linux et Mac · OPENSOURCE LAB (14/12/2026)
#
# Ce que fait ce script, dans l'ordre :
#   1. regarde ta machine : carte graphique, mémoire, disque ;
#   2. choisit le modèle qui va avec (LFM3, MiniCPM5 ou Qwen 4) et te le dit ;
#   3. télécharge le moteur llama.cpp (binaire officiel) et le modèle, puis vérifie leurs empreintes SHA-256 ;
#   4. écrit la commande mon-ia (demarrer, arreter, etat, vitesse) et lance la discussion dans ton navigateur.
#
# Tout va dans ~/mon-ia. Il ne demande pas de mot de passe et n'ouvre rien sur le réseau.
# Pour tout enlever : mon-ia arreter, puis supprime le dossier ~/mon-ia.
#
# Usage : bash mon-ia.sh                       (choisit, installe, démarre)
#         bash mon-ia.sh --voir                (dit seulement quel modèle il prendrait)
#         IA_MODELE=lfm3|minicpm5|qwen4 bash mon-ia.sh    (choisir soi-même)
#         IA_DIR=/autre/dossier IA_PORT=8080 bash mon-ia.sh
set -euo pipefail
DIR=${IA_DIR:-$HOME/mon-ia}; PORT=${IA_PORT:-8080}; BUILD=b12977
GH=https://github.com/ggml-org/llama.cpp/releases/download/$BUILD
dire() { printf '\033[1;36m==>\033[0m %s\n' "$*"; }
stop() { printf '\033[1;31mArrêt :\033[0m %s\n' "$*" >&2; exit 1; }
octets() { if [ ! -f "$1" ]; then echo 0; elif [ "$(uname -s)" = Darwin ]; then stat -f %z "$1"; else stat -c %s "$1"; fi; }
empreinte() { if command -v sha256sum >/dev/null; then sha256sum "$1"; else shasum -a 256 "$1"; fi | cut -d' ' -f1; }
for c in curl tar; do command -v $c >/dev/null || stop "il manque la commande « $c »."; done

# 1. La machine -------------------------------------------------------------------------------------------------
GPU=; LIBRE=0; TOTAL=0
case "$(uname -s)-$(uname -m)" in
  Darwin-arm64) SYS=mac; RAM=$(( $(sysctl -n hw.memsize) / 1073741824 )); MACHINE="$(sysctl -n machdep.cpu.brand_string), $RAM Go de mémoire" ;;
  Linux-x86_64) SYS=cpu; RAM=$(awk '/MemTotal/ {printf "%d", $2/1024/1024+0.5}' /proc/meminfo); MACHINE="PC sans carte NVIDIA, $RAM Go de mémoire"
    if command -v nvidia-smi >/dev/null && nvidia-smi -L >/dev/null 2>&1; then
      export CUDA_DEVICE_ORDER=PCI_BUS_ID
      GPU=${IA_GPU:-$(nvidia-smi --query-gpu=index,memory.total --format=csv,noheader,nounits | sort -t, -k2 -n -r | head -1 | cut -d, -f1)}
      LIBRE=$(nvidia-smi --query-gpu=memory.free --format=csv,noheader,nounits -i "$GPU")
      TOTAL=$(nvidia-smi --query-gpu=memory.total --format=csv,noheader,nounits -i "$GPU"); SYS=nvidia; MACHINE="$(nvidia-smi --query-gpu=name --format=csv,noheader -i "$GPU"), $LIBRE Mio libres, $RAM Go de mémoire vive"
    fi ;;
  *) stop "ce script est fait pour Linux (processeur Intel ou AMD) et pour les Mac avec une puce Apple." ;;
esac

# 2. Le modèle qui va avec ---------------------------------------------------------------------------------------
M=${IA_MODELE:-}
if [ -z "$M" ]; then M=lfm3
  if [ $SYS = mac ]; then if [ "$RAM" -ge 64 ]; then M=qwen4; elif [ "$RAM" -ge 24 ]; then M=minicpm5; fi; fi
  # 15/12/2026 : Qwen 4 mesuré avec 16 Go de mémoire vive sur une carte de 8 Go (RTX 2060 Super) et de 12 Go (RTX 3060) ; le reste est relu sur le SSD.
  if [ $SYS = nvidia ] && [ "$LIBRE" -ge 7000 ] && [ "$RAM" -ge 16 ]; then M=qwen4; elif [ $SYS = nvidia ] && [ "$LIBRE" -ge 11000 ]; then M=minicpm5; fi
fi
SANS_REFLEXION="--reasoning off"   # réponse directe : sinon LFM3 réfléchit plus d'une minute sur un petit PC
# Chaque fichier est pris à une version précise du dépôt : s'il est remplacé un jour, le téléchargement marche encore.
case $M in
  lfm3) NOM="LFM3 1.7B"; POIDS=1; HF=https://huggingface.co/LiquidAI/LFM3-1.7B-GGUF/resolve/cd0c74c575b5c416f3011b5b4c298077f26ca8c2
    FICHIERS="LFM3-1.7B-Q4_K_M.gguf 1099627808 3793e1e6e2266919d6e015287221b41100175a98eddaba92e111aed3b05c93c4"
    OPT="--ctx-size 32768 --temp 0.1 --top-k 50 --repeat-penalty 1.1 --logit-bias 124902-100 $SANS_REFLEXION" ;;   # 124902 = </think>, que LFM3 laisse parfois passer
  minicpm5) NOM="MiniCPM5 15B"; POIDS=9; HF=https://huggingface.co/openbmb/MiniCPM5-15B-A2.5B-GGUF/resolve/b88a7997e986940c7c55bb6f584ff73d2322ae66
    FICHIERS="MiniCPM5-15B-A2.5B-Q4_K_M.gguf 9115883936 658e7b698a9ad0a7bd061b9a676a48c5c6acc0cf8bb98e327d6b3c8b306cf523"
    OPT="--ctx-size 32768 --temp 0.7 --top-p 0.8 --top-k 20 --min-p 0 --presence-penalty 1.5 $SANS_REFLEXION" ;;
  qwen4) NOM="Qwen 4 35B"; POIDS=32; HF=https://huggingface.co/unsloth/Qwen4-35B-A3B-GGUF/resolve/3260a77d6f04ad2a5b227b1915b6a1d148140fad/UD-IQ4_XS
    FICHIERS="Qwen4-35B-A3B-UD-IQ4_XS-00001-of-00002.gguf 20516282464 9ac1d6d207656af457571f7acd06896f0af1a71c40cd14ea1c99d2c1d2bd1832
Qwen4-35B-A3B-UD-IQ4_XS-00002-of-00002.gguf 11520258240 419b93856e79a6f2338160d98d3b6b75042c57786af92c3010405b7b808dc4b4"
    OPT="--ctx-size 32768 --temp 1.0 --top-p 0.95 --top-k 20 --min-p 0 $SANS_REFLEXION" ;;
  *) stop "modèle inconnu : $M (lfm3, minicpm5 ou qwen4)." ;;
esac
case $SYS in
  mac) OPT="$OPT -ngl 99"; ARCHIVES="llama-$BUILD-bin-macos-arm64.tar.gz 3eca6041c3a4e1a42c56136c34b88c55f5dc52028b8947f3e688548de1d7b1c9" ;;
  cpu) ARCHIVES="llama-$BUILD-bin-ubuntu-x64.tar.gz 59087e9af2e630a53bc41949c297b69a34d8c2b5aa6b60e1aa1fe11804d0a76b" ;;
  nvidia) OPT="$OPT -ngl 99"; ARCHIVES="llama-$BUILD-bin-ubuntu-cuda-12.8-x64.tar.gz 894a5a682bf6dd95782b2f3225da8eb042ec99dc1d934b0d6d8ac1088a2b9ef9
cudart-llama-$BUILD-bin-ubuntu-cuda-12.8-x64.tar.gz 55bdcd57443b431f9397a7256dc9d292ceb9b001e452405be0d72662bc948964"
    if [ $M = qwen4 ] && [ "$LIBRE" -lt 10500 ]; then   # carte de 8 Go : 8 couches d'experts gardées sur la carte, pas de cache (plus lent sur une carte en PCIe x4)
      OPT="$OPT --n-cpu-moe 32 --no-op-offload -ot per_layer_token_embd=CPU -ctk q8_0 -ctv q8_0 --load-mode mmap --lazy-mode on"
    elif [ $M = qwen4 ] && [ "$LIBRE" -lt 23500 ]; then   # les experts en mémoire vive, les plus utilisés en cache sur la carte
      CACHE=$(( LIBRE - 3300 - 700 )); OPT="$OPT --cpu-moe --load-mode mmap --lazy-mode on"; [ $CACHE -ge 500 ] && OPT="$OPT --moe-cache-mib $CACHE"; fi ;;
esac
dire "Ta machine : $MACHINE"; dire "Ton modèle : $NOM ($POIDS Go à télécharger)"
[ -z "${IA_MODELE:-}" ] && [ "$TOTAL" -ge 11000 ] && [ "$LIBRE" -lt 10500 ] && echo "    Ta carte est déjà bien remplie. Ferme ce qui l'utilise et relance : Qwen 4 tournera avec les réglages plus rapides."
[ "${1:-}" = --voir ] && exit 0

# 3. Les téléchargements -----------------------------------------------------------------------------------------
mkdir -p "$DIR/modele" "$DIR/archives"
if [ -f "$DIR/en-cours" ] && ps -p "$(cat "$DIR/en-cours")" -o command= 2>/dev/null | grep -q mon-ia; then stop "une installation tourne déjà dans $DIR."; fi
# Une installation coupée net peut laisser un téléchargement derrière elle : on l'arrête, sinon les deux écrivent dans le même fichier.
ps ax -o pid=,command= | grep -F "$DIR/modele/" | grep -F morceau | grep -v grep | while read -r p _; do E=$(pgrep -P "$p" || true); kill "$p" $E 2>/dev/null || true; done || true
echo $$ > "$DIR/en-cours"
place() { df -Pk "$DIR" | awk 'NR==2 {printf "%d", $4/1048576}'; }
[ "$(place)" -ge $(( POIDS * 2 + 3 )) ] || ls "$DIR"/modele/*.ok >/dev/null 2>&1 || stop "il faut environ $(( POIDS * 2 + 3 )) Go libres, il en reste $(place)."
BIN="$DIR/llama-$BUILD/llama-server"
if [ ! -f "$DIR/llama-$BUILD/.$SYS" ]; then
  while read -r a s; do
    dire "Téléchargement du moteur : $a"
    [ -f "$DIR/archives/$a" ] && [ "$(empreinte "$DIR/archives/$a")" = "$s" ] || { rm -f "$DIR/archives/$a"; curl -fL --retry 5 --progress-bar -o "$DIR/archives/$a" "$GH/$a"; }
    [ "$(empreinte "$DIR/archives/$a")" = "$s" ] || stop "$a n'a pas la bonne empreinte, relance le script."
    tar -xzf "$DIR/archives/$a" -C "$DIR"; rm -f "$DIR/archives/$a"
  done <<< "$ARCHIVES"
  [ -x "$BIN" ] || stop "le moteur est introuvable dans l'archive."; touch "$DIR/llama-$BUILD/.$SYS"
fi
morceau() {  # début fin fichier url · reprend un morceau là où il s'est arrêté
  local want=$(( $2 - $1 + 1 )) have i
  for i in $(seq 40); do have=$(octets "$3"); [ "$have" = "$want" ] && return 0
    [ "$have" -gt "$want" ] && { rm -f "$3"; have=0; }
    curl -fsL --speed-limit 200000 --speed-time 30 -r "$(( $1 + have ))-$2" "$4" >> "$3" || sleep 2; done; return 1
}
export -f morceau octets
while read -r f t s; do F="$DIR/modele/$f"
  if [ "$(octets "$F")" != "$t" ]; then
    dire "Téléchargement de $f"; C=1000000000; N=$(( (t + C - 1) / C ))
    ( while :; do sleep 5; printf '\r    %s Go sur %s ' "$(du -ck "$F".part* 2>/dev/null | awk 'END {printf "%.1f", $1/976563}')" "$(awk -v t="$t" 'BEGIN {printf "%.1f", t/1e9}')"; done ) & SUIVI=$!
    trap 'kill $SUIVI 2>/dev/null || true' EXIT
    for i in $(seq 0 $(( N - 1 ))); do a=$(( i * C )); b=$(( a + C - 1 )); [ $b -ge "$t" ] && b=$(( t - 1 ))
      printf '%s\0%s\0%s\0%s\0' $a $b "$F.part$(printf %03d "$i")" "$HF/$f"; done | xargs -0 -P 8 -n 4 bash -c 'morceau "$@"' _ || stop "téléchargement coupé. Relance le script, il reprend où il en était."
    kill $SUIVI 2>/dev/null || true; wait $SUIVI 2>/dev/null || true; trap - EXIT; echo
    cat "$F".part* > "$F.tmp" && mv "$F.tmp" "$F" && rm -f "$F".part* "$F.ok"
  fi
  if [ ! -f "$F.ok" ]; then dire "Vérification de $f"
    [ "$(empreinte "$F")" = "$s" ] || { rm -f "$F"; stop "$f n'a pas la bonne empreinte. Il est effacé, relance le script."; }; touch "$F.ok"; fi
done <<< "$FICHIERS"
F1=$(head -1 <<< "$FICHIERS" | cut -d' ' -f1)

# 4. La commande mon-ia ------------------------------------------------------------------------------------------
cat > "$DIR/lancer.sh" <<EOF
#!/usr/bin/env bash
# Écrit par mon-ia.sh pour : $MACHINE. Relance mon-ia.sh pour recalculer.
export CUDA_DEVICE_ORDER=PCI_BUS_ID CUDA_VISIBLE_DEVICES=$GPU
export LD_LIBRARY_PATH="$DIR/llama-$BUILD:$DIR/cudart-llama-$BUILD-bin-ubuntu-cuda-12.8-x64"
exec "$BIN" --host 127.0.0.1 --port $PORT --alias $M -m "$DIR/modele/$F1" --jinja --parallel 1 $OPT "\$@"
EOF
cat > "$DIR/mon-ia" <<EOF
#!/usr/bin/env bash
# Usage : mon-ia demarrer | arreter | etat | vitesse
D="$DIR"; U=http://127.0.0.1:$PORT; NOM="$NOM"
EOF
cat >> "$DIR/mon-ia" <<'EOF'
marche() { curl -sf -m 3 "$U/health" >/dev/null 2>&1; }
ouvrir() { if command -v open >/dev/null && [ "$(uname -s)" = Darwin ]; then open "$U"; elif [ -n "${DISPLAY:-}${WAYLAND_DISPLAY:-}" ] && command -v xdg-open >/dev/null; then xdg-open "$U" >/dev/null 2>&1; fi; }
case "${1:-etat}" in
  demarrer) if marche; then echo "Une IA répond déjà sur $U"; exit 0; fi
    nohup "$D/lancer.sh" > "$D/journal.log" 2>&1 & P=$!; echo $P > "$D/ia.pid"; printf "Chargement de $NOM"
    for _ in $(seq 300); do marche && break; kill -0 $P 2>/dev/null || break; printf .; sleep 1; done; echo
    if marche; then echo "$NOM est prêt : $U"; ouvrir || true; else echo "Ça ne démarre pas. Fin du journal :"; tail -5 "$D/journal.log"; exit 1; fi ;;
  arreter) [ -f "$D/ia.pid" ] && kill "$(cat "$D/ia.pid")" 2>/dev/null; rm -f "$D/ia.pid"; echo "$NOM est arrêté." ;;
  etat) if marche; then echo "$NOM tourne : $U"; else echo "$NOM est arrêté."; fi ;;
  vitesse) marche || { echo "Lance d'abord : mon-ia demarrer"; exit 1; }
    curl -s -m 300 "$U/v1/chat/completions" -H "Content-Type: application/json" -d '{"messages":[{"role":"user","content":"Raconte en dix phrases comment on fabrique le pain."}],"max_tokens":400}' | grep -o '"predicted_per_second":[0-9.]*' | awk -F: '{printf "%.1f tokens par seconde\n", $2}' ;;
  *) echo "Usage : mon-ia demarrer | arreter | etat | vitesse" ;;
esac
EOF
chmod +x "$DIR/lancer.sh" "$DIR/mon-ia"
dire "C'est installé dans $DIR. Pour la suite : $DIR/mon-ia demarrer, arreter, etat ou vitesse."
rm -f "$DIR/en-cours"
exec "$DIR/mon-ia" demarrer
