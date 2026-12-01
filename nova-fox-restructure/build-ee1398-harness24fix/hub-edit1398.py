#!/usr/bin/env python3
"""EE 1398 harness-only fix (diagnosis EE 1397 section 5), cdp_test3.mjs ONLY.
Three changes, each an exact-match single replacement:
 (1) per-attempt instrumentation in the touch-crossing retry loop
 (2) yaw=0/pitch=0 after teleportTo(8,8) before playing 1-4-9
 (3) per-attempt patience 30000 -> 60000 (walkThroughRift parity) and the
     early abort gated on 'no rift ever armed this attempt'.
"""
import sys

P = "builds/demo79/cdp_test3.mjs"
src = open(P).read()

def rep(old, new, label):
    global src
    n = src.count(old)
    if n != 1:
        print(f"ABORT {label}: expected exactly 1 match, found {n}")
        sys.exit(4)
    src = src.replace(old, new)
    print(f"ok {label}")

# --- (1)+(2)+(3): replace the whole touch-crossing retry loop block ---
old_loop = """  for (let touchAttempt = 1; touchAttempt <= 3; touchAttempt++) {
    if ((await evalJs("NOVA_FOX3.state.realm")) === "ashfall") break;
    await evalJs("NOVA_FOX3.teleportTo(8, 8)"); // Nova's Arrival meadow
    await sleep(300);
    await key("1", "Digit1");
    await key("4", "Digit4");
    await key("9", "Digit9");
    await keyDown("w", "KeyW");
    let touchCrossed = false;
    const touchT0 = Date.now();
    while (Date.now() - touchT0 < 30000) {
      if ((await evalJs("NOVA_FOX3.state.realm")) === "ashfall") {
        touchCrossed = true;
        break;
      }
      if (await evalJs("!!NOVA_FOX3.state.dead")) break;
      if (Date.now() - touchT0 > 4000 && Date.now() - touchT0 < 10000 &&
          !(await evalJs("!!NOVA_FOX3.state.rift")) &&
          !(await evalJs("!!NOVA_FOX3.state.transit"))) break;
      await sleep(250);
    }
    await keyUp("w", "KeyW");
    if (touchCrossed) break;
    console.log(`  .. touch crossing attempt ${touchAttempt} failed; retrying`);
  }"""

new_loop = """  // EE 1398 harness fix (diagnosis EE 1397 section 5; Jenkins #70
  // exhausted all 3 attempts and the flip legs cascaded): harness
  // only, no game code, no check name or assertion changes.
  // (1) Instrument every attempt: log realm/pos/yaw/rift/transit/
  // dead/gravDir at attempt start and at abort/exit, so the
  // micro-mechanism of a failed attempt is decidable from one run.
  // (2) Control the heading: openRift plants the rift a few steps
  // ahead of the fox (heading-relative, game3.js) and W walks the
  // current facing, but this loop never set yaw -- it inherited
  // whatever the preceding sections left. Set yaw = 0 / pitch = 0
  // after the teleport, the same known heading the post-crossing
  // code below uses, before playing 1-4-9.
  // (3) Align patience with walkThroughRift's proven 60 s poll
  // (was ~30 s per attempt), and fire the early abort only when
  // no rift ever armed during the attempt -- a rift that armed
  // and folded mid-window no longer aborts the attempt.
  const touchSnap = async (tag) => {
    const s = await evalJs(`(() => { const st = NOVA_FOX3.state; return {
      realm: st.realm,
      pos: { x: +st.pos.x.toFixed(2), y: +st.pos.y.toFixed(2), z: +st.pos.z.toFixed(2) },
      yaw: +st.yaw.toFixed(3), rift: !!st.rift, transit: !!st.transit,
      dead: !!st.dead, gravDir: st.gravDir }; })()`);
    console.log(`  .. touch crossing ${tag}: ${JSON.stringify(s)}`);
    return s;
  };
  for (let touchAttempt = 1; touchAttempt <= 3; touchAttempt++) {
    if ((await evalJs("NOVA_FOX3.state.realm")) === "ashfall") break;
    await evalJs("NOVA_FOX3.teleportTo(8, 8)"); // Nova's Arrival meadow
    await sleep(300);
    await evalJs("NOVA_FOX3.state.yaw = 0; NOVA_FOX3.state.pitch = 0;");
    await touchSnap(`attempt ${touchAttempt} start`);
    await key("1", "Digit1");
    await key("4", "Digit4");
    await key("9", "Digit9");
    await keyDown("w", "KeyW");
    let touchCrossed = false;
    let touchRiftArmed = false;
    const touchT0 = Date.now();
    while (Date.now() - touchT0 < 60000) {
      if ((await evalJs("NOVA_FOX3.state.realm")) === "ashfall") {
        touchCrossed = true;
        break;
      }
      if ((await evalJs("!!NOVA_FOX3.state.rift")) ||
          (await evalJs("!!NOVA_FOX3.state.transit"))) touchRiftArmed = true;
      if (await evalJs("!!NOVA_FOX3.state.dead")) break;
      if (!touchRiftArmed &&
          Date.now() - touchT0 > 4000 && Date.now() - touchT0 < 10000 &&
          !(await evalJs("!!NOVA_FOX3.state.rift")) &&
          !(await evalJs("!!NOVA_FOX3.state.transit"))) break;
      await sleep(250);
    }
    await keyUp("w", "KeyW");
    await touchSnap(`attempt ${touchAttempt} exit crossed=${touchCrossed} riftArmed=${touchRiftArmed}`);
    if (touchCrossed) break;
    console.log(`  .. touch crossing attempt ${touchAttempt} failed; retrying`);
  }"""

rep(old_loop, new_loop, "touch-crossing loop: instrument + yaw + patience")

# --- keep the EE 1379 comment honest about the patience change ---
rep("  // discipline — up to 3 attempts, per-attempt patience ~30 s,",
    "  // discipline — up to 3 attempts, per-attempt patience ~30 s\n  // (raised to 60 s at EE 1398, see the fix note at the loop),",
    "EE1379 comment patience note")

open(P, "w").write(src)
print("WROTE", P)
