#!/bin/bash
set +e
echo "=== BUILD EE1571 demo110 START ==="
echo "now=$(date -Is) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-repo || exit 1
echo "head_before=$(git rev-parse HEAD)"
if [ -e builds/demo110 ]; then echo "STOP demo110 already exists"; exit 1; fi
cp -a builds/demo109 builds/demo110; echo "cp_exit=$?"
ls -d builds/demo110
python3 - <<'PYEOF'
import sys
p = "builds/demo110/cdp_test3.mjs"
s = open(p, encoding="utf-8").read()
old = "    await evalJs(`NOVA_FOX3.teleportTo(${terrain.steep.x}, ${terrain.steep.z})`);\n"
new = old + "    // EE1571 (EE1570 diagnosis S6): pin the slope leg's ENTRY hp to full\n    // immediately after the teleport and before the foxSnapBefore capture,\n    // so the traversal probe measures the carve, not suite-order hp\n    // attrition (fox entered at hp 4/20 in Jenkins #116 and took a\n    // positioned hit mid-probe). Precondition pin only; assertion unchanged.\n    await evalJs(\"NOVA_FOX3.state.hp = NOVA_FOX3.state.maxHp; NOVA_FOX3.state.dead = false;\");\n"
c = s.count(old)
print(f"pin-anchor: occurrences={c}")
if c != 1:
    print("STOP: expected exactly 1 occurrence"); sys.exit(1)
s = s.replace(old, new)
open(p, "w", encoding="utf-8").write(s)
print("EDIT APPLIED")
PYEOF
echo "python_exit=$?"
echo "=== BUILD SCRIPT DONE ==="
