#!/usr/bin/env bash
# Verify that the built .app is built for Apple Silicon only and works.
# Overwrites the clipboard.
set -euo pipefail

APP_DIR=".build/SecureClipboard.app"
MACOS="${APP_DIR}/Contents/MacOS"
BUNDLE="SecureClipboard_SecureClipboard.bundle"

for binary in \
    "${MACOS}/SecureClipboard" \
    "${MACOS}/SecureClipboardCLI" \
    "${APP_DIR}/Contents/Resources/${BUNDLE}/Resources/secretlint" \
    "${APP_DIR}/${BUNDLE}/Resources/secretlint"; do
    archs=$(lipo -archs "${binary}")
    if [ "${archs}" != "arm64" ]; then
        echo "Not an arm64-only binary: ${binary} (${archs})" >&2
        exit 1
    fi
    echo "arm64: ${binary}"
done

echo "secretlint $("${APP_DIR}/${BUNDLE}/Resources/secretlint" --version) runs"

# Launch the app through the CLI and check that a secret is masked
secret="xoxb-1234567890123-1234567890123-AbCdEfGhIjKlMnOpQrStUvWx"
printf '%s' "${secret}" | "${MACOS}/secure-pbcopy"
actual=$("${MACOS}/secure-pbpaste")
if [[ "${actual}" != "***"* ]]; then
    echo "Secret was not masked by the app" >&2
    exit 1
fi
echo "App masks secrets"
