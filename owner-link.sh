#!/bin/bash
# Run interactively only. Never write credentials into deployment logs.
set -euo pipefail
[[ -t 1 ]] || { echo 'Use a private interactive terminal.' >&2; exit 1; }
if [[ -z ${PI_PUBLIC_DOMAIN:-} ]]; then exec pi-roam; fi
[[ $PI_PUBLIC_DOMAIN =~ ^[a-zA-Z0-9.-]+$ ]] || exit 1
pi-roam 2>&1 | sed -E "s#http://127[.]0[.]0[.]1:8799/#https://${PI_PUBLIC_DOMAIN,,}/#g"
