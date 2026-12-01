#!/usr/bin/env python3
# P-3 patch: unit pins — test3.mjs (demo42 lineage).
import sys

path = sys.argv[1]
src = open(path, encoding="utf-8").read()

def rep(old, new, count=1):
    global src
    n = src.count(old)
    if n != count:
        raise SystemExit(f"ANCHOR FAIL ({n}x, want {count}): {old[:80]!r}")
    src = src.replace(old, new)

rep(
"""  AGGRO_TICKS, TRAVERSAL_GROWTH_FLOOR, TRAVERSAL_CELLS,""",
"""  AGGRO_TICKS, TRAVERSAL_GROWTH_FLOOR, TRAVERSAL_CELLS,
  SEARCH_TICKS, PACK_SHARE_CELLS, RISE_MIN_CELLS, REALM_SURFACE_CAP,""")

PINS = r"""
// --- EE 1088 (P-3): monsters, second pass --------------------------------------
// Behavior only: the pack paths over the world AS EDITED, remembers
// the fox's last known place and searches it, and the realm's spawns
// keep their hygiene. No stat moves — hp and damage stand as shipped.
{
  console.log("\n== EE 1088 (P-3): monsters — edited ground, pack memory, hygiene ==");
  check("P-3: stats stand as shipped (surface 2, wisp 2, guardian 6)",
    (() => {
      const s = new Subspace();
      return s.spawnMonster("nova", 5, 5, "surface").hp === 2 &&
        s.spawnMonster("nova", 5, 6, "wisp").hp === 2 &&
        s.spawnMonster("nova", 27, 19, "guardian").hp === 6;
    })());

  // The ground a monster reads.
  {
    const s = new Subspace();
    check("P-3: the unedited ground reads as generation",
      s.groundHeightAt("nova", 21, 21) === heightAt("nova", 21, 21) &&
      s.groundHeightAt("ashfall", 21, 21) === heightAt("ashfall", 21, 21));
    const bx = 21, bz = 21, h = heightAt("nova", bx, bz);
    let carved = true;
    for (let y = h; y > h - 5; y--) {
      if (!s.chiselBlock("nova", bx, y, bz).ok) carved = false;
    }
    check("P-3: a carve lowers the ground a monster reads",
      carved && s.groundHeightAt("nova", bx, bz) === h - 5,
      `ground=${s.groundHeightAt("nova", bx, bz)} h=${h}`);
    const s2 = new Subspace();
    for (let y = h + 1; y <= h + 4; y++) s2.setOverride("nova", bx, y, bz, BLOCK.STONE);
    check("P-3: placed blocks raise the ground a monster reads",
      s2.groundHeightAt("nova", bx, bz) === h + 4,
      `ground=${s2.groundHeightAt("nova", bx, bz)} h=${h}`);
    // P-1's layer, composed: the geometry record under the overrides,
    // exactly genChunk's order — installed by hand in P-1's resolved
    // shape (realm -> Map "x,y,z" -> block).
    const s3 = new Subspace();
    const gx81 = 81, gz81 = 81, h81 = heightAt("nova", gx81, gz81);
    s3.geo = new Map([["nova", new Map([[`${gx81},${h81},${gz81}`, BLOCK.AIR]])]]);
    check("P-3: the geometry record is read (a recorded carve lowers the ground)",
      s3.groundHeightAt("nova", gx81, gz81) === h81 - 1,
      `ground=${s3.groundHeightAt("nova", gx81, gz81)} h=${h81}`);
    s3.setOverride("nova", gx81, h81, gz81, BLOCK.STONE);
    check("P-3: a local override stands over the record (genChunk's order)",
      s3.groundHeightAt("nova", gx81, gz81) === h81);
  }

  // Pathing over edited ground: find a level run in the Rolling
  // Plains (plain: base 12, amp ~1.8 — the realm is nearly flat).
  const findRun = (s) => {
    for (let gy = 30; gy < 90; gy++) {
      for (let gx = 30; gx < 84; gx++) {
        const h = s.groundHeightAt("plain", gx * 2 + 1, gy * 2 + 1);
        if (h < 9) continue;
        let ok = true;
        for (let k = 0; k < 7 && ok; k++) {
          if (s.groundHeightAt("plain", (gx + k) * 2 + 1, gy * 2 + 1) !== h) ok = false;
        }
        for (const dz of [-1, 1]) {
          const ht = s.groundHeightAt("plain", (gx + 2) * 2 + 1, (gy + dz) * 2 + 1);
          if (Math.abs(ht - h) > 1) ok = false;
        }
        if (ok) return { gx, gy, h };
      }
    }
    return null;
  };
  const carveCell = (s, realm, cgx, cgy, depth) => {
    const bx = cgx * 2 + 1, bz = cgy * 2 + 1;
    const top = s.groundHeightAt(realm, bx, bz);
    let okAll = true;
    for (let y = top; y > top - depth; y--) {
      if (!s.chiselBlock(realm, bx, y, bz).ok) okAll = false;
    }
    return okAll;
  };
  {
    const s = new Subspace();
    const run = findRun(s);
    check("P-3: found a level run in the plains", !!run);
    if (run) {
      const { gx, gy } = run;
      const m = s.spawnMonster("plain", gx, gy, "surface");
      m.role = "hunter";
      let dug = true;
      for (const dz of [-1, 0, 1]) {
        if (!carveCell(s, "plain", gx + 2, gy + dz, 6)) dug = false;
      }
      check("P-3: the trench is dug (three cells, six deep)", dug);
      const player = { realmId: "plain", bx: (gx + 6) * 2 + 1, bz: gy * 2 + 1 };
      for (let i = 0; i < 12; i++) s.tick(player);
      check("P-3: a dug trench stops a pursuing monster",
        m.gx === gx + 1, `gx=${m.gx} want=${gx + 1}`);
      // Bridge it: fill the middle trench cell back to its own top.
      const bx = (gx + 2) * 2 + 1, bz = gy * 2 + 1;
      const top = heightAt("plain", bx, bz);
      for (let y = top - 6; y <= top; y++) s.setOverride("plain", bx, y, bz, BLOCK.STONE);
      check("P-3: the bridged cell reads as ground again",
        s.groundHeightAt("plain", bx, bz) === top);
      for (let i = 0; i < 16 && m.gx < gx + 3; i++) s.tick(player);
      check("P-3: a placed bridge admits the pack again",
        m.gx >= gx + 3, `gx=${m.gx}`);
    }
  }
  {
    // A single dug pit on the direct row is a trap the same way.
    const s = new Subspace();
    const run = findRun(s);
    check("P-3: found a level run for the pit", !!run);
    if (run) {
      const { gx, gy } = run;
      const m = s.spawnMonster("plain", gx, gy, "surface");
      m.role = "hunter";
      carveCell(s, "plain", gx + 2, gy, 5);
      const player = { realmId: "plain", bx: (gx + 6) * 2 + 1, bz: gy * 2 + 1 };
      for (let i = 0; i < 10; i++) s.tick(player);
      check("P-3: a dug pit traps the direct pursuit",
        m.gx === gx + 1, `gx=${m.gx} want=${gx + 1}`);
    }
  }

  // Pack memory: contact is shared; losing the fox starts a search.
  {
    const s = new Subspace();
    s.getScroll("nova", 0, 0); s.getScroll("nova", 1, 0);
    s.monsters.length = 0;
    const m2 = s.spawnMonster("nova", 11, 10, "surface"); // 49 cells out: no contact of its own
    const m1 = s.spawnMonster("nova", 19, 10, "surface"); // 41 cells out: contact
    m1.role = "hunter"; m2.role = "hunter";
    s.tick({ realmId: "nova", bx: 121, bz: 21 }); // the fox at cell (60, 10)
    check("P-3: contact writes the hunter's last known place",
      m1.mode === "hunt" && m1.lastKnown && m1.lastKnown.x === 60 && m1.lastKnown.y === 10,
      `mode=${m1.mode} lk=${JSON.stringify(m1.lastKnown)}`);
    check("P-3: the pack is told — a packmate beyond the sphere shares the place",
      m2.mode === "hunt" && m2.lastKnown && m2.lastKnown.x === 60,
      `mode=${m2.mode} lk=${JSON.stringify(m2.lastKnown)}`);
    const far = { realmId: "nova", bx: 401, bz: 21 }; // the fox at cell (200, 10): gone
    s.tick(far);
    check("P-3: a lost pack searches the last known place",
      m1.mode === "search" && m2.mode === "search" &&
      s.wal.some((w) => w.op === "search"),
      `m1=${m1.mode} m2=${m2.mode}`);
    for (let i = 0; i < SEARCH_TICKS + 60; i++) s.tick(far);
    check("P-3: the search gives up — memory clears, the dispersal is written",
      m1.mode === null && m1.lastKnown === null &&
      s.wal.some((w) => w.op === "give-up"),
      `mode=${m1.mode}`);
    for (let i = 0; i < 200; i++) s.tick(far);
    check("P-3: after giving up, the thing walks home to where it rose",
      m1.gx === m1.hx && m1.gy === m1.hy, `at=${m1.gx},${m1.gy} home=${m1.hx},${m1.hy}`);
  }

  // Hygiene: rises land beyond sight; the realm's bound caps them.
  {
    const s = new Subspace();
    for (let sy = 0; sy < 3; sy++) for (let sx = 0; sx < 3; sx++) s.getScroll("nova", sx, sy);
    s.monsters.length = 0;
    const near = { realmId: "nova", bx: 25, bz: 25 }; // the fox at cell (12, 12)
    let risen = null, walBefore = 0;
    for (let i = 0; i < 600 && !risen; i++) {
      walBefore = s.wal.length;
      const idsBefore = new Set(s.monsters.map((m) => m.id));
      s.tick(near);
      const rose = s.wal.slice(walBefore).some((w) => w.op === "rise");
      if (rose) risen = s.monsters.find((m) => !idsBefore.has(m.id)) || null;
    }
    check("P-3: a rise lands beyond the farthest sight (34–44 cells)",
      !!risen && (() => {
        const d = Math.hypot(risen.gx - 12, risen.gy - 12);
        return d >= RISE_MIN_CELLS - 1 && d <= 45;
      })(),
      risen ? `at=${risen.gx},${risen.gy}` : "no rise in 600 ticks");
    const s2 = new Subspace();
    s2.getScroll("nova", 0, 0);
    s2.monsters.length = 0;
    for (let i = 0; i < REALM_SURFACE_CAP; i++) {
      const mm = s2.spawnMonster("nova", 200, 200, "surface");
      mm.engaged = true; // engaged things never sink (EE 995) — the realm stays full
    }
    for (let i = 0; i < 400; i++) s2.tick(near);
    check("P-3: the realm's standing bound caps the rise (no accumulation)",
      !s2.wal.some((w) => w.op === "rise") && s2.monsters.length === REALM_SURFACE_CAP,
      `monsters=${s2.monsters.length}`);
  }
}

"""

rep(
"""// --- EE 1034: the flight gate ------------------------------------------------""",
PINS + """// --- EE 1034: the flight gate ------------------------------------------------""")

open(path, "w", encoding="utf-8").write(src)
print("test3.mjs patched OK")
