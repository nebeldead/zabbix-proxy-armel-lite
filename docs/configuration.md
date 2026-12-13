<!-- SPDX-License-Identifier: AGPL-3.0-only -->

# Configuration

The image generates its Zabbix configuration from environment
variables during startup.

## Main variables

| Variable | Default or requirement |
|---|---|
| ZBX_SERVER | Required |
| ZBX_HOSTNAME | MTK-ZABBIX-PROXY-LITE |
| ZBX_PROXYMODE | 0 |
| ZBX_TLSCONNECT | Set by administrator |
| DNS_SERVERS | Required |
| TZ | UTC |
| ZBX_ENABLEREMOTECOMMANDS | 0 |
| ZBX_PROXYCONFIGFREQUENCY | 60 |
| ZBX_DATASENDERFREQUENCY | 1 |
| ZBX_TIMEOUT | 10 |
| ZBX_DEBUGLEVEL | 3 |

Proxy mode 0 is active.
Proxy mode 1 is passive.

The default example uses an active proxy.

## Memory configuration

| Variable | Default |
|---|---|
| ZBX_PROXYMEMORYBUFFERSIZE | 8M |
| ZBX_CACHESIZE | 8M |
| ZBX_HISTORYCACHESIZE | 4M |
| ZBX_HISTORYINDEXCACHESIZE | 4M |
| ZBX_MAXCONCURRENTCHECKSPERPOLLER | 100 |

These settings affect application memory consumption.

Do not increase them without monitoring available router RAM.

## Pollers

The default configuration enables one process for each
supported poller category used by the minimal deployment.

Refer to generate-config.sh and the upstream Zabbix
configuration documentation for details.

## Enforced restrictions

The generator enforces RAM-oriented database and buffer
settings, console logging and non-root application execution.

Excluded monitoring subsystems remain disabled.

The SNMP trap receiver is always disabled.

## DNS

DNS_SERVERS accepts up to three resolver addresses separated
by spaces or commas.

Optional DNS settings:

- DNS_SEARCH
- DNS_TIMEOUT
- DNS_ATTEMPTS

## Timezone

UTC is the supported default.

The image does not include the full timezone database.

## Applying changes

Stop the container before modifying environment variables.

Start it again after changing the environment.

Configuration is regenerated at container startup.

Do not edit files inside the volatile root filesystem
when persistent configuration is required.
