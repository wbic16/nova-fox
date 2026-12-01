#!/bin/bash
set -u
cd ~/nf-build-ee1747/builds/demo171
python3 - <<'PY'
import pathlib
w = pathlib.Path("world.js"); s = w.read_text()
old = """  _guardianBodyClearAt(m, px, py) {
    if (m.realmId !== DUNGEON.realm) return true;
    const H = GUARDIAN_BODY_HALF_BLOCKS;
    const cx = px * 2 + 1.5, cz = py * 2 + 1.5;"""
new = """  _guardianBodyClearAt(m, px, py) {
    if (m.realmId !== DUNGEON.realm) return true;
    const H = GUARDIAN_BODY_HALF_BLOCKS;
    // The body is centred on the cell's representative block point
    // (bx = px*2+1 — the same point _monsterPassable has always
    // named for a cell), NOT on the view's mesh anchor
    // (monsterWorldPos places the mesh group at that block's
    // centre, +0.5). Centring on the mesh anchor would make the
    // guardian's own post row impassable past the (60,40) pillar
    // corner and rewrite the shipped fight (F-GAME-41/51 rush
    // travel, F-GAME-61's proxy) — the fixture bars wall ENTRY,
    // and the representative-point box refuses every pillar,
    // pedestal and wall cell while keeping the shipped reach.
    const cx = px * 2 + 1, cz = py * 2 + 1;"""
assert s.count(old) == 1; s = s.replace(old, new)
old2 = """// about the mesh centre (px*2+1.5,
// py*2+1.5). Before this constant the guardian was a point: its"""
new2 = """// about the cell's representative block point (px*2+1,
// py*2+1 — see _guardianBodyClearAt for the centre convention).
// Before this constant the guardian was a point: its"""
assert s.count(old2) == 1; s = s.replace(old2, new2)
w.write_text(s)
t = pathlib.Path("test3.mjs"); u = t.read_text()
oldt = """  // BODY BOX — centre at the shipped mesh position (px*2+1.5,
  // py*2+1.5), half-extent GUARDIAN_BODY_HALF_BLOCKS — never overlaps"""
newt = """  // BODY BOX — centre at the cell's representative block point
  // (px*2+1, py*2+1, _monsterPassable's own convention),
  // half-extent GUARDIAN_BODY_HALF_BLOCKS — never overlaps"""
assert u.count(oldt) == 1; u = u.replace(oldt, newt)
oldh = "      const cx = m.px * 2 + 1.5, cz = m.py * 2 + 1.5;"
newh = "      const cx = m.px * 2 + 1, cz = m.py * 2 + 1;"
assert u.count(oldh) == 1; u = u.replace(oldh, newh)
t.write_text(u)
print("centre convention switched to representative block point")
PY
node --check world.js && echo "world syntax OK"
node --check test3.mjs && echo "test syntax OK"
python3 build3.py > /tmp/build-fix2.log 2>&1; echo "build_exit=$?"
python3 build3.py --lite > /tmp/build-lite-fix2.log 2>&1; echo "build_lite_exit=$?"
grep -o "NF_SHIP_EE:[0-9]*" index.html | sort | uniq -c
node test3.mjs > /tmp/unit-fixed2.log 2>&1; echo "unit_exit=$?"
tail -2 /tmp/unit-fixed2.log
grep -n "FAIL" /tmp/unit-fixed2.log | head -20
grep -c "ok  fgame114" /tmp/unit-fixed2.log
