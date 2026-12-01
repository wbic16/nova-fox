#!/bin/bash
set +e
echo "=== PRODUCER REBASE EE1373 FLICKER FIX (tx/ty composition) START ==="
python3 - <<'PYEOF'
p = '/tmp/nf1373/merged/world.js'
src = open(p, encoding='utf-8').read()

# 1) const tx -> let tx, and lift _turnMonster/aim out of the declaration spot
old_decl = """        const tx = pcx, ty = pcy;
        this._turnMonster(m, tx, ty);
        const aim = (m.gx === tx && m.gy === ty) ? { x: tx, y: ty } : headingAimCell(m, 8);
"""
assert src.count(old_decl) == 1, 'decl anchor count %d' % src.count(old_decl)
src = src.replace(old_decl, "        let tx = pcx, ty = pcy;\n")

# 2) extract the flicker transit block (comment start .. just before the cap line)
start_anchor = "        // THE FLICKER (EE 1365 targetability): its speed lives ONLY in"
cap_anchor = "        steps = Math.min(steps, PURSUIT_CAP_CELLS);"
i = src.index(start_anchor)
j = src.index(cap_anchor)
assert i < j
block = src[i:j]
assert 'flickerTransit' in block and 'tx = m._flickerTarget.x' in block
src = src[:i] + src[j:]

# 3) re-insert the block right after the stalker steps line
stalker = '        if (m.role === "stalker" && ddx * ddx + ddy * ddy > 36) steps += 1;\n'
assert src.count(stalker) == 1
src = src.replace(stalker, stalker + block)

# 4) after the cap line, insert the composition note + turn/aim (aim now bends toward the effective target)
cap_line = src[src.index(cap_anchor):src.index('\n', src.index(cap_anchor)) + 1]
assert 'F-GAME-33' in cap_line
turn_aim = """        // REBASE EE 1373 (Flicker x tuning composition): the turn
        // and the aim are taken AFTER the flicker block above, so a
        // bursting flicker's heading bends toward its CAPTURED
        // target cell — the burst is never re-aimed mid-burst —
        // while every other kind turns and aims at the fox's own
        // cell exactly as F-GAME-33/41 wrote it.
        this._turnMonster(m, tx, ty);
        const aim = (m.gx === tx && m.gy === ty) ? { x: tx, y: ty } : headingAimCell(m, 8);
"""
src = src.replace(cap_line, cap_line + turn_aim)
open(p, 'w', encoding='utf-8').write(src)
print('fix applied OK')
PYEOF
echo "fix_exit=$?"
node --check /tmp/nf1373/merged/world.js && echo "world_syntax_OK"
echo "--- composed hunt block (decl through step loop) ---"
S=$(grep -n "let tx = pcx" /tmp/nf1373/merged/world.js | head -1 | cut -d: -f1); echo "decl_line=$S"
sed -n "${S},$((S+55))p" /tmp/nf1373/merged/world.js
echo "--- install into demo74, rebuild, unit ---"
cp /tmp/nf1373/merged/world.js ~/nf-flicker/builds/demo74/world.js; echo "cp_exit=$?"
cd ~/nf-flicker/builds/demo74 || exit 1
python3 build3.py > /tmp/nf1373/build74b.log 2>&1; echo "build_exit=$?"
tail -3 /tmp/nf1373/build74b.log
echo "index_bytes=$(stat -c%s index.html) narration_mentions=$(grep -c -i narration index.html) ship_tokens=$(grep -c 'NF_SHIP_EE:1361' index.html)"
node test3.mjs > /tmp/nf1373/unit74b.log 2>&1; echo "unit_exit=$?"
tail -3 /tmp/nf1373/unit74b.log
grep -c "  ok  " /tmp/nf1373/unit74b.log
grep -n -i -E "^not ok|FAIL|TypeError" /tmp/nf1373/unit74b.log | head -20
echo "=== FIX DONE ==="
