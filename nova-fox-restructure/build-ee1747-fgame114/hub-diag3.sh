#!/bin/bash
set -u
echo "== demo170 assets/1743 =="; ls ~/nf-ship-ee1743/builds/demo170/assets/1743/ | head; du -sh ~/nf-ship-ee1743/builds/demo170/assets/1743
echo "== demo169 assets/1734 =="; ls ~/nf-build-ee1736/builds/demo169/assets/1734/ | head
echo "== build3 manifest refs =="; grep -n "manifest\|snapshot\|assets" ~/nf-build-ee1747/builds/demo171/build3.py | head -30
echo "== copy-tree ship1743 =="; cat ~/nf-ship-ee1743/copy-tree.sh
