<!-- SPDX-License-Identifier: AGPL-3.0-only -->

# Changelog

## 7.4.16-v4 / RC2

- Retained the original v4 binary image without modification.
- Added explicit installation confirmation.
- Added archive size and deployment collision checks.
- Replaced automatic update and uninstall scripts with
  read-only preflight checks and documented manual procedures.
- Added AGPL-3.0-only licensing for project-developed components.
- Added a preliminary dependency vulnerability assessment.
- Documented the absence of Bookworm ARMEL security updates.
- Documented deployment restrictions and residual security risks.
- Added short-term NAND write observations.
- Evaluated Debian 13 ARMEL as a potential future base.

RC2 identifies the distribution revision, not a new binary build.

## 7.4.16-v4 / RC1

- ARMv5TE soft-float Zabbix Proxy build.
- Minimal single-layer scratch image.
- Custom HTTP/HTTPS curl build with OpenSSL.
- RAM-backed root filesystem and SQLite database.
- Memory-based history buffering.
- Disabled SNMP trap receiver.
- Added iputils ping and Dash.
- Restored ICMP capabilities during container initialization.
- Corrected shell command resolution for ping and setpriv.
- Validated native ICMP and SNMP monitoring.
- Validated automatic restoration after RouterOS reboot.
- Validated startup without physically attached USB storage.
- Added deployment scripts, corresponding sources and SBOM.
