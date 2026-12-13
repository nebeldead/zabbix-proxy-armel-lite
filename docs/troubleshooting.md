<!-- SPDX-License-Identifier: AGPL-3.0-only -->

# Troubleshooting

## Collect diagnostics

    /import file-name=diagnostics.rsc

Review and redact output before sharing.

## Container does not start

Check:

- Container package and device mode.
- CPU architecture.
- Local archive presence.
- TMPFS mount status.
- Available memory.
- Container logs.
- Startup scheduler execution.

## Illegal instruction

Confirm that the image is the ARMv5TE soft-float build.

An ARM hard-float image may not work in environments
without the required floating-point instruction support.

## Image restoration fails

Verify the archive filename and persistent storage location.

Verify the archive checksum on a trusted workstation.

Check TMPFS capacity and available router memory.

## DNS failures

Verify DNS_SERVERS and resolver reachability.

Check RouterOS input and forward chains.

## Proxy cannot synchronize

Verify server address, TCP port 10051, proxy name,
transport configuration and server-side authorization.

## ICMP failures

The entrypoint restores CAP_NET_RAW on fping and ping.

Inspect initialization logs for capability errors.

Use /bin/sh rather than BusyBox ash when testing external
ping and setpriv command resolution.

## SNMP failures

Check UDP port 161 access, community or SNMPv3 credentials
and supported OIDs on the monitored device.

Unsupported OIDs do not necessarily indicate a proxy defect.

The SNMP trap receiver is intentionally excluded.

## SQLite errors

The database is expected to be created again after reboot.

Check TMPFS capacity and available memory if database
creation fails.

## Missing history after reboot

This is expected behavior.

The image does not provide persistent local history.
