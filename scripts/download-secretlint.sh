#!/usr/bin/env bash
set -euo pipefail

VERSION="${1:?Usage: download-secretlint.sh <version>}"

BASE_URL="https://github.com/secretlint/secretlint/releases/download/v${VERSION}"
CHECKSUM_FILE="secretlint-${VERSION}-sha256sum.txt"
DEST="SecureClipboard/Resources/secretlint"

WORK_DIR=$(mktemp -d)
trap 'rm -rf "${WORK_DIR}"' EXIT

curl -fSL "${BASE_URL}/${CHECKSUM_FILE}" -o "${WORK_DIR}/${CHECKSUM_FILE}"

# secretlint is released per architecture, so download and verify both
for platform in darwin-arm64 darwin-x64; do
    binary_name="secretlint-${VERSION}-${platform}"
    echo "Downloading secretlint ${VERSION} for ${platform}..."
    curl -fSL "${BASE_URL}/${binary_name}" -o "${WORK_DIR}/${binary_name}"

    expected=$(awk -v name="${binary_name}" '$2 == name { print $1 }' "${WORK_DIR}/${CHECKSUM_FILE}")
    actual=$(shasum -a 256 "${WORK_DIR}/${binary_name}" | awk '{print $1}')
    if [ -z "${expected}" ] || [ "${expected}" != "${actual}" ]; then
        echo "Checksum verification failed for ${binary_name}!" >&2
        echo "Expected: ${expected}" >&2
        echo "Actual:   ${actual}" >&2
        exit 1
    fi
    echo "Checksum verified."
done

# Merge into a universal binary that runs on both Apple Silicon and Intel
lipo -create \
    "${WORK_DIR}/secretlint-${VERSION}-darwin-arm64" \
    "${WORK_DIR}/secretlint-${VERSION}-darwin-x64" \
    -output "${DEST}"
chmod +x "${DEST}"
echo "Downloaded to ${DEST}"
