#!/usr/bin/env python3
"""F-GAME-97 test3.mjs patcher: imports, 4 named stalker re-pins, pin section."""
import sys

D = sys.argv[1]
PINS = sys.argv[2]
path = f"{D}/test3.mjs"
src = open(path).read()

def rep(old, new, n=1):
    global src
    c = src.count(old)
    assert c == n, f"count {c} != {n} for {old[:90]!r}"
    src = src.replace(old, new)

# imports
rep("  angleWrap, turnHeadingToward, headingAimCell, facingErrorRad, monsterMeshYaw,",
    "  angleWrap, turnHeadingToward, headingAimCell, facingErrorRad, monsterMeshYaw,\n"
    "  monsterThreatStance, THREAT_LEAN_RAD, THREAT_CROUCH_FRAC, THREAT_LEAN_SHIFT, THREAT_STANCE_BOSS_FACTOR, STALK_PAUSE_TICKS,")

# named re-pins: the F-GAME-97 stalker's pause spends 3 ticks of the
# twelve-tick close; the arrival expectation is unchanged, the window
# grows by exactly the pause. Snare legs keep the 12-tick staging.
for name, fn, lane in [
    ("stratum", "stageStratum", None),
    ("reach", "stageReach", " (the stratum lane)"),
    ("pillar", "stagePillar", " (the stratum/reach lane)"),
    ("moss", "stageMoss", " (the stratum lane)"),
]:
    rep(f"const {fn} = (snareTicks) => {{", f"const {fn} = (snareTicks, ticks = 12) => {{")
    # first loop bound after the staging function's start
    i = src.index(f"const {fn} = (snareTicks, ticks = 12)")
    j = src.index("i < 12", i)
    src = src[:j] + "i < ticks" + src[j + len("i < 12"):]
    base = name + ": a stalker at normal pace — it closes and presses at the fox's side in "
    title_old = base + "twelve ticks" + (lane or "")
    title_new = base + "fifteen ticks (F-GAME-97 re-pin: the stalker's pause spends three of the twelve)" + (lane or "")
    rep(title_old, title_new)
    rep(f"{fn}(0) === 11, `gx=${{{fn}(0)}}`);", f"{fn}(0, 15) === 11, `gx=${{{fn}(0, 15)}}`);")

# pin section before the final summary
pins = open(PINS).read()
anchor = "console.log(`\\n${pass} passed, ${fail} failed`);"
assert src.count(anchor) == 1
src = src.replace(anchor, pins + "\n" + anchor)

open(path, "w").write(src)
print("test3.mjs patches ok")
