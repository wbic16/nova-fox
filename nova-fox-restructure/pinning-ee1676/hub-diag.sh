#!/bin/bash
set +e
echo "=== DIAG full loader shape ==="
cd ~/nf-repo
git show 2bbf88d1423f593cc36a27bcb2af17cf9e0e43e2:builds/demo154/index.html > /tmp/pin1659-full.html
echo "--- phextSha256 occurrences in full ---"
grep -c "phextSha256" /tmp/pin1659-full.html
grep -o "phextSha256[^,]\{0,90\}" /tmp/pin1659-full.html | head -5
echo "--- LOADER occurrences in full ---"
grep -c "LOADER" /tmp/pin1659-full.html
grep -o "LOADER[^;]\{0,160\}" /tmp/pin1659-full.html | head -8
echo "--- ee occurrences in full ---"
grep -o '"ee": "[0-9]*"' /tmp/pin1659-full.html | sort | uniq -c | head
grep -o 'ee: "[0-9]*"' /tmp/pin1659-full.html | sort | uniq -c | head
echo "--- title ---"
grep -o "<title>[^<]*</title>" /tmp/pin1659-full.html | head -2
echo "--- compare: 1630 FULL file loader shape (existing pin) ---"
grep -c "phextSha256" ~/nf-variants/1630/nova-fox-full.html
grep -o "LOADER = {[^}]*}" ~/nf-variants/1630/nova-fox-full.html | head -2
grep -o '"ee": "[0-9]*"' ~/nf-variants/1630/nova-fox-full.html | sort | uniq -c | head -3
grep -c "LOADER" ~/nf-variants/1630/nova-fox-full.html
echo "--- compare: 1630 slot index (lite) ---"
grep -o "LOADER = {[^}]*}" ~/nf-variants/1630/index.html | head -1
echo "--- full 1659: is there an embedded LOADER json with different spacing? ---"
grep -o "LOADER\s*=\s*{[^}]*}" /tmp/pin1659-full.html | head -2
grep -o "window.LOADER[^;]\{0,160\}" /tmp/pin1659-full.html | head -3
python3 - <<'PY'
import re
t=open('/tmp/pin1659-full.html',encoding='utf-8',errors='replace').read()
i=t.find('phextSha256')
print('context around first phextSha256:', repr(t[max(0,i-300):i+120]) if i>=0 else 'NONE')
PY
echo "=== DIAG DONE ==="
