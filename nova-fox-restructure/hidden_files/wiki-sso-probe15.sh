#!/bin/bash
# render_page, INDEX_HTML serve sites, paintProviders call sites, git state.
set -u
F=~/phext-lattice-reader/src/bin/phext_edit.rs
echo "===== fn render_page ====="
grep -n "fn render_page" "$F"
sed -n "$(grep -n 'fn render_page' "$F" | head -1 | cut -d: -f1),+25p" "$F"
echo
echo "===== render_page(INDEX_HTML) call sites ====="
grep -n "render_page(INDEX_HTML)\|render_page(" "$F" | head
echo
echo "===== paintProviders call sites ====="
grep -n "paintProviders()" "$F"
echo
echo "===== loadSession definition + call sites ====="
grep -n "loadSession" "$F" | head
echo
echo "===== git state ====="
cd ~/phext-lattice-reader
git branch -a | head -20
git log --oneline -2 exo 2>/dev/null || echo "no local exo branch"
git status --short | head -3
