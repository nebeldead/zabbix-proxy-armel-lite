# syntax=docker/dockerfile:1
# SPDX-License-Identifier: AGPL-3.0-only

FROM runtime_builder AS assembly

USER root

WORKDIR /

COPY scripts/assemble-rootfs.sh /assemble-rootfs.sh

RUN bash /assemble-rootfs.sh

COPY --chmod=0755 scripts/generate-config.sh /rootfs/usr/bin/generate-config.sh
COPY --chmod=0755 scripts/generate-dns.sh /rootfs/usr/bin/generate-dns.sh
COPY --chmod=0755 scripts/docker-entrypoint.sh /rootfs/usr/bin/docker-entrypoint.sh

RUN mkdir -p /rootfs/usr/lib/arm-linux-gnueabi/ossl-modules && \
    cp /usr/lib/arm-linux-gnueabi/ossl-modules/legacy.so \
       /rootfs/usr/lib/arm-linux-gnueabi/ossl-modules/

RUN chmod 0755 /rootfs/etc/zabbix && \
    chmod 0755 /rootfs/usr/bin/generate-config.sh && \
    chmod 0755 /rootfs/usr/bin/generate-dns.sh && \
    chmod 0755 /rootfs/usr/bin/docker-entrypoint.sh

RUN chroot /rootfs /bin/sh -n /usr/bin/generate-config.sh && \
    chroot /rootfs /bin/sh -n /usr/bin/generate-dns.sh && \
    chroot /rootfs /bin/sh -n /usr/bin/docker-entrypoint.sh

RUN echo "========== FINAL ROOTFS SIZE ==========" && \
    du -sh /rootfs

FROM scratch

LABEL org.opencontainers.image.title="Zabbix Proxy ARMEL LITE"
LABEL org.opencontainers.image.description="Minimal ARMv5TE soft-float Zabbix Proxy for RAM-backed container deployments"
LABEL org.opencontainers.image.version="7.4.16"
LABEL org.opencontainers.image.base.name="scratch"

COPY --from=assembly /rootfs/ /

ENV PATH="/usr/bin:/usr/sbin:/bin:/sbin"
ENV TZ="UTC"
ENV LC_ALL="C"
ENV HOME="/var/lib/zabbix"
ENV MIBS=":"
ENV OPENSSL_MODULES="/usr/lib/arm-linux-gnueabi/ossl-modules"

USER 0:0

EXPOSE 10051/tcp

STOPSIGNAL SIGTERM

ENTRYPOINT ["/usr/bin/docker-entrypoint.sh"]
