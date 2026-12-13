#!/bin/sh
# SPDX-License-Identifier: AGPL-3.0-only

set -eu

umask 027

TEMPLATE=/usr/share/zabbix/zabbix_proxy.conf.template
CONFIG=/etc/zabbix/zabbix_proxy.conf

mkdir -p /etc/zabbix

awk '
BEGIN {
    defaults["ProxyMode"]="0"
    defaults["Hostname"]="MTK-ZABBIX-PROXY-LITE"
    defaults["ListenPort"]="10051"

    defaults["LogType"]="console"
    defaults["DebugLevel"]="3"

    defaults["DBName"]="/var/lib/zabbix/db/zabbix_proxy.db"
    defaults["PidFile"]="/var/run/zabbix/zabbix_proxy.pid"
    defaults["SocketDir"]="/var/run/zabbix"
    defaults["TmpDir"]="/tmp"

    defaults["ProxyBufferMode"]="memory"
    defaults["ProxyMemoryBufferSize"]="8M"
    defaults["ProxyLocalBuffer"]="0"
    defaults["ProxyOfflineBuffer"]="24"

    defaults["ProxyConfigFrequency"]="60"
    defaults["DataSenderFrequency"]="1"

    defaults["CacheSize"]="8M"
    defaults["HistoryCacheSize"]="4M"
    defaults["HistoryIndexCacheSize"]="4M"

    defaults["StartPollers"]="1"
    defaults["StartPollersUnreachable"]="1"
    defaults["StartAgentPollers"]="1"
    defaults["StartSNMPPollers"]="1"
    defaults["StartHTTPAgentPollers"]="1"
    defaults["StartPingers"]="1"
    defaults["StartTrappers"]="1"
    defaults["StartDiscoverers"]="1"
    defaults["StartPreprocessors"]="1"
    defaults["StartDBSyncers"]="1"
    defaults["StartHTTPPollers"]="1"
    defaults["MaxConcurrentChecksPerPoller"]="100"

    defaults["StartIPMIPollers"]="0"
    defaults["StartJavaPollers"]="0"
    defaults["StartVMwareCollectors"]="0"
    defaults["StartBrowserPollers"]="0"
    defaults["StartSNMPTrapper"]="0"

    defaults["Timeout"]="10"
    defaults["AllowRoot"]="0"
    defaults["User"]="zabbix"

    defaults["EnableRemoteCommands"]="0"
    defaults["LogRemoteCommands"]="1"

    defaults["FpingLocation"]="/usr/bin/fping"
    defaults["Fping6Location"]="/usr/bin/fping"

    defaults["ExternalScripts"]="/var/lib/zabbix/externalscripts"
    defaults["SSHKeyLocation"]="/var/lib/zabbix/ssh_keys"
    defaults["LoadModulePath"]="/var/lib/zabbix/modules"

    defaults["SSLCertLocation"]="/var/lib/zabbix/ssl/certs"
    defaults["SSLKeyLocation"]="/var/lib/zabbix/ssl/keys"
    defaults["SSLCALocation"]="/var/lib/zabbix/ssl/ssl_ca"
}

/^### Option:/ {
    param=$3
    envname="ZBX_" toupper(param)

    supported[envname]=1

    value=""

    if (param in defaults)
        value=defaults[param]

    if (envname in ENVIRON)
        value=ENVIRON[envname]

    # Backward compatibility
    if (param == "ProxyConfigFrequency" &&
        !(envname in ENVIRON) &&
        "ZBX_CONFIGFREQUENCY" in ENVIRON)
        value=ENVIRON["ZBX_CONFIGFREQUENCY"]

    # Mandatory LITE restrictions
    if (param == "StartSNMPTrapper" ||
        param == "StartIPMIPollers" ||
        param == "StartJavaPollers" ||
        param == "StartVMwareCollectors" ||
        param == "StartBrowserPollers" ||
        param == "AllowRoot")
        value="0"

    if (param == "LogType")
        value="console"

    if (param == "User")
        value="zabbix"

    if (param == "DBName")
        value="/var/lib/zabbix/db/zabbix_proxy.db"

    if (param == "ProxyBufferMode")
        value="memory"

    if (param == "ProxyMemoryBufferAge")
        value=""

    if (param == "StartODBCPollers")
        value="0"

    if (param == "PidFile")
        value="/var/run/zabbix/zabbix_proxy.pid"

    if (param == "SocketDir")
        value="/var/run/zabbix"

    if (param == "TmpDir")
        value="/tmp"

    if (param == "Server" && value == "")
        value=ENVIRON["ZBX_SERVER_HOST"]

    if (value ~ /[\r\n]/) {
        print "ERROR: invalid multiline value in " envname > "/dev/stderr"
        exit 1
    }

    if (value != "")
        print param "=" value
}

END {
    if (!("ZBX_STARTODBCPOLLERS" in supported))
        print "StartODBCPollers=0"

    supported["ZBX_STARTODBCPOLLERS"]=1

    for (name in ENVIRON) {
        if (name ~ /^ZBX_/ &&
            !(name in supported) &&
            name != "ZBX_SERVER_HOST" &&
            name != "ZBX_CONFIGFREQUENCY")
            print "WARNING: unsupported variable " name > "/dev/stderr"
    }
}
' "$TEMPLATE" > "$CONFIG.tmp"

if ! grep -q '^Server=.' "$CONFIG.tmp"; then
    rm -f "$CONFIG.tmp"
    echo "ERROR: ZBX_SERVER or ZBX_SERVER_HOST is required" >&2
    exit 1
fi

chown 0:1997 "$CONFIG.tmp"
chmod 0640 "$CONFIG.tmp"

mv "$CONFIG.tmp" "$CONFIG"

echo "Zabbix Proxy configuration generated"
