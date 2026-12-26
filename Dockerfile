FROM node:26-trixie-slim
RUN apt-get update && apt-get install -y --no-install-recommends \
    ca-certificates curl git libatomic1 procps socat tini xz-utils \
    && rm -rf /var/lib/apt/lists/* \
    && groupmod -n roam node && usermod -l roam -d /home/roam -m node \
    && install -d -o roam -g roam /opt/pi-runtime
ARG PI_VERSION=latest
USER roam
WORKDIR /home/roam
ENV HOME=/home/roam
# Keep the npm release outside the persistent volume. Do not run dependency scripts.
RUN set -eu; \
    node -e 'if (!/^(latest|[0-9]+[.][0-9]+[.][0-9]+)$/.test(process.env.PI_VERSION)) process.exit(1)'; \
    prefix=/opt/pi-runtime/pi/install/current; \
    npm install --prefix "$prefix" --engine-strict --ignore-scripts --no-audit --no-fund \
        "@earendil-works/pi-roam@$PI_VERSION"; \
    actual=$("$prefix/node_modules/.bin/pi-roam" --version); \
    test "$PI_VERSION" = latest || test "$actual" = "$PI_VERSION"; \
    echo "Installed Pi Roam: $actual"; \
    npm cache clean --force
USER root
RUN ln -s /opt/pi-runtime/pi/install/current/node_modules/.bin/pi-roam /usr/local/bin/pi-roam
COPY --chmod=755 owner-link.sh /usr/local/bin/roam-owner-link
COPY --chmod=644 domain.sh /usr/local/lib/roam-domain.sh
COPY --chmod=755 entrypoint.sh /usr/local/bin/roam-entrypoint
LABEL org.opencontainers.image.source="https://github.com/forge-z/pi-roam-docker" \
      org.opencontainers.image.version="${PI_VERSION}"
USER roam
EXPOSE 8800
HEALTHCHECK --start-period=90s --interval=15s --timeout=5s --retries=4 CMD curl --silent --show-error --max-time 4 -o /dev/null http://127.0.0.1:8800/ || exit 1
ENTRYPOINT ["/usr/bin/tini", "-g", "--", "roam-entrypoint"]
CMD ["pi-roam", "server", "--port", "8799"]
