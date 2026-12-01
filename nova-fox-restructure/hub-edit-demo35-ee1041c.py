#!/usr/bin/env python3
# EE 1041 (demo35) edit 3: fox-vision cross-back -- Ashfall's
# gravity is realm-wide; restore it through the game's own
# shared-chart read-back (the gravity section's Nova idiom),
# then take the arrival-pad stance.
import sys
path = sys.argv[1]
src = open(path).read()
old = '''    // EE 1041 probe addendum (hub probe, demo35): the arrival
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
new = '''    // EE 1041 probe addendum (hub probes, demo35): the
    // arrival pad alone is the WRONG stance at this point in
    // the suite, for a reason the first probe made exact.
    // The touch section flipped ASHFALL's gravity, and a
    // flip is realm-wide (world.js flipGravity: "down is now
    // up across the whole realm -- the world remembers";
    // there is no unflipped Ashfall scroll to stand in --
    // the (80, 8) stance was tried in build #14 and the fox
    // sank there too). A flipped fox teleported to floor
    // height is deposited UNDER the world at y=0 (probe:
    // settle y 17.01 -> 1.98 -> 0, onGround true on the
    // bedrock underside), then walks under the ring (ring
    // feetY 15, dy ~ -16, outside the 2.4 gate). Nor can he
    // cross from the ceiling (y=46): the door's feetY is the
    // floor's. His own shift is spent for today (the touch
    // section's refusal check), so the way down-is-down
    // again is the game's own shared-chart path -- the one
    // the gravity section itself uses for Nova: another
    // fox's later shift, read back through gravityReadback,
    // attunes the realm. Only then does the pad stance +
    // tune + walk premise hold. The Hall assertions below
    // are unchanged.
    const fvToday = (() => {
      const d = new Date();
      const mm = String(d.getMonth() + 1).padStart(2, "0");
      const dd = String(d.getDate()).padStart(2, "0");
      return `${d.getFullYear()}-${mm}-${dd}`;
    })();
    await evalJs(`NOVA_FOX3.gravityReadback("grav|ashfall|1|another-fox|${fvToday}|${Date.now() + 60000}")`);
    await waitFor("NOVA_FOX3.state.gravDir === 1", 20000, "ashfall down restored for the cross-back");
    for (let attempt = 0; attempt < 3; attempt++) {
      await evalJs("NOVA_FOX3.teleportTo(120, 120)"); // fold any standing door
      await sleep(400);
      await evalJs("NOVA_FOX3.teleportTo(8, 8)"); // the Ashfall arrival stance
      await evalJs("NOVA_FOX3.state.yaw = 0; NOVA_FOX3.state.pitch = 0;");
      await waitFor("NOVA_FOX3.state.onGround", 8000, "grounded for the fox-vision cross-back tune");'''
assert src.count(old) == 1, f"count={src.count(old)}"
src = src.replace(old, new)
open(path, "w").write(src)
print("edit 3 applied OK")
