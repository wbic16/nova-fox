#!/usr/bin/env python3
import pathlib, re
p = pathlib.Path.home() / "nf-build-ee1797/builds/demo179/test3.mjs"
s = p.read_text()

def rep(old, new, count=1):
    global s
    n = s.count(old)
    assert n == count, f"count {n} != {count} for: {old[:80]!r}"
    s = s.replace(old, new)

# imports: smallOneRises with the other Rises helpers
rep("mesaRises, mossRises, bouncerRises, FLICKER_BURST_TICKS", "mesaRises, mossRises, bouncerRises, smallOneRises, FLICKER_BURST_TICKS")
# imports: smallone measures after the Bouncer import group
rep("bouncerNextLandingMs, bouncerSpringAtMs, bouncerSpringDue,",
    "bouncerNextLandingMs, bouncerSpringAtMs, bouncerSpringDue,\n  SMALLONE_FLINCH_LEAD_MS, SMALLONE_EAR_SCALE, SMALLONE_BODY_SCALE, SMALLONE_VOICE_HZ, SMALLONE_VOICE_HZ2, SMALLONE_VOICE_GAIN, SMALLONE_VOICE_MS, smallOneEarScale, smallOneBodyScale, smallOneFlinchPoseAt,")
# remove the fixture fallback destructure block (from the const SMALLONE_ line through the smallOneFlinchPoseAt fallback line)
pat = re.compile(r"  const SMALLONE_FLINCH_LEAD_MS = WORLD\.SMALLONE_FLINCH_LEAD_MS \?\? -1;\n.*?  const smallOneFlinchPoseAt = WORLD\.smallOneFlinchPoseAt \|\| \(\(\) => \(\{ active: false, k: -1 \}\)\);\n", re.S)
s2, n = pat.subn("", s)
assert n == 1, f"fallback block removals: {n}"
s = s2
# bouncer cast-count pin: 17 -> 18 (a count pin, not a table pin — the new kind bumps the cast; bouncer's own tables stand, pinned unchanged in the smallone block)
rep('''  check("bouncer: the cast is now seventeen kinds — the sixteen shipped plus the bouncer alone",
    Object.keys(FIGHT_STAGE_TICKS).length === 17 && Object.keys(MONSTER_ACTIONS).length === 17);''',
    '''  check("bouncer: the cast was seventeen kinds at his ship — the sixteen shipped plus the bouncer alone (eighteen since EE 1797's small one; the bouncer's own tables stand unchanged, pinned in his block and the smallone block alike)",
    Object.keys(FIGHT_STAGE_TICKS).length === 18 && Object.keys(MONSTER_ACTIONS).length === 18);''')
# pin fix 1 (mesh): anchor the PointLight slice inside the mesh branch (the bouncer idiom), and pin the live-scale ternary
rep('''    gameSrc.includes('if (kind === "smallone")') &&
    gameSrc.includes("g.scale.setScalar(SMALLONE_BODY_SCALE)") &&
    gameSrc.includes("SMALLONE_EAR_SCALE") &&
    gameSrc.includes("g.userData.smallOneEars") &&
    !gameSrc.slice(gameSrc.indexOf('if (kind === "smallone")'), gameSrc.indexOf("g.userData.mats = mats")).includes("THREE.PointLight"));''',
    '''    gameSrc.includes('if (kind === "smallone") {\\n    // THE SMALL ONE (F-GAME-90 §4 item 4, EE 1795-1796): a NEW') &&
    gameSrc.includes("g.scale.setScalar(SMALLONE_BODY_SCALE)") &&
    gameSrc.includes('m.kind === "smallone" ? SMALLONE_BODY_SCALE') &&
    gameSrc.includes("SMALLONE_EAR_SCALE") &&
    gameSrc.includes("g.userData.smallOneEars") &&
    !gameSrc.slice(gameSrc.indexOf("a very small figure after Shepard"), gameSrc.indexOf("g.userData.mats = mats")).includes("THREE.PointLight"));''')
# pin fix 2 (world slices): the short Bracehold anchor has an earlier occurrence (the _braceAcc ledger comment) — use the pace block's full first line, scoped to the smallone block
i = s.index("// --- THE SMALL ONE")
head, tail = s[:i], s[i:]
n = tail.count('worldSrc.indexOf("THE BRACEHOLD: its own pace")')
assert n == 2, f"bracehold anchor occurrences in smallone block: {n}"
tail = tail.replace('worldSrc.indexOf("THE BRACEHOLD: its own pace")', 'worldSrc.indexOf("THE BRACEHOLD: its own pace — slow by nature")')
s = head + tail
p.write_text(s)
print("test3.mjs finalized")
