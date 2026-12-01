#!/bin/bash
set +e
echo "=== BUILD EE1567 demo109 START ==="
echo "now=$(date -Is) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-repo || exit 1
echo "head_before=$(git rev-parse HEAD)"
if [ -e builds/demo109 ]; then echo "STOP demo109 already exists"; exit 1; fi
cp -a builds/demo108 builds/demo109; echo "cp_exit=$?"
ls -d builds/demo109
python3 - <<'PYEOF'
import sys
p = "builds/demo109/cdp_test3.mjs"
s = open(p, encoding="utf-8").read()
def rep(old, new, label):
    global s
    c = s.count(old)
    print(f"{label}: occurrences={c}")
    if c != 1:
        print(f"STOP: {label} expected exactly 1 occurrence")
        sys.exit(1)
    s = s.replace(old, new)
# (1) narration leg L387-389: 27 -> 28 + BEAT-dance ready conjunct
rep(
  'check("narration is embedded: all 27 Joy beats ready (demo22 \u2014 N-03 in both schemes, none for the silent beats)",\n    await evalJs("Object.keys(NOVA_FOX3.narration.manifest()).length") === 27 &&\n    await evalJs("NOVA_FOX3.narration.ready(\'N-01\') && NOVA_FOX3.narration.ready(\'BEAT-quest\') && NOVA_FOX3.narration.ready(\'BEAT-wash\') && NOVA_FOX3.narration.ready(\'BEAT-sandmelt\')") &&',
  'check("narration is embedded: all 28 Joy beats ready (demo22 \u2014 N-03 in both schemes, none for the silent beats)",\n    await evalJs("Object.keys(NOVA_FOX3.narration.manifest()).length") === 28 &&\n    await evalJs("NOVA_FOX3.narration.ready(\'N-01\') && NOVA_FOX3.narration.ready(\'BEAT-quest\') && NOVA_FOX3.narration.ready(\'BEAT-wash\') && NOVA_FOX3.narration.ready(\'BEAT-sandmelt\') && NOVA_FOX3.narration.ready(\'BEAT-dance\')") &&',
  "edit1-narration")
# (2a) slope leg: pre-probe snapshot immediately before conRun("rift-slope") at L2116
rep(
  '    await evalJs("localStorage.setItem(\'nova-phox-token\', JSON.stringify(\'e2e-console-token\'))");\n    const slopeOut = await conRun("rift-slope");',
  '    await evalJs("localStorage.setItem(\'nova-phox-token\', JSON.stringify(\'e2e-console-token\'))");\n    // EE1567 (EE1566 diagnosis S6 item 2): assertion unchanged; capture a\n    // PRE-PROBE fox snapshot (same fields as slopeSnap below) immediately\n    // before the probe runs, so a recurrence records the fox\'s ENTRY hp\n    // -- the one datum the post-probe foxSnap exposed as missing.\n    // Detail-only; no assertion weakened.\n    const foxSnapBefore = await evalJs(`(() => { const st = NOVA_FOX3.state; return { x: +st.pos.x.toFixed(2), y: +st.pos.y.toFixed(2), z: +st.pos.z.toFixed(2), hp: st.hp, maxHp: st.maxHp, dead: !!st.dead, velY: +st.vel.y.toFixed(2), onGround: !!st.onGround, realm: st.realm }; })()`);\n    const slopeOut = await conRun("rift-slope");',
  "edit2a-slope-before")
# (2b) slope leg: append foxSnapBefore to the failure detail alongside foxSnap (L2144)
rep(
  'slopeOut.trim() + ` | foxSnap pos=${slopeSnap.x},${slopeSnap.y},${slopeSnap.z} hp=${slopeSnap.hp}/${slopeSnap.maxHp} dead=${slopeSnap.dead} velY=${slopeSnap.velY} onGround=${slopeSnap.onGround} realm=${slopeSnap.realm} wentDown=${slopeOut.includes("went down mid-probe")}`);',
  'slopeOut.trim() + ` | foxSnap pos=${slopeSnap.x},${slopeSnap.y},${slopeSnap.z} hp=${slopeSnap.hp}/${slopeSnap.maxHp} dead=${slopeSnap.dead} velY=${slopeSnap.velY} onGround=${slopeSnap.onGround} realm=${slopeSnap.realm} wentDown=${slopeOut.includes("went down mid-probe")} | foxSnapBefore pos=${foxSnapBefore.x},${foxSnapBefore.y},${foxSnapBefore.z} hp=${foxSnapBefore.hp}/${foxSnapBefore.maxHp} dead=${foxSnapBefore.dead} velY=${foxSnapBefore.velY} onGround=${foxSnapBefore.onGround} realm=${foxSnapBefore.realm}`);',
  "edit2b-slope-detail")
open(p, "w", encoding="utf-8").write(s)
print("ALL EDITS APPLIED")
PYEOF
echo "python_exit=$?"
echo "=== BUILD SCRIPT DONE (edits only) ==="
