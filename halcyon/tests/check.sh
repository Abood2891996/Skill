#!/usr/bin/env bash
# Runs every automated check for Halcyon. Usage: bash tests/check.sh
# Needs: cargo (to build the Luau test runner once), selene, rojo. See docs/RUNBOOK.md.
set -euo pipefail
cd "$(dirname "$0")/.."
RUNNER=tools/luaurun/target/release/luaurun
if [ ! -x "$RUNNER" ]; then
  echo "== building Luau test runner (official Luau VM via mlua)"
  (cd tools/luaurun && cargo build --release --quiet)
fi
mkdir -p build
echo "== 1/4 selene lint"
selene src
echo "== 2/4 compile every .luau file with the Luau compiler"
find "$PWD/src" -name "*.luau" | sort > build/files.txt
"$RUNNER" tests/compile.luau
echo "== 3/4 unit + content + world smoke tests"
"$RUNNER" tests/run.luau
echo "== 4/4 rojo build"
rojo build default.project.json -o build/Halcyon.rbxl
echo "ALL CHECKS PASSED"
