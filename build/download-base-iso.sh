#!/usr/bin/env bash
set -euo pipefail

# Download the official Kubuntu 24.04.3 LTS amd64 desktop image and verify
# the ISO against the SHA256SUMS file hosted by the official release server.
VERSION="${KUBUNTU_VERSION:-24.04.3}"
ARCH="amd64"
FILENAME="kubuntu-${VERSION}-desktop-${ARCH}.iso"
BASE_URL="https://cdimage.ubuntu.com/kubuntu/releases/${VERSION}/release"
OUT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/iso"

command -v curl >/dev/null || { echo "Missing dependency: curl" >&2; exit 1; }
command -v sha256sum >/dev/null || { echo "Missing dependency: sha256sum" >&2; exit 1; }
mkdir -p "$OUT_DIR"
cd "$OUT_DIR"

echo "Downloading official checksum list..."
curl --fail --location --retry 3 --output SHA256SUMS "${BASE_URL}/SHA256SUMS"
echo "Downloading ${FILENAME} (this is several GB)..."
curl --fail --location --retry 3 --continue-at - --output "$FILENAME" "${BASE_URL}/${FILENAME}"

EXPECTED="$(awk -v file="$FILENAME" '$2 == file || $2 == "*" file { print $1; exit }' SHA256SUMS)"
if [[ ! "$EXPECTED" =~ ^[[:xdigit:]]{64}$ ]]; then
  echo "Could not find a valid checksum for ${FILENAME} in the official SHA256SUMS." >&2
  exit 1
fi
printf '%s  %s\n' "$EXPECTED" "$FILENAME" | sha256sum --check --status || {
  echo "Checksum verification FAILED; do not use this ISO." >&2
  rm -f "$FILENAME"
  exit 1
}
echo "Verified SHA-256 for ${FILENAME}."
echo "Note: for stronger provenance, verify the official SHA256SUMS GPG signature too."
echo "Saved: ${OUT_DIR}/${FILENAME}"
