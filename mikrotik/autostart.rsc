# SPDX-License-Identifier: AGPL-3.0-only
# Zabbix Proxy ARMEL LITE
# Restore the local image into RAM after RouterOS startup.

{
    :if ([:len [/system/script/find where name="zabbix-lite-start"]] > 0) do={
        :error "Startup script already exists"
    }

    :if ([:len [/system/scheduler/find where name="zabbix-lite-autostart"]] > 0) do={
        :error "Startup scheduler already exists"
    }

    /system/script/add name=zabbix-lite-start policy=read,write,test source={

        :local cname "zabbix-proxy-lite"
        :local archive "zabbix-proxy-7.4.16-armv5-armel-lite-v4.tar"
        :local ramdisk "zbx-lite-ram"
        :local rootfs "zbx-lite-ram/rootfs"

        :local cid [/container/find where name=$cname]

        :if ([:len $cid] != 1) do={
            :error "ZBX-LITE: Container not found"
        }

        :if ([/container/get $cid running]) do={
            :log info "ZBX-LITE: Already running"
            :return
        }

        :local attempts 0

        :while (([:len [/file/find where name=$ramdisk and type="disk"]] = 0) && ($attempts < 60)) do={
            :delay 1s
            :set attempts ($attempts + 1)
        }

        :if ([:len [/file/find where name=$ramdisk and type="disk"]] = 0) do={
            :error "ZBX-LITE: RAM filesystem unavailable"
        }

        :if ([:len [/file/find where name=$archive]] = 0) do={
            :error "ZBX-LITE: Local image archive not found"
        }

        :if ([:len [/file/find where name=$rootfs]] = 0) do={

            :log info "ZBX-LITE: Restoring image from NAND into RAM"

            /container/repull $cid

            :set attempts 0

            :while (([:len [/file/find where name=$rootfs]] = 0) && ($attempts < 60)) do={
                :delay 1s
                :set attempts ($attempts + 1)
            }

            :if ([:len [/file/find where name=$rootfs]] = 0) do={
                :error "ZBX-LITE: Image restoration failed"
            }

            :delay 5s
        }

        :set attempts 0

        :while ((![/container/get $cid running]) && ($attempts < 12)) do={

            :set attempts ($attempts + 1)

            :log info ("ZBX-LITE: Start attempt " . $attempts)

            :do {
                /container/start $cid
            } on-error={
                :log warning "ZBX-LITE: Start request failed"
            }

            :delay 5s
        }

        :if (![/container/get $cid running]) do={
            :error "ZBX-LITE: Container startup failed"
        }

        :log info "ZBX-LITE: Container started successfully"
    }

    /system/scheduler/add name=zabbix-lite-autostart start-time=startup interval=0s on-event="/system/script/run zabbix-lite-start" policy=read,write,test comment="Restore Zabbix Proxy LITE from NAND into RAM at startup"

    :put "Startup script and scheduler installed."
    :put "Run /system/script/run zabbix-lite-start when ready."
}
