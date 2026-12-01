#!/usr/bin/env python3
# EE 1041 (demo35) harness edits for Item #1 BUILD return.
# Harness only: builds/demo35/cdp_test3.mjs. Each replacement is
# asserted to occur exactly once (span edits use unique markers).
import re, sys

path = sys.argv[1]
src = open(path).read()
orig = src

def rep(old, new, n=1):
    global src
    c = src.count(old)
    assert c == n, f"expected {n} occurrence(s), found {c}: {old[:70]!r}"
    src = src.replace(old, new)

# --- 1. private port 9415 ---
rep("process.env.NF_PORT || 9407", "process.env.NF_PORT || 9415")
rep("// demo33: its own private port (9407 \u2014 fresh: 9393 is demo27's,",
    "// demo35: its own private port (9415 \u2014 fresh: 9407 is demo33's, 9393 is demo27's,")

# --- 2. walkUntilRealm -> pulse walk (span replace) ---
pat = re.compile(r"async function walkUntilRealm\(realm, capMs\) \{.*?\n\}\n", re.S)
m = pat.search(src)
assert m, "walkUntilRealm span not found"
new_walk = '''async function walkUntilRealm(realm, capMs) {
  const t0 = Date.now();
  // EE 1041 (demo35) pulse walk, on EE 1038 build #12 evidence:
  // the continuous W-hold outran the realm poll. A crossing
  // deposits the fox at the far end's landing, 3.4 blocks from
  // that end's ring, with the ring already armed (landing
  // dist2 = 11.56 > the arming gate 4) and velocity zeroed --
  // but W was still held, so before the next poll released the
  // key he walked straight back through the door he had just
  // crossed (standing-door return in #12: crosses=3, fox back
  // on the Ashfall pad (8.5, 8.5), ring at land+3.4 =
  // (8.5, 11.9); slope leg in #12: crosses=103 ping-ponging on
  // one link for the walk's full cap). The walk now pulses:
  // 500 ms of W, release, THEN poll the realm and re-face the
  // ring. Between pulses the fox stands still, so a crossing
  // mid-pulse deposits him parked, and post-crossing travel
  // within one pulse at hub slow-motion pace is well under
  // the ~1.85 blocks he would need to re-enter the disc. The
  // verified condition (the realm flip), the re-facing homing,
  // and the EE 1029 stuck-hop are unchanged.
  let lastX = null, lastZ = null, lastMoveT = Date.now(), lastHopT = 0;
  while (Date.now() - t0 < capMs) {
    if (await evalJs(`NOVA_FOX3.state.realm === "${realm}"`)) return true;
    await evalJs(`(() => {
      const r = NOVA_FOX3.state.rift, p = NOVA_FOX3.state.pos;
      if (r) NOVA_FOX3.state.yaw = Math.atan2(-(r.x - p.x), -(r.z - p.z));
      return !!r;
    })()`);
    await keyDown("w", "KeyW");
    await sleep(500);
    await keyUp("w", "KeyW");
    const wp = await evalJs("({ x: NOVA_FOX3.state.pos.x, z: NOVA_FOX3.state.pos.z })");
    if (lastX === null || Math.hypot(wp.x - lastX, wp.z - lastZ) > 0.3) {
      lastX = wp.x; lastZ = wp.z; lastMoveT = Date.now();
    } else if (Date.now() - lastMoveT > 2500 && Date.now() - lastHopT > 3000) {
      lastHopT = Date.now();
      await key(" ", "Space");
    }
  }
  return await evalJs(`NOVA_FOX3.state.realm === "${realm}"`);
}
'''
src = src[:m.start()] + new_walk + src[m.end():]

# --- 3. fox-vision cross-back: arrival-pad stance + verified bridge door ---
rep('''  if (!(await evalJs("NOVA_FOX3.state.realm === 'nova'"))) {
    await key("1", "Digit1");
    await key("4", "Digit4");
    await key("9", "Digit9");
    await crossToRealm("nova");
  }
  console.log("  .. fox-vision cross-back: realm=" +''',
'''  if (!(await evalJs("NOVA_FOX3.state.realm === 'nova'"))) {
    // EE 1041 (demo35): the EE 1029 named fix, on EE 1038 build
    // #12 evidence -- from the touch section's end stance (fox
    // on the Ashfall ceiling at (8.5, 46, -15.7)) the 1-4-9
    // tune opens a POCKET rift (build #12 portalDetail:
    // targetType "pocket", crosses=0), because chordTarget is
    // stance-dependent, and the cross-back walk can never flip
    // the realm. Take the Ashfall arrival-pad stance first --
    // the gesture-home leg's own idiom (fold any standing
    // door, teleportTo(8, 8), yaw 0, grounded) -- then play
    // the tune and verify the door that stood is the bridge
    // door home (destRealm "nova"); if a pocket stood
    // instead, fold it, let the note buffer expire, and
    // replay from the pad. The Hall assertions below are
    // unchanged.
    for (let attempt = 0; attempt < 3; attempt++) {
      await evalJs("NOVA_FOX3.teleportTo(120, 120)"); // fold any standing door
      await sleep(400);
      await evalJs("NOVA_FOX3.teleportTo(8, 8)"); // the Ashfall arrival stance
      await evalJs("NOVA_FOX3.state.yaw = 0; NOVA_FOX3.state.pitch = 0;");
      await waitFor("NOVA_FOX3.state.onGround", 8000, "grounded for the fox-vision cross-back tune");
      const fvLinkBefore = await evalJs("NOVA_FOX3.portalState().linkId");
      await key("1", "Digit1");
      await key("4", "Digit4");
      await key("9", "Digit9");
      const fvStood = await waitFor(
        `!!NOVA_FOX3.state.rift && NOVA_FOX3.portalState().linkId !== ${fvLinkBefore}`,
        6000, "fox-vision cross-back rift stands");
      if (fvStood &&
          (await evalJs("NOVA_FOX3.portalState().destRealm")) === "nova") break;
      await sleep(4500); // let any partial note buffer expire before a replay
    }
    await crossToRealm("nova");
  }
  console.log("  .. fox-vision cross-back: realm=" +''')

# --- 4. slope leg: verify the bridge door stood before walking ---
rep('''  const slopeLinkBefore = await evalJs("NOVA_FOX3.portalState().linkId");
  await key("1", "Digit1");
  await key("4", "Digit4");
  await key("9", "Digit9");
  check("portal regression: the slope rift opens on the ring's own ground",''',
'''  const slopeLinkBefore = await evalJs("NOVA_FOX3.portalState().linkId");
  // EE 1041 (demo35) premise repair, on EE 1038 build #12
  // evidence: that run's slope tune opened a POCKET link, not
  // the bridge door -- the failure detail's ring sat at the
  // pocket's far end (160.5, -92.1), the fox at its landing
  // (160.5, -94.7), crosses=103 after the homing walk
  // ping-ponged on the same-realm link for its full cap (the
  // pulse walk above now stops the ping-pong, but this leg's
  // premise is the BRIDGE door, uphill). A stray or dropped
  // note under load turns 1-4-9 into some other chord
  // (state.notes holds three notes toward a chord, with a
  // 4 s expiry). Verify the door that stood is the bridge
  // door (destRealm "ashfall"); if a pocket stood, fold it,
  // re-take the slope stance, let the note buffer expire,
  // and replay the tune. The opens check below is unchanged.
  for (let attempt = 0; attempt < 3; attempt++) {
    await key("1", "Digit1");
    await key("4", "Digit4");
    await key("9", "Digit9");
    const slopeStood = await waitFor(
      `!!NOVA_FOX3.state.rift && NOVA_FOX3.portalState().linkId !== ${slopeLinkBefore}`,
      6000, "slope rift stands");
    if (slopeStood &&
        (await evalJs("NOVA_FOX3.portalState().destRealm")) === "ashfall") break;
    await evalJs("NOVA_FOX3.teleportTo(120, 120)"); // fold the wrong door
    await sleep(400);
    await evalJs("NOVA_FOX3.teleportTo(10, 29)");
    await evalJs("NOVA_FOX3.state.yaw = 0; NOVA_FOX3.state.pitch = 0;");
    await waitFor("NOVA_FOX3.state.onGround", 8000, "grounded for the slope tune replay");
    await sleep(4500); // note-buffer expiry (playNote's 4 s slate)
  }
  check("portal regression: the slope rift opens on the ring's own ground",''')

# --- 5. idea flush: backlog-measured sliding-window loop ---
rep('''  let ideaFlushed = false;
  for (let i = 0; i < 40 && !ideaFlushed; i++) {
    await evalJs("NOVA_FOX3.backendFlush()");
    ideaFlushed =
      (await evalJs("window.__ideaNet.inserts.filter(i => i.coord === '1.1.1/1.1.7/1.1.1').length")) === 1 &&
      (await evalJs("NOVA_FOX3.ideaState().queued")) === 0;
    if (!ideaFlushed) await sleep(5000);
  }''',
'''  // EE 1041 (demo35) flush-window repair, on EE 1038 build
  // #12 evidence: the demo21 sliding-window loop WAS present
  // in demo33 (40 polls x 5 s) and was OUTRUN -- that run's
  // stub recorded 460 log-coord inserts landed during the
  // loop and the idea insert still had not. The whole
  // suite's marks backlog (plus the folded outbox, promoted
  // back 1000 at a time, and the eco queue) sits ahead of
  // the idea in backendFlush's order (marks -> board -> eco
  // -> ideas) under the one shared 115/min insertBudget,
  // and no flush can spend budget before a token exists --
  // this section signs in only here, so the backlog is the
  // full suite's. 460 inserts is four full budget windows;
  // the true depth is larger. The loop now MEASURES the
  // backlog it must outlast (the persisted outboxes
  // backendFlush will drain, read from localStorage) and
  // polls across that many budget windows plus margin,
  // capped at 15 minutes. The assertion is untouched:
  // exactly one IDEA insert to 1.1.1/1.1.7/1.1.1 and the
  // idea queue drained.
  const flushBacklog = await evalJs(`(() => {
    const n = (k) => { try { const v = JSON.parse(localStorage.getItem(k) || "[]"); return Array.isArray(v) ? v.length : 0; } catch (e) { return 0; } };
    return n('nova-phox-outbox') + n('nova-phox-outbox-folded') + n('nova-phox-eco-outbox');
  })()`);
  const flushWindows = Math.max(2, Math.ceil(flushBacklog / 115) + 1);
  const flushDeadline = Math.min(Date.now() + flushWindows * 65000 + 60000,
    Date.now() + 900000);
  let ideaFlushed = false;
  while (!ideaFlushed && Date.now() < flushDeadline) {
    await evalJs("NOVA_FOX3.backendFlush()");
    ideaFlushed =
      (await evalJs("window.__ideaNet.inserts.filter(i => i.coord === '1.1.1/1.1.7/1.1.1').length")) === 1 &&
      (await evalJs("NOVA_FOX3.ideaState().queued")) === 0;
    if (!ideaFlushed) await sleep(5000);
  }''')

rep('''(await evalJs("window.__ideaNet.inserts.filter(i => i.coord === '1.1.1/1.1.1/1.1.1').length")));''',
    '''(await evalJs("window.__ideaNet.inserts.filter(i => i.coord === '1.1.1/1.1.1/1.1.1').length")) +
      " backlog=" + flushBacklog + " windows=" + flushWindows);''')

assert src != orig
open(path, "w").write(src)
print("edits applied OK, bytes:", len(src))
