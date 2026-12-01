#!/usr/bin/env python3
# EE 1029 (demo32) round-2 harness edits, on Jenkins build #7 evidence
# (203 passed / 11 failed). Harness-only; anchors asserted.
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

# --- R1: stuck-hop in walkUntilRealm ---
OLD_R1 = '''async function walkUntilRealm(realm, capMs) {
  const t0 = Date.now();
  await keyDown("w", "KeyW");
  try {
    while (Date.now() - t0 < capMs) {
      if (await evalJs(`NOVA_FOX3.state.realm === "${realm}"`)) return true;'''
NEW_R1 = '''async function walkUntilRealm(realm, capMs) {
  const t0 = Date.now();
  // EE 1029 (demo32) round-2, on build #7 evidence: the standing-
  // door crossing walk stalled 1.6 blocks short of the ring for
  // the full cap — fox at (8.5, y18, 6.3), ring at (8.5, 4.7) —
  // walked up against a 2-block rise walking cannot climb. A
  // player hops the step. The homing walk now does the same:
  // if the fox's position has not changed for ~2.5 s while W is
  // held, tap Space once (3 s cooldown) and keep walking. The
  // verified condition (the realm flip) is unchanged.
  let lastX = null, lastZ = null, lastMoveT = Date.now(), lastHopT = 0;
  await keyDown("w", "KeyW");
  try {
    while (Date.now() - t0 < capMs) {
      if (await evalJs(`NOVA_FOX3.state.realm === "${realm}"`)) return true;
      const wp = await evalJs("({ x: NOVA_FOX3.state.pos.x, z: NOVA_FOX3.state.pos.z })");
      if (lastX === null || Math.hypot(wp.x - lastX, wp.z - lastZ) > 0.3) {
        lastX = wp.x; lastZ = wp.z; lastMoveT = Date.now();
      } else if (Date.now() - lastMoveT > 2500 && Date.now() - lastHopT > 3000) {
        lastHopT = Date.now();
        await key(" ", "Space");
      }'''
rep(OLD_R1, NEW_R1, "walkUntilRealm stuck-hop")

# --- R2: fox-vision realm premise (cross back to Nova first) ---
OLD_R2 = '''  // ticks every 650 ms and would rotate the phase mid-assertion.)
  await evalJs("NOVA_FOX3.teleportTo(8, 8)");'''
NEW_R2 = '''  // ticks every 650 ms and would rotate the phase mid-assertion.)
  // EE 1029 (demo32) realm premise, on build #7 evidence: the
  // Hall is a Nova room and this section sets Nova coordinates,
  // but the touch section now legitimately ends in Ashfall — in
  // EE 1027 build #6 this section passed only because the touch
  // crossing had FAILED and left the fox in Nova (all four
  // in-Hall checks failed in build #7 with the fox in Ashfall).
  // Bring him home the player's way (bridge tune + walk) before
  // taking the Arrival stance; the Hall assertions are unchanged.
  if (!(await evalJs("NOVA_FOX3.state.realm === 'nova'"))) {
    await key("1", "Digit1");
    await key("4", "Digit4");
    await key("9", "Digit9");
    await crossToRealm("nova");
  }
  await evalJs("NOVA_FOX3.teleportTo(8, 8)");'''
rep(OLD_R2, NEW_R2, "fox-vision cross-back")

open(P, "w").write(s)
print("WROTE", P)
