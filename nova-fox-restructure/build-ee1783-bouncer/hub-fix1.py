#!/usr/bin/env python3
import pathlib
base = pathlib.Path.home() / "nf-build-ee1783/builds/demo177"

g = base / "game3.js"
s = g.read_text()
def repg(old, new, count=1):
    global s
    n = s.count(old)
    assert n == count, f"game count {n} != {count} for: {old[:80]!r}"
    s = s.replace(old, new)
# revert the dispatch-line change (a whistler pin asserts it verbatim)
repg('''      if (m.kind !== "flicker" && m.kind !== "bouncer") cuteMotion(m, mesh, now, dt); // EE 1023 (item 3): charm, when nothing is wrong — THE WHISTLER is exempt: no charm motion, his stillness is the point (F-GAME-90) — THE BOUNCER is exempt too: his motion is the bounce itself, and a charm hop would double it''',
     '''      if (m.kind !== "flicker") cuteMotion(m, mesh, now, dt); // EE 1023 (item 3): charm, when nothing is wrong — THE WHISTLER is exempt: no charm motion, his stillness is the point (F-GAME-90)''')
# exempt the bouncer inside cuteMotion instead — the pillar idiom
repg('''  if (m.kind === "pillar") return; // THE LONG-EARS (F-GAME-90 slice 4): no charm motion — his body is pillar-still; only the ears and the eyes move''',
     '''  if (m.kind === "pillar") return; // THE LONG-EARS (F-GAME-90 slice 4): no charm motion — his body is pillar-still; only the ears and the eyes move
  if (m.kind === "bouncer") return; // THE BOUNCER (F-GAME-90 §4 item 4): no charm motion — his motion is the bounce itself (syncBouncer), and a charm hop or twirl would double it''')
g.write_text(s)
print("game3 fix OK")

t = base / "test3.mjs"
s = t.read_text()
def rept(old, new, count=1):
    global s
    n = s.count(old)
    assert n == count, f"test count {n} != {count} for: {old[:80]!r}"
    s = s.replace(old, new)
# mesh-only pin: bound the measures block by searching the end marker FROM the block start
rept('''    const bEnd = worldSrc.indexOf("THE BRACEHOLD: its own pace");''',
     '''    const bEnd = worldSrc.indexOf("THE BRACEHOLD: its own pace", bStart);''')
# mesh pin: anchor the branch slice on its distinctive comment, not the generic kind test
rept('''    gameSrc.includes('if (kind === "bouncer")') &&
    gameSrc.includes("for (let i = 0; i < BOUNCER_STRIPE_COUNT; i++)") &&
    gameSrc.includes("bouncerStripeOffsetAt(i, 0)") &&
    gameSrc.includes("g.userData.bouncerStripes") && gameSrc.includes("g.userData.bouncerTail") &&
    gameSrc.includes("THREE.TorusGeometry") &&
    !gameSrc.slice(gameSrc.indexOf('if (kind === "bouncer")'), gameSrc.indexOf("g.userData.mats = mats")).includes("THREE.PointLight"));''',
     '''    gameSrc.includes('if (kind === "bouncer") {\\n    // THE BOUNCER (F-GAME-90 §4 item 4, EE 1782): a NEW KIND') &&
    gameSrc.includes("for (let i = 0; i < BOUNCER_STRIPE_COUNT; i++)") &&
    gameSrc.includes("bouncerStripeOffsetAt(i, 0)") &&
    gameSrc.includes("g.userData.bouncerStripes") && gameSrc.includes("g.userData.bouncerTail") &&
    gameSrc.includes("THREE.TorusGeometry") &&
    !gameSrc.slice(gameSrc.indexOf("spring-hindquartered figure"), gameSrc.indexOf("g.userData.mats = mats")).includes("THREE.PointLight"));''')
t.write_text(s)
print("test fix OK")
