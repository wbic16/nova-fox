#!/bin/bash
set +e
echo "=== BUILD EE1576 demo111 START ==="
echo "now=$(date -Is) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-repo || exit 1
echo "head_before=$(git rev-parse HEAD)"
if [ -e builds/demo111 ]; then echo "STOP demo111 already exists"; exit 1; fi
cp -a builds/demo110 builds/demo111; echo "cp_exit=$?"
ls -d builds/demo111
python3 - <<'PYEOF'
import sys
p = "builds/demo111/cdp_test3.mjs"
s = open(p, encoding="utf-8").read()
old = (
    '  const resumePos = await evalJs("({ x: NOVA_FOX3.state.pos.x, z: NOVA_FOX3.state.pos.z })");\n'
    '  await keyDown("w", "KeyW");\n'
    '  await sleep(900);\n'
    '  await keyUp("w", "KeyW");\n'
)
new = (
    '  const resumePos = await evalJs("({ x: NOVA_FOX3.state.pos.x, z: NOVA_FOX3.state.pos.z })");\n'
    '  await keyDown("w", "KeyW");\n'
    '  // EE1576 (EE1575 diagnosis S7): the fixed 900 ms hold was a\n'
    '  // frame-delivery bet, not a resume test -- under SwiftShader pace\n'
    '  // a 900 ms wall window can contain a single animate() frame, and\n'
    '  // one dt-clamped frame from rest displaces exactly 0.42 blocks\n'
    '  // (accel 42 x dt 0.1 x dt 0.1), short of the 0.5 threshold\n'
    '  // (Jenkins #117). Hold W and poll state.pos until the fox has\n'
    '  // genuinely moved > 0.5 or the suite\'s own 60 s patience\n'
    '  // (walkThroughRift / crossHomeToNova / touch crossing) expires;\n'
    '  // W is released before resumePos2 is read. Pacing fix only --\n'
    '  // the assertion below stays byte-unchanged.\n'
    '  const resumeT0 = Date.now();\n'
    '  while (Date.now() - resumeT0 < 60000) {\n'
    '    const resumePoll = await evalJs("({ x: NOVA_FOX3.state.pos.x, z: NOVA_FOX3.state.pos.z })");\n'
    '    if (Math.hypot(resumePoll.x - resumePos.x, resumePoll.z - resumePos.z) > 0.5) break;\n'
    '    await sleep(100);\n'
    '  }\n'
    '  await keyUp("w", "KeyW");\n'
)
c = s.count(old)
print(f"resume-anchor: occurrences={c}")
if c != 1:
    print("STOP: expected exactly 1 occurrence"); sys.exit(1)
s = s.replace(old, new)
open(p, "w", encoding="utf-8").write(s)
print("EDIT APPLIED")
PYEOF
echo "python_exit=$?"
echo "=== BUILD SCRIPT DONE ==="
