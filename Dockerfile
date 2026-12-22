FROM debian:trixie-slim
RUN apt-get update && apt-get install -y --no-install-recommends \
    ca-certificates curl git libatomic1 procps socat tini xz-utils \
    && rm -rf /var/lib/apt/lists/* \
    && useradd --create-home --uid 1000 --shell /bin/bash roam \
    && install -d -o roam -g roam /opt/pi-runtime
ARG PI_BUILD=stable
USER roam
WORKDIR /home/roam
ENV HOME=/home/roam
# Install the complete official release outside the persistent home directory.
RUN set -eu; test -n "$PI_BUILD"; \
    curl --proto '=https' --proto-redir '=https' -fsSL --retry 3 https://pi.dev/roam/install.sh -o /tmp/install.sh; \
    XDG_DATA_HOME=/opt/pi-runtime sh /tmp/install.sh --yes --no-enroll; \
    actual=$(basename "$(readlink -f /opt/pi-runtime/pi/install/current)"); \
    test "$PI_BUILD" = stable || test "$actual" = "$PI_BUILD"; \
    echo "Installed official Pi Roam build: $actual"; \
    rm /tmp/install.sh "$HOME/.local/bin/pi-roam"
USER root
RUN ln -s /opt/pi-runtime/pi/install/current/bin/pi-roam /usr/local/bin/pi-roam
COPY --chmod=755 owner-link.sh /usr/local/bin/roam-owner-link
COPY --chmod=644 domain.sh /usr/local/lib/roam-domain.sh
COPY --chmod=755 entrypoint.sh /usr/local/bin/roam-entrypoint
LABEL org.opencontainers.image.source="https://github.com/forge-z/pi-roam-docker" \
      org.opencontainers.image.version="${PI_BUILD}"
USER roam
EXPOSE 8800
HEALTHCHECK --start-period=90s --interval=15s --timeout=5s --retries=4 CMD curl --silent --show-error --max-time 4 -o /dev/null http://127.0.0.1:8800/ || exit 1
ENTRYPOINT ["/usr/bin/tini", "-g", "--", "roam-entrypoint"]
CMD ["pi-roam", "server", "--port", "8799"]
