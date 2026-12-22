#!/bin/sh
set -eu
manifest=$(curl -fsSL --retry 3 https://dl.earendil.com/pi-roam/stable/manifest.json)
build=$(printf '%s\n' "$manifest" | sed -nE 's/^[[:space:]]*"build"[[:space:]]*:[[:space:]]*"([0-9]{12})",?.*/\1/p')
case "$build" in ''|*[!0-9]*) echo 'Invalid stable manifest' >&2; exit 1;; esac
printf '%s\n' "$build"
