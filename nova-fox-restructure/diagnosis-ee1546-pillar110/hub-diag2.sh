#!/bin/bash
set +e
echo "=== CONSOLE DETAIL #110 + COMPARISONS ==="
for BN in 107 108 109 110; do echo "--- #$BN summary lines ---"; grep -E "E2E-SUMMARY|passed|FAIL " /tmp/diag1546-$BN.txt | head -20; done
echo "=== #110 FAIL lines with context (-B4 -A6) ==="
grep -n "FAIL " /tmp/diag1546-110.txt
for pat in "strike hint: the Shadow falls" "strike hint: the vanquish" "out of phase, the Keeper"; do echo "### $pat"; grep -n -B6 -A8 "$pat" /tmp/diag1546-110.txt; done
echo "=== strike/foxvision section lines #110 ==="
grep -n -E "strike|fox vision|Keeper|Shadow|vanquish" /tmp/diag1546-110.txt
echo "=== same sections #107 #108 #109 ==="
for BN in 107 108 109; do echo "--- #$BN ---"; grep -E "strike hint|fox vision" /tmp/diag1546-$BN.txt; done
python3 - <<'PY'
import re
def names(bn):
    s=set(); ok=0; fail=0
    for line in open(f'/tmp/diag1546-{bn}.txt',errors='replace'):
        m=re.match(r'\s*(ok|FAIL)\s+(.*?)\s*$', line)
        if m:
            s.add(m.group(2).strip())
            if m.group(1)=='ok': ok+=1
            else: fail+=1
    return s,ok,fail
sets={}
for bn in (107,108,109,110):
    s,o,f=names(bn); sets[bn]=s; print(f"#{bn} names={len(s)} ok={o} fail={f}")
for a,b in ((107,110),(108,110),(109,110),(107,108),(108,109)):
    print(f"diff {a}<->{b}: only-{a}={sorted(sets[a]-sets[b])} only-{b}={sorted(sets[b]-sets[a])}")
PY
echo "=== normalized diff line counts (timestamps/tree/port/build stripped) ==="
norm() { sed -E 's/[0-9]{2}:[0-9]{2}:[0-9]{2}(\.[0-9]+)?//g; s/demo10[01]/demoXXX/g; s/959[0-9]/PORT/g; s/#1(07|08|09|10)/#BN/g; s/build (107|108|109|110)/build BN/g' /tmp/diag1546-$1.txt; }
for pair in "107 110" "108 110" "109 110"; do set -- $pair; echo "diff $1 vs $2 lines=$(diff <(norm $1) <(norm $2) | wc -l)"; diff <(norm $1) <(norm $2) | head -60; done
echo "=== DONE ==="
