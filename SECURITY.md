<!-- SPDX-License-Identifier: AGPL-3.0-only -->

# Security

## Important release limitations

This is an experimental release for controlled evaluation.

Debian 12 ARMEL no longer receives official security
updates through bookworm-security.

Known unresolved dependency security issues remain.

Production deployment and exposure to untrusted networks
are not recommended.

See VULNERABILITY-ASSESSMENT.md for the assessment
methodology, findings and limitations.

Network isolation reduces exposure but does not eliminate
risks associated with vulnerable runtime components.

## Deployment model

Run the container in non-privileged mode.

Initialization requires root privileges inside the container
to prepare runtime directories and restore ICMP capabilities.

The Zabbix Proxy process subsequently runs as an
unprivileged user with UID and GID 1997.

## Network access

Restrict access to TCP port 10051 to authorized Zabbix
components.

Permit only the DNS, monitoring and upstream connections
required for the deployment.

Do not expose container management interfaces to the Internet.

## Transport security

The example installer uses unencrypted Zabbix transport.
Use it only over trusted networks or protected VPN tunnels.

TLS support is compiled into the binary, but certificate
and PSK provisioning require additional administrator
configuration.

End-to-end TLS authentication has not been validated
for this release candidate.

## Remote commands

Remote commands are disabled by default.

Enabling remote commands increases the security impact
of a compromised Zabbix Server or administrative account.

Keep this feature disabled during evaluation.

## Credentials

Do not publish RouterOS environment variables, SNMP
communities, PSKs, private keys or unredacted diagnostic logs.

Secrets configured in RouterOS must be protected using
appropriate administrative access controls.

## Volatile data

Runtime data is intentionally stored in RAM.

A router reboot, RAM exhaustion or container restoration
can result in loss of pending monitoring data.

This distribution is unsuitable for deployments requiring
durable local history or guaranteed data delivery.

## Updates

The image contains a fixed set of runtime components.
It does not include an operational package manager for
updating the installed runtime.

Security updates require building and deploying a new image.

Review component versions against relevant security advisories.

No claim is made that this image is free of vulnerabilities.

## Status

This is an independently maintained release candidate.
No commercial support or security response SLA is provided.
