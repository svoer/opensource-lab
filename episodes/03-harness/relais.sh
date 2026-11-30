#!/bin/sh
# (Re)lance le relais compteur sur 127.0.0.1:8191 (8090 est pris par un autre service sur serveur).
cd "$(dirname "$0")" || exit 1
if [ -f resultats/relais.pid ]; then kill "$(cat resultats/relais.pid)" 2>/dev/null; sleep 1; fi
mkdir -p resultats
setsid nohup python3 relais_compteur.py --amont http://127.0.0.1:8080 --port 8191 \
  --journal resultats/relais.jsonl --essai-courant essai-courant.txt > resultats/relais.log 2>&1 < /dev/null &
echo $! > resultats/relais.pid
sleep 1
kill -0 "$(cat resultats/relais.pid)" && echo "relais actif (pid $(cat resultats/relais.pid))"
