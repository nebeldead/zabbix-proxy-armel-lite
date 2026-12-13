# SPDX-License-Identifier: AGPL-3.0-only
# Zabbix Proxy ARMEL LITE
# Read-only update preflight.
# This script does not modify RouterOS configuration.

{
    :local oldArchive "zabbix-proxy-7.4.16-armv5-armel-lite-v4.tar"
    :local newArchive "CHANGE_ME"

    :if ($newArchive = "CHANGE_ME") do={
        :error "Set the replacement archive filename"
    }

    :if ($oldArchive = $newArchive) do={
        :error "Use separate filenames for update and rollback"
    }

    :if ([:len [/file/find where name=$oldArchive]] != 1) do={
        :error "Previous archive unavailable"
    }

    :if ([:len [/file/find where name=$newArchive]] != 1) do={
        :error "Replacement archive unavailable"
    }

    :if ([:len [/container/find where name="zabbix-proxy-lite"]] != 1) do={
        :error "Expected exactly one LITE container"
    }

    :put "========== UPDATE PREFLIGHT =========="
    /system/resource/print
    /container/print
    /container/config/print
    /disk/print detail

    :put "========== IMAGE ARCHIVES =========="
    /file/print detail where name=$oldArchive
    /file/print detail where name=$newArchive

    :put "========== STARTUP CONFIGURATION =========="
    /system/scheduler/print detail where name="zabbix-lite-autostart"

    :put "No configuration changes have been made."
    :put "Verify both archive checksums on your workstation."
    :put "Follow the manual update procedure in docs/maintenance.md."
}
