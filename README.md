# Pi Roam Docker

[Português](README.pt-BR.md) · Unofficial Linux amd64/arm64 packaging of the [official stable distribution](https://dl.earendil.com/pi-roam/stable/manifest.json). No fork, patched application, extra plugins, enrollment or bundled credentials. The upstream installer selects Node, Pi Roam and pi-env together. Image tags track **build IDs**, not npm versions.

## Deploy

Use Docker Engine 28+ with Compose v2. After the first successful release, authenticate to GHCR with package read access if private. From this folder:

```sh
cp .env.example .env  # first install only
# Choose the volume and host port before starting.
docker compose pull
docker compose up -d --wait
docker compose exec roam pi-roam status
```

Open http://localhost:8799. For a remote host use an SSH tunnel (`ssh -L 8799:127.0.0.1:8799 user@server`). Use `docker compose exec roam pi-roam` privately for the initial owner link. Never share sign-in links, logs or the volume. Only the host loopback port is published. A TCP relay inside the container reaches the official loopback server. Keep the Compose network isolated from untrusted containers. No Docker socket or host networking is required.

## Upgrade and recovery

The workflow checks stable daily at 05:17 UTC. A new upstream build triggers native tests on both architectures, including a volume recreation check, before publishing `latest` and the build ID. Manual runs and packaging changes can rebuild a tag. GitHub Actions needs Linux ARM runners and GHCR write access. The installer verifies upstream pieces; the Docker build rejects a different build ID. This trusts the upstream installer and distribution, not an independently signed mirror.

The server does **not** update itself. Stop and back up the whole `/home/roam` volume before upgrading. Run `docker compose pull && docker compose up -d --wait`. Set `PI_TAG` to a published build ID to select a specific release. Restore a matching backup if the data format changed. Never use `down -v` on real data. For migration, stop the old server first, point `PI_VOLUME` at the existing named volume, and ensure UID 1000 owns the home. Never share one writable home across running instances.

## Build locally without GHCR

```sh
build=$(sh stable.sh) && docker build --pull --build-arg PI_BUILD="$build" -t ghcr.io/forge-z/pi-roam-docker:local .
PI_TAG=local docker compose up --pull never -d --wait
```

The build argument invalidates the installer layer when stable changes. It checks the release, not a historical download selector. Use existing image tags for older releases.
