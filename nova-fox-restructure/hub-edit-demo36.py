#!/usr/bin/env python3
# EE 1051 (demo36): console-probe premise repairs in cdp_test3.mjs.
# Exact-match replacements only; abort if any anchor is not unique.
import sys

P = "/home/wbic16/nf-repo/builds/demo36/cdp_test3.mjs"
src = open(P, encoding="utf-8").read()

def rep(old, new, count=1):
    global src
    n = src.count(old)
    if n != count:
        print(f"ANCHOR FAIL: count={n} expected={count} :: {old[:80]!r}")
        sys.exit(1)
    src = src.replace(old, new, count)

# 1. Private port for demo36.
rep(
  'const PORT = Number(process.env.NF_PORT || 9415); // demo35: its own private port (9415',
  'const PORT = Number(process.env.NF_PORT || 9423); // demo36: its own private port (9423 — fresh: 9416 is demo16\'s, 9415 is demo35\'s, 9407 is demo33\'s, 9393 is demo27\'s, 9385 is demo25\'s, 9377 demo23\'s/demo26\'s, 9369 demo21\'s, 9361 the old demo20 harness\'s, 9353 demo14\'s')

# 2. Console-section header: the slope premise flip is now recorded.
rep(
  """  // honestly. The slope leg still asserts the diagnosed report —
  // it flips when the defect-2 fix lands in a later tree.""",
  """  // honestly. The slope leg's premise flips in demo36 (EE 1051):
  // the defect-2 fix did land (riftEnd anchors feetY to the ring's
  // own ground, EE 954) — what kept the slope report flipping was
  // the legs running in the wrong realm (see conCrossBack below)
  // and wall stances the old mono pick admitted (see the
  // measureTerrain step rule below).""")

# 3. conCrossBack helper, inserted right after conRun.
conrun = """  async function conRun(line) {
    const before = (await evalJs("NOVA_FOX3.nfConsole.text()")).length;
    await evalJs(`NOVA_FOX3.nfConsole.run(${JSON.stringify(line)})`);
    return (await evalJs("NOVA_FOX3.nfConsole.text()")).slice(before);
  }"""
helper = conrun + """
  // EE 1051 (demo36) realm-premise repair — the root cause of the
  // straight and slope probe failures since EE 1029, probe-proven
  // on the hub (hub-probe-demo36-keys.mjs, demo36): while the
  // console is OPEN, its capture-phase keydown handler
  // stopPropagation()s every keystroke — the "typing never reaches
  // the game" discipline checked below — so this harness's CDP
  // keys never reach the game's bubble-phase keys listener.
  // Measured on the hub: a 3 s CDP W hold moved the fox 13.17
  // blocks with the console closed and 0.00 with it open; a pulse
  // cross-back with the console closed crossed home in 8 pulses.
  // Every cross-back written for this section (crossToRealm's W
  // pulses and the 1-4-9 fallback tune alike) was therefore
  // impotent while the console stood open: the veer probe's
  // crossing left the fox in Ashfall, and the straight and slope
  // legs ran there on stances measured in Nova. heightAt is a
  // pure function of the realm seed, so a Nova flat is
  // Ashfall-rugged — the straight probe missed its ring laterally
  // on unmeasured terrain, walked past it to the 30-block leash
  // and folded (closest 1.462/1.455 in #13/#14, 2.166 in #15,
  // 1.883 in #16 — stance-identical, realm-wrong), and the slope
  // probe's outcome flipped with whatever Ashfall ground stood
  // at the Nova stance's coordinates. The game's own probes were
  // never broken: run from a measured stance in the measured
  // realm, rift-straight crosses in 0.7 s (hub diagnostic, EE
  // 1051). The cross-back therefore closes the console with the
  // same Backquote key that opened it, crosses with the ordinary
  // harness walk, and reopens the console for the next leg. The
  // realm premise of each leg is asserted by the checks at the
  // call sites, not assumed.
  async function conCrossBack(realm) {
    await key("`", "Backquote");
    await sleep(300);
    let ok = await crossToRealm(realm);
    if (!ok) {
      await key("1", "Digit1");
      await key("4", "Digit4");
      await key("9", "Digit9");
      ok = await crossToRealm(realm);
    }
    await key("`", "Backquote");
    await sleep(300);
    return ok;
  }"""
rep(conrun, helper)

# 4. measureTerrain: a mono steep pick must also be climbable —
# every sampled step <= 1 block (moveHorizontal's step-up is 1.02).
rep(
  """          // EE 992 stance fix: the console's rift-slope probe
          // scans for a direction whose ground rises the whole
          // way; an endpoint-only stance can hide a dip the probe
          // refuses (demo25 build #3: probe NOT RUN from the old
          // stance). Prefer a monotonic rise of >= 2.6 — the
          // shape the defect-2 leg at (10, 29) proves walkable.
          if (!steep || !steep.mono) {
            let prev = g0, mono = true;
            for (const s of [0.85, 1.7, 2.55, 3.4]) {
              const gs = g(Math.floor(x + 0.5 - Math.sin(yaw) * s), Math.floor(z + 0.5 - Math.cos(yaw) * s));
              if (gs < prev - 0.01) { mono = false; break; }
              prev = gs;
            }
            if (mono && prev - g0 >= 2.6) steep = { x, z, rise: prev - g0, yaw, mono: true };
          }""",
  """          // EE 992 stance fix: the console's rift-slope probe
          // scans for a direction whose ground rises the whole
          // way; an endpoint-only stance can hide a dip the probe
          // refuses (demo25 build #3: probe NOT RUN from the old
          // stance). Prefer a monotonic rise of >= 2.6 — the
          // shape the defect-2 leg at (10, 29) proves walkable.
          // EE 1051 (demo36) climbability rule: monotonic alone
          // admits a 3-block WALL face (samples 16,16,16,19 are
          // non-decreasing), and the fox cannot climb it —
          // moveHorizontal's step-up is 1.02 blocks — so at a
          // wall stance the probe stands at the face with |dy|
          // ~= the whole rise and reports the height gate NOT
          // met, while at a stair stance (every step <= 1) he
          // climbs to the ring's own ground and crosses (the
          // ring's feetY is anchored there since EE 954). That
          // wall/stair coin flip, on top of the wrong-realm
          // premise above, was the slope probe's run-to-run
          // variance (#13/#14 NOT met, #15/#16 crossed). The
          // mono pick now requires every sampled step <= 1
          // block, so the picked stance is a climbable stair by
          // construction and the crossed outcome is the
          // deterministic one the checks below assert.
          if (!steep || !steep.mono) {
            let prev = g0, mono = true;
            for (const s of [0.85, 1.7, 2.55, 3.4]) {
              const gs = g(Math.floor(x + 0.5 - Math.sin(yaw) * s), Math.floor(z + 0.5 - Math.cos(yaw) * s));
              if (gs < prev - 0.01) { mono = false; break; }
              if (gs - prev > 1.01) { mono = false; break; }
              prev = gs;
            }
            if (mono && prev - g0 >= 2.6) steep = { x, z, rise: prev - g0, yaw, mono: true };
          }""")

# 5+6. The two identical cross-back blocks: first follows the veer
# leg, second precedes the slope re-measurement. Replace each, in
# order, with conCrossBack + a realm-premise check.
block = """    if (!(await evalJs("NOVA_FOX3.state.realm === 'nova'"))) {
      await crossToRealm("nova");
    }
    if (!(await evalJs("NOVA_FOX3.state.realm === 'nova'"))) {
      await key("1", "Digit1");
      await key("4", "Digit4");
      await key("9", "Digit9");
      await crossToRealm("nova");
    }"""
block2 = """  if (!(await evalJs("NOVA_FOX3.state.realm === 'nova'"))) {
    await crossToRealm("nova");
  }
  if (!(await evalJs("NOVA_FOX3.state.realm === 'nova'"))) {
    await key("1", "Digit1");
    await key("4", "Digit4");
    await key("9", "Digit9");
    await crossToRealm("nova");
  }"""
if src.count(block) != 1 or src.count(block2) != 1:
    print(f"CROSSBACK BLOCK COUNT FAIL: block={src.count(block)} block2={src.count(block2)}")
    sys.exit(1)
veer_block = """    // EE 1051: the cross-back goes through conCrossBack (console
    // closed first — CDP keys cannot reach the game while it is
    // open), and the realm premise is checked, not assumed.
    check("console: cross-back after the veer leg leaves the fox in Nova (EE 1051 realm premise)",
      await conCrossBack("nova"),
      "realm=" + (await evalJs("NOVA_FOX3.state.realm")))"""
src = src.replace(block, veer_block, 1)
straight_block = """  // EE 1051: same conCrossBack as after the veer leg — the
  // straight probe's crossing leaves the fox in Ashfall, and the
  // slope stance must be measured in the realm he stands in.
  check("console: cross-back after the straight leg leaves the fox in Nova (EE 1051 realm premise)",
    await conCrossBack("nova"),
    "realm=" + (await evalJs("NOVA_FOX3.state.realm")))"""
src = src.replace(block2, straight_block, 1)

# 7. Slope checks: assert the crossed outcome with its measured
# gates — the EE 992 veer precedent (premise updated on evidence
# when the traversal fix has landed), not a flip to the last run.
rep(
  """    const slopeOut = await conRun("rift-slope");
    check("console: slope probe runs on a real rise and reports both gates",
      slopeOut.includes("steepest rise") && slopeOut.includes("the two gates, measured"),
      slopeOut.trim().slice(-300));
    check("console: slope probe reports the height gate unmet on this build",
      slopeOut.includes("FAIL") && /height \\|dy\\| [\\d.]+ vs 2\\.4 — NOT met/.test(slopeOut),
      slopeOut.trim().slice(-300));""",
  """    const slopeOut = await conRun("rift-slope");
    // EE 1051 (demo36) slope premise flip, on the EE 992 veer
    // precedent: a check's premise is updated when the fix it was
    // written against has landed and the mechanism is proven.
    // The old pair asserted the defect-2 report (height gate NOT
    // met) from when riftEnd anchored the ring to the opener's
    // feet. EE 954 anchored feetY to the ring's own ground; since
    // then the probe crosses whenever its stance is a climbable
    // stair in the measured realm (Jenkins #15: "crossed ... up
    // a 3.00-block rise; |dy| there 2.01"; #16: "|dy| 1.01") and
    // reported NOT met only from wall stances / the wrong realm
    // (EE 1051 diagnoses above). With both premises repaired —
    // conCrossBack for the realm, the <= 1-block step rule for
    // the stance — the crossed outcome is deterministic, and
    // these checks assert it with the probe's own measured
    // numbers: a real rise of >= 2.4 blocks in the report, and
    // |dy| at closest approach inside the 2.4 gate the crossing
    // itself had to satisfy. The honesty condition is unchanged
    // (the probe's report must match the measured terrain and
    // the actual realm); what changed is which truthful report
    // the fixed traversal produces.
    const slopeRise = slopeOut.match(/up a ([\\d.]+)-block rise/);
    const slopeDy = slopeOut.match(/\\|dy\\| there ([\\d.]+)/);
    check("console: slope probe crosses dead-center on a climbable rise (defect 2 fixed, EE 954)",
      slopeOut.includes("PASS") && slopeOut.includes("crossed") &&
        !!slopeRise && Number(slopeRise[1]) >= 2.4,
      slopeOut.trim().slice(-300));
    check("console: slope probe reports the height gate met at the ring (|dy| < 2.4, EE 1051)",
      !!slopeDy && Number(slopeDy[1]) < 2.4,
      slopeOut.trim().slice(-300));""")

open(P, "w", encoding="utf-8").write(src)
print("EDIT OK")
