<!-- SPDX-License-Identifier: AGPL-3.0-only -->

# Build from source

The accompanying source distribution contains the build
recipes and corresponding source archives.

## Requirements

- Linux build host.
- Docker Engine.
- Docker Buildx.
- ARM emulation through QEMU/binfmt on non-ARM hosts.
- dpkg-source.
- Python 3.
- Bash.
- Standard archive and checksum utilities.
- Sufficient free disk space and RAM.

## Build stages

1. Custom curl build.
2. ARMEL Zabbix Proxy compilation.
3. Runtime dependency preparation.
4. Minimal root filesystem assembly.
5. Single-layer scratch image export.

## Builder setup

Prepare a Buildx builder capable of building linux/arm/v5.

Example:

    docker buildx create --name armel-builder \
        --driver docker-container \
        --platform linux/arm/v5

    docker buildx inspect armel-builder --bootstrap

ARM emulation must be configured separately when needed.

## Build

From the source distribution:

    cd source
    chmod +x build.sh
    ./build.sh

Optional environment variables:

- BUILDER
- BUILD_JOBS
- IMAGE_TAG
- OUTPUT_DIR

The default rebuild tag differs from the original release
tag to avoid overwriting the validated image.

## Reproducibility

The original base image is pinned by digest.

However, APT repositories are not pinned to a historical
snapshot in the supplied Dockerfiles.

Future builds may therefore use different package versions.

The resulting image is not guaranteed to be byte-identical
to the tested release image.

The provided SBOM describes the original v4 image,
not an arbitrary future rebuild.

The packaged build script has passed Bash syntax
validation but has not completed an independent full
rebuild test.

## Source correspondence

The source archives and Debian patches for the original
runtime components are included separately.

The source inventory records their exact versions.

The custom curl modifications are applied by the build
recipe.

Review the resulting component versions and generate a
new SBOM when publishing a rebuilt image.
