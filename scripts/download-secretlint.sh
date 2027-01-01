#!/usr/bin/env bash
set -euo pipefail

VERSION="${1:?Usage: download-secretlint.sh <version>}"

# Only Apple Silicon is supported
BINARY_NAME="secretlint-${VERSION}-darwin-arm64"
BASE_URL="https://github.com/secretlint/secretlint/releases/download/v${VERSION}"
CHECKSUM_FILE="secretlint-${VERSION}-sha256sum.txt"
DEST="SecureClipboard/Resources/secretlint"

WORK_DIR=$(mktemp -d)
trap 'rm -rf "${WORK_DIR}"' EXIT

echo "Downloading ${BINARY_NAME}..."
curl -fSL "${BASE_URL}/${CHECKSUM_FILE}" -o "${WORK_DIR}/${CHECKSUM_FILE}"
curl -fSL "${BASE_URL}/${BINARY_NAME}" -o "${WORK_DIR}/${BINARY_NAME}"

# Checksum verification
EXPECTED=$(awk -v name="${BINARY_NAME}" '$2 == name { print $1 }' "${WORK_DIR}/${CHECKSUM_FILE}")
ACTUAL=$(shasum -a 256 "${WORK_DIR}/${BINARY_NAME}" | awk '{print $1}')
if [ -z "${EXPECTED}" ] || [ "${EXPECTED}" != "${ACTUAL}" ]; then
    echo "Checksum verification failed!" >&2
    echo "Expected: ${EXPECTED}" >&2
    echo "Actual:   ${ACTUAL}" >&2
    exit 1
fi
echo "Checksum verified."

mv "${WORK_DIR}/${BINARY_NAME}" "${DEST}"
chmod +x "${DEST}"
echo "Downloaded to ${DEST}"
