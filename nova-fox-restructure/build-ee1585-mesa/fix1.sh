#!/bin/bash
set +e
cd ~/nf-repo/builds/demo116 || exit 9
python3 - <<'PYEOF'
import pathlib
p = pathlib.Path("test3.mjs"); s = p.read_text()
# 1) stale spit-ternary pins (bloom/reach/pale/pillar sections) -> extended string
old = 'const range = m.kind === "guardian" ? 12 : (m.kind === "husk" || m.kind === "withe" || m.kind === "reach") ? 9 : 11;'
new = 'const range = m.kind === "guardian" ? 12 : (m.kind === "husk" || m.kind === "withe" || m.kind === "reach" || m.kind === "mesa") ? 9 : 11;'
assert s.count(old) == 4, s.count(old)
s = s.replace(old, new)
# labels naming the range-9 set in those sections
for o, n in [
  ("range 9 was husk+withe's at EE 1507 and THE REACH joined it at EE 1516 by design; the bloom's spit stays the standard 11",
   "range 9 was husk+withe's at EE 1507, THE REACH joined it at EE 1516 and THE MESA at EE 1585 by design; the bloom's spit stays the standard 11"),
  ('check("reach: the spit-range ternary IS extended on the withe precedent — range 9 is husk+withe+reach\'s"',
   'check("reach: the spit-range ternary IS extended on the withe precedent — range 9 is husk+withe+reach\'s (THE MESA joined it at EE 1585)"'),
  ("range 9 stays husk+withe+reach's; the pale's spit is the standard 11",
   "range 9 stays husk+withe+reach+mesa's; the pale's spit is the standard 11"),
  ("range 9 stays husk+withe+reach's; the pillar's spit is the standard 11",
   "range 9 stays husk+withe+reach+mesa's; the pillar's spit is the standard 11"),
]:
    assert s.count(o) == 1, (o[:60], s.count(o))
    s = s.replace(o, n)
# 2) mesa live-scroll checks: realm seed is "logos-prime", not "logos"
o1 = 'mesaRises("logos", Math.floor(m.gx / LIFE_N), Math.floor(m.gy / LIFE_N))'
assert s.count(o1) == 2, s.count(o1)
s = s.replace(o1, 'mesaRises("logos-prime", Math.floor(m.gx / LIFE_N), Math.floor(m.gy / LIFE_N))')
o2 = 'braceholdRises("logos", Math.floor(m.gx / LIFE_N), Math.floor(m.gy / LIFE_N))'
assert s.count(o2) == 1, s.count(o2)
s = s.replace(o2, 'braceholdRises("logos-prime", Math.floor(m.gx / LIFE_N), Math.floor(m.gy / LIFE_N))')
p.write_text(s)
print("fix ok")
PYEOF
echo "fix_exit=$?"
node --check test3.mjs && echo check_test_ok
node test3.mjs > /tmp/unit116b.log 2>&1; echo "unit_exit=$?"
grep -E "^[0-9]+ passed" /tmp/unit116b.log; grep "FAIL" /tmp/unit116b.log | head
