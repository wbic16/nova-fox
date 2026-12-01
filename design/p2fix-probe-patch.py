#!/usr/bin/env python3
"""Probe settle-window revision (fix-verification only) — anchored,
fail-closed edits to the demo50 tree's probe-p2.mjs copy.
Assertions are NOT touched: three settle windows widen."""
from pathlib import Path

P = Path("/home/wbic16/nf-env/areas/p2fix/builds/demo50/probe-p2.mjs")

def patch(old, new, count=1):
    text = P.read_text(encoding="utf-8")
    n = text.count(old)
    assert n == count, f"anchor found {n}x, expected {count}x:\n{old[:80]}"
    P.write_text(text.replace(old, new), encoding="utf-8")
    print("patched")

# A — header note (5).
patch(
"""// carry"); its failure is the defect's signature, recorded in
// P2-PRODUCER-REPORT.md (EE 1101).
""",
"""// carry"); its failure is the defect's signature, recorded in
// P2-PRODUCER-REPORT.md (EE 1101).
// (5) FIX VERIFICATION (this tree only — the chiselYield fix):
// the defect above is FIXED in this tree, so no leg is expected
// to fail. Three settle windows widen; every assertion stands
// exactly as written. The pack baseline is read until two
// consecutive reads agree (the economy record's landing can lag
// the boot under load, and a baseline read mid-landing poisons
// every delta after it — fix-probe builds #1/#2). The A2 reopen
// poll runs 90 s (same landing, slower profile). And the
// carve-back waits until the placed block actually stands in
// A2's own chunk view before its single stroke: a stroke fired
// before the chunk builds passes the placed cell by and breaks
// the ground under it — the control run on the UNFIXED tree
// (build #9) showed that failure alongside the defect's own,
// and fix-probe build #2 showed it here.
""")

# B — A baseline settles.
patch(
"""  const packStart = (await A.evalJs("NOVA_FOX3.digState()")).materials;
""",
"""  // The baseline settles before it is recorded (header point
  // 5): poll until two consecutive reads agree, max 45 s.
  let packStart = null;
  {
    let prev = null;
    const t0 = Date.now();
    while (Date.now() - t0 < 45000) {
      const m = (await A.evalJs("NOVA_FOX3.digState()")).materials;
      if (prev !== null && mapsEqual(m, prev)) { packStart = m; break; }
      prev = m;
      await sleep(1000);
    }
    if (packStart === null) packStart = prev || {};
  }
""")

# C — A2 reopen poll window 20 s -> 90 s (comment + loop bound).
patch(
"""  // The pack read settles: poll until it matches the expectation or
  // 20 s pass, logging the first and last packs seen, so a late
""",
"""  // The pack read settles: poll until it matches the expectation or
  // 90 s pass, logging the first and last packs seen, so a late
""")
patch(
"""    const t0 = Date.now();
    while (Date.now() - t0 < 20000) {
      try {
        const m = (await A2.evalJs("NOVA_FOX3.digState()")).materials;
""",
"""    const t0 = Date.now();
    while (Date.now() - t0 < 90000) {
      try {
        const m = (await A2.evalJs("NOVA_FOX3.digState()")).materials;
""")

# D — carve-back readiness: the placed block must stand in A2's view.
patch(
"""  await A2.evalJs(aimDown(PLACE_X + 0.5, hP + 3.4, RANGE_Z + 0.5));
  await A2.key("c", "KeyC");
""",
"""  // The stroke fires only once the placed block stands in THIS
  // client's chunk view (header point 5): two consecutive reads
  // of the placed type, 1 s apart, max 90 s.
  {
    const t0 = Date.now();
    let seen = 0;
    while (Date.now() - t0 < 90000) {
      const cell = await A2.evalJs(`NOVA_FOX3.geoBlockAt('ashfall', ${PLACE_X}, ${hP + 1}, ${RANGE_Z})`);
      if (cell === PT) { if (++seen >= 2) break; } else seen = 0;
      await sleep(1000);
    }
    console.log(`  .. A2 carve-back readiness: placed block standing=${seen >= 2}`);
  }
  await A2.evalJs(aimDown(PLACE_X + 0.5, hP + 3.4, RANGE_Z + 0.5));
  await A2.key("c", "KeyC");
""")
print("probe settle revision applied")
