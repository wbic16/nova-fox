#!/bin/bash
set +e
cd ~/nf-repo/builds/demo98 || exit 9
python3 - <<'PY'
import pathlib
p = pathlib.Path("test3.mjs")
t = p.read_text()
def rep(t, old, new, cnt=1):
    assert t.count(old)==cnt, f"count {t.count(old)} != {cnt} for: {old[:110]}"
    return t.replace(old,new)
# FIX 1 (design-mandated): the EE 1516 design extends the spit-range ternary
# for reach on the withe precedent, superseding the bloom section's EE 1507
# pin of the unextended ternary. The bloom's own fact is unchanged — bloom
# is NOT in the range-9 set and its spit stays the standard 11 (its
# behavioural reach checks below still pin 11-fires / 12-misses).
t = rep(t, '''  check("bloom: the spit-range ternary is NOT extended — range 9 stays husk+withe's",
    worldSrc.includes('const range = m.kind === "guardian" ? 12 : (m.kind === "husk" || m.kind === "withe") ? 9 : 11;'));''',
'''  check("bloom: the spit-range ternary names bloom nowhere — range 9 was husk+withe's at EE 1507 and THE REACH joined it at EE 1516 by design; the bloom's spit stays the standard 11",
    worldSrc.includes('const range = m.kind === "guardian" ? 12 : (m.kind === "husk" || m.kind === "withe" || m.kind === "reach") ? 9 : 11;'));''')
# FIX 2 (test-harness wording): the reach mesh comment itself says "NO
# PointLight of its own" inside the sliced window; pin the construction,
# not the word — no THREE.PointLight may be built in the branch.
t = rep(t, '''    !gameSrc.slice(gameSrc.indexOf("drawn long and low"), gameSrc.indexOf("drawn long and low") + 1400).includes("PointLight"));''',
'''    !gameSrc.slice(gameSrc.indexOf("drawn long and low"), gameSrc.indexOf("drawn long and low") + 1400).includes("THREE.PointLight"));''')
p.write_text(t)
print("test3.mjs fixes ok")
PY
echo "py_exit=$?"
node --check test3.mjs && echo "check_test3=OK"
node test3.mjs > unit.log 2>&1; echo "unit_exit=$?"
tail -3 unit.log; grep "FAIL" unit.log | head
grep "passed" unit.log | tail -1
