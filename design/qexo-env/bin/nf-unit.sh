#!/bin/bash
# nf-unit — run the Nova Fox unit suite (test3.mjs) inside an isolated builder area.
# Usage: nf-unit.sh <area-name> [tree-subpath]   (default subpath: engine/integration)
# Writes the full log to ~/nf-env/registry/unit-<area>.log and a result file
# ~/nf-env/registry/unit-<area>.result whose first line is "exit:<n>".
# This script's exit code IS the suite's exit code.
set -u
AREA="$HOME/nf-env/areas/${1:?area name required}"
SUB="${2:-engine/integration}"
LOG="$HOME/nf-env/registry/unit-${1}.log"
RES="$HOME/nf-env/registry/unit-${1}.result"
mkdir -p "$HOME/nf-env/registry"
cd "$AREA/$SUB" || { echo "no tree at $AREA/$SUB" >&2; exit 2; }
node test3.mjs > "$LOG" 2>&1
rc=$?
echo "exit:$rc" > "$RES"
grep -E "[0-9]+ */ *[0-9]+|[0-9]+ passed" "$LOG" | tail -1 >> "$RES" || true
tail -5 "$LOG"
echo "unit exit: $rc (log: $LOG)"
exit $rc
