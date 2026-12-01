#!/bin/bash
set +e
echo "=== BUILD EE1559 demo107 START ==="
echo "now=$(date -Is) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-repo || exit 1
echo "head_before=$(git rev-parse HEAD)"
if [ -e builds/demo107 ]; then echo "STOP demo107 already exists"; exit 1; fi
cp -a builds/demo105 builds/demo107; echo "cp_exit=$?"
ls -d builds/demo107
python3 - <<'PYEOF'
import sys
p = "builds/demo107/cdp_test3.mjs"
s = open(p, encoding="utf-8").read()
def rep(old, new, label):
    global s
    c = s.count(old)
    print(f"{label}: occurrences={c}")
    if c != 1:
        print(f"STOP: {label} expected exactly 1 occurrence")
        sys.exit(1)
    s = s.replace(old, new)
# (1) narration 25 -> 27 + BEAT-wash/BEAT-sandmelt ready conjunct
rep(
  'check("narration is embedded: all 25 Joy beats ready (demo22 \u2014 N-03 in both schemes, none for the silent beats)",\n    await evalJs("Object.keys(NOVA_FOX3.narration.manifest()).length") === 25 &&\n    await evalJs("NOVA_FOX3.narration.ready(\'N-01\') && NOVA_FOX3.narration.ready(\'BEAT-quest\')") &&',
  'check("narration is embedded: all 27 Joy beats ready (demo22 \u2014 N-03 in both schemes, none for the silent beats)",\n    await evalJs("Object.keys(NOVA_FOX3.narration.manifest()).length") === 27 &&\n    await evalJs("NOVA_FOX3.narration.ready(\'N-01\') && NOVA_FOX3.narration.ready(\'BEAT-quest\') && NOVA_FOX3.narration.ready(\'BEAT-wash\') && NOVA_FOX3.narration.ready(\'BEAT-sandmelt\')") &&',
  "edit1-narration")
# (2) beyond-range fox vision: single-evaluate phase pin + detail
rep(
  '  check("fox vision: a familiar beyond subspace range stays dark",\n    await evalJs(`NOVA_FOX3.familiarSeen(${farId})`) === false);',
  '  // EE1559 (EE1558 diagnosis S3/S6): the same single-evaluate pin as\n  // the out-of-phase leg above (EE1550/EE1551 idiom). This leg was\n  // left unpinned: spawn in one evaluate, read in the next, so a\n  // 650 ms subspace tick in the gap could rotate a born phase-2\n  // monster to phase 0 and make it seen. Pin m.phase = 1 inside the\n  // reading evaluate (find -> pin -> read, one synchronous\n  // evaluate, so no tick can interleave). The assertion itself is\n  // unchanged: familiarSeen(farId) must still be false. The detail\n  // string records phase/engaged/monsterVisible/familiarSeen (and\n  // visionReveals derived as fam && !vis) so any recurrence is\n  // self-diagnosing.\n  const farDiag = await evalJs(`(() => { const m = NOVA_FOX3.sub.monsters.find((x) => x.id === ${farId}); if (!m) return { missing: true, pass: false }; m.phase = 1; const vis = NOVA_FOX3.sub.monsterVisible(m); const fam = NOVA_FOX3.familiarSeen(${farId}); return { phase: m.phase, engaged: m.engaged, vis, fam, visionReveals: fam && !vis, pass: fam === false }; })()`);\n  check("fox vision: a familiar beyond subspace range stays dark",\n    farDiag.pass === true,\n    `phase=${farDiag.phase} engaged=${farDiag.engaged} monsterVisible=${farDiag.vis} familiarSeen=${farDiag.fam} visionReveals=${farDiag.visionReveals}`);',
  "edit2-foxvision")
# (3) slope probe: assertion unchanged, failure detail + fox snapshot
rep(
  '    check("console: slope probe crosses on a standable rise (the carve)",\n      /PASS\\s+crossed/.test(slopeOut),\n      slopeOut.trim());',
  '    // EE1559 (EE1558 diagnosis S4): assertion unchanged; the\n    // failure detail now also carries a fox snapshot taken at\n    // failure time (pos / health / dead, plus velY/onGround as the\n    // fall window) so a mid-probe death is self-diagnosing instead\n    // of an un-instrumented transcript. No dead-cause field is\n    // exposed on NOVA_FOX3.state (hurtPlayer records none), so the\n    // snapshot records the available window and whether the probe\n    // itself reported the went-down line.\n    const slopeSnap = await evalJs(`(() => { const st = NOVA_FOX3.state; return { x: +st.pos.x.toFixed(2), y: +st.pos.y.toFixed(2), z: +st.pos.z.toFixed(2), hp: st.hp, maxHp: st.maxHp, dead: !!st.dead, velY: +st.vel.y.toFixed(2), onGround: !!st.onGround, realm: st.realm }; })()`);\n    check("console: slope probe crosses on a standable rise (the carve)",\n      /PASS\\s+crossed/.test(slopeOut),\n      slopeOut.trim() + ` | foxSnap pos=${slopeSnap.x},${slopeSnap.y},${slopeSnap.z} hp=${slopeSnap.hp}/${slopeSnap.maxHp} dead=${slopeSnap.dead} velY=${slopeSnap.velY} onGround=${slopeSnap.onGround} realm=${slopeSnap.realm} wentDown=${slopeOut.includes("went down mid-probe")}`);',
  "edit3-slope")
open(p, "w", encoding="utf-8").write(s)
print("ALL THREE EDITS APPLIED")
PYEOF
echo "python_exit=$?"
echo "=== BUILD SCRIPT DONE (edits only) ==="
