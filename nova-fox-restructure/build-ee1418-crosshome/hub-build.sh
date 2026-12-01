#!/bin/bash
set -e
cd ~/nf-repo
echo "head_before=$(git rev-parse HEAD)"
cp -a builds/demo81 builds/demo82
echo "copied demo82"
python3 - <<'PY'
import pathlib
p = pathlib.Path("builds/demo82/cdp_test3.mjs")
src = p.read_text()

def rep(old, new, count=1):
    global src
    assert src.count(old) == count, f"count {src.count(old)} != {count} for: {old[:80]!r}"
    src = src.replace(old, new)

# 1) helper before the A2-HARNESS comment block preceding crossHomeToNova
helper = '''async function crossHomeSnap(tag) {
  const s = await evalJs(`(() => { const st = NOVA_FOX3.state; return {
    realm: st.realm,
    pos: { x: +st.pos.x.toFixed(2), y: +st.pos.y.toFixed(2), z: +st.pos.z.toFixed(2) },
    yaw: +st.yaw.toFixed(3), pitch: +st.pitch.toFixed(3), rift: !!st.rift, transit: !!st.transit,
    dead: !!st.dead, gravDir: st.gravDir }; })()`);
  console.log(`  .. crossHomeToNova ${tag}: ${JSON.stringify(s)}`);
  return s;
}
'''
anchor = "// A2-HARNESS: cross home to Nova Prime by the player's own path"
rep(anchor, helper + anchor)

# 2) attempt start snapshot: after teleport+sleep(300), before 1-4-9 tune
rep('''    await evalJs("NOVA_FOX3.teleportTo(8, 8)"); // this realm's Arrival meadow
    await sleep(300);
    await key("1", "Digit1");''',
'''    await evalJs("NOVA_FOX3.teleportTo(8, 8)"); // this realm's Arrival meadow
    await sleep(300);
    await crossHomeSnap(`attempt ${attempt} start`);
    await key("1", "Digit1");''')

# 3) exit-reason bookkeeping (conditions unchanged)
rep('''    let crossed = false;
    const t0 = Date.now();''',
'''    let crossed = false;
    let reason = "timeout";
    const t0 = Date.now();''')
rep('''      if ((await evalJs("NOVA_FOX3.state.realm")) === "nova") {
        crossed = true;
        break;
      }
      if (await evalJs("!!NOVA_FOX3.state.dead")) break;
      if (Date.now() - t0 > 4000 && Date.now() - t0 < 10000 &&
          !(await evalJs("!!NOVA_FOX3.state.rift")) &&
          !(await evalJs("!!NOVA_FOX3.state.transit"))) break;''',
'''      if ((await evalJs("NOVA_FOX3.state.realm")) === "nova") {
        crossed = true;
        reason = "crossed";
        break;
      }
      if (await evalJs("!!NOVA_FOX3.state.dead")) { reason = "dead"; break; }
      if (Date.now() - t0 > 4000 && Date.now() - t0 < 10000 &&
          !(await evalJs("!!NOVA_FOX3.state.rift")) &&
          !(await evalJs("!!NOVA_FOX3.state.transit"))) { reason = "folded"; break; }''')

# 4) attempt exit snapshot: after keyUp, before crossed return / failure line
rep('''    await keyUp("w", "KeyW");
    if (crossed) return true;
    console.log(`  .. crossHomeToNova attempt ${attempt} failed; retrying`);''',
'''    await keyUp("w", "KeyW");
    await crossHomeSnap(`attempt ${attempt} exit crossed=${crossed} reason=${reason}`);
    if (crossed) return true;
    console.log(`  .. crossHomeToNova attempt ${attempt} failed; retrying`);''')

p.write_text(src)
print("edit ok")
PY
node --check builds/demo82/cdp_test3.mjs && echo "node_check=OK"
echo "--- diff stat demo81 vs demo82 (names) ---"
diff -rq builds/demo81 builds/demo82 || true
echo "--- unified diff cdp_test3.mjs ---"
diff -u builds/demo81/cdp_test3.mjs builds/demo82/cdp_test3.mjs || true
echo "--- index checks ---"
sha256sum builds/demo81/index.html builds/demo82/index.html
cmp builds/demo81/index.html builds/demo82/index.html && echo "index_cmp=identical"
echo "demo82_NF_SHIP_EE_count=$(grep -o 'NF_SHIP_EE:[0-9]*' builds/demo82/index.html | wc -l)"
grep -o 'NF_SHIP_EE:[0-9]*' builds/demo82/index.html
