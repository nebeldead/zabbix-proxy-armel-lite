#!/usr/bin/env bash
# SPDX-License-Identifier: AGPL-3.0-only

set -euo pipefail

export LC_ALL=C

VERSION="7.4.16"
CURL_VERSION="7.88.1"
CURL_DEBIAN_VERSION="7.88.1-10+deb12u15"

PLATFORM="linux/arm/v5"
BUILDER="${BUILDER:-armel-builder}"
BUILD_JOBS="${BUILD_JOBS:-4}"

IMAGE_NAME="zabbix-proxy-armel-lite"
IMAGE_TAG="${IMAGE_TAG:-7.4.16-rebuild}"

BASE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

OUTPUT_DIR="${OUTPUT_DIR:-$BASE_DIR/output}"

WORK_DIR="$(mktemp -d)"

trap 'rm -rf "$WORK_DIR"' EXIT

for command in docker dpkg-source sha256sum tar python3; do
    command -v "$command" >/dev/null || {
        echo "Missing required command: $command" >&2
        exit 1
    }
done

mkdir -p "$OUTPUT_DIR"

OUTPUT_DIR="$(cd "$OUTPUT_DIR" && pwd)"

echo "========== BUILD ENVIRONMENT =========="

echo "Platform: $PLATFORM"
echo "Builder: $BUILDER"
echo "Build jobs: $BUILD_JOBS"
echo "Image: $IMAGE_NAME:$IMAGE_TAG"

docker version

docker buildx inspect "$BUILDER" --bootstrap

echo "========== VERIFY SOURCE ARCHIVES =========="

(
    cd "$BASE_DIR/sources"
    sha256sum -c SHA256SUMS
)

echo "========== PREPARE BUILD CONTEXT =========="

mkdir -p "$WORK_DIR/context/sources/curl"
mkdir -p "$WORK_DIR/oci"
mkdir -p "$WORK_DIR/zabbix-source"

cp "$BASE_DIR"/Dockerfile* "$WORK_DIR/context/"

cp -a "$BASE_DIR/scripts" "$WORK_DIR/context/"

cp "$BASE_DIR/sources/zabbix/zabbix-$VERSION.tar.gz" \
    "$WORK_DIR/zabbix-source/"

dpkg-source -x \
    "$BASE_DIR/sources/curl/curl_${CURL_DEBIAN_VERSION}.dsc" \
    "$WORK_DIR/context/sources/curl/curl-$CURL_VERSION"

cat > "$WORK_DIR/context/.dockerignore" <<'EOF'
output/
.git/
*.log
*.bak
EOF

export_oci() {

    local archive="$1"
    local destination="$2"

    mkdir -p "$destination"

    tar -xf "$archive" -C "$destination"
}

get_oci_digest() {

    python3 - "$1/index.json" <<'PY'
import json
import sys

with open(sys.argv[1]) as f:
    index = json.load(f)

manifests = index["manifests"]

if len(manifests) != 1:
    raise SystemExit("Expected exactly one OCI manifest")

print(manifests[0]["digest"])
PY
}

echo "========== STAGE 1: CURL =========="

docker buildx build \
    --builder "$BUILDER" \
    --platform "$PLATFORM" \
    --build-arg "BUILD_JOBS=$BUILD_JOBS" \
    --provenance=false \
    --sbom=false \
    --progress=plain \
    --output "type=oci,dest=$WORK_DIR/curl.tar" \
    -f "$WORK_DIR/context/Dockerfile.curl" \
    "$WORK_DIR/context"

export_oci \
    "$WORK_DIR/curl.tar" \
    "$WORK_DIR/oci/curl"

CURL_DIGEST="$(get_oci_digest "$WORK_DIR/oci/curl")"

rm "$WORK_DIR/curl.tar"

echo "========== STAGE 2: ZABBIX =========="

docker buildx build \
    --builder "$BUILDER" \
    --platform "$PLATFORM" \
    --build-arg "BUILD_JOBS=$BUILD_JOBS" \
    --build-arg "ZABBIX_VERSION=$VERSION" \
    --build-context "curl_lite=oci-layout://$WORK_DIR/oci/curl@$CURL_DIGEST" \
    --build-context "zabbix_source=$WORK_DIR/zabbix-source" \
    --provenance=false \
    --sbom=false \
    --progress=plain \
    --output "type=oci,dest=$WORK_DIR/zabbix.tar" \
    -f "$WORK_DIR/context/Dockerfile.zabbix" \
    "$WORK_DIR/context"

export_oci \
    "$WORK_DIR/zabbix.tar" \
    "$WORK_DIR/oci/zabbix"

ZABBIX_DIGEST="$(get_oci_digest "$WORK_DIR/oci/zabbix")"

rm "$WORK_DIR/zabbix.tar"

echo "========== STAGE 3: RUNTIME =========="

docker buildx build \
    --builder "$BUILDER" \
    --platform "$PLATFORM" \
    --build-context "zabbix_builder=oci-layout://$WORK_DIR/oci/zabbix@$ZABBIX_DIGEST" \
    --provenance=false \
    --sbom=false \
    --progress=plain \
    --output "type=oci,dest=$WORK_DIR/runtime.tar" \
    -f "$WORK_DIR/context/Dockerfile.runtime" \
    "$WORK_DIR/context"

export_oci \
    "$WORK_DIR/runtime.tar" \
    "$WORK_DIR/oci/runtime"

RUNTIME_DIGEST="$(get_oci_digest "$WORK_DIR/oci/runtime")"

rm "$WORK_DIR/runtime.tar"

echo "========== STAGE 4: FINAL IMAGE =========="

docker buildx build \
    --builder "$BUILDER" \
    --platform "$PLATFORM" \
    --build-context "runtime_builder=oci-layout://$WORK_DIR/oci/runtime@$RUNTIME_DIGEST" \
    --provenance=false \
    --sbom=false \
    --progress=plain \
    --load \
    -f "$WORK_DIR/context/Dockerfile" \
    -t "$IMAGE_NAME:$IMAGE_TAG" \
    "$WORK_DIR/context"

echo "========== IMAGE VALIDATION =========="

docker image inspect "$IMAGE_NAME:$IMAGE_TAG" |
python3 -c '
import json
import sys

image = json.load(sys.stdin)[0]

assert image["Architecture"] == "arm"
assert image.get("Variant") == "v5"
assert image["Os"] == "linux"
assert len(image["RootFS"]["Layers"]) == 1

print("PASS: linux/arm/v5")
print("PASS: single-layer image")
'

echo "========== EXPORT IMAGE =========="

ARCHIVE="$IMAGE_NAME-$VERSION-armv5-rebuild.tar"

docker save \
    -o "$OUTPUT_DIR/$ARCHIVE" \
    "$IMAGE_NAME:$IMAGE_TAG"

(
    cd "$OUTPUT_DIR"
    sha256sum "$ARCHIVE" > "$ARCHIVE.sha256"
    sha256sum -c "$ARCHIVE.sha256"
)

echo "========== BUILD COMPLETED =========="

ls -lh "$OUTPUT_DIR"

