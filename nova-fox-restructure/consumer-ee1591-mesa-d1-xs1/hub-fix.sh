#!/bin/bash
set +e
echo "=== CONSUMER EE1591 FIX: manual additive resolution of test3.mjs XS1 conflict ==="
echo "now=$(date -Is) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-consumer-ee1591/builds/demo120 || exit 1
echo "--- reconstruct post-D1 test3.mjs (clean D1 merge, as in land step) ---"
cp ../demo116/test3.mjs /tmp/c1591-fix-cur
git merge-file -p --marker-size=7 /tmp/c1591-fix-cur /tmp/c1591-d1base/test3.mjs /tmp/c1591-d1prod/test3.mjs > /tmp/c1591-postd1.mjs 2>/tmp/c1591-fix.err
echo "d1_remerge rc=$? markers=$(grep -c '^<<<<<<<' /tmp/c1591-postd1.mjs) err=$(cat /tmp/c1591-fix.err)"
node --check /tmp/c1591-postd1.mjs 2>&1 && echo "postd1 syntax OK"
echo "--- construct resolved file in python: post-D1 + XS1 block inserted before final console.log tail ---"
python3 - <<'PYEOF'
a = open('/tmp/c1591-postd1.mjs').read()
b = open('/tmp/c1591-xs1prod/test3.mjs').read()
tail_marker = "\nconsole.log("
ai = a.rindex(tail_marker)
a_head, a_tail = a[:ai], a[ai:]
bs = b.index("// ---------- ExoSand XS-1")
bi = b.rindex(tail_marker)
b_block_full = b[bs:bi]  # comment .. block close + trailing blank(s)
block = b_block_full.rstrip("\n")
assert block.endswith("}"), "XS1 block does not end with } : " + repr(block[-40:])
assert a_head.rstrip("\n").endswith("}"), "post-D1 head does not end with }"
out = a_head.rstrip("\n") + "\n\n" + block + a_tail
open('/tmp/c1591-resolved.mjs','w').write(out)
print("resolved_lines", out.count("\n")+1)
print("has D1 pins:", out.count("D1 pin"), "has XS-1 pins:", out.count("XS-1 pin"), "has mesa:", out.count("mesa:"))
PYEOF
node --check /tmp/c1591-resolved.mjs 2>&1 && echo "resolved syntax OK" || echo "RESOLVED SYNTAX FAIL"
python3 -c "
s=open('/tmp/c1591-resolved.mjs').read(); print('brace diff', s.count('{')-s.count('}'), '(base/prod both 30)')
print('conflict markers', s.count('<<<<<<<'))
"
cp /tmp/c1591-resolved.mjs test3.mjs
echo "--- rebuild demo120 ---"
python3 build3.py > /tmp/c1591-build2.log 2>&1; echo "build_exit=$?"
tail -6 /tmp/c1591-build2.log
for f in game3.js world.js test3.mjs; do node --check $f 2>&1 && echo "check $f OK"; done
echo "index:"; grep -o "NF_SHIP_EE:[0-9]*" index.html | sort | uniq -c
sha256sum index.html lite.html
echo "--- quick unit run on fixed tree (full unit is in gates step; this is the resolution proof) ---"
node test3.mjs > /tmp/unit-fix-ee1591.log 2>&1; echo "unit_exit=$?"
grep -E "passed|failed" /tmp/unit-fix-ee1591.log | tail -3
echo "=== FIX DONE ==="
