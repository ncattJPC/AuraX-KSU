#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")" && pwd)"
VERSION="$(sed -n 's/^version=//p' "$ROOT_DIR/module.prop" | head -n 1)"
OUT_ZIP="$(dirname "$ROOT_DIR")/AuraX-KSU-${VERSION}.zip"

rm -f "$OUT_ZIP"
cd "$ROOT_DIR"
zip -r9 "$OUT_ZIP" . \
  -x "build.sh" \
  -x "README.md" \
  -x ".git/*" \
  -x "*.DS_Store"

echo "Built: $OUT_ZIP"
