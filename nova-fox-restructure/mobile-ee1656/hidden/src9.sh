#!/bin/bash
cd ~/nf-ship-ee1654/builds/demo153 || exit 1
echo "=== .overlay base + body CSS (index.html 30-60) ==="
sed -n '30,60p' index.html
echo "=== build3.py: what it assembles ==="
grep -n "page3\|index.html\|game3\|open(\|read\|write" build3.py | head -n 30
echo "=== viewport meta ==="
grep -n "viewport" index.html page3.html lite.html | head
echo "=== menu markup ==="
grep -n "id=\"menu\"" index.html
sed -n "$(grep -n 'id="menu"' index.html | head -1 | cut -d: -f1),+8p" index.html
