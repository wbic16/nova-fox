#!/bin/bash
set -u
cd /home/wbic16/nf-repo/builds/demo37 || exit 99
echo "=== test imports / harness ==="
sed -n '1,80p' test3.mjs
echo "=== form checks ==="
grep -n 'form:' test3.mjs
echo "=== form section context ==="
awk '/form:/{print NR": "$0}' test3.mjs | head -60
# print region around first form check
FIRST=$(grep -n 'form:' test3.mjs | head -1 | cut -d: -f1)
echo "FIRST_FORM_LINE=$FIRST"
START=$((FIRST-40)); [ $START -lt 1 ] && START=1
END=$((FIRST+220))
sed -n "${START},${END}p" test3.mjs
echo "=== built module forms presence ==="
grep -n 'svgNaturalSize' _built_module3.mjs | head
grep -n 'svgNaturalSize' index.html | head
ls -l _built_module3.mjs
grep -c 'NF_SHIP_EE' _built_module3.mjs || true
echo "=== splice precedents: grep build scripts ==="
grep -rn 'splice\|_built_module' ../demo36/*.py ../demo36/*.md 2>/dev/null | head -40
grep -n 'forms' build3.py | head -40
sed -n '1,120p' build3.py
