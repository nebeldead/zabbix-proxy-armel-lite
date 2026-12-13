#!/bin/sh
# SPDX-License-Identifier: AGPL-3.0-only

set -eu

umask 027

export PATH=/usr/bin:/usr/sbin:/bin:/sbin
export LC_ALL=C
export TZ="${TZ:-UTC}"
export HOME=/var/lib/zabbix
export MIBS=:

echo "========================================"
echo "Zabbix Proxy 7.4.16 ARMEL LITE"
echo "ARMv5TE / EABI5 / Soft-float"
echo "========================================"

if [ "$(id -u)" != "0" ]; then
    echo "ERROR: Entrypoint requires root for initialization" >&2
    exit 1
fi

echo "[INIT] Preparing runtime directories"

mkdir -p \
    /var/lib/zabbix/db \
    /var/lib/zabbix/externalscripts \
    /var/lib/zabbix/modules \
    /var/lib/zabbix/ssh_keys \
    /var/lib/zabbix/ssl/certs \
    /var/lib/zabbix/ssl/keys \
    /var/lib/zabbix/ssl/ssl_ca \
    /var/run/zabbix \
    /etc/zabbix \
    /tmp

chmod 1777 /tmp

chown -R 1997:1997 /var/lib/zabbix
chown -R 1997:1997 /var/run/zabbix

chmod 0750 /var/lib/zabbix
chmod 0750 /var/lib/zabbix/db
chmod 0750 /var/run/zabbix
chmod 0700 /var/lib/zabbix/ssh_keys
chmod 0700 /var/lib/zabbix/ssl/keys

cd /var/lib/zabbix

echo "[INIT] Configuring DNS"

/usr/bin/generate-dns.sh

echo "[INIT] Configuring Zabbix Proxy"

/usr/bin/generate-config.sh

echo "[INIT] Restoring ICMP capabilities"

for binary in /usr/bin/fping /usr/bin/ping; do
    if ! /usr/bin/setcap cap_net_raw+ep "$binary"; then
        echo "ERROR: Unable to configure capability for $binary" >&2
        exit 1
    fi
    echo "[INIT] CAP_NET_RAW configured: $binary"
done

echo "[INIT] Validating Zabbix configuration"

/usr/bin/setpriv \
    --reuid=1997 \
    --regid=1997 \
    --init-groups \
    /usr/bin/zabbix_proxy \
    -T \
    -c /etc/zabbix/zabbix_proxy.conf

echo "[INIT] Starting Zabbix Proxy"
echo "[INIT] History buffer: memory"
echo "[INIT] Database: volatile RAM filesystem"
echo "[INIT] Logging: console"
echo "[INIT] SNMP Trap Receiver: disabled"

exec /usr/bin/tini -- \
    /usr/bin/setpriv \
        --reuid=1997 \
        --regid=1997 \
        --init-groups \
        /usr/bin/zabbix_proxy \
        -f \
        -c /etc/zabbix/zabbix_proxy.conf
