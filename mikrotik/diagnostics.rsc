# SPDX-License-Identifier: AGPL-3.0-only
# Zabbix Proxy ARMEL LITE
# Read-only diagnostics.

:put "========== SYSTEM RESOURCES =========="
/system/resource/print

:put "========== DEVICE MODE =========="
/system/device-mode/print

:put "========== STORAGE =========="
/disk/print detail

:put "========== CONTAINER =========="
/container/print where name="zabbix-proxy-lite"

:put "========== CONTAINER CONFIGURATION =========="
/container/config/print

:put "========== STARTUP SCHEDULER =========="
/system/scheduler/print detail where name="zabbix-lite-autostart"

:put "========== RAM FILESYSTEM =========="
/file/print detail where name~"zbx-lite-ram"

:put "========== LOCAL IMAGE =========="
/file/print detail where name~"zabbix-proxy.*tar"

:put "========== NETWORK =========="
/interface/veth/print detail where name="veth-zabbix-lite"
/ip/address/print where interface="br-zbx-lite"

:put "========== LOGGING =========="
/system/logging/print

:put "========== STARTUP AND RUNTIME LOGS =========="
/log/print where topics~"script|container" and message~"ZBX-LITE|error|failed|received configuration|extract done"

:put "========== DIAGNOSTICS COMPLETED =========="
:put "Review and redact output before sharing it publicly."
