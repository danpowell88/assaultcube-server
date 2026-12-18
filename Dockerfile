# AssaultCube 1.3.0.2 dedicated server, from the official release tarball (open source; content freely distributable).
FROM debian:trixie-slim AS fetch
ARG AC_URL=https://github.com/assaultcube/AC/releases/download/v1.3.0.2/AssaultCube_v1.3.0.2_LockdownEdition_RC1.tar.bz2
# sha256 of the official tarball (checked at build time).
ARG AC_SHA256=9b3118e7929253f0114fa06cad8310faab646d177b4660406011152f34086b55
RUN apt-get update && apt-get install -y --no-install-recommends ca-certificates curl bzip2 && rm -rf /var/lib/apt/lists/*
RUN curl -fsSL -o /ac.tar.bz2 "$AC_URL" && sha256sum /ac.tar.bz2 && \
    if [ -n "$AC_SHA256" ]; then echo "$AC_SHA256  /ac.tar.bz2" | sha256sum -c -; fi && \
    mkdir /src && tar -xjf /ac.tar.bz2 -C /src && ls /src && \
    D=$(find /src -maxdepth 2 -name server.sh -printf '%h\n' | head -n1) && echo "tree: $D" && \
    mkdir -p /out/bin_unix /out/packages && \
    cp "$D/bin_unix/linux_64_server" /out/bin_unix/ && \
    cp -r "$D/config" /out/config && \
    cp -r "$D/packages/maps" /out/packages/maps && \
    mkdir -p /out/docs && cp "$D/docs/commandline.html" /out/docs/ 2>/dev/null || true; \
    du -sh /out/*

FROM debian:trixie-slim
LABEL org.opencontainers.image.title="AssaultCube dedicated server" \
      org.opencontainers.image.source="https://github.com/danpowell88/assaultcube-server"
RUN apt-get update && apt-get install -y --no-install-recommends zlib1g && rm -rf /var/lib/apt/lists/* && \
    useradd -r -u 10001 -m -d /ac -s /usr/sbin/nologin ac
COPY --from=fetch /out /opt/ac
COPY maprot.cfg /opt/ac/defaults/maprot.cfg
COPY entrypoint.sh /opt/entrypoint.sh
RUN chmod 755 /opt/entrypoint.sh /opt/ac/bin_unix/linux_64_server
ENV PORT=28763 \
    NAME="AssaultCube" \
    MOTD="" \
    MAXCLIENTS=16 \
    MASTER=1 \
    EXTRA_ARGS=""
# /ac: config (maprot, passwords, server key, vita database), logs and demos (persisted).
VOLUME ["/ac"]
USER ac
WORKDIR /ac
EXPOSE 28763/udp 28764/udp
ENTRYPOINT ["/opt/entrypoint.sh"]
