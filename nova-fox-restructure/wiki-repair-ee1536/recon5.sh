#!/bin/bash
# Wiki repair recon 5 (EE 1536) — read-only, hub. Shell/catalog internals.
set -u
cd ~/work/phext-lattice
git fetch origin 2>&1 | tail -1
echo "HEAD: $(git rev-parse HEAD)  origin/exo: $(git rev-parse origin/exo)"
f=src/bin/phext_edit.rs
echo "== session handler =="
grep -n '"/api/session"\|api/session\|fn session' $f | head
echo "== serve_catalog def =="
grep -n 'fn serve_catalog\|fn nav_view\|fn scroll_view\|fn shell\|wiki shell\|reader' $f | head -20
echo "== lines 1370-1440 (catalog serving) =="
sed -n '1370,1440p' $f
