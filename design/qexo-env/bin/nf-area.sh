#!/bin/bash
# nf-area — isolated builder areas for Nova Fox, exported from the clone of record.
# An area is a clean export of origin/exo (git archive: read-only on ~/nf-repo,
# never touches any working tree) plus a registered private CDP port.
# Port scheme: env range starts at 9411, +1 per area, recorded in
# ~/nf-env/registry/ports.tsv as: name <TAB> port <TAB> commit <TAB> created.
# Legacy estate allocations OUTSIDE this range (9381, 9393 — dev-loop/demo trees)
# are not reused.
# Usage: nf-area.sh create <name> | list | path <name> | port <name>
set -eu
ENV_DIR="$HOME/nf-env"
AREAS="$ENV_DIR/areas"
REG="$ENV_DIR/registry/ports.tsv"
REPO="$HOME/nf-repo"
mkdir -p "$AREAS" "$(dirname "$REG")"
touch "$REG"
cmd="${1:-}"
case "$cmd" in
  create)
    name="${2:?usage: nf-area.sh create <name>}"
    dir="$AREAS/$name"
    [ -e "$dir" ] && { echo "area exists: $dir" >&2; exit 4; }
    if awk -F'\t' -v n="$name" '$1==n {found=1} END {exit !found}' "$REG"; then
      echo "name already registered: $name" >&2; exit 4
    fi
    last=$(awk -F'\t' '$2 ~ /^[0-9]+$/ {print $2}' "$REG" | sort -n | tail -1)
    port=$(( ${last:-9410} + 1 ))
    [ "$port" -lt 9411 ] && port=9411
    mkdir -p "$dir"
    git -C "$REPO" archive origin/exo | tar -x -C "$dir"
    commit=$(git -C "$REPO" rev-parse origin/exo)
    printf '%s\t%s\t%s\t%s\n' "$name" "$port" "$commit" "$(date -Is)" >> "$REG"
    echo "area: $dir"
    echo "cdp_port: $port"
    echo "commit: $commit"
    ;;
  list) cat "$REG" ;;
  path) awk -F'\t' -v n="${2:?}" -v a="$AREAS" '$1==n {print a"/"$1; found=1} END {exit !found}' "$REG" ;;
  port) awk -F'\t' -v n="${2:?}" '$1==n {print $2; found=1} END {exit !found}' "$REG" ;;
  *) echo "usage: nf-area.sh create|list|path|port" >&2; exit 2 ;;
esac
