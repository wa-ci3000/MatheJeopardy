#!/usr/bin/env bash
# Führt einen Befehl bis zu N-mal aus, z. B. bei Maven-Rate-Limits (HTTP 429) auf CI-Runnern.
#   bash scripts/retry.sh <Versuche> <Wartezeit in s> <Befehl> [Argumente...]
set -uo pipefail

max="${1:?Anzahl Versuche angeben}"
wait_s="${2:?Wartezeit in Sekunden angeben}"
shift 2

for ((i = 1; i <= max; i++)); do
  if "$@"; then
    exit 0
  fi
  echo "Befehl fehlgeschlagen (Versuch $i/$max)."
  if [ "$i" -lt "$max" ]; then
    echo "Warte ${wait_s}s und versuche es erneut ..."
    sleep "$wait_s"
  fi
done
exit 1
