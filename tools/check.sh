#!/usr/bin/env bash
# Read-only verification used locally, in CI and before releases.
set -euo pipefail
cd "$(dirname "$0")/.."
export PYTHONDONTWRITEBYTECODE=1
LUAC="$(command -v luac5.1 || true)"
[[ -n "$LUAC" ]] || { echo "luac5.1 not found; install Lua 5.1 to run the checks" >&2; exit 2; }

echo "== Lua 5.1 syntax"
find Core UI Modules -name '*.lua' -print0 | sort -z | xargs -0 -n1 "$LUAC" -p
echo "== Generated data"
for part in weights signals tabs; do python3 tools/gen_gearadvisor.py "$part" --check; done
echo "== Lua tests"
tools/test.sh
