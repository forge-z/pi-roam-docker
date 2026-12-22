#!/bin/bash
# Sourced by the container entrypoint, only for the default foreground server.
configure_domain() {
  local domain=${PI_PUBLIC_DOMAIN:-} label
  local dir="${XDG_CONFIG_HOME:-$HOME/.config}/pi/server/default/plugins/docker-domain"
  if [[ -z $domain ]]; then
    if [[ -f $dir/.docker-managed ]]; then rm -f "$dir/README.md" "$dir/package.json" "$dir/plugin.ts" "$dir/server.ts" "$dir/plugin.json" "$dir/.docker-managed"; rmdir "$dir" || true; fi
    return 0
  fi
  local LC_ALL=C
  domain=${domain,,}
  if [[ ${#domain} -gt 253 || ! $domain =~ ^[a-z0-9.-]+\.[a-z]{2,63}$ || $domain == *..* || $domain == .* ]]; then
    echo 'PI_PUBLIC_DOMAIN must be a DNS hostname only' >&2; return 1
  fi
  local -a labels
  IFS=. read -ra labels <<< "$domain"
  for label in "${labels[@]}"; do
    if [[ ! $label =~ ^[a-z0-9]([a-z0-9-]{0,61}[a-z0-9])?$ ]]; then echo 'Invalid PI_PUBLIC_DOMAIN label' >&2; return 1; fi
  done
  if [[ -e $dir && ! -f $dir/.docker-managed ]]; then echo 'Domain plugin directory already in use' >&2; return 1; fi
  mkdir -p "$dir"
  touch "$dir/.docker-managed"
  printf "%s\n" "# Docker public domain" "" "Admit the HTTPS host set by PI_PUBLIC_DOMAIN." > "$dir/README.md"
  echo '{"name":"forge-docker-domain","version":"1.0.0","type":"module","private":true,"peerDependencies":{"@earendil-works/pi-roam":"*"}}' > "$dir/package.json"
  printf "%s\n" "import { plugin } from '@earendil-works/pi-roam/v1';" "export const domain = plugin('forge.docker-domain');" > "$dir/plugin.ts"
  cat > "$dir/server.ts" <<JS
import { contribute, defineFacet } from '@earendil-works/pi-roam/v1';
import { Http, PublicAddresses } from '@earendil-works/pi-roam/v1/server';
import { domain } from "./plugin.ts";
export default defineFacet(host => {
  contribute(host, domain.id('admission'), self => {
    self.contribute(Http, { hosts: ['$domain'] });
    self.contribute(PublicAddresses, { kind: 'host', origin: 'https://$domain' });
  });
});
JS
  printf '%s\n' '{"name":"forge.docker-domain","version":"1.0.0","title":"Docker public domain","description":"Admit the configured HTTPS hostname."}' > "$dir/plugin.json"
}
configure_domain
