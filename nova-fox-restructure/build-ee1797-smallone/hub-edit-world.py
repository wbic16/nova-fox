#!/usr/bin/env python3
import pathlib
p = pathlib.Path.home() / "nf-build-ee1797/builds/demo179/world.js"
s = p.read_text()

def rep(old, new, count=1):
    global s
    n = s.count(old)
    assert n == count, f"count {n} != {count} for: {old[:80]!r}"
    s = s.replace(old, new)

# 1. FIGHT_STAGE_TICKS — smallone before guardian
rep('  guardian: [10, 24], // Keeper: Woken at 10, Heart-Bared at 24',
    '  smallone: [5, 15], // THE SMALL ONE: Startled at 5, Scattered at 15 — the flicker\'s tick pair on the roster\'s mercy lesson; he startles early and scatters fast\n  guardian: [10, 24], // Keeper: Woken at 10, Heart-Bared at 24')
# 2. FIGHT_STAGE_NAMES
rep('  guardian: ["Keeper", "Woken", "Heart-Bared"],',
    '  smallone: ["Huddled", "Startled", "Scattered"],\n  guardian: ["Keeper", "Woken", "Heart-Bared"],')
# 3. MONSTER_ACTIONS
rep('  guardian: ["shadow-spit", "roar"],',
    '  smallone: ["lunge", "spit", "guard"], // THE SMALL ONE: lunge first, spit second — the surface/flicker/bouncer cycle reused (reuse is the cast\'s own precedent); he answers only when struck, but he does answer; all three verbs already exist\n  guardian: ["shadow-spit", "roar"],')
# 4. FIGHT_ACTION_BASE_TICKS
rep('mesa: 6, moss: 6, bouncer: 5 };', 'mesa: 6, moss: 6, bouncer: 5, smallone: 5 };')
# 5. MONSTER_ACCEL — smallone at 2.0, the shipped ceiling
rep('export const MONSTER_ACCEL = { surface: 1.0, flicker: 2.0, husk: 0.5, bracehold: 0.5, guardian: 1.0, withe: 2.0 }; // THE WITHE: the flicker\'s spool value (2.0) on a continuously-moving hunter — no burst clock, no stop',
    'export const MONSTER_ACCEL = { surface: 1.0, flicker: 2.0, husk: 0.5, bracehold: 0.5, guardian: 1.0, withe: 2.0, smallone: 2.0 }; // THE WITHE: the flicker\'s spool value (2.0) on a continuously-moving hunter — no burst clock, no stop // THE SMALL ONE: "very fast" at that same shipped ceiling (2.0) — no spool above 2.0 exists and none is created')
# 6. hp chains (monsterMaxHp + spawnMonster spawnHp) — both occurrences
rep('kind === "bouncer" ? 2', 'kind === "smallone" ? 2 : kind === "bouncer" ? 2', count=2)
# 7. rise chain — smallone after bouncer
rep('''          : realmId === "nova" && bouncerRises(r.seed, sx, sy)
            ? "bouncer" // THE BOUNCER: a Nova Prime scroll that would rise a surface thing rises a bouncer instead when its hash says so (one in four — see bouncerRises); placed AFTER the flicker branch, so in Nova Prime the flicker keeps precedence and the bouncer's effective rise is (4/5)x(1/4) = 1/5 — every other realm's chain is untouched''',
    '''          : realmId === "nova" && bouncerRises(r.seed, sx, sy)
            ? "bouncer" // THE BOUNCER: a Nova Prime scroll that would rise a surface thing rises a bouncer instead when its hash says so (one in four — see bouncerRises); placed AFTER the flicker branch, so in Nova Prime the flicker keeps precedence and the bouncer's effective rise is (4/5)x(1/4) = 1/5 — every other realm's chain is untouched
            : realmId === "nova" && smallOneRises(r.seed, sx, sy)
              ? "smallone" // THE SMALL ONE: a Nova Prime scroll that would rise a surface thing rises a small one instead when its hash says so (one in four — see smallOneRises); placed AFTER the bouncer branch, so in Nova Prime the flicker and the bouncer keep precedence and the small one's effective rise is (4/5)x(3/4)x(1/4) = 3/20 — every other realm's chain is untouched''')
# 8. full-cast kind lists — add smallone to six lists (NOT the engage-on-sight list at the FAMILIAR_RANGE engage site: he never engages on sight)
rep('|| m.kind === "bouncer") {', '|| m.kind === "bouncer" || m.kind === "smallone") {', count=2)  # reengage hysteresis + rest/home upkeep
rep('|| m.kind === "bouncer") && (m.engaged || m.aggro)) {', '|| m.kind === "bouncer" || m.kind === "smallone") && (m.engaged || m.aggro)) {')
rep('|| m.kind === "bouncer") && m.realmId === realmId) n++;', '|| m.kind === "bouncer" || m.kind === "smallone") && m.realmId === realmId) n++;')
rep('|| m.kind === "bouncer") && m.engaged) this._disengage(m);', '|| m.kind === "bouncer" || m.kind === "smallone") && m.engaged) this._disengage(m);')
rep('|| m.kind === "bouncer") && m.nativeRealmId && m.nativeRealmId !== m.realmId', '|| m.kind === "bouncer" || m.kind === "smallone") && m.nativeRealmId && m.nativeRealmId !== m.realmId')
# (role chain: NO entry — the fallback ": kind" gives him the kind-name role, the design pin)
# 9. display-name chains (glance / struck / scar-abroad / morph) — 4 occurrences
rep('m.kind === "bouncer" ? "bouncer" :', 'm.kind === "bouncer" ? "bouncer" : m.kind === "smallone" ? "small one" :', count=4)
# 10. home scar detail — for this kind only, the book remembers by name
rep(': "struck out of the world; the place keeps the scar");',
    ': m.kind === "smallone" ? "the Small One was struck out of the world; the book remembers" : "struck out of the world; the place keeps the scar"); // THE SMALL ONE: killed at home, his scar line names him — the book remembers which foxes did (EE 1795-1796 design pin); every other kind\'s generic line stands')
# 11. smallOneRises after bouncerRises
rep('''export function bouncerRises(seed, sx, sy) {
  return kernels.hash(`${seed}|bouncer|${sx},${sy}`) % 4 === 0;
}''',
    '''export function bouncerRises(seed, sx, sy) {
  return kernels.hash(`${seed}|bouncer|${sx},${sy}`) % 4 === 0;
}

// THE SMALL ONE: whether a Nova Prime scroll rises a small one
// instead of a surface thing — one in four, hashed on the scroll's
// own identity, exactly the huskRises idiom (his own salt:
// |smallone|).
export function smallOneRises(seed, sx, sy) {
  return kernels.hash(`${seed}|smallone|${sx},${sy}`) % 4 === 0;
}''')
# 12. measures block — after the Bouncer block (bouncerSpringDue), before the Bracehold pace block
measures = '''
// THE SMALL ONE (F-GAME-90 §4 item 4, EE 1795-1796 design): a NEW
// KIND — §3.6's second subspace figure maps to no shipped kind (no
// kind is very small, the two fast kinds are taken or pinned, and
// his non-threat teaching contradicts the hunter/stalker roles),
// so he is authored whole in the new-kind idiom: kind id
// "smallone", hp 2, FIGHT_STAGE_TICKS [5, 15], stage names
// [Huddled, Startled, Scattered], MONSTER_ACTIONS [lunge, spit,
// guard], FIGHT_ACTION_BASE_TICKS 5, MONSTER_ACCEL 2.0, role =
// the kind-name FALLBACK (no role-chain entry: he never hunts,
// stalks, or aggros on sight — he enters a fight only when
// struck, by strikeMonster's universal aggro, and then answers
// with his repertoire), carriable, cap-counted, visibility
// default (phase 0 only), scar-only on death — with one
// distinction no kind has: killed at home, his scar line names
// him ("the Small One was struck out of the world; the book
// remembers"); every other kind's generic line stands. Native to
// Nova Prime: smallOneRises 1-in-4, placed in the rise chain
// AFTER bouncerRises — effective (4/5)x(3/4)x(1/4) = 3/20.
// His wrongness is kindness (§3.6): he FLINCHES from the fox — a
// full-body startle 120 ms before the fox's own action lands, as
// if he heard it first. The -120 ms is a fiction of perception,
// not of the clock (the EE 1795-1796 route (a) pin): the fox's
// strike lands synchronously, so the startle is keyed to the
// swing's start (the view writes a per-kind timestamp at the
// showSwing() moment) and posed mesh-only by syncSmallOne across
// SMALLONE_FLINCH_LEAD_MS while the swing arc travels — damage
// still applies synchronously, exactly as shipped for every
// kind, and no movement, velocity, accel, position or fight code
// reads the pose, ever; no strike is gated, bonused or refused
// by it. His ears are +25% (§3.6 pins the number) and never move
// — no flick, no lag is imported (the Prince's ear-flick and
// Long-Ears' lags stay theirs); the flinch is his only motion.
// §3.6 pins no face measure and none is invented. No new physics.
export const SMALLONE_FLINCH_LEAD_MS = 120; // the startle's window: he flinches 120 ms before the fox's action lands, exactly as designed
export const SMALLONE_EAR_SCALE = 1.25; // his ears at +25% over the mesh's base ear size, exactly as designed
export const SMALLONE_BODY_SCALE = 0.6; // "very small": the mesh group's scale — below the cast's smallest shipped group scale, the undercut's 0.95
export const SMALLONE_VOICE_HZ = 880; // the voice-shaped noise: a first formant-like blip, rising as if a word were starting...
export const SMALLONE_VOICE_HZ2 = 1170; // ...and a second that stops before it resolves into one
export const SMALLONE_VOICE_GAIN = 0.1;
export const SMALLONE_VOICE_MS = 90; // the whole phrase is shorter than the flinch window — it never finishes becoming a word
export function smallOneEarScale() { return SMALLONE_EAR_SCALE; }
export function smallOneBodyScale() { return SMALLONE_BODY_SCALE; }
// The startle's shape across the swing window: nothing before the
// swing, a full-body crouch-lean peaking mid-window, gone at the
// window's end (the perceived landing). Pure — the view poses it.
export function smallOneFlinchPoseAt(elapsedMs) {
  const e = elapsedMs || 0;
  if (e < 0 || e >= SMALLONE_FLINCH_LEAD_MS) return { active: false, k: 0 };
  return { active: true, k: Math.sin((e / SMALLONE_FLINCH_LEAD_MS) * Math.PI) };
}
'''
rep('''export function bouncerSpringDue(elapsedMs, lastCycle) {
  const c = bouncerCycleIndexAt(elapsedMs);
  return c !== (lastCycle === undefined ? -1 : lastCycle) && (elapsedMs || 0) >= bouncerSpringAtMs(elapsedMs) ? c : -1;
}
''', '''export function bouncerSpringDue(elapsedMs, lastCycle) {
  const c = bouncerCycleIndexAt(elapsedMs);
  return c !== (lastCycle === undefined ? -1 : lastCycle) && (elapsedMs || 0) >= bouncerSpringAtMs(elapsedMs) ? c : -1;
}
''' + measures)
p.write_text(s)
print("world.js edits OK")
