#!/usr/bin/env bash
# Builds the zip uploaded to the Chrome Web Store and addons.mozilla.org.
# Only files the extension needs at runtime are included.
set -euo pipefail

cd "$(dirname "$0")/.."

version=$(sed -n 's/^ *"version": *"\([^"]*\)".*/\1/p' manifest.json)
out="dist/watch-later-quick-delete-v${version}.zip"

mkdir -p dist
rm -f "$out"
zip -qr "$out" manifest.json src icons _locales -x '*.DS_Store' 'icons/*.svg'

echo "$out"
