#!/usr/bin/env python3
# EE 1041 (demo35) edit 2: fox-vision cross-back stance --
# take the stance in an UNFLIPPED Ashfall scroll.
import sys
path = sys.argv[1]
src = open(path).read()
old = '''    for (let attempt = 0; attempt < 3; attempt++) {
      await evalJs("NOVA_FOX3.teleportTo(120, 120)"); // fold any standing door
      await sleep(400);
      await evalJs("NOVA_FOX3.teleportTo(8, 8)"); // the Ashfall arrival stance
      await evalJs("NOVA_FOX3.state.yaw = 0; NOVA_FOX3.state.pitch = 0;");
      await waitFor("NOVA_FOX3.state.onGround", 8000, "grounded for the fox-vision cross-back tune");'''
new = '''    // EE 1041 probe addendum (hub probe, demo35): the arrival
    // pad itself is the WRONG stance at this point in the
    // suite -- the touch section flipped gravity at Ashfall
    // scroll (0, 0) (the pad's own scroll; the shift is spent
    // for today, so it cannot be flipped back), and a
    // flipped fox teleported to floor height is deposited
    // UNDER the world at y=0 (probe: stance settle y 17.01 ->
    // 1.98 -> 0, onGround true on the bedrock underside),
    // then walks under the ring (ring feetY 15, dy ~ -16,
    // outside the 2.4 gate) oscillating as the homing walk
    // re-faces him. Nor could he cross from the ceiling
    // (y=46): the door's feetY is the floor's. Gravity is
    // per-scroll (updatePlayer reads gravityOf for the fox's
    // own scroll), and Ashfall scroll (1, 0) was never
    // flipped -- the player-honest stance is a down-is-down
    // scroll of the same realm. Stance: teleportTo(80, 8).
    for (let attempt = 0; attempt < 3; attempt++) {
      await evalJs("NOVA_FOX3.teleportTo(120, 120)"); // fold any standing door
      await sleep(400);
      await evalJs("NOVA_FOX3.teleportTo(80, 8)"); // an unflipped Ashfall scroll
      await evalJs("NOVA_FOX3.state.yaw = 0; NOVA_FOX3.state.pitch = 0;");
      await waitFor("NOVA_FOX3.state.onGround", 8000, "grounded for the fox-vision cross-back tune");'''
assert src.count(old) == 1, f"count={src.count(old)}"
src = src.replace(old, new)
open(path, "w").write(src)
print("edit 2 applied OK")
