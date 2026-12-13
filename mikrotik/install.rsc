# SPDX-License-Identifier: AGPL-3.0-only
# Zabbix Proxy ARMEL LITE
# Initial installation
# Tested image: 7.4.16-v4
# Review all settings before importing.

{
    # Confirm that the subnet, storage paths and security
    # settings have been reviewed.
    :local confirmInstall false

    :local server "CHANGE_ME"
    :local proxyname "CHANGE_ME"
    :local dnsServer "CHANGE_ME"

    :local cname "zabbix-proxy-lite"
    :local archive "zabbix-proxy-7.4.16-armv5-armel-lite-v4.tar"
    :local expectedArchiveSize 8499200

    :local ramdisk "zbx-lite-ram"
    :local bridgeName "br-zbx-lite"
    :local vethName "veth-zabbix-lite"
    :local envName "zabbix-lite-env"

    :local gateway "172.30.250.1"
    :local gatewayCIDR "172.30.250.1/24"
    :local containerCIDR "172.30.250.2/24"

    :if (($server = "CHANGE_ME") || ($proxyname = "CHANGE_ME") || ($dnsServer = "CHANGE_ME")) do={
        :error "Edit server, proxyname and dnsServer before installation"
    }

    :if (!$confirmInstall) do={
        :error "Review network and storage settings, then set confirmInstall=true"
    }

    :if ([/system/resource/get architecture-name] != "arm") do={
        :error "This installer targets RouterOS ARM devices"
    }

    :if ([:len [/container/find]] > 0) do={
        :error "Existing containers detected. Manual integration required"
    }

    :if ([:len [/file/find where name=$archive]] != 1) do={
        :error "Upload the local image archive first"
    }

    :local archiveId [/file/find where name=$archive]

    :if ([/file/get $archiveId size] != $expectedArchiveSize) do={
        :error "Unexpected archive size. Verify SHA256 on your workstation"
    }

    :if ([:len [/system/script/find where name="zabbix-lite-start"]] > 0) do={
        :error "Startup script already exists"
    }

    :if ([:len [/system/scheduler/find where name="zabbix-lite-autostart"]] > 0) do={
        :error "Startup scheduler already exists"
    }

    :if ([:len [/file/find where name=$ramdisk]] > 0) do={
        :error "RAM filesystem path already exists"
    }

    :if ([/system/resource/get free-memory] < 134217728) do={
        :error "At least 128 MiB of free RAM is required by this installer"
    }

    :if ([:len [/disk/find where slot=$ramdisk]] > 0) do={
        :error "RAM disk name already exists"
    }

    :if ([:len [/interface/find where name=$bridgeName]] > 0) do={
        :error "Bridge name already exists"
    }

    :if ([:len [/interface/find where name=$vethName]] > 0) do={
        :error "VETH name already exists"
    }

    :if ([:len [/container/envs/find where list=$envName]] > 0) do={
        :error "Environment list already exists"
    }

    :put "Previous global container settings:"
    /container/config/print

    :put "Global layer-dir and tmpdir will be changed."
    :put "Retain the previous settings for manual restoration."

    :log info "ZBX-LITE: Creating RAM filesystem"

    /disk/add type=tmpfs slot=$ramdisk tmpfs-max-size=67108864

    :local attempts 0

    :while (([:len [/file/find where name=$ramdisk and type="disk"]] = 0) && ($attempts < 60)) do={
        :delay 1s
        :set attempts ($attempts + 1)
    }

    :if ([:len [/file/find where name=$ramdisk and type="disk"]] = 0) do={
        :error "RAM filesystem mount failed"
    }

    /container/config/set layer-dir="/zbx-lite-ram/layers" tmpdir="/zbx-lite-ram/tmp"

    :log info "ZBX-LITE: Creating container network"

    /interface/bridge/add name=$bridgeName protocol-mode=none comment="Zabbix Proxy LITE"
    /ip/address/add address=$gatewayCIDR interface=$bridgeName comment="Zabbix Proxy LITE"
    /interface/veth/add name=$vethName address=$containerCIDR gateway=$gateway comment="Zabbix Proxy LITE"
    /interface/bridge/port/add bridge=$bridgeName interface=$vethName

    :log info "ZBX-LITE: Creating environment"

    /container/envs/add list=$envName key=ZBX_SERVER value=$server
    /container/envs/add list=$envName key=ZBX_HOSTNAME value=$proxyname
    /container/envs/add list=$envName key=ZBX_PROXYMODE value="0"
    /container/envs/add list=$envName key=ZBX_TLSCONNECT value="unencrypted"
    /container/envs/add list=$envName key=ZBX_ENABLEREMOTECOMMANDS value="0"
    /container/envs/add list=$envName key=DNS_SERVERS value=$dnsServer
    /container/envs/add list=$envName key=TZ value="UTC"

    :log info "ZBX-LITE: Importing local image"

    /container/add file=$archive name=$cname interface=$vethName root-dir="/zbx-lite-ram/rootfs" layer-dir="/zbx-lite-ram/layers" envlists=$envName hostname=$proxyname dns="" logging=yes start-on-boot=no privileged=no stop-time=10s

    :log info "ZBX-LITE: Installation requested"
    :put "Review firewall and routing before starting the container."
    :put "Wait for image extraction to finish, then import autostart.rsc."
}
