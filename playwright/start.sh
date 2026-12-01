#!/bin/bash
set -euo pipefail
MCP="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
if [[ -L "$MCP/node_modules" || -L "$MCP/.cache" ]]; then echo 'Unexpected symlink' >&2; exit 22; fi
mkdir -p "$MCP/.cache/tmp" "$MCP/.cache/browsers" "$MCP/artifacts/shared" "$MCP/.s"
SOCKET_DIR="/tmp/mcpgo-pw-$(id -u)"
if [[ -L "$SOCKET_DIR" ]]; then echo 'Unsafe Playwright socket directory' >&2; exit 23; fi
mkdir -p "$SOCKET_DIR"
if [[ -L "$SOCKET_DIR" || ! -d "$SOCKET_DIR" || "$(stat -f '%u' "$SOCKET_DIR")" != "$(id -u)" ]]; then
  echo 'Unsafe Playwright socket directory' >&2
  exit 23
fi
chmod 700 "$SOCKET_DIR"
export PWTEST_SOCKETS_DIR="$SOCKET_DIR"
export PLAYWRIGHT_BROWSERS_PATH="$MCP/.cache/browsers"
cd "$MCP"
# Apply/verify the pinned Playwright compatibility patch after every install.
node "$MCP/patch-playwright.mjs"
exec node "$MCP/../launchers/browser.mjs" "$@"
