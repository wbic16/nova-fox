import pathlib, sys
p = pathlib.Path.home()/"nf-harnessfix/builds/demo73/cdp_test3.mjs"
s = p.read_text()
old = """  await evalJs(`(() => { const b = document.getElementById('board');
    if (b.style.display === 'block') document.getElementById('btn-board').click(); return true; })()`);
  await sleep(300);
  await key("1", "Digit1");
  await key("4", "Digit4");
  await key("9", "Digit9");
  await walkThroughRift("ashfall");
"""
new = """  await evalJs(`(() => { const b = document.getElementById('board');
    if (b.style.display === 'block') document.getElementById('btn-board').click(); return true; })()`);
  await sleep(300);
  // EE 1379 harness fix (diagnosis EE 1376 \u00a76): the bare tune +
  // walkThroughRift above inherited wherever the strike-hint
  // sections left the fox \u2014 an uncontrolled position/facing whose
  // geography is monster-position-dependent, and tuning v2
  // (F-GAME-41..44) rewrote exactly that monster movement, so the
  // blind 60 s W-hold intermittently never completes (Jenkins
  // #60-#63: the crossing times out, the fox stays in Nova where
  // the day's shift is already spent, and the four flip legs fail
  // as a cascade). Mirror crossHomeToNova's established robust
  // pattern instead: teleport to the Arrival meadow (8, 8) in
  // Nova, settle, then play 1-4-9 and walk with the same retry
  // discipline \u2014 up to 3 attempts, per-attempt patience ~30 s,
  // an attempt aborted early on a dead fox or a folded rift
  // (!state.rift && !state.transit after ~4 s). Harness only:
  // no game code, no check name or assertion changes.
  for (let touchAttempt = 1; touchAttempt <= 3; touchAttempt++) {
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
  }
"""
assert s.count(old)==1, f"count={s.count(old)}"
s = s.replace(old, new)
p.write_text(s)
print("patched OK")
