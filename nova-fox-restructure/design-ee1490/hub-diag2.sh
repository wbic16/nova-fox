#!/bin/sh
set +e
cd "$HOME/nf-repo/builds/demo94" || exit 1
echo "=== classifyStroke game3.js 11080-11280 with numbers ==="
sed -n '11080,11280p' game3.js | cat -n | sed 's/^/REL /'
echo "--- absolute via awk ---"
awk 'NR>=11100 && NR<=11260 {printf "%d: %s\n", NR, $0}' game3.js
echo "=== caller1 context 11090-11160 ==="
awk 'NR>=11090 && NR<=11160 {printf "%d: %s\n", NR, $0}' game3.js
echo "=== caller2 context 11630-11720 ==="
awk 'NR>=11630 && NR<=11720 {printf "%d: %s\n", NR, $0}' game3.js
echo "=== export line 12900-12915 ==="
awk 'NR>=12900 && NR<=12915 {printf "%d: %s\n", NR, $0}' game3.js
echo "=== build3.py 1-120 ==="
awk 'NR>=1 && NR<=120 {printf "%d: %s\n", NR, $0}' build3.py
echo "=== build3.py 290-340 ==="
awk 'NR>=290 && NR<=340 {printf "%d: %s\n", NR, $0}' build3.py
echo "=== build3.py lite flag handling ==="
grep -n "lite\|--lite\|sys.argv\|argparse" build3.py | head -n 80
