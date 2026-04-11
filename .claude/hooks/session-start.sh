#!/bin/bash
set -euo pipefail

# Only run in remote/web environments
if [ "${CLAUDE_CODE_REMOTE:-}" != "true" ]; then
  exit 0
fi

PROJECT_DIR="${CLAUDE_PROJECT_DIR:-$(cd "$(dirname "$0")/../.." && pwd)}"

# --- TypeScript dependencies ---
echo "Installing TypeScript dependencies..."
cd "$PROJECT_DIR/typescript"
npm install

# --- Python dependencies ---
echo "Installing Python dependencies..."
for pkg_dir in "$PROJECT_DIR"/python/packages/*/; do
  if [ -f "$pkg_dir/pyproject.toml" ]; then
    echo "  Installing $(basename "$pkg_dir")..."
    cd "$pkg_dir"
    poetry install --no-interaction
  fi
done

echo "Session start hook completed successfully."
