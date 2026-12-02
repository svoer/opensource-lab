#!/bin/sh
# Prouve que Ponytail est dans le prompt système de la session « ponytail » et absent de la session « témoin »,
# avec exactement les drapeaux des essais. Lit le message système réellement envoyé (mode JSON de Pi).
# Usage : sh verifier-chargement.sh
. "$(dirname "$0")/drapeaux.sh"
ssh -o BatchMode=yes serveur "mkdir -p /tmp/ptchk && cd /tmp/ptchk
for A in pi-pony-temoin pi-pony-ponytail; do
  PI_CODING_AGENT_DIR=\$HOME/\$A PI_OFFLINE=1 timeout 180 ~/.local/bin/pi --no-session $PI_FLAGS --mode json -p 'Dis juste OK.' < /dev/null > /tmp/ptchk/\$A.json 2>&1
  python3 ~/pony/lire-systeme.py \$A /tmp/ptchk/\$A.json
done"
