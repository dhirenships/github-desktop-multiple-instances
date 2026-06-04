#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
YARN=(node "$ROOT/vendor/yarn-1.21.1.js")

cd "$ROOT"

if [[ "$(uname -s)" != "Darwin" ]]; then
  echo "This runner is intended for macOS."
  exit 1
fi

if ! command -v node >/dev/null 2>&1; then
  echo "Node.js is required. Install the version from .node-version, then rerun this script."
  exit 1
fi

NODE_MAJOR="$(node -p "process.versions.node.split('.')[0]")"
if [[ "$NODE_MAJOR" != "20" ]]; then
  echo "Warning: this repo expects Node $(cat "$ROOT/.node-version"); current Node is $(node -v)."
fi

if ! xcode-select -p >/dev/null 2>&1; then
  echo "Xcode Command Line Tools are required. Run: xcode-select --install"
  exit 1
fi

echo "Installing dependencies with the vendored Yarn..."
"${YARN[@]}" install --frozen-lockfile

echo "Building GitHub Desktop for macOS..."
"${YARN[@]}" build:prod

APP="$ROOT/dist/GitHub Desktop-darwin-$(uname -m | sed 's/aarch64/arm64/; s/x86_64/x64/')/GitHub Desktop.app"

echo "Registering this app bundle with macOS..."
/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister -f "$APP"
xattr -dr com.apple.quarantine "$APP" 2>/dev/null || true

echo "Starting GitHub Desktop..."
open "$APP"
