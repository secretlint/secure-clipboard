#!/usr/bin/env bash
# Verify that the built .app is universal and works on the current architecture.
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
    lipo "${binary}" -verify_arch arm64 x86_64 || {
        echo "Not a universal binary: ${binary} ($(lipo -archs "${binary}"))" >&2
        exit 1
    }
    echo "Universal: ${binary}"
done

echo "secretlint $("${APP_DIR}/${BUNDLE}/Resources/secretlint" --version) runs on $(uname -m)"

# Launch the app through the CLI and check that a secret is masked
secret="xoxb-1234567890123-1234567890123-AbCdEfGhIjKlMnOpQrStUvWx"
printf '%s' "${secret}" | "${MACOS}/secure-pbcopy"
actual=$("${MACOS}/secure-pbpaste")
if [[ "${actual}" != "***"* ]]; then
    echo "Secret was not masked by the app" >&2
    exit 1
fi
echo "App masks secrets on $(uname -m)"
