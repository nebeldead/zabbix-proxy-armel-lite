<!-- SPDX-License-Identifier: AGPL-3.0-only -->

# Third-party notices

This distribution incorporates third-party open-source
software.

Each component remains subject to its applicable license
and copyright notices.

## Zabbix

Version: 7.4.16

License: GNU Affero General Public License, version 3.

The original license text is included in:

    licenses/zabbix-COPYING

The corresponding upstream source archive is included in
the accompanying source distribution.

## curl

Version: 7.88.1-10+deb12u15

A custom build is produced from the Debian patched source.

Selected Debian TLS backend patches are reversed to enable
the intended OpenSSL build.

Build-time changes are described in Dockerfile.curl.

The original license text is included in:

    licenses/curl-COPYING

The corresponding source distribution includes the original
source archive, Debian patch archive and DSC metadata.

## Debian runtime components

Selected files from Debian Bookworm ARMEL packages are
included in the final image.

Their exact package and source versions are recorded in:

    sbom/debian-packages.tsv
    sbom/debian-sources.tsv

Copyright and license notices are provided under licenses/.

Common license texts are provided under licenses/common/.

## Corresponding source

The accompanying source distribution includes:

- Zabbix source archive.
- curl source and Debian packaging.
- 24 Debian source packages.
- Dockerfiles.
- Root filesystem assembly and initialization scripts.
- Build instructions and build script.

The binary and corresponding source distributions should
be published together and remain accessible to recipients.

## SBOM

A component-level SPDX 2.3 JSON document is provided in:

    sbom/sbom.spdx.json

NOASSERTION identifies fields for which a definitive
conclusion has not been recorded.

The individual component licenses remain authoritative.

## Trademarks

Zabbix, MikroTik and other product names belong to their
respective owners.

This independent distribution does not imply affiliation,
endorsement or certification.
