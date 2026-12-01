#!/bin/bash
set +e
cd ~/nf-ladderfix/builds/demo77 || exit 1
node test3.mjs > /tmp/nf1386-unit.log 2>&1; echo "unit_exit=$?"
tail -5 /tmp/nf1386-unit.log
grep -E "passed|failed" /tmp/nf1386-unit.log | tail -3
cd ~/nf-ladderfix || exit 1
git add builds/demo77/cdp_test3.mjs
git -c user.name="nova-fox producer" -c user.email="producer@phext.local" commit -m "demo77 harness EE 1386: ladder credit assertions to delta form (EE 1287 fix)

Read ladderBase = NOVA_FOX3.ecoState().credits at ladder-section entry
and assert ladderBase + 10 (ten conversions), ladderBase + 5 (pip buy),
ladderBase + 5 (Beat-2 refusal). Diagnosis EE 1385: a fox can hold +1
credit from the daily-prize draw before the ladder section, which failed
all three absolute assertions (11/6/6) while game behavior was correct.
Amounts and check names unchanged; no assertion weakened; harness only.
The two in-page assertions interpolate the Node-side delta value into
the eval string." 2>&1 | tail -3
echo "COMMIT=$(git rev-parse HEAD)"
echo "PARENT=$(git rev-parse HEAD^)"
git log --oneline -2
git show --stat HEAD | tail -4
git status --porcelain | head -5
echo "nf-repo HEAD still: $(cd ~/nf-repo && git rev-parse HEAD)"
echo "=== UNIT-COMMIT DONE ==="
