# SPDX-License-Identifier: AGPL-3.0-only
# Zabbix Proxy ARMEL LITE
# Read-only uninstall preflight.
# This script does not remove any configuration.

:put "========== UNINSTALL PREFLIGHT =========="

:put "========== CONTAINERS =========="
/container/print

:put "========== GLOBAL CONTAINER SETTINGS =========="
/container/config/print

:put "========== STORAGE =========="
/disk/print detail

:put "========== STARTUP OBJECTS =========="
/system/script/print where name="zabbix-lite-start"
/system/scheduler/print detail where name="zabbix-lite-autostart"

:put "========== NETWORK OBJECTS =========="
/interface/bridge/print detail where name="br-zbx-lite"
/interface/bridge/port/print detail where bridge="br-zbx-lite"
/interface/veth/print detail where name="veth-zabbix-lite"
/ip/address/print detail where interface="br-zbx-lite"
/interface/list/member/print detail where interface="br-zbx-lite"

:put "========== FIREWALL =========="
/ip/firewall/filter/print detail
/ip/firewall/nat/print detail

:put "No configuration changes have been made."
:put "Check all shared dependencies before removing objects."
:put "Follow the manual procedure in docs/maintenance.md."
:put "Redact diagnostic output before sharing it."
