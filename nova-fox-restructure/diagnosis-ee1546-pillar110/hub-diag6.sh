#!/bin/bash
set +e
cd ~/nf-repo/builds/demo101 || exit 1
echo "=== tryStrike (game3) ==="
grep -n "tryStrike" game3.js | head
ln=$(grep -n "tryStrike" game3.js | head -1 | cut -d: -f1); sed -n "$((ln-10)),$((ln+90))p" game3.js
echo "=== Shadow fight: worth/phase (world 470-520) ==="
sed -n '470,520p' world.js
echo "=== Shadow boss step (world 2587-2740) ==="
sed -n '2587,2740p' world.js
echo "=== strikeMonster guardian/heart handling (world 2445-2586 excerpts) ==="
grep -n "guardian\|boss\|heart\|Heart\|worth" world.js | sed -n '1,80p'
echo "=== engage block (world 1740-1830) ==="
sed -n '1740,1830p' world.js
echo "=== fixed name sets ==="
python3 - <<'PY'
import re
def names(bn):
    s=set(); fails=set()
    for line in open(f'/tmp/diag1546-{bn}.txt',errors='replace'):
        m=re.search(r'\]\s+(ok|FAIL)\s{2}(.+?)\s*$', line)
        if m:
            s.add(m.group(2).strip())
            if m.group(1)=='FAIL': fails.add(m.group(2).strip())
    return s,fails
S={}
for bn in (107,108,109,110):
    s,f=names(bn); S[bn]=s; print(bn, "names", len(s), "fails", sorted(f))
for a,b in ((107,110),(108,110),(109,110)):
    print(a,b,"only-a",sorted(S[a]-S[b]),"only-b",sorted(S[b]-S[a]))
PY
echo "=== crossHome + anomaly counts ==="
for BN in 107 108 109 110; do echo "#$BN crossed_false=$(grep -c 'crossed=false' /tmp/diag1546-$BN.txt) timeout_lines=$(grep -c 'timeout waiting' /tmp/diag1546-$BN.txt) dead_substr=$(grep -o dead /tmp/diag1546-$BN.txt | wc -l)"; grep 'timeout waiting' /tmp/diag1546-$BN.txt; done
echo "=== DONE ==="
