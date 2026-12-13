#!/bin/bash
# SPDX-License-Identifier: AGPL-3.0-only

set -euo pipefail

export LC_ALL=C

ROOTFS=/rootfs

mkdir -p "$ROOTFS"/{bin,sbin,etc,lib,usr/bin,usr/sbin}
mkdir -p "$ROOTFS"/{proc,sys,dev,tmp,run,root}
mkdir -p "$ROOTFS"/etc/{zabbix,snmp,ssl/certs}
mkdir -p "$ROOTFS"/var/{lib,log,run}
mkdir -p "$ROOTFS"/var/lib/zabbix/{db,externalscripts,modules,ssh_keys}
mkdir -p "$ROOTFS"/var/lib/zabbix/ssl/{certs,keys,ssl_ca}
mkdir -p "$ROOTFS"/var/run/zabbix
mkdir -p "$ROOTFS"/usr/share/zabbix

chmod 1777 "$ROOTFS/tmp"
chmod 0700 "$ROOTFS/root"

echo "========== BUSYBOX =========="

install -m 0755 /bin/busybox "$ROOTFS/bin/busybox"

/bin/busybox --list | while read -r applet; do
    case "$applet" in
        busybox|sh|dash|ping|ping6|setpriv)
            continue
            ;;
    esac
    ln -sf busybox "$ROOTFS/bin/$applet"
done

echo "========== EXECUTABLES =========="

BINARIES=(
    "/bin/dash"
    "/opt/zabbix-lite/sbin/zabbix_proxy"
    "/opt/curl-lite/bin/curl"
    "/usr/bin/fping"
    "/usr/bin/ping"
    "/usr/bin/setpriv"
    "/usr/bin/snmpget"
    "/usr/bin/snmpwalk"
    "/usr/bin/snmpbulkwalk"
    "/usr/bin/sqlite3"
    "/usr/bin/tini"
    "/usr/sbin/setcap"
)

for binary in "${BINARIES[@]}"; do

    name=$(basename "$binary")

    install -m 0755 "$binary" "$ROOTFS/usr/bin/$name"

    echo "Installed: $name"

done

ln -sf ../bin/zabbix_proxy \
    "$ROOTFS/usr/sbin/zabbix_proxy"

ln -sf fping "$ROOTFS/usr/bin/fping6"
ln -sf ping "$ROOTFS/usr/bin/ping6"

ln -sf ../usr/bin/ping "$ROOTFS/bin/ping"
ln -sf ../usr/bin/ping6 "$ROOTFS/bin/ping6"
ln -sf ../usr/bin/setpriv "$ROOTFS/bin/setpriv"

ln -sf ../usr/bin/dash "$ROOTFS/bin/dash"
ln -sf dash "$ROOTFS/bin/sh"

echo "========== RUNTIME LIBRARIES =========="

for binary in "${BINARIES[@]}"; do

    ldd "$binary" > /tmp/ldd-current.txt

    if grep -q "not found" /tmp/ldd-current.txt; then
        cat /tmp/ldd-current.txt
        exit 1
    fi

    awk '
        $3 ~ /^\// {print $3}
        $1 ~ /^\// {print $1}
    ' /tmp/ldd-current.txt

done | sort -u > /tmp/runtime-libraries.txt

while read -r library; do

    case "$library" in

        /opt/curl-lite/lib/*)
            destination="$ROOTFS/lib/arm-linux-gnueabi/$(basename "$library")"
            ;;

        *)
            destination="$ROOTFS$library"
            ;;

    esac

    mkdir -p "$(dirname "$destination")"

    cp -L "$library" "$destination"

    chmod 0755 "$destination"

    echo "$library -> $destination"

done < /tmp/runtime-libraries.txt

echo "========== NSS LIBRARIES =========="

for library in libnss_dns.so.2 libnss_files.so.2; do

    source="/lib/arm-linux-gnueabi/$library"

    if [ -f "$source" ]; then
        cp -L "$source" "$ROOTFS/lib/arm-linux-gnueabi/$library"
    fi

done

echo "========== SYSTEM CONFIGURATION =========="

cat > "$ROOTFS/etc/passwd" <<'EOP'
root:x:0:0:root:/root:/bin/sh
zabbix:x:1997:1997:Zabbix:/var/lib/zabbix:/bin/sh
EOP

cat > "$ROOTFS/etc/group" <<'EOG'
root:x:0:
zabbix:x:1997:
EOG

cat > "$ROOTFS/etc/nsswitch.conf" <<'EON'
passwd: files
group: files
hosts: files dns
networks: files
services: files
protocols: files
EON

cat > "$ROOTFS/etc/hosts" <<'EOH'
127.0.0.1 localhost
::1 localhost ip6-localhost
EOH

printf 'UTC\n' > "$ROOTFS/etc/timezone"

for file in services protocols; do
    cp "/etc/$file" "$ROOTFS/etc/$file"
done

cp /etc/ssl/certs/ca-certificates.crt \
    "$ROOTFS/etc/ssl/certs/"

printf 'mibs :\n' > "$ROOTFS/etc/snmp/snmp.conf"

cp /opt/zabbix-lite/etc/zabbix_proxy.conf \
    "$ROOTFS/usr/share/zabbix/zabbix_proxy.conf.template"

chmod 0644 "$ROOTFS/etc/passwd"
chmod 0644 "$ROOTFS/etc/group"
chmod 0644 "$ROOTFS/etc/hosts"
chmod 0644 "$ROOTFS/etc/nsswitch.conf"

chown -R 1997:1997 "$ROOTFS/var/lib/zabbix"
chown -R 1997:1997 "$ROOTFS/var/run/zabbix"

echo "========== ICMP CAPABILITIES =========="

setcap cap_net_raw+ep "$ROOTFS/usr/bin/fping"
setcap cap_net_raw+ep "$ROOTFS/usr/bin/ping"

getcap "$ROOTFS/usr/bin/fping" "$ROOTFS/usr/bin/ping"

echo "========== ROOTFS SIZE =========="

du -sh "$ROOTFS"

du -h -d 2 "$ROOTFS" | sort -hr | head -30

echo "========== ROOTFS ASSEMBLY COMPLETE =========="
