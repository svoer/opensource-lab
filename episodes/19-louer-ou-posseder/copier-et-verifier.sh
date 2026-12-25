#!/usr/bin/env bash
# Copie un modèle (fichier ou dossier) sur un autre disque, puis relit la copie
# et compare les empreintes SHA-256. Mac et Linux.
# Usage : bash copier-et-verifier.sh <fichier ou dossier> <dossier de destination>
set -euo pipefail

[ $# -eq 2 ] || { echo "Usage : bash copier-et-verifier.sh <fichier ou dossier> <dossier de destination>"; exit 2; }
source="${1%/}"; destination="${2%/}"
[ -e "$source" ] || { echo "Introuvable : $source"; exit 2; }
[ -d "$destination" ] || { echo "Dossier de destination introuvable : $destination"; exit 2; }

if command -v sha256sum >/dev/null 2>&1; then empreinte() { sha256sum "$@"; }
else empreinte() { shasum -a 256 "$@"; }; fi

nom="$(basename "$source")"
copie="$destination/$nom"
liste="$destination/$nom.sha256"
[ ! -e "$copie" ] || { echo "Il y a déjà « $copie ». Je n'écrase rien : déplace-le ou choisis un autre dossier."; exit 2; }

besoin=$(du -sk "$source" | awk '{print $1}')
libre=$(df -Pk "$destination" | awk 'NR==2 {print $4}')
[ "$libre" -gt "$besoin" ] || { echo "Pas assez de place : il faut $((besoin / 1024)) Mo, il reste $((libre / 1024)) Mo."; exit 1; }

echo "1/3  Empreintes de l'original"
( cd "$(dirname "$source")" && find "$nom" -type f ! -name '.DS_Store' -print0 | sort -z |
  while IFS= read -r -d '' f; do empreinte "$f"; done ) > "$liste"
[ -s "$liste" ] || { echo "Aucun fichier à copier."; rm -f "$liste"; exit 1; }

echo "2/3  Copie vers $destination"
cp -R "$source" "$destination/"

echo "3/3  Relecture de la copie"
if ( cd "$destination" && empreinte -c "$nom.sha256" ); then
  echo "Copie identique à l'original. Les empreintes sont dans $liste"
else
  echo "La copie est différente de l'original : supprime-la et recommence."; exit 1
fi
