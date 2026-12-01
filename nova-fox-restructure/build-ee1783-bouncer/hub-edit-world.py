#!/usr/bin/env python3
import pathlib
p = pathlib.Path.home() / "nf-build-ee1783/builds/demo177/world.js"
s = p.read_text()

def rep(old, new, count=1):
    global s
    n = s.count(old)
    assert n == count, f"count {n} != {count} for: {old[:80]!r}"
    s = s.replace(old, new)

# 1. FIGHT_STAGE_TICKS — bouncer after moss, before guardian
rep('  guardian: [10, 24], // Keeper: Woken at 10, Heart-Bared at 24',
    '  bouncer: [6, 18], // THE BOUNCER: Sprung at 6, Loose at 18 — the pale\'s tick pair on a timing monster; it kindles on the hang\'s clock, not the ground\'s\n  guardian: [10, 24], // Keeper: Woken at 10, Heart-Bared at 24')
# 2. FIGHT_STAGE_NAMES
rep('  guardian: ["Keeper", "Woken", "Heart-Bared"],',
    '  bouncer: ["Crouched", "Sprung", "Loose"],\n  guardian: ["Keeper", "Woken", "Heart-Bared"],')
# 3. MONSTER_ACTIONS
rep('  guardian: ["shadow-spit", "roar"],',
    '  bouncer: ["lunge", "spit", "guard"], // THE BOUNCER: lunge first, spit second — the surface/flicker cycle reused (the brace-free space is exhausted; reuse is the cast\'s own precedent); its identity is its bounce, not its cycle; all three verbs already exist\n  guardian: ["shadow-spit", "roar"],')
# 4. FIGHT_ACTION_BASE_TICKS
rep('mesa: 6, moss: 6 };', 'mesa: 6, moss: 6, bouncer: 5 };')
# 5. hp chains (monsterMaxHp + spawnMonster spawnHp) — both occurrences
rep('kind === "mesa" ? 2', 'kind === "bouncer" ? 2 : kind === "mesa" ? 2', count=2)
# 6. rise chain — bouncer after flicker
rep('''          ? "flicker" // THE FLICKER: a Nova Prime scroll that would rise a surface thing rises a flicker instead when its hash says so (one in five — see flickerRises)''',
    '''          ? "flicker" // THE FLICKER: a Nova Prime scroll that would rise a surface thing rises a flicker instead when its hash says so (one in five — see flickerRises)
          : realmId === "nova" && bouncerRises(r.seed, sx, sy)
            ? "bouncer" // THE BOUNCER: a Nova Prime scroll that would rise a surface thing rises a bouncer instead when its hash says so (one in four — see bouncerRises); placed AFTER the flicker branch, so in Nova Prime the flicker keeps precedence and the bouncer's effective rise is (4/5)x(1/4) = 1/5 — every other realm's chain is untouched''')
# 7. full-cast kind lists (mesa+moss lists) — add bouncer
n = s.count('m.kind === "mesa" || m.kind === "moss"')
print("kind-list occurrences:", n)
assert n == 7, n  # 2452, 2465, 2500, 2718, 3114 (cap), 3175, 3416 (scar-abroad condition)
s = s.replace('m.kind === "mesa" || m.kind === "moss"', 'm.kind === "mesa" || m.kind === "moss" || m.kind === "bouncer"')
# 8. role — hunter after mesa's role line
rep('''        : kind === "mesa" ? "hunter" // THE MESA: always a hunter, never a stalker — it comes straight at the fox across the steps, alone on the terraces''',
    '''        : kind === "mesa" ? "hunter" // THE MESA: always a hunter, never a stalker — it comes straight at the fox across the steps, alone on the terraces
        : kind === "bouncer" ? "hunter" // THE BOUNCER: always a hunter, never a stalker — it comes straight at the fox, alone on the bounce''')
# 9. display-name chains (glance / struck / scar-abroad / morph) — 4 occurrences
n = s.count('m.kind === "mesa" ? "mesa" : m.kind === "moss" ? "moss" :')
print("name-chain occurrences:", n)
assert n == 4, n
s = s.replace('m.kind === "mesa" ? "mesa" : m.kind === "moss" ? "moss" :',
              'm.kind === "mesa" ? "mesa" : m.kind === "moss" ? "moss" : m.kind === "bouncer" ? "bouncer" :')
# 10. (scar-abroad condition list at 3416 was covered by step 7's replace-all.)
# 11. bouncerRises after mossRises
rep('''export function mossRises(seed, sx, sy) {
  return kernels.hash(`${seed}|moss|${sx},${sy}`) % 4 === 0;
}''',
    '''export function mossRises(seed, sx, sy) {
  return kernels.hash(`${seed}|moss|${sx},${sy}`) % 4 === 0;
}

// THE BOUNCER: whether a Nova Prime scroll rises a bouncer instead
// of a surface thing — one in four, hashed on the scroll's own
// identity, exactly the huskRises idiom (his own salt: |bouncer|).
export function bouncerRises(seed, sx, sy) {
  return kernels.hash(`${seed}|bouncer|${sx},${sy}`) % 4 === 0;
}''')

# 12. measures block — before THE BRACEHOLD pace block (which follows the Prince block)
measures = '''
// THE BOUNCER (F-GAME-90 §4 item 4, EE 1782 design): a NEW KIND —
// §3.6's subspace figure maps to no shipped kind (the five redesign
// slices took flicker/surface/guardian/pillar/mesa, and no other
// kind bounces), so he is authored whole in the new-kind idiom:
// kind id "bouncer", hp 2, FIGHT_STAGE_TICKS [6, 18], stage names
// [Crouched, Sprung, Loose], MONSTER_ACTIONS [lunge, spit, guard],
// FIGHT_ACTION_BASE_TICKS 5, hunter, solitary, carriable,
// cap-counted, visibility default (phase 0 only), NO MONSTER_ACCEL
// entry (default 1.0), scar-only on death. Native to Nova Prime:
// bouncerRises 1-in-4, placed in the rise chain AFTER flickerRises.
// His wrongness is motion, stripes and sound alone (§3.6 pins no
// face measure and none is invented): he hangs at the apex 350 ms
// too long, lands without compression, bounces on a prime count of
// frames, his stripe spacing drifts 2% per bounce, and the spring
// of him sounds BEFORE the landing it belongs to. Monsters have no
// native Y, so the bounce is a MESH-ONLY arc (the wisp-bob /
// cuteMotion-hop / F-GAME-95 precedents): the helpers below are
// pure reads of a bounce clock — no movement, velocity, accel,
// position or fight code reads them, ever; no new physics.
export const BOUNCER_APEX_HANG_MS = 350; // +0.35 s at the top of every bounce, exactly as designed
export const BOUNCER_BOUNCE_FRAMES = 47; // a prime count of frames per full bounce cycle, exactly as designed
export const BOUNCER_FRAME_MS = 1000 / 60; // the realm's frame quantum the cycle count is counted in
export const BOUNCER_STRIPE_COUNT = 9; // the stripe count — constant; it is the SPACING that drifts (below)
export const BOUNCER_STRIPE_BASE_SPACING = 0.11; // local units between stripe centres at bounce zero
export const BOUNCER_STRIPE_DRIFT = 1.02; // spacing x1.02 per bounce, accumulating over the encounter, exactly as designed
export const BOUNCER_SPRING_LEAD_MS = 180; // the spring sounds 180 ms BEFORE the landing it belongs to, exactly as designed
export const BOUNCER_SPRING_HZ = 2400; // a dry spring twang
export const BOUNCER_SPRING_GAIN = 0.12;
export const BOUNCER_BOUNCE_HEIGHT = 0.85; // the mesh arc's height, local units — view only
export const BOUNCER_LANDING_COMPRESSION = 0; // he lands without compression: no squash, no settle, ever
export function bouncerCycleMs() { return BOUNCER_BOUNCE_FRAMES * BOUNCER_FRAME_MS; }
export function bouncerCycleIndexAt(elapsedMs) { return Math.floor(Math.max(0, elapsedMs || 0) / bouncerCycleMs()); }
export function bouncerPhaseMsAt(elapsedMs) { const c = bouncerCycleMs(); return ((Math.max(0, elapsedMs || 0) % c) + c) % c; }
// The arc: rise, HANG at the apex for BOUNCER_APEX_HANG_MS, fall.
// Rise and fall split what the hang leaves, evenly.
export function bouncerArcAt(elapsedMs) {
  const cycle = bouncerCycleMs();
  const phase = bouncerPhaseMsAt(elapsedMs);
  const hang = BOUNCER_APEX_HANG_MS;
  const leg = Math.max(1, (cycle - hang) / 2);
  const hanging = phase >= leg && phase < leg + hang;
  let h;
  if (phase < leg) h = phase / leg;
  else if (hanging) h = 1;
  else h = Math.max(0, 1 - (phase - leg - hang) / leg);
  return { cycle: bouncerCycleIndexAt(elapsedMs), phaseMs: phase, height: h, hanging, apex: h >= 1 };
}
export function bouncerMeshYOffsetAt(elapsedMs) { return bouncerArcAt(elapsedMs).height * BOUNCER_BOUNCE_HEIGHT; }
export function bouncerCompressionAt(elapsedMs) { return BOUNCER_LANDING_COMPRESSION; } // always 0: the spring never shortens
export function bouncerStripeCount() { return BOUNCER_STRIPE_COUNT; }
export function bouncerStripeSpacingAt(bounceCount) {
  const n = Math.max(0, Math.floor(bounceCount || 0));
  return BOUNCER_STRIPE_BASE_SPACING * Math.pow(BOUNCER_STRIPE_DRIFT, n);
}
export function bouncerStripeOffsetAt(index, bounceCount) {
  const i = Math.max(0, Math.min(BOUNCER_STRIPE_COUNT - 1, Math.floor(index || 0)));
  return (i - (BOUNCER_STRIPE_COUNT - 1) / 2) * bouncerStripeSpacingAt(bounceCount);
}
// Landings fall on cycle boundaries; the spring belongs to the
// NEXT landing and sounds BOUNCER_SPRING_LEAD_MS before it.
export function bouncerNextLandingMs(elapsedMs) { return (bouncerCycleIndexAt(elapsedMs) + 1) * bouncerCycleMs(); }
export function bouncerSpringAtMs(elapsedMs) { return bouncerNextLandingMs(elapsedMs) - BOUNCER_SPRING_LEAD_MS; }
export function bouncerSpringDue(elapsedMs, lastCycle) {
  const c = bouncerCycleIndexAt(elapsedMs);
  return c !== (lastCycle === undefined ? -1 : lastCycle) && (elapsedMs || 0) >= bouncerSpringAtMs(elapsedMs) ? c : -1;
}
'''
rep("\n// THE BRACEHOLD: its own pace", measures + "\n// THE BRACEHOLD: its own pace")
p.write_text(s)
print("world.js edits OK")
