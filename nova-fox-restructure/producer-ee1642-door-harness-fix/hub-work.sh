#!/bin/bash
set +e
echo "=== PRODUCER EE1642 DOOR-HARNESS-FIX WORK ==="
echo "now=$(date -Is) EE_NOW=$(( ( $(date +%s) - 1795327200 ) / 420 + 1 ))"
cd ~/nf-repo || exit 1
echo "exo_now=$(git ls-remote origin exo)"
[ -d ~/nf-producer-ee1642-doorfix ] && { echo "WT_EXISTS_ABORT"; exit 1; }
git worktree add --detach ~/nf-producer-ee1642-doorfix 1b6b167f938a6abf44723456de87b257dc2bcaf7 2>&1; echo "wt_exit=$?"
cd ~/nf-producer-ee1642-doorfix || exit 1
echo "wt_head=$(git rev-parse HEAD) status_lines=$(git status --porcelain | wc -l)"
ls builds/
[ -f ./copy-tree.sh ] && echo "copy_tree_present=YES" || echo "copy_tree_present=NO"
./copy-tree.sh builds/demo146 builds/demo147 2>&1; echo "copy_exit=$?"
echo "demo147_index_sha_pre=$(sha256sum builds/demo147/index.html)"
echo "demo147_cdp_sha_pre=$(sha256sum builds/demo147/cdp_test3.mjs)"
echo "demo147_snapshot_dirs=$(find builds/demo147/assets -maxdepth 1 -type d -regex '.*/[0-9]+' | wc -l)"
echo "--- the line to replace (expect exactly 1, at 851) ---"
grep -n 'state.yaw += Math.PI.*the door is at your back' builds/demo147/cdp_test3.mjs
echo "pi_line_count=$(grep -c 'state.yaw += Math.PI.*the door is at your back' builds/demo147/cdp_test3.mjs)"
echo "doorSnap_preexisting=$(grep -c 'doorSnap' builds/demo147/cdp_test3.mjs) returnWalk_preexisting=$(grep -c 'returnWalk' builds/demo147/cdp_test3.mjs)"
mkdir -p /tmp/p1642
cp builds/demo147/cdp_test3.mjs /tmp/p1642/cdp-pre.mjs
python3 - <<'PYEOF'
import io
p = "builds/demo147/cdp_test3.mjs"
src = io.open(p, encoding="utf-8").read()
old = '''  await evalJs("NOVA_FOX3.state.yaw += Math.PI"); // the door is at your back — turn for it
  await walkThroughRift("nova");
'''
new = '''  // EE 1642 (door diagnosis EE 1641): this leg carried no state
  // logging at all — snap the return leg's state so any future
  // failure here carries evidence, not just a timeout label.
  const doorSnap = async (tag) => {
    const s = await evalJs(`(() => { const st = NOVA_FOX3.state; return {
      realm: st.realm,
      pos: { x: +st.pos.x.toFixed(2), y: +st.pos.y.toFixed(2), z: +st.pos.z.toFixed(2) },
      yaw: +st.yaw.toFixed(3),
      rift: st.rift ? { x: +st.rift.x.toFixed(2), z: +st.rift.z.toFixed(2), end: st.rift.end } : null,
      transit: !!st.transit, linkId: st.riftLink ? st.riftLink.id : null,
      crosses: NOVA_FOX3.portalState().crosses, dead: !!st.dead,
      hp: (typeof st.hp === "number") ? st.hp : null }; })()`);
    console.log(`  .. standing door ${tag}: ${JSON.stringify(s)}`);
    return s;
  };
  await doorSnap("before the return aim");
  // F52 arrival already faces the ring; aim at it absolutely, as the
  // portal-regression legs do — never by a relative turn.
  await evalJs(`(() => { const r = NOVA_FOX3.state.rift, p = NOVA_FOX3.state.pos;
    if (r) NOVA_FOX3.state.yaw = Math.atan2(-(r.x - p.x), -(r.z - p.z)); return true; })()`);
  const returnWalk = walkThroughRift("nova");
  await sleep(5000);
  await doorSnap("return walk, ~5 s in");
  await returnWalk;
'''
assert src.count(old) == 1, f"old block count = {src.count(old)}"
src = src.replace(old, new)
io.open(p, "w", encoding="utf-8").write(src)
print("EDIT_APPLIED")
PYEOF
echo "edit_exit=$?"
echo "--- diff pre vs post (the whole harness change) ---"
diff /tmp/p1642/cdp-pre.mjs builds/demo147/cdp_test3.mjs
echo "diff_rc=$?"
echo "--- syntax ---"
node --check builds/demo147/cdp_test3.mjs; echo "cdp_check=$?"
echo "--- the two check lines: byte-identical vs demo146? ---"
for t in "the same door takes you home" "one link, two crossings"; do
  a=$(grep -F "$t" /tmp/p1642/cdp-pre.mjs | head -3 | sha256sum | cut -d' ' -f1)
  b=$(grep -F "$t" builds/demo147/cdp_test3.mjs | head -3 | sha256sum | cut -d' ' -f1)
  echo "check_line[$t] pre=$a post=$b same=$([ "$a" = "$b" ] && echo YES || echo NO)"
done
sed -n '850,862p' builds/demo147/cdp_test3.mjs
echo "--- whole-tree diff demo146 vs demo147 (expect ONLY cdp_test3.mjs) ---"
diff -rq builds/demo146 builds/demo147 2>&1 | head -10
echo "demo147_cdp_sha_post=$(sha256sum builds/demo147/cdp_test3.mjs)"
echo "demo147_index_sha_post=$(sha256sum builds/demo147/index.html)"
echo "demo147_NF=$(grep -o 'NF_SHIP_EE:[0-9]*' builds/demo147/index.html | sort | uniq -c)"
echo "game_code_untouched: game3 diff lines=$(diff builds/demo146/game3.js builds/demo147/game3.js | wc -l) world diff lines=$(diff builds/demo146/world.js builds/demo147/world.js | wc -l)"
echo "=== WORK PART 1 DONE ==="
