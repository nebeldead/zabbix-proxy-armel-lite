<!-- SPDX-License-Identifier: AGPL-3.0-only -->

# Zabbix Proxy ARMEL LITE

A compact, independently packaged Zabbix Proxy container for
ARMv5TE soft-float environments, with a RAM-backed deployment
model designed for MikroTik RouterOS.

This is an unofficial community distribution.
It is not an official Zabbix or MikroTik product.

## Release

- Zabbix Proxy: 7.4.16
- Image revision: v4
- Release status: Experimental Release Candidate 2 (RC2)
- Platform: linux/arm/v5
- ABI: ARM EABI5 soft-float
- Database: SQLite
- Image format: single-layer Docker-compatible TAR
- Base: scratch with Debian 12 ARMEL runtime components

> **Security warning**
>
> Debian 12 ARMEL no longer receives official security
> updates through bookworm-security.
>
> This experimental release contains dependencies with
> known unresolved security issues.
>
> Use only for controlled evaluation in isolated or
> otherwise protected network environments.
> Production deployment is not recommended.
>
> See [Vulnerability Assessment](VULNERABILITY-ASSESSMENT.md)
> and [Security](SECURITY.md).

## Highlights

- Approximately 8.1 MiB image archive.
- Approximately 24-26 MiB observed container memory usage.
- No external USB storage required.
- Local image restoration into RAM at startup.
- Volatile SQLite database.
- Memory-based monitoring history buffer.
- Console logging.
- Non-privileged container operation.
- Automatic restoration through RouterOS Scheduler.
- No registry download required during normal startup.

## Monitoring capabilities

The image includes support for:

- ICMP monitoring using fping.
- SNMP polling.
- Active and passive Zabbix proxy modes.
- Zabbix agent polling and active-agent communication.
- HTTP and HTTPS monitoring.
- SSH monitoring.
- Network discovery and preprocessing.
- TLS and IPv6.

See TEST-RESULTS.md for the distinction between compiled
capabilities and experimentally validated functionality.

## Intentionally excluded

- SNMP trap receiver.
- VMware monitoring.
- IPMI.
- ODBC.
- LDAP.
- Modbus.
- Browser monitoring.
- XML-dependent functionality.
- Embedded Zabbix Agent.
- Persistent monitoring history.

The custom curl build supports HTTP and HTTPS only.

## Tested platform

MikroTik hAP ax S, RouterOS 7.25.2,
512 MiB RAM and 128 MiB internal storage.

Compatibility with other hardware and RouterOS versions
has not been established.

## Quick start

1. Read docs/installation.md, SECURITY.md and VULNERABILITY-ASSESSMENT.md.
2. Verify the image SHA256 checksum.
3. Enable RouterOS container support.
4. Upload the image archive to persistent internal storage.
5. Review global container settings and edit mikrotik/install.rsc, including explicit installation confirmation.
6. Import install.rsc.
7. Configure routing, firewall and DNS access.
8. Import mikrotik/autostart.rsc.
9. Run the startup script.
10. Validate operation using mikrotik/diagnostics.rsc.

## Storage model

The image archive is retained in persistent storage.
Image layers, root filesystem, writable overlay, temporary files,
database and monitoring history are placed in RAM.

All local runtime data is lost when the router reboots.

The design avoids intentional persistent runtime storage.
RouterOS itself may still write to its internal storage.

## Security

Remote commands are disabled by default.
The example deployment uses unencrypted Zabbix transport
and must only be used over a trusted network or protected VPN.

Read SECURITY.md and VULNERABILITY-ASSESSMENT.md
before deployment.

The RC2 distribution retains the exact tested v4 binary image.
Only documentation, packaging and deployment scripts have changed.

## Distribution

The binary distribution contains the tested image,
deployment scripts, documentation, notices and SBOM.

The corresponding source distribution contains the source
archives, Debian patches and build recipes.

Both distributions should be made available together.

## Licensing

Project-developed components are licensed under
AGPL-3.0-only.

Zabbix and other included third-party components retain
their applicable original licenses and copyright notices.

See LICENSE, LICENSING.md, THIRD-PARTY-NOTICES.md
and the licenses directory.
