#!/usr/bin/env python3
# EE 1029 (demo32) round-3 harness edits, on Jenkins builds #7/#8
# evidence. Harness-only; anchors asserted.
import sys

P = "/home/wbic16/nf-repo/builds/demo32/cdp_test3.mjs"
s = open(P).read()

def rep(old, new, label):
    global s
    n = s.count(old)
    if n != 1:
        print(f"ANCHOR FAIL {label}: count={n}")
        sys.exit(1)
    s = s.replace(old, new)
    print(f"ok {label}")

# --- R3a: standing-door section takes the Arrival stance, and its
# crossing leg walks instrumented ---
OLD_A = '''  await evalJs("NOVA_FOX3.state.invulnUntil = performance.now() + 120000");
  await key("1", "Digit1");
  await key("4", "Digit4");
  await key("9", "Digit9");
  check("the bridge rift opens as a standing link",'''
NEW_A = '''  await evalJs("NOVA_FOX3.state.invulnUntil = performance.now() + 120000");
  // EE 1029 (demo32) round-3 stance premise, on builds #7/#8
  // evidence: this section played its tune wherever the home
  // crossing had deposited the fox (the Ashfall arrival pad's
  // Nova twin, (8.5, ~16, 8.5)); the ring planted at (8.5, 4.7)
  // and the approach crossed a rise at z~6.3 the fox could not
  // climb — two runs stalled at the identical spot (8.5, y18,
  // 6.3), 1.6 blocks short, door open, crosses=0, and the
  // round-2 stuck-hop did not free him (a 2-block rise is not a
  // 1-block step). Every sibling door section (veer, slope,
  // touch) takes the flat Arrival stance first; this one now
  // does too. Same tune, same assertions.
  await evalJs("NOVA_FOX3.teleportTo(9, 9)");
  await evalJs("NOVA_FOX3.state.yaw = 0; NOVA_FOX3.state.pitch = 0;");
  await waitFor("NOVA_FOX3.state.onGround", 8000, "grounded for the standing door");
  await key("1", "Digit1");
  await key("4", "Digit4");
  await key("9", "Digit9");
  check("the bridge rift opens as a standing link",'''
rep(OLD_A, NEW_A, "standing-door stance")

OLD_B = '''  await crossToRealm("ashfall");
  check("crossing through the standing door reaches Ashfall",
    await waitFor("NOVA_FOX3.state.realm === 'ashfall'", 15000, "link crossing"),
    await portalDetail());'''
NEW_B = '''  const linkCross = await crossInstrumented("ashfall", 90000);
  check("crossing through the standing door reaches Ashfall",
    linkCross.ok &&
      await waitFor("NOVA_FOX3.state.realm === 'ashfall'", 15000, "link crossing"),
    `instrumented: minApproach=${linkCross.minD} foxYatMin=${linkCross.yAtMin} ringFeetYatMin=${linkCross.feetYAtMin} crosses=${linkCross.crosses0}->${linkCross.crosses} ` +
    await portalDetail());'''
rep(OLD_B, NEW_B, "standing-door instrumented crossing")

# --- R3b: fox-vision cross-back gets evidence (log + check detail) ---
OLD_C = '''  if (!(await evalJs("NOVA_FOX3.state.realm === 'nova'"))) {
    await key("1", "Digit1");
    await key("4", "Digit4");
    await key("9", "Digit9");
    await crossToRealm("nova");
  }
  await evalJs("NOVA_FOX3.teleportTo(8, 8)");
  await sleep(300);
  check("fox vision: Arrival is not the Hall",'''
NEW_C = '''  if (!(await evalJs("NOVA_FOX3.state.realm === 'nova'"))) {
    await key("1", "Digit1");
    await key("4", "Digit4");
    await key("9", "Digit9");
    await crossToRealm("nova");
  }
  console.log("  .. fox-vision cross-back: realm=" +
    await evalJs("NOVA_FOX3.state.realm") + " " + await portalDetail());
  await evalJs("NOVA_FOX3.teleportTo(8, 8)");
  await sleep(300);
  check("fox vision: Arrival is not the Hall",'''
rep(OLD_C, NEW_C, "fox-vision cross-back log")

OLD_D = '''  check("fox vision: the deep room is the Hall",
    await waitFor("NOVA_FOX3.foxVisionState().inHall", 5000, "hall entry"));'''
NEW_D = '''  check("fox vision: the deep room is the Hall",
    await waitFor("NOVA_FOX3.foxVisionState().inHall", 5000, "hall entry"),
    "realm=" + await evalJs("NOVA_FOX3.state.realm") +
      " pos=" + JSON.stringify(await evalJs("NOVA_FOX3.state.pos")) +
      " vision=" + JSON.stringify(await evalJs("NOVA_FOX3.foxVisionState()")));'''
rep(OLD_D, NEW_D, "fox-vision hall detail")

open(P, "w").write(s)
print("WROTE", P)
