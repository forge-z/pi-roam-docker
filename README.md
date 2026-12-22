# Pi Roam Docker

[Português](README.pt-BR.md) · Unofficial Linux amd64/arm64 packaging of the [official stable distribution](https://dl.earendil.com/pi-roam/stable/manifest.json). No fork, patched application, enrollment or bundled credentials. Domain adapter disabled by default. The upstream installer selects Node, Pi Roam and pi-env together. Image tags track **build IDs**, not npm versions.

## Coolify (default)

1. Choose the Git repository, `main`, Docker Compose and `/compose.yaml`. No GHCR credential or build variable is needed. Coolify builds from Debian and the official upstream stable installer on the deploy machine. `no_cache` refreshes the installer on rebuild; a simple container restart does not update it.
2. Set `PI_VOLUME` to a unique named volume for this deployment **before** starting. Never point two live instances at one volume. Keep the same value on subsequent deployments. Back up `/home/roam` before upgrades.
3. Route the Coolify domain to service `roam` on **container port 8800**. The default file publishes no host ports. Use trusted TLS access and configure the public address in Pi Roam as required. Never expose it without authentication. Run `pi-roam status` in the container terminal and use `roam-owner-link` privately for the owner link.
4. To update, rebuild and redeploy from Coolify. If Docker Hub or the official installer is unavailable the build fails; no GitHub Actions or GHCR service is involved. The registry workflow below is optional and requires working GitHub billing.

## Prebuilt image (optional)

Use Docker Engine 28+ with Compose v2. After the first successful release, authenticate to GHCR with package read access if private. From this folder:

```sh
cp .env.example .env  # first install only
# Choose the volume and host port before starting.
docker compose -f compose.registry.yaml pull
docker compose -f compose.registry.yaml up -d --wait
docker compose -f compose.registry.yaml exec roam pi-roam status
```

Open http://localhost:8799. For a remote host use an SSH tunnel (`ssh -L 8799:127.0.0.1:8799 user@server`). Use `docker compose -f compose.registry.yaml exec roam pi-roam` privately for the initial owner link. Never share sign-in links, logs or the volume. Only the host loopback port is published. A TCP relay inside the container reaches the official loopback server. Keep the Compose network isolated from untrusted containers. No Docker socket or host networking is required.

## Upgrade and recovery

The workflow checks stable daily at 05:17 UTC. A new upstream build triggers native tests on both architectures, including a volume recreation check, before publishing `latest` and the build ID. Manual runs and packaging changes can rebuild a tag. GitHub Actions needs Linux ARM runners and GHCR write access. The installer verifies upstream pieces; the Docker build rejects a different build ID. This trusts the upstream installer and distribution, not an independently signed mirror.

The server does **not** update itself. Stop and back up the whole `/home/roam` volume before upgrading. Run `docker compose -f compose.registry.yaml pull && docker compose -f compose.registry.yaml up -d --wait`. Set `PI_TAG` to a published build ID to select a specific release. Restore a matching backup if the data format changed. Never use `down -v` on real data. For migration, stop the old server first, point `PI_VOLUME` at the existing named volume, and ensure UID 1000 owns the home. Never share one writable home across running instances.

## Build locally without GHCR

```sh
build=$(sh stable.sh) && docker build --pull --build-arg PI_BUILD="$build" -t ghcr.io/forge-z/pi-roam-docker:local .
PI_TAG=local docker compose -f compose.registry.yaml up --pull never -d --wait
```

The build argument invalidates the installer layer when stable changes. It checks the release, not a historical download selector. Use existing image tags for older releases.

## Optional public hostname

`PI_PUBLIC_DOMAIN=` is blank by default. Set only a DNS hostname you control in Coolify, configure HTTPS for that hostname on port 8800, preserve Host and WebSocket forwarding, then redeploy. Run `roam-owner-link` in a private interactive container terminal for a fresh sign-in link. Never paste links into logs or chat. Use a rebuilt image with these scripts.

When set, the entrypoint generates a small native host admission plugin in the default instance's own plugin directory (`docker-domain`). No core patches. Clearing the variable and recreating the service removes the managed adapter, not other addresses configured in Pi. The proxy, DNS and TLS are not configured by this variable.
