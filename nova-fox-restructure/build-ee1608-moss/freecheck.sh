#!/bin/bash
for d in ~/nf-repo/builds ~/nf-*/builds; do
  [ -d "$d" ] || continue
  ls "$d" 2>/dev/null | grep -E '^demo[0-9]+$' | sed "s|^|$d/|"
done | sort -t o -k3 -n | tail -15
echo "--- global max ---"
for d in ~/nf-repo/builds ~/nf-*/builds; do
  [ -d "$d" ] || continue
  ls "$d" 2>/dev/null | grep -E '^demo[0-9]+$'
done | sed 's/demo//' | sort -n | tail -3
