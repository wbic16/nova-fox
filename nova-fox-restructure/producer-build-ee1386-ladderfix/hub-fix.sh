#!/bin/bash
set +e
cd ~/nf-repo || exit 1
echo "before_sha:"; sha256sum builds/demo77/cdp_test3.mjs
if [ -d ~/nf-ladderfix ]; then echo "WT EXISTS - ABORT"; exit 1; fi
git worktree add -b ladderfix-ee1386 ~/nf-ladderfix 847444224dfc9792b8819eac5c2c950ea29e826e 2>&1 | tail -3
cd ~/nf-ladderfix || exit 1
echo "WT_HEAD=$(git rev-parse HEAD) WT_BRANCH=$(git branch --show-current)"
cat > /tmp/nf1386-fix.py <<'PYEOF'
import sys
p = "builds/demo77/cdp_test3.mjs"
s = open(p).read()
def rep(old, new):
    global s
    n = s.count(old)
    if n != 1:
        print(f"ABORT: pattern count {n} != 1 for: {old[:80]!r}"); sys.exit(1)
    s = s.replace(old, new)
    print(f"replaced ok: {old[:60]!r}...")
# 1. ladderBase read at ladder-section entry, before the accrual/conversion loop
rep('  await evalJs("NOVA_FOX3.ecoAccrue(90000)"); // 25 more hours of drip: 500 flux',
    '  // EE 1287 fix: assert ladder balances as DELTAS from the purse at\n'
    '  // section entry — a fox may legitimately hold credits earned in\n'
    '  // play before this section (e.g. the daily prize), which must not\n'
    '  // skew the ladder reads (the A2-LOAD accrual delta above is the\n'
    '  // in-file precedent).\n'
    '  const ladderBase = await evalJs("NOVA_FOX3.ecoState().credits");\n'
    '  await evalJs("NOVA_FOX3.ecoAccrue(90000)"); // 25 more hours of drip: 500 flux')
# 2. ten conversions: Node-side comparison
rep('await evalJs("NOVA_FOX3.ecoState().credits") === 10);',
    'await evalJs("NOVA_FOX3.ecoState().credits") === ladderBase + 10);')
# 3. pip buy: comparison lives inside the page-eval string -> interpolate the Node-side delta value
rep('"return e.credits === 5 && !!e.ladder[\'keepsake-tune-pip\'] && " +',
    '"return e.credits === " + (ladderBase + 5) + " && !!e.ladder[\'keepsake-tune-pip\'] && " +')
# 4. Beat-2 refusal: same, inside page-eval string
rep('"return r.ok === false && r.reason === \'beat\' && NOVA_FOX3.ecoState().credits === 5; })()") === true);',
    '"return r.ok === false && r.reason === \'beat\' && NOVA_FOX3.ecoState().credits === " + (ladderBase + 5) + "; })()") === true);')
open(p, "w").write(s)
print("EDIT_OK")
PYEOF
python3 /tmp/nf1386-fix.py || exit 1
echo "after_sha:"; sha256sum builds/demo77/cdp_test3.mjs
echo "--- ladderBase lines ---"; grep -n "ladderBase" builds/demo77/cdp_test3.mjs
echo "--- remaining absolute credit asserts in ladder section (1199-1230) ---"
sed -n '1199,1232p' builds/demo77/cdp_test3.mjs | grep -n "credits" 
echo "--- syntax ---"; node --check builds/demo77/cdp_test3.mjs && echo SYNTAX_OK
echo "--- diff ---"; git diff
echo "--- diff stat ---"; git diff --stat
echo "=== FIX DONE ==="
