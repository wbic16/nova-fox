#!/bin/bash
set +e
cd ~/nf-repo || exit 1
git fetch origin exo 2>&1; echo "fetch_exit=$?"
HEAD=$(git rev-parse HEAD)
echo "head=$HEAD"
if [ "$HEAD" != "a2534458aba858d91873594c7a94fb23b1ae6de2" ]; then echo "HEAD_MOVED_ABORT"; exit 2; fi
if [ -n "$(git status --porcelain -- builds/demo77)" ]; then echo "DEMO77_DIRTY_ABORT"; git status --porcelain -- builds/demo77; exit 2; fi
if [ -e builds/demo78 ]; then echo "DEMO78_EXISTS_ABORT"; exit 2; fi
cp -a builds/demo77 builds/demo78 || { echo "CP_FAIL"; exit 2; }
echo "copied demo77 -> demo78"
cd builds/demo78 || exit 1
python3 - <<'PYEOF'
import sys
p = "cdp_test3.mjs"
s = open(p, encoding="utf-8").read()

old1 = """  await evalJs(`(() => {
    const a = { x: 8.5, z: 8.5 };
    const m = NOVA_FOX3.sub.monsters.find(
      (m) => m.alive && m.kind === "surface" && m.realmId === "nova" &&
        Math.hypot(m.gx * 2 + 1 - a.x, m.gy * 2 + 1 - a.z) > 18);
    if (m) NOVA_FOX3.teleportTo(m.gx * 2 + 1, m.gy * 2 + 1);
    return !!m;
  })()`);"""
new1 = """  // #24 hardening: capture the dwell monster's identity BEFORE the
  // HP wait, so the drop (and the noise it sounds) can be attributed
  // to this exact contact in the leg's evidence below.
  const dwellMonster = await evalJs(`(() => {
    const a = { x: 8.5, z: 8.5 };
    const m = NOVA_FOX3.sub.monsters.find(
      (m) => m.alive && m.kind === "surface" && m.realmId === "nova" &&
        Math.hypot(m.gx * 2 + 1 - a.x, m.gy * 2 + 1 - a.z) > 18);
    if (m) NOVA_FOX3.teleportTo(m.gx * 2 + 1, m.gy * 2 + 1);
    return m ? { kind: m.kind, id: m.id, gx: m.gx, gy: m.gy } : null;
  })()`);"""
if s.count(old1) != 1:
    print("ANCHOR1_FAIL count=%d" % s.count(old1)); sys.exit(3)
s = s.replace(old1, new1)

old2 = """  const ctxAtHit = await evalJs("NOVA_FOX3.audioState().ctx");
  console.log("  .. fight #24: audio ctx at the hit:", ctxAtHit);
  check("the landed hit sounds the contact noise, not a voice (feedback #24)",
    (await evalJs("NOVA_FOX3.sfxStats().contactNoises")) > noisesBefore,
    `ctx=${ctxAtHit} noises ${noisesBefore} -> ${await evalJs("NOVA_FOX3.sfxStats().contactNoises")}`);"""
new2 = """  const ctxAtHit = await evalJs("NOVA_FOX3.audioState().ctx");
  console.log("  .. fight #24: audio ctx at the hit:", ctxAtHit);
  console.log("  .. fight #24: damage source: dwell contact with",
    dwellMonster ? `${dwellMonster.kind} #${dwellMonster.id} at (${dwellMonster.gx}, ${dwellMonster.gy})` : "no surface monster found",
    "ctx:", ctxAtHit);
  // #24 hardening: POLL the counter with waitFor, symmetric with the
  // HP drop above — the drop is learned on waitFor's 250 ms poll and
  // the game sounds the noise in the same contact pass, so a single
  // snapshot races the increment (the Jenkins #54 noises 0 -> 0
  // flake). Bounded at 10 s, well inside the leg's 30 s window.
  const noiseLanded = await waitFor(
    "NOVA_FOX3.sfxStats().contactNoises > " + noisesBefore, 10000, "contact noise");
  // One value, tested and reported: sampled once, after the wait.
  const noisesAfter = await evalJs("NOVA_FOX3.sfxStats().contactNoises");
  check("the landed hit sounds the contact noise, not a voice (feedback #24)",
    noiseLanded && noisesAfter > noisesBefore,
    `ctx=${ctxAtHit} src=${dwellMonster ? dwellMonster.kind + "#" + dwellMonster.id : "none"} noises ${noisesBefore} -> ${noisesAfter}`);"""
if s.count(old2) != 1:
    print("ANCHOR2_FAIL count=%d" % s.count(old2)); sys.exit(3)
s = s.replace(old2, new2)

open(p, "w", encoding="utf-8").write(s)
print("EDIT_OK")
PYEOF
echo "edit_exit=$?"
node --check cdp_test3.mjs; echo "node_check_exit=$?"
echo "--- edited leg (grep context) ---"
grep -n "dwellMonster\|noiseLanded\|noisesAfter" cdp_test3.mjs
echo "--- unit suite ---"
node test3.mjs > /tmp/demo78-unit.log 2>&1; echo "unit_exit=$?"
tail -5 /tmp/demo78-unit.log
grep -E "passed|failed" /tmp/demo78-unit.log | tail -3
cd ~/nf-repo
echo "--- invariants ---"
diff -rq builds/demo77 builds/demo78; echo "diff_exit=$?"
sha256sum builds/demo77/index.html builds/demo78/index.html
grep -o "NF_SHIP_EE:[0-9]*" builds/demo78/index.html | sort | uniq -c
echo "=== BUILD DONE ==="
