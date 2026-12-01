#!/usr/bin/env python3
"""patch_roster_test — the roster-law pin (a state seats nobody)
for the MP-1 area tree's test3.mjs, added when the two-client
probe showed a household fox from another realm haunting the
room roster. Fail-closed."""
import sys

p = sys.argv[1]
s = open(p, encoding="utf-8").read()
CHECKS = '''
// ---------- MP-1 roster law: a state seats nobody --
{
  const R2 = mpNewRoster();
  mpRosterApply(R2, { t: "s", id: "elsewhere", seq: 1,
    p: [1, 2, 3], h: 0, a: "" }, "me", 1000);
  check("mp: a state from a fox outside the room does not seat it",
    R2.size === 0);
  mpRosterApply(R2, { t: "join", id: "roommate", name: "R" }, "me", 1100);
  mpRosterApply(R2, { t: "s", id: "roommate", seq: 1,
    p: [4, 5, 6], h: 0, a: "" }, "me", 1200);
  check("mp: a roommate's state still lands on its seat",
    R2.size === 1 && R2.get("roommate").samples.length === 1);
}

'''
anchor = 'console.log(`\\n${pass} passed, ${fail} failed`);'
assert s.count(anchor) == 1
if "a state from a fox outside the room" in s:
    print("already installed")
    sys.exit(0)
s = s.replace(anchor, CHECKS + "\n" + anchor)
open(p, "w").write(s)
print("test3.mjs patched: roster-law pin installed")
