#!/bin/bash
set -u
F=~/wiki-repair-app/src/bin/phext_edit.rs
echo "== router fn =="
grep -n "fn reader_fragment_router\|fn reader_page_url" $F
sed -n "$(grep -n 'fn reader_page_url' $F | head -1 | cut -d: -f1),+8p" $F
sed -n "$(grep -n 'fn reader_fragment_router' $F | head -1 | cut -d: -f1),+40p" $F
echo "== router test =="
sed -n "$(grep -n 'fn reader_fragment_router_routes' $F | head -1 | cut -d: -f1),+45p" $F
