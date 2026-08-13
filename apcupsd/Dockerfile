ARG BUILD_FROM=ghcr.io/home-assistant/base:3.23
FROM ${BUILD_FROM}

RUN apk add --no-cache apcupsd=3.14.14-r6

COPY rootfs /

RUN chmod 0755 \
    /etc/apcupsd/doreboot \
    /etc/apcupsd/doshutdown \
    /etc/apcupsd/killpower \
    /etc/services.d/apcupsd/finish \
    /etc/services.d/apcupsd/run \
    /usr/bin/apcupsd-config

HEALTHCHECK --interval=30s --timeout=5s --start-period=15s --retries=3 \
    CMD nc -z 127.0.0.1 3551 || exit 1

LABEL \
    org.opencontainers.image.title="Home Assistant App: APCUPSD" \
    org.opencontainers.image.description="Monitor an APC UPS over USB or an APCUPSD network server" \
    org.opencontainers.image.source="https://github.com/iscodeminister/hass_apcupsd" \
    org.opencontainers.image.licenses="MIT"
