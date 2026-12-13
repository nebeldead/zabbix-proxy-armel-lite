<!-- SPDX-License-Identifier: AGPL-3.0-only -->

# Installation on MikroTik RouterOS

## Prerequisites

- Compatible ARM RouterOS hardware.
- Installed container package.
- Enabled container device mode.
- RouterOS support for TMPFS container storage.
- At least 128 MiB free RAM for the example installer.
- Sufficient persistent storage for the image archive.
- A configured Zabbix Server.
- Administrative access to the router.

The tested platform is MikroTik hAP ax S with RouterOS 7.25.2.

The installer assumes there are no existing containers.
Manual integration is required on shared container hosts.

## 1. Verify the image

On a Linux workstation:

    sha256sum image/zabbix-proxy-7.4.16-armv5-armel-lite-v4.tar

Expected SHA256:

    1e97961271869b74e3b48af7132d6c1698306df02e5f0fe3462b4e037018fda1

## 2. Enable container support

Install the container package matching the RouterOS version
and architecture.

Inspect device mode:

    /system/device-mode/print

If necessary, enable container support using the documented
RouterOS device-mode procedure.

Physical confirmation or a power cycle may be required.

## 3. Prepare the Zabbix Server

Create an active proxy using the desired proxy name.

The name must match ZBX_HOSTNAME exactly.

Assign monitored hosts to this proxy.

Use the transport configuration appropriate to your network.

## 4. Prepare persistent storage

Upload the image archive to a location retained across reboot.

The provided scripts expect this filename:

    zabbix-proxy-7.4.16-armv5-armel-lite-v4.tar

Some RouterOS devices require a flash directory for
persistent files. Adapt all archive references consistently
when using a different location.

Do not place the only copy of the archive on TMPFS.

SCP may be used where supported. Verify SSH access and
restrict it to trusted administrative networks.

## 5. Configure the installer

Edit mikrotik/install.rsc before uploading it.

Set:

- server: Zabbix Server address and port.
- proxyname: configured Zabbix proxy name.
- dnsServer: reachable DNS resolver.

Review the example container subnet:

    172.30.250.0/24

Default example gateway:

    172.30.250.1

Default example container address:

    172.30.250.2

Ensure this network does not overlap any existing local,
remote or VPN network.

Save existing global container settings and a configuration
backup before installation.

The installer changes the global layer-dir and tmpdir settings.
Record their original values for future restoration.

Verify that the example subnet is unused, and that unencrypted
transport is acceptable only within a trusted network or VPN.

Set confirmInstall=true after completing these checks.

The installer verifies the expected image size. This is not a
substitute for SHA256 verification.

Installation is not transactional. If an import fails, inspect
the partially created objects before attempting another import.
Do not blindly rerun the installer.

## 6. Import the installer

Upload the edited script.

    /import file-name=install.rsc

Review the resulting configuration.

    /container/print
    /container/config/print
    /disk/print detail

Wait for image extraction to finish.

## 7. Configure network access

The installer creates a dedicated bridge and VETH interface.

It does not modify existing firewall, NAT or DNS policies.

Permit the following traffic as appropriate:

| Source | Destination | Protocol |
|---|---|---|
| Proxy | Zabbix Server | TCP 10051 |
| Proxy | DNS resolver | UDP/TCP 53 |
| Proxy | Monitored devices | ICMP |
| Proxy | SNMP devices | UDP 161 |
| Proxy | Passive agents | TCP 10050 |
| Authorized active agents | Proxy | TCP 10051 |
| Proxy | HTTP/HTTPS targets | TCP 80/443 |
| Proxy | SSH targets | TCP 22 |

Passive proxy mode requires appropriate inbound server access.

Add source NAT only if needed by the routing design.

If the router itself is the DNS resolver or SNMP target,
review the RouterOS input chain and restrict access to
the container address.

Do not enable unrestricted DNS recursion or SNMP access.

## 8. Configure automatic startup

Upload and import:

    /import file-name=autostart.rsc

Start the container:

    /system/script/run zabbix-lite-start

Check:

    /container/print
    /log/print where message~"ZBX-LITE"

## 9. Verify monitoring

Confirm proxy availability and configuration synchronization
in the Zabbix frontend.

Check recent monitoring values.

## 10. Verify reboot recovery

Reboot the router during an approved maintenance window.

Confirm TMPFS is mounted and the proxy starts automatically.

Use diagnostics.rsc for further verification.

All local runtime data is lost during reboot.
