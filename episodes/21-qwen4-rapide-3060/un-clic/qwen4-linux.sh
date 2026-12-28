#!/usr/bin/env bash
# Qwen 4 avec Strata et le MTP, réglé selon ta mémoire · OPENSOURCE LAB (28/12/2026) · Linux, carte NVIDIA
# Usage : bash qwen4-linux.sh [installer|lancer|vitesse|arreter|simuler]     (sans rien : installer)
#         DOSSIER=/mnt/ssd/ia bash qwen4-linux.sh     pour ranger le modèle ailleurs
set -euo pipefail
V=v0.2.44; H=78dcd25f3263436f9af8b0cd19734859097610f586d0557b7b489f56e74a61dc; SITE=https://github.com/Niko1221/Strata/releases/download/$V
NOM=opensource-lab-qwen4; U=http://127.0.0.1:8080; QUOI=${1:-installer}
dire(){ echo "==> $*"; }; arret(){ echo "Arrêt : $*" >&2; exit 1; }
trouver(){ S=$(command -v strata || true); [ -n "$S" ] || S=${STRATA_BIN_DIR:-$HOME/.local/bin}/strata; [ -x "$S" ]; }
marche(){ curl -sf -m 4 "$U/v1/models" >/dev/null; }
vitesse(){
  marche || arret "Qwen 4 ne tourne pas : bash qwen4-linux.sh lancer"
  dire "Mesure : une page web de 600 tokens (la première réponse ne compte pas)"
  local m n t0 t1 r k
  m=$(curl -sf -m 5 "$U/v1/models" | grep -o '"id": *"[^"]*"' | head -1 | cut -d'"' -f4)
  for n in 40 600; do
    t0=$(date +%s%N)
    r=$(curl -sf -m 1800 "$U/v1/chat/completions" -H 'Content-Type: application/json' -d "{\"model\":\"$m\",\"max_tokens\":$n,\"temperature\":0,\"reasoning_effort\":\"none\",\"messages\":[{\"role\":\"user\",\"content\":\"Write a complete HTML page for a bakery, with its CSS.\"}]}") || arret "la mesure a échoué."
    t1=$(date +%s%N)
  done
  k=$(grep -o '"completion_tokens": *[0-9]*' <<<"$r" | tail -1 | grep -o '[0-9]*$')
  echo "    $(( k * 1000000000 / (t1 - t0) )) tokens par seconde (lecture de la demande comprise)"
}
case $QUOI in
  lancer) trouver || arret "Strata n'est pas installé : bash qwen4-linux.sh"; marche || "$S" launch --preset $NOM --yes --no-tui; dire "Prêt : $U"; exit;;
  vitesse) vitesse; exit;;
  arreter) trouver || arret "Strata n'est pas installé."; "$S" launch --stop; exit;;
  installer|simuler) ;;
  *) arret "je connais : installer, lancer, vitesse, arreter, simuler.";;
esac

# 1. La machine
command -v curl >/dev/null || arret "il manque curl."
L=$(nvidia-smi --query-gpu=memory.total --format=csv,noheader,nounits 2>&1) || arret "la carte NVIDIA ne répond pas. Installe ou répare le pilote, redémarre, puis relance. ($(head -1 <<<"$L"))"
VRAM=$(sort -n <<<"$L" | tail -1); RAM=$(awk '/MemTotal/ {print int($2/1048576+0.5)}' /proc/meminfo)
dire "Ta machine : $((VRAM/1024)) Go de mémoire vidéo, $RAM Go de RAM"
[ "$VRAM" -ge 5600 ] || arret "il faut au moins 6 Go de mémoire vidéo pour garder le MTP actif."
[ "$RAM" -ge 15 ] || arret "il faut au moins 16 Go de RAM."

# 2. Le choix : Compact, Balanced et Ultra suivent la règle de Strata, UD-IQ4_XS est le réglage de la vidéo
P=()
if [ "$VRAM" -ge 30720 ]; then M=Ultra; D=41; elif [ "$VRAM" -ge 22528 ]; then M=Balanced; D=38
elif [ "$VRAM" -ge 11776 ] && [ "$RAM" -ge 60 ]; then M=UD-IQ4_XS; D=35; P=(--set mtp-q4=all)
else M=Compact; D=28; fi
C=(launch --family qwen4-35b-a3b --model $M --mtp on --draft-vocab latin ${P[@]+"${P[@]}"} --port 8080 --save-preset $NOM --yes --no-tui)
[ -z "${DOSSIER:-}" ] || { mkdir -p "$DOSSIER"; C+=(--data-dir "$DOSSIER"); }
LIBRE=$(( $(df -Pk "${DOSSIER:-$HOME}" | awk 'NR==2 {print $4}') / 976563 ))
dire "Version choisie : $M"
[ "$VRAM" -ge 11776 ] || echo "    Moins de 12 Go : sur ma carte de 8 Go, llama.cpp allait deux à trois fois plus vite, voir episodes/14-qwen4-petite-config"
dire "Disque : $LIBRE Go libres, il en faut environ $((D+8)) la première fois"
dire "Commande : strata ${C[*]}"
[ "$QUOI" != simuler ] || { echo "Simulation : rien n'a été installé."; exit 0; }
marche && arret "un serveur répond déjà sur $U. Arrête-le d'abord (pour Strata : bash qwen4-linux.sh arreter)."

# 3. Strata, puis le modèle
if ! trouver; then
  [ "$LIBRE" -ge $((D+8)) ] || arret "pas assez de place. Choisis un autre disque : DOSSIER=/chemin bash qwen4-linux.sh"
  dire "Installation de Strata $V"
  f=$(mktemp); curl -fsSL --connect-timeout 15 -o "$f" "$SITE/install.sh"
  echo "$H  $f" | sha256sum -c --status || { rm -f "$f"; arret "l'installeur de Strata n'a pas la bonne empreinte. Rien n'a été installé."; }
  STRATA_FEED=$SITE sh "$f"; rm -f "$f"; trouver || arret "l'installation de Strata a échoué."
fi
dire "Téléchargement du modèle puis démarrage. C'est long la première fois ; si ça coupe, relance, il reprend."
"$S" "${C[@]}" || arret "Strata n'est pas allé au bout. La raison est écrite juste au-dessus."
vitesse; dire "C'est prêt : $U"
