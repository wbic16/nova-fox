#!/bin/bash
set -u
F=~/wiki-repair-app/src/bin/phext_edit.rs
echo "== reader_fragment_map =="
sed -n "$(grep -n 'fn reader_fragment_map' $F | head -1 | cut -d: -f1),+20p" $F
echo "== router test, remainder =="
sed -n "$(($(grep -n 'fn reader_fragment_router_routes' $F | head -1 | cut -d: -f1)+45)),+30p" $F
