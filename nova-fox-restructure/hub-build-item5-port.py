#!/usr/bin/env python3
# Item #5 BUILD: port demo36 harness fixes onto demo43 (copy of demo42).
# Harness only: builds/demo43/cdp_test3.mjs. Segment splices extracted
# verbatim from builds/demo36/cdp_test3.mjs by markers; hard-fail on
# any anchor mismatch.
import pathlib, sys
r = pathlib.Path("builds")
src = (r/"demo36"/"cdp_test3.mjs").read_text(encoding="utf-8")
dst_path = r/"demo43"/"cdp_test3.mjs"
dst = dst_path.read_text(encoding="utf-8")
orig42 = (r/"demo42"/"cdp_test3.mjs").read_text(encoding="utf-8")
assert dst == orig42, "demo43 copy differs from demo42 before port"

def must(cond, msg):
    if not cond:
        print("PORT_FAIL:", msg); sys.exit(5)

def seg(t, start, end, start_occurrence=1):
    i = -1
    for _ in range(start_occurrence):
        i = t.index(start, i+1)
    j = t.index(end, i)
    return i, j

def splice(dst, src, s_start, s_end, d_start, d_end, label, d_start_occ=1, s_start_occ=1):
    si, sj = seg(src, s_start, s_end, s_start_occ)
    di, dj = seg(dst, d_start, d_end, d_start_occ)
    block = src[si:sj]
    out = dst[:di] + block + dst[dj:]
    print(f"{label}: spliced src[{si}:{sj}] ({len(block)} chars) over dst[{di}:{dj}]")
    return out

# --- Unit 1: helper block after walkThroughRift ---
si, sj = seg(src, "// Crossing walks (demo25, EE 980 BUILD return)", "async function mouse(")
helpers = src[si:sj]
must(all(n in helpers for n in ["walkUntilRealm","crossToRealm","crossInstrumented","portalDetail","walkVeer"]), "helper block content")
must("async function mouse(" not in helpers, "helper block overrun")
di = dst.index("async function mouse(")
dst = dst[:di] + helpers + dst[di:]
print("U1 helpers inserted:", len(helpers), "chars")

# --- Unit 3: keys-home leg ---
# dst start: last 'await key("1"' before the keys-home check; src start: EE 1029 comment
kcheck = 'check("keys still cross home after the gesture (through the rift)"'
di = dst.rindex('  await key("1", "Digit1");', 0, dst.index(kcheck))
dj = dst.index("  // THE DOOR STANDS")
si = src.index("  // EE 1029 (demo33) premise repair, on EE 992/1027 evidence:")
sj = src.index("  // THE DOOR STANDS")
dst = dst[:di] + src[si:sj] + dst[dj:]
print("U3 keys-home spliced")

# --- Units 2b/2c/4/5: standing door + portal regression whole segment ---
dst = splice(dst, src,
    "  // THE DOOR STANDS", "  // REPEATED DIGITS",
    "  // THE DOOR STANDS", "  // REPEATED DIGITS",
    "U4+U5 standing/portal")
must("if (!r) return false;" in dst, "faceTheRing guard missing")
must("if (!r) return { near: null, far: null };" in dst, "carryIds guard missing")
must('crossInstrumented("ashfall", 90000)' in dst, "standing link crossInstrumented missing")
must("await walkVeer()" in dst, "walkVeer call missing")

# --- Unit 7: economy delta baselines ---
dst = splice(dst, src,
    "  // THE ECONOMY", "  // THE LADDER SHOP",
    "  // THE ECONOMY", "  // THE LADDER SHOP",
    "U7 economy")
must("ecoBefore.tokens + 20" in dst, "eco delta missing")

# --- Unit 6: touch preamble ---
dst = splice(dst, src,
    '  // TOUCH (Will, 2026-11-26): "mobile needs a way to play."',
    '  await send("Emulation.setTouchEmulationEnabled"',
    '  // TOUCH (Will, 2026-11-26): "mobile needs a way to play."',
    '  await send("Emulation.setTouchEmulationEnabled"',
    "U6 touch preamble")
must('crossInstrumented("ashfall", 240000)' in dst, "touch crossInstrumented missing")

# --- Unit 8: fox-vision cross-back (insert before Arrival stance teleport) ---
si = src.index("  // EE 1029 (demo33) realm premise, on build #7 evidence:")
ci = src.index('  console.log("  .. fox-vision cross-back:', si)
sj = src.index('  await evalJs("NOVA_FOX3.teleportTo(8, 8)");', ci)
fv = src[si:sj]
must("gravityReadback" in fv and 'crossToRealm("nova")' in fv, "fox-vision block content")
anchor = '  await evalJs("NOVA_FOX3.teleportTo(8, 8)");\n  await sleep(300);\n  check("fox vision: Arrival is not the Hall",'
must(dst.count(anchor) == 1, f"fox-vision anchor count={dst.count(anchor)}")
dst = dst.replace(anchor, fv + anchor, 1)
print("U8 fox-vision cross-back inserted")
# detail-only: deep-room Hall check gains realm/pos/vision detail (demo36 body)
old_hall = '''  check("fox vision: the deep room is the Hall",
    await waitFor("NOVA_FOX3.foxVisionState().inHall", 5000, "hall entry"));'''
must(dst.count(old_hall) == 1, "hall check anchor")
si2 = src.index('  check("fox vision: the deep room is the Hall",')
sj2 = src.index("\n", src.index("vision=\" + JSON.stringify", si2)) + 1
# safer: take src lines up to the line ending with ')));' after si2
sj2 = src.index(")));\n", si2) + len(")));\n")
dst = dst.replace(old_hall, src[si2:sj2].rstrip("\n"), 1)
print("U8 hall detail spliced")

# --- Unit 9a: console intro + conRun + conCrossBack ---
dst = splice(dst, src,
    "  // --- the in-game test console (2026-11-26)",
    '  check("console: Backquote opens the in-game test console",',
    "  // --- the in-game test console (2026-11-26)",
    '  check("console: Backquote opens the in-game test console",',
    "U9a console intro/conCrossBack")
must("async function conCrossBack(realm)" in dst, "conCrossBack missing")

# --- Unit 9b: version check reads NF_SHIP_EE from build ---
dst = splice(dst, src,
    "  // EE 992 stale-pin fix:",
    '  check("console: purse reads the live economy state"',
    '  check("console: version reports the build\'s ship EE",',
    '  check("console: purse reads the live economy state"',
    "U9b version")
must('includes("EE 950")' not in dst, "stale EE 950 literal check remains")
must("NF_SHIP_EE:(\\d+)" in dst, "shipEE read missing")

# --- Unit 9c: measureTerrain + veer/straight/slope legs ---
dst = splice(dst, src,
    "  // Terrain at hand, measured off the live heightAt (surfaceY):",
    '  const runallOut = await conRun("runall");',
    "  // Terrain at hand, measured off the live heightAt (surfaceY):",
    '  const runallOut = await conRun("runall");',
    "U9c terrain/legs")
must("const measureTerrain" in dst, "measureTerrain missing")
must(dst.count("EE 1051 realm premise") >= 2, "realm-premise checks missing")

# --- Unit 10: idea-flush backlog loop ---
dst = splice(dst, src,
    "  // EE 1041 (demo35) flush-window repair",
    '  check("idea door: the flushed insert is one IDEA line',
    "  let ideaFlushed = false;",
    '  check("idea door: the flushed insert is one IDEA line',
    "U10 idea flush")
must("flushBacklog" in dst and "windows=" in dst, "flush backlog missing")

# --- Port: demo43 private CDP port 9463 ---
old_port = "const PORT = Number(process.env.NF_PORT || 9455); // demo42: its own private port (9455 \u2014 fresh: 9447 is demo41's,"
must(dst.count(old_port) == 1, f"port anchor count={dst.count(old_port)}")
dst = dst.replace(old_port,
    "const PORT = Number(process.env.NF_PORT || 9463); // demo43: its own private port (9463 \u2014 fresh: 9455 is demo42's, 9447 demo41's,", 1)
print("port set to 9463")

dst_path.write_text(dst, encoding="utf-8")
print("PORT_OK bytes=", len(dst))
