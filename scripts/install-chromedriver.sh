#!/usr/bin/env bash
# Downloads the stable chromedriver from Chrome for Testing
# (https://googlechromelabs.github.io/chrome-for-testing/)
# and installs it to ~/bin
set -euo pipefail

PLATFORM=mac-arm64
VERSIONS_URL=https://googlechromelabs.github.io/chrome-for-testing/last-known-good-versions.json
INSTALL_DIR="${INSTALL_DIR:-$HOME/bin}"

if [[ "$(uname -s)" != "Darwin" || "$(uname -m)" != "arm64" ]]; then
  echo "Error: this script supports only $PLATFORM, but this machine is $(uname -s) $(uname -m)" >&2
  exit 1
fi

version=$(curl -fsSL "$VERSIONS_URL" | plutil -extract channels.Stable.version raw -o - -)
if [[ ! "$version" =~ ^[0-9]+(\.[0-9]+)+$ ]]; then
  echo "Error: unexpected version: $version" >&2
  exit 1
fi
download_url="https://storage.googleapis.com/chrome-for-testing-public/$version/$PLATFORM/chromedriver-$PLATFORM.zip"

tmp_dir=$(mktemp -d)
trap 'rm -rf "$tmp_dir"' EXIT

echo "Downloading chromedriver $version from $download_url"
curl -fsSL -o "$tmp_dir/chromedriver.zip" "$download_url"
unzip -q "$tmp_dir/chromedriver.zip" -d "$tmp_dir"

mkdir -p "$INSTALL_DIR"
install -m 755 "$tmp_dir/chromedriver-$PLATFORM/chromedriver" "$INSTALL_DIR/chromedriver"
# allow running the binary without macOS Gatekeeper blocking it
xattr -c "$INSTALL_DIR/chromedriver"

echo "Installed $("$INSTALL_DIR/chromedriver" --version) to $INSTALL_DIR/chromedriver"
