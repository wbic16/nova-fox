#!/bin/bash
set +e
echo "--- merged file lines 12395-12536 (end of cur side, other side tail, after-marker) ---"
sed -n '12395,12536p' /tmp/c1591-merged | cat -n
echo "--- union file lines 12480-12533 (tail region) ---"
sed -n '12480,12533p' /tmp/c1591-union | cat -n
echo "--- brace balance ---"
for f in /tmp/c1591-xs1base-test3.mjs /tmp/c1591-xs1prod/test3.mjs /tmp/c1591-union /tmp/c1591-merged; do python3 -c "
import sys
s=open('$f',errors='replace').read()
print('$f', 'open', s.count('{'), 'close', s.count('}'), 'diff', s.count('{')-s.count('}'))
"; done
echo "--- D1 prod (demo115) test3 tail structure: last 60 lines ---"
git -C ~/nf-repo show e782c3cdb40d36a93d00a9d170febbbbe21a501e:builds/demo115/test3.mjs | tail -8
echo "=== DIAG2 DONE ==="
