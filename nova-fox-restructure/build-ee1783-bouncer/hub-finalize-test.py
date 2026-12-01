#!/usr/bin/env python3
import pathlib, re
p = pathlib.Path.home() / "nf-build-ee1783/builds/demo177/test3.mjs"
s = p.read_text()

def rep(old, new, count=1):
    global s
    n = s.count(old)
    assert n == count, f"count {n} != {count} for: {old[:80]!r}"
    s = s.replace(old, new)

# imports: bouncerRises with the other Rises helpers
rep("mesaRises, mossRises, FLICKER_BURST_TICKS", "mesaRises, mossRises, bouncerRises, FLICKER_BURST_TICKS")
# imports: bouncer measures after the Prince import group
rep("princeBreathPeriodMs, princeBreathVisible, princeBreathScale,",
    "princeBreathPeriodMs, princeBreathVisible, princeBreathScale,\n  BOUNCER_APEX_HANG_MS, BOUNCER_BOUNCE_FRAMES, BOUNCER_FRAME_MS, BOUNCER_STRIPE_COUNT, BOUNCER_STRIPE_BASE_SPACING, BOUNCER_STRIPE_DRIFT, BOUNCER_SPRING_LEAD_MS, BOUNCER_SPRING_HZ, BOUNCER_SPRING_GAIN, BOUNCER_BOUNCE_HEIGHT, BOUNCER_LANDING_COMPRESSION, bouncerCycleMs, bouncerCycleIndexAt, bouncerPhaseMsAt, bouncerArcAt, bouncerMeshYOffsetAt, bouncerCompressionAt, bouncerStripeCount, bouncerStripeSpacingAt, bouncerStripeOffsetAt, bouncerNextLandingMs, bouncerSpringAtMs, bouncerSpringDue,")
# remove the fixture fallback destructure block (from the const { BOUNCER_ line through the bouncerSpringDue fallback line)
pat = re.compile(r"  const \{ BOUNCER_APEX_HANG_MS.*?\n  const bouncerSpringDue = WORLD\.bouncerSpringDue \|\| \(\(\) => -1\);\n", re.S)
s2, n = pat.subn("", s)
assert n == 1, f"fallback block removals: {n}"
s = s2
p.write_text(s)
print("test3.mjs finalized")
