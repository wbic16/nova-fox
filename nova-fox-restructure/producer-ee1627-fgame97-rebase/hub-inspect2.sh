#!/bin/bash
set +e
echo "=== EOF structure ==="
for f in base other current merged; do echo "--- $f total lines=$(wc -l < /tmp/ee1627/$f-test3.mjs) last 8 lines ---"; tail -8 /tmp/ee1627/$f-test3.mjs | cat -A | head -20; echo "--- $f block starts near EOF ---"; grep -n "F-GAME-93 (EE\|F-GAME-94:\|F-GAME-97:\|PRESENCE FIX" /tmp/ee1627/$f-test3.mjs; done
echo "--- current: lines around F93 start and F94 start and EOF ---"
grep -n "F-GAME-93 (EE\|F-GAME-94:" /tmp/ee1627/current-test3.mjs
sed -n '13445,13460p' /tmp/ee1627/current-test3.mjs
echo "--- current last 30 lines numbered ---"
tail -30 /tmp/ee1627/current-test3.mjs | cat -n
echo "--- other last 30 lines numbered ---"
tail -30 /tmp/ee1627/other-test3.mjs | cat -n
echo "--- base last 30 ---"
tail -30 /tmp/ee1627/base-test3.mjs | cat -n
echo "--- merged conflict boundaries exact ---"
awk 'NR>=13450 && NR<=13456' /tmp/ee1627/merged-test3.mjs | cat -A
awk 'NR>=13615 && NR<=13625' /tmp/ee1627/merged-test3.mjs | cat -A
awk 'NR>=13848 && NR<=13860' /tmp/ee1627/merged-test3.mjs | cat -A
echo "--- counts inside conflict sides ---"
python3 - <<'PY'
lines=open('/tmp/ee1627/merged-test3.mjs').read().split('\n')
# find markers
for i,l in enumerate(lines):
    if l.startswith('<<<<<<<') or l=='=======' or l.startswith('>>>>>>>'):
        print(i+1, repr(l))
PY
echo "=== DONE ==="
