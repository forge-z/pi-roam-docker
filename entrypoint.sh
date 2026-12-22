#!/bin/bash
set -eu
if [[ ${1:-} != pi-roam || ${2:-} != server ]]; then exec "$@"; fi
source /usr/local/lib/roam-domain.sh
# The official server binds loopback. Keep the host port restricted in Compose.
socat TCP4-LISTEN:8800,reuseaddr,fork TCP4:127.0.0.1:8799 &
relay=$!
"$@" &
server=$!
shutdown() {
  trap - TERM INT
  kill -TERM "$server" "$relay" 2>/dev/null || true
  wait "$server" 2>/dev/null || true
  wait "$relay" 2>/dev/null || true
}
trap 'shutdown; exit 0' TERM INT
status=0
wait -n "$server" "$relay" || status=$?
shutdown
exit "$status"
