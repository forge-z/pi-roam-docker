#!/bin/sh
set -eu
metadata=$(curl -fsSL --retry 3 https://registry.npmjs.org/@earendil-works%2fpi-roam/latest)
printf '%s' "$metadata" | node -e '
  const {name, version} = JSON.parse(require("node:fs").readFileSync(0, "utf8"));
  if (name !== "@earendil-works/pi-roam" || typeof version !== "string" || !/^\d+\.\d+\.\d+$/.test(version)) process.exit(1);
  console.log(version);'
