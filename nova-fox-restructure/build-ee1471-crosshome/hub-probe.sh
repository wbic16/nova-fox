#!/bin/bash
set +e
cd ~/nf-repo || exit 9
cp -a builds/demo92 builds/demo93 || exit 8
cd builds/demo93 || exit 9
python3 - <<'PY'
import pathlib
p = pathlib.Path("cdp_test3.mjs")
t = p.read_text()
def rep(old, new, cnt=1):
    global t
    assert t.count(old)==cnt, f"count {t.count(old)} for: {old[:120]}"
    t = t.replace(old, new)

# 1) Extend crossHomeSnap with console-open, rift link id, ring, scheme. Keep existing fields.
rep("""async function crossHomeSnap(tag) {
  const s = await evalJs(`(() => { const st = NOVA_FOX3.state; return {
    realm: st.realm,
    pos: { x: +st.pos.x.toFixed(2), y: +st.pos.y.toFixed(2), z: +st.pos.z.toFixed(2) },
    yaw: +st.yaw.toFixed(3), pitch: +st.pitch.toFixed(3), rift: !!st.rift, transit: !!st.transit,
    dead: !!st.dead, gravDir: st.gravDir }; })()`);
  console.log(`  .. crossHomeToNova ${tag}: ${JSON.stringify(s)}`);
  return s;
}""",
"""async function crossHomeSnap(tag) {
  const s = await evalJs(`(() => { const st = NOVA_FOX3.state; return {
    realm: st.realm,
    pos: { x: +st.pos.x.toFixed(2), y: +st.pos.y.toFixed(2), z: +st.pos.z.toFixed(2) },
    yaw: +st.yaw.toFixed(3), pitch: +st.pitch.toFixed(3), rift: !!st.rift, transit: !!st.transit,
    dead: !!st.dead, gravDir: st.gravDir,
    consoleOpen: (typeof NOVA_FOX3.nfConsole !== "undefined" && NOVA_FOX3.nfConsole) ? !!NOVA_FOX3.nfConsole.isOpen() : null,
    linkId: st.riftLink ? st.riftLink.id : null,
    scheme: st.scheme,
    ring: st.rift ? { x: +st.rift.x.toFixed(2), z: +st.rift.z.toFixed(2), feetY: st.rift.feetY, end: st.rift.end } : null }; })()`);
  console.log(`  .. crossHomeToNova ${tag}: ${JSON.stringify(s)}`);
  return s;
}""")

# 2) Post-tune snapshot: after 1-4-9 keys, before W hold.
rep("""    await key("1", "Digit1");
    await key("4", "Digit4");
    await key("9", "Digit9");""",
"""    await key("1", "Digit1");
    await key("4", "Digit4");
    await key("9", "Digit9");
    await crossHomeSnap(`attempt ${attempt} posttune`);""")

# 3) Mid-poll snapshot ~5s into W hold, once per attempt. No condition/timing changed.
rep("""    await keyDown("w", "KeyW");
    let crossed = false;
    let reason = "timeout";
    const t0 = Date.now();
    while (Date.now() - t0 < 30000) {""",
"""    await keyDown("w", "KeyW");
    let crossed = false;
    let reason = "timeout";
    let midLogged = false;
    const t0 = Date.now();
    while (Date.now() - t0 < 30000) {
      if (!midLogged && Date.now() - t0 >= 5000) {
        midLogged = true;
        await crossHomeSnap(`attempt ${attempt} midpoll`);
      }""")

p.write_text(t)
print("probe edits ok")
PY
echo "py_exit=$?"
node --check cdp_test3.mjs && echo "check_cdp=OK"
echo "=== diff vs demo92 (cdp only expected) ==="
cd ~/nf-repo
diff -rq builds/demo92 builds/demo93; echo "diff_exit=$?"
diff builds/demo92/cdp_test3.mjs builds/demo93/cdp_test3.mjs | head -n 120
echo "=== unit demo93 ==="
cd builds/demo93
node test3.mjs > /tmp/nf1471-unit-probe.txt 2>&1; echo "unit_exit=$?"
tail -5 /tmp/nf1471-unit-probe.txt
grep -E "passed|failed" /tmp/nf1471-unit-probe.txt | tail -5
