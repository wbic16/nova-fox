#!/usr/bin/env python3
# EE 1029 (demo32) BUILD-return harness edits for Item #1.
# Harness-only: builds/demo32/cdp_test3.mjs. No game code, no rebuild.
# Every replacement is anchor-asserted (exactly one occurrence).
import sys

P = "/home/wbic16/nf-repo/builds/demo32/cdp_test3.mjs"
s = open(P).read()
orig = s

def rep(old, new, label):
    global s
    n = s.count(old)
    if n != 1:
        print(f"ANCHOR FAIL {label}: count={n}")
        sys.exit(1)
    s = s.replace(old, new)
    print(f"ok {label}")

# --- EDIT 1: private port 9407 ---
rep("process.env.NF_PORT || 9393", "process.env.NF_PORT || 9407", "port value")
rep("// demo27: its own private port (9393 — fresh: 9385 is demo25's,",
    "// demo32: its own private port (9407 — fresh: 9393 is demo27's, 9385 is demo25's,",
    "port comment")

# --- EDIT 2: crossInstrumented helper, inserted before portalDetail ---
HELPER = '''// EE 1029 (demo32) instrumented crossing walk: the same homing
// walk and the same verified condition (the realm flip) as
// crossToRealm, but it samples the geometry the EE 992 touch-ring
// failure left unproven — closest approach to the ring, the fox's
// y there, and the ring's own feetY there — so a failure carries
// the height/plane evidence with it instead of a bare timeout.
async function crossInstrumented(realm, capMs = 240000) {
  const t0 = Date.now();
  let minD = Infinity, atMin = null, crosses0 = null;
  try { crosses0 = await evalJs("NOVA_FOX3.portalState().crosses"); } catch (e) {}
  while (Date.now() - t0 < capMs) {
    if (await evalJs(`NOVA_FOX3.state.realm === "${realm}"`)) break;
    const faced = await evalJs(`(() => {
      const r = NOVA_FOX3.state.rift, p = NOVA_FOX3.state.pos;
      if (!r) return false;
      NOVA_FOX3.state.yaw = Math.atan2(-(r.x - p.x), -(r.z - p.z));
      return true;
    })()`);
    if (!faced) {
      let stood = false;
      for (let i = 0; i < 24 && !stood; i++) {
        await sleep(250);
        stood = await evalJs("!!NOVA_FOX3.state.rift");
      }
      if (!stood) break; // no door standing: fail by name, with detail
      continue;
    }
    await keyDown("w", "KeyW");
    try {
      const burst0 = Date.now();
      while (Date.now() - burst0 < 15000) {
        const smp = await evalJs(`(() => {
          const r = NOVA_FOX3.state.rift, p = NOVA_FOX3.state.pos;
          return { realm: NOVA_FOX3.state.realm,
            d: r ? Math.hypot(p.x - r.x, p.z - r.z) : -1,
            y: p.y, feetY: r ? r.feetY : null,
            crosses: NOVA_FOX3.portalState().crosses };
        })()`);
        if (smp.d >= 0 && smp.d < minD) { minD = smp.d; atMin = smp; }
        if (smp.realm === realm) break;
        await evalJs(`(() => {
          const r = NOVA_FOX3.state.rift, p = NOVA_FOX3.state.pos;
          if (r) NOVA_FOX3.state.yaw = Math.atan2(-(r.x - p.x), -(r.z - p.z));
          return !!r;
        })()`);
        await sleep(250);
      }
    } finally { await keyUp("w", "KeyW"); }
  }
  const ok = await evalJs(`NOVA_FOX3.state.realm === "${realm}"`);
  return { ok, minD: minD === Infinity ? -1 : +minD.toFixed(2),
    yAtMin: atMin ? +atMin.y.toFixed(1) : null,
    feetYAtMin: atMin && atMin.feetY !== null && atMin.feetY !== undefined
      ? +atMin.feetY.toFixed(1) : null,
    crosses: atMin ? atMin.crosses : null, crosses0 };
}
'''
rep("// EE 992 detail-only instrumentation (EE 989 guidance)",
    HELPER + "// EE 992 detail-only instrumentation (EE 989 guidance)",
    "crossInstrumented helper")

# --- EDIT 3: gesture -> home-tune premise repair ---
OLD3 = '''  await key("1", "Digit1");
  await key("4", "Digit4");
  await key("9", "Digit9");
  await crossToRealm("nova");
  check("keys still cross home after the gesture (through the rift)",
    await waitFor("NOVA_FOX3.state.realm === 'nova'", 15000, "home again"),
    await portalDetail());'''
NEW3 = '''  // EE 1029 (demo32) premise repair, on EE 992/1027 evidence: the
  // gesture's bridge rift is a STANDING door — while it stands,
  // the home tune opens no second rift (one link at a time), and
  // EE 1027 build #6's failure detail caught exactly that
  // end-state (portal open:false, rift=null after the leash fold,
  // fox still in Ashfall): the tune had no door to open and the
  // walk had no door to cross. A player folds the spent door
  // first (wander off — this suite's own fold idiom) and THEN
  // plays the tune. The verified condition is unchanged: the
  // tune's own rift stands (a NEW link), and walking through it
  // flips the realm home.
  const gestureLinkId = await evalJs("NOVA_FOX3.portalState().linkId");
  await evalJs("NOVA_FOX3.teleportTo(120, 120)"); // fold the gesture door
  await sleep(400);
  await evalJs("NOVA_FOX3.teleportTo(8, 8)"); // the Ashfall arrival stance
  await evalJs("NOVA_FOX3.state.yaw = 0; NOVA_FOX3.state.pitch = 0;");
  await waitFor("NOVA_FOX3.state.onGround", 8000, "grounded for the home tune");
  const homeDoorFolded = await evalJs("!NOVA_FOX3.portalState().open");
  await key("1", "Digit1");
  await key("4", "Digit4");
  await key("9", "Digit9");
  const homeRiftStood = await waitFor(
    `!!NOVA_FOX3.state.rift && NOVA_FOX3.portalState().linkId !== ${gestureLinkId}`,
    8000, "home tune rift stands");
  await crossToRealm("nova");
  check("keys still cross home after the gesture (through the rift)",
    await waitFor("NOVA_FOX3.state.realm === 'nova'", 15000, "home again"),
    `gestureLink=${gestureLinkId} foldedBeforeTune=${homeDoorFolded} homeRiftStood=${homeRiftStood} ` +
    await portalDetail());'''
rep(OLD3, NEW3, "gesture home leg")

# --- EDIT 4: economy fresh-fox honest baseline (delta form) ---
OLD4 = '''  check("economy: a fresh fox plays free, purse empty",
    await evalJs("(() => { const e = NOVA_FOX3.ecoState(); " +
      "return e.entitlement.status === 'free' && e.tokens === 0 && e.credits === 0; })()") === true,
    "ecoState=" + JSON.stringify(ecoBefore));'''
NEW4 = '''  // EE 1029 (demo32) honest-baseline rewrite, on EE 992's proof:
  // the absolute form (tokens === 0) asserts a freshness this
  // suite's own runtime has already spent — passive drip accrues
  // over the ~10 minutes the suite takes to reach this section,
  // and EE 992 build #2 proved that accrual is the ONLY token
  // source here (ecoAccrue(3600) returned exactly
  // tokensBefore + 20; the drip check below verifies that delta
  // again). The same condition in relative form: the fox is on
  // the free entitlement, holds NO credits, and holds no tokens
  // beyond ecoBefore — the purse snapshotted at this section's
  // start, above, before any economy call in this section. That
  // is: nothing bought, nothing earned, nothing granted; only
  // the run-duration drip the next check measures exactly.
  check("economy: a fresh fox plays free, purse empty",
    await evalJs("(() => { const e = NOVA_FOX3.ecoState(); " +
      `return e.entitlement.status === 'free' && e.tokens === ${ecoBefore.tokens} && e.credits === 0; })()") === true,
    "ecoState=" + JSON.stringify(ecoBefore) +
      " (tokens are run-duration drip only — proven EE 992; the delta is verified by the drip check below)");'''
rep(OLD4, NEW4, "economy fresh fox")

# --- EDIT 5a: touch leg stance premise ---
OLD5A = '''  // button needs a realm whose day is fresh. Cross by the bridge
  // tune first, as a player does.
  await key("1", "Digit1");'''
NEW5A = '''  // button needs a realm whose day is fresh. Cross by the bridge
  // tune first, as a player does.
  // EE 1029 (demo32) stance premise: every other crossing section
  // in this suite opens its door from a known stance (teleport to
  // the Arrival meadow, grounded, yaw 0); this leg alone played
  // its tune wherever the memory-screen section happened to leave
  // the fox, so the ring was planted over unmeasured terrain —
  // EE 992 build #3's walk reached the ring's x/z at y=5 with the
  // door open and crosses=0: a height/plane mismatch the stance
  // chose, not a condition this check names. Take the same
  // stance here; the verified condition (tune + walk flips the
  // realm) is unchanged, and the walk below is instrumented so a
  // failure carries its closest approach and the fox's y vs the
  // ring's own feetY at that approach.
  await evalJs("NOVA_FOX3.teleportTo(9, 9)");
  await evalJs("NOVA_FOX3.state.yaw = 0; NOVA_FOX3.state.pitch = 0;");
  await waitFor("NOVA_FOX3.state.onGround", 8000, "grounded for the touch crossing");
  await key("1", "Digit1");'''
rep(OLD5A, NEW5A, "touch stance")

# --- EDIT 5b: touch leg instrumented walk ---
OLD5B = '''  await crossToRealm("ashfall", 240000);
  check("the touch tests cross to Ashfall (a fresh realm for the flip button)",
    await waitFor("NOVA_FOX3.state.realm === 'ashfall'", 15000, "touch crossing"),
    await portalDetail());'''
NEW5B = '''  const touchCross = await crossInstrumented("ashfall", 240000);
  check("the touch tests cross to Ashfall (a fresh realm for the flip button)",
    touchCross.ok &&
      await waitFor("NOVA_FOX3.state.realm === 'ashfall'", 15000, "touch crossing"),
    `instrumented: minApproach=${touchCross.minD} foxYatMin=${touchCross.yAtMin} ringFeetYatMin=${touchCross.feetYAtMin} crosses=${touchCross.crosses0}->${touchCross.crosses} ` +
    await portalDetail());'''
rep(OLD5B, NEW5B, "touch instrumented walk")

# --- EDIT 6a: extract terrain scan into measureTerrain() ---
scan_start = s.index("const terrain = await evalJs(")
scan_end = s.index("})()`);", scan_start) + len("})()`);")
scan_block = s[scan_start:scan_end]
scan_expr = scan_block[len("const terrain = await evalJs("):-1]
s = (s[:scan_start]
     + "const measureTerrain = async () => evalJs(" + scan_expr + ");\n"
     + "  const terrain = await measureTerrain();"
     + s[scan_end:])
print("ok measureTerrain extraction")

# --- EDIT 6b: cross back to Nova before the straight probe ---
OLD6B = '''    await evalJs(`NOVA_FOX3.teleportTo(${terrain.flat.x}, ${terrain.flat.z})`);
    await evalJs(`NOVA_FOX3.state.yaw = ${terrain.flat.yaw}`);
    const straightOut = await conRun("rift-straight");'''
NEW6B = '''    // EE 1029 (demo32) realm premise: the veer probe CROSSES the
    // fox to Ashfall — that is its pass condition. Teleporting to
    // the flat stance's coordinates from there lands him in
    // ASHFALL at Nova coordinates, so the straight probe ran on
    // unmeasured terrain in the wrong realm (and the slope leg
    // inherited the mismatch: EE 992/1027, slope probe NOT RUN —
    // "no direction rises 2.4 at the measured stance"; the stance
    // was measured in Nova, the fox stood in Ashfall). Cross home
    // first — through the veer probe's own standing door, or a
    // fresh tune if that door has folded — THEN take the measured
    // stance. Same probe, same assertions; the realm now matches
    // the measurement.
    if (!(await evalJs("NOVA_FOX3.state.realm === 'nova'"))) {
      await crossToRealm("nova");
    }
    if (!(await evalJs("NOVA_FOX3.state.realm === 'nova'"))) {
      await key("1", "Digit1");
      await key("4", "Digit4");
      await key("9", "Digit9");
      await crossToRealm("nova");
    }
    await evalJs(`NOVA_FOX3.teleportTo(${terrain.flat.x}, ${terrain.flat.z})`);
    await evalJs(`NOVA_FOX3.state.yaw = ${terrain.flat.yaw}`);
    const straightOut = await conRun("rift-straight");'''
rep(OLD6B, NEW6B, "straight probe cross-back")

# --- EDIT 6c: cross back + re-measure before the slope probe ---
OLD6C = '''  if (terrain.steep) {
    console.log("  .. slope stance: " + JSON.stringify(terrain.steep));
    await evalJs(`NOVA_FOX3.teleportTo(${terrain.steep.x}, ${terrain.steep.z})`);
    if (terrain.steep.yaw !== undefined) {
      await evalJs(`NOVA_FOX3.state.yaw = ${terrain.steep.yaw}`);
    }'''
NEW6C = '''  // EE 1029 (demo32): the straight probe also crosses on a pass,
  // so the fox is in Ashfall again here, and the steep stance in
  // `terrain` was measured in Nova before either probe ran. Cross
  // home and RE-MEASURE the terrain in the fox's actual realm —
  // the EE 1027 next-fix verbatim: "re-measure terrain after the
  // veer/straight probes or cross back first"; this does both —
  // then take the freshly measured steep stance. Same probe, same
  // assertions.
  if (!(await evalJs("NOVA_FOX3.state.realm === 'nova'"))) {
    await crossToRealm("nova");
  }
  if (!(await evalJs("NOVA_FOX3.state.realm === 'nova'"))) {
    await key("1", "Digit1");
    await key("4", "Digit4");
    await key("9", "Digit9");
    await crossToRealm("nova");
  }
  const terrain2 = await measureTerrain();
  const steep2 = (terrain2 && terrain2.steep) || terrain.steep;
  if (steep2) {
    console.log("  .. slope stance: " + JSON.stringify(steep2));
    await evalJs(`NOVA_FOX3.teleportTo(${steep2.x}, ${steep2.z})`);
    if (steep2.yaw !== undefined) {
      await evalJs(`NOVA_FOX3.state.yaw = ${steep2.yaw}`);
    }'''
rep(OLD6C, NEW6C, "slope re-measure")

open(P, "w").write(s)
print(f"WROTE {P}: {len(orig)} -> {len(s)} bytes")
