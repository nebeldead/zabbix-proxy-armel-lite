<!-- SPDX-License-Identifier: AGPL-3.0-only -->

# Test results

## Release candidate

Distribution: RC2 (experimental)

Image: zabbix-proxy-armel-lite:7.4.16-v4

The binary image is unchanged from RC1.

Image archive size: 8,499,200 bytes.

SHA256:

    1e97961271869b74e3b48af7132d6c1698306df02e5f0fe3462b4e037018fda1

## Native test platform

- MikroTik hAP ax S.
- RouterOS 7.25.2.
- 512 MiB RAM.
- 128 MiB internal storage.
- ARM container environment.

## Validated tests

| Test | Result |
|---|---|
| ARMEL executable startup | PASS |
| Configuration validation | PASS |
| Non-privileged container mode | PASS |
| Non-root Zabbix Proxy process | PASS |
| ICMP using fping | PASS |
| ICMP using iputils ping | PASS |
| SNMP GET | PASS |
| SNMP BULKWALK | PASS |
| DNS resolution | PASS |
| SQLite integrity check | PASS |
| Active proxy configuration synchronization | PASS |
| Monitoring data delivery | PASS |
| Automatic restoration after reboot | PASS |
| Startup without attached USB storage | PASS |
| Local archive extraction without registry download | PASS |
| RAM-backed runtime filesystem | PASS |

## Observed resource usage

| Metric | Observation |
|---|---|
| Image archive | 8.11 MiB |
| Extracted root filesystem | Approximately 18 MiB |
| Container memory | Approximately 24-26 MiB |
| Container CPU | Approximately 0.2-0.7 percent |
| RAM filesystem capacity | 64 MiB |
| RAM filesystem utilization | Approximately 32 percent |
| Image restoration | 6-7 seconds |
| Startup script to configuration synchronization | Approximately 13 seconds |

These measurements describe a specific test workload.
They are not guaranteed capacity or performance limits.

## NAND write observations

Short-term measurements were performed on the native
RouterOS test platform.

| Test condition | Observation |
|---|---|
| Running proxy, DHCP persistence enabled | 2 additional write sectors over 10 minutes |
| Running proxy, DHCP persistence disabled | 2 additional write sectors over 15 minutes |
| Stopped proxy, DHCP persistence disabled | No additional write sectors over 14 minutes |
| Subsequent proxy startup | No additional write sectors observed |

RouterOS NAND counters describe whole-device activity.
Individual writes cannot be attributed conclusively to
the container or another RouterOS service.

The container root filesystem, writable overlay,
image layers, temporary files and SQLite database were
located in RAM-backed storage.

The original DHCP persistence configuration was restored.

These measurements do not establish zero NAND writes,
long-term flash endurance or guaranteed performance.

## Shutdown behavior

Native container stop tests observed forced process
termination with SIGKILL.

Graceful shutdown is not guaranteed. Pending monitoring
data may be lost.

## Outstanding tests

- Startup with WAN disconnected.
- End-to-end active-agent monitoring.
- End-to-end passive-agent monitoring.
- End-to-end Zabbix HTTP/HTTPS item validation.
- End-to-end SSH monitoring.
- Native integration testing of the revised RC2 installer.
- TLS PSK and certificate authentication.
- Sustained high-volume monitoring.
- Memory exhaustion handling.
- Long-term NAND write attribution.
- Fresh installation using the packaged installer.
- Update and uninstall procedures.
- Compatibility with additional ARM devices.
- Full execution of the packaged build script.

The installed startup procedure passed native reboot tests.
The remaining packaged deployment scripts require
additional integration testing.

The project is therefore classified as a release candidate.
