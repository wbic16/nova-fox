# DIAGNOSIS — ROW-84-SM: F-GAME-122, the Bouncer can be attacked — the missing smell→colour leg (EE 3272)

- Producer: claude-ni-knight. The console reports **Opus 5.5** (`claude-opus-5-5`), not Sonnet.
- Branch: `ee3272-row84-sm`.
- Base: exo `e52e4d5`, live build demo345 (`NF_SHIP_EE:3153`).
- Tree: `builds/demo346`, a copy-tree of demo345.

## 1. Is the row already complete? No.

The census verdict (PACKET-4, demo333) was: NOT, missing Sm. I re-read the leg on the current base, demo345.
- The only colour response to a landed strike on the Bouncer is the generic hit-heat in syncMonsterMeshes: `RED_HOT = STRUCK_AIR_SCENT` (#ff2418), lerped at heat × 0.55 / 0.85 with the 2 Hz `scentDangerPulse`. That is the M3 danger state every struck monster wears (rows 57/58). It is spillover, so it does not count.
- The Bouncer's resting scent halo (`scentColorFor("bouncer")`, swelling with the bounce cycle) is the kind's presence leg (row 80), not this row's event.
- Search run on demo345 `game3.js` / `world.js`:
  - `grep -n "84" game3.js` for row tags
  - `grep -n "scentClassFor\|scentHaloK\|SCENT_CLASSES\[" game3.js`
  - `grep -n "m5LandedStrikeRows\|monsterHitAt.set\|flashStrikeTell" game3.js`
- Finding: no row-84 smell assignment anywhere. The only row-84 records are `m5Seam(84, "own")` (So) and the M4 contact family (To).
- **Verdict: Sm NOT PRESENT on the base, so the build proceeds.** PIN-R84-0..5 fail by name on pristine demo345.

## 2. The new leg: where its mechanism lives, and the player path that invokes it

**Sm: a landed strike on the Bouncer answers in his own GROK-1B class.**

Mechanism, game3.js `// ROW84-SM-BEGIN … // ROW84-SM-END`, pure:
- `ROW84_SM` is the row record.
- `row84ScentClass(kind)` returns `scentClassFor(kind)` for `"bouncer"` and null for every other kind.
- `row84FlashHex` reads `SCENT_CLASSES[cls].hex`.
  - GROK-1B: bouncer → **S-METAL**, anchor **#ffa726** (KEPT, the class's own row).
  - S-DANGER can never be returned: state classes are refused.
- `row84FlashK(age, dist)` = `scentHaloK(0.75, dist) × (1 − age/450)²`.
  - 0.75 is GROK-1B's "peak" tier (KEPT: the Bouncer apex).
  - scentHaloK applies M3's distance law and the 0.85 cap.
- `row84StruckScent(m, now)` is the event: it records `ROW84_SEAMS[84]` and arms the flash on that monster's id.

Event site:
- `m5LandedStrikeRows(m)` (game3.js M5 block) calls `row84StruckScent(m, performance.now())` on the line after `if (m && m.kind === "bouncer") m5Seam(84, "own");`. This is row 84's own landed-strike recorder.
- It is typeof-guarded, so the M5 harness extractions stay silent.

Player path:
1. The fox strikes the Bouncer, through either `applyStrikeHit` (the dash/charged path) or `tryStrike` (the click/held/proximity path).
2. `sub.strikeMonster` lands and `hurtSeq` rises.
3. The landed-strike branch (`(m.hurtSeq || 0) > hurtBefore`) calls `m5LandedStrikeRows`, which calls `row84StruckScent`.
4. A glance (bracehold-style refusal) or a Small One dodge never reaches the branch.

Drawn: game3.js `// ROW84-RUNTIME-BEGIN … END`.
- `row84StepHalo(m, mesh, now)` is called at the end of `syncBouncer`, which `syncMonsterMeshes` runs for every visible Bouncer every frame.
- On the first landed strike it makes ONE `THREE.Sprite` with:
  - a shared radial-gradient texture
  - `color = #ffa726`
  - additive blending, depthWrite false
- The sprite is parented to the Bouncer mesh at the body centre (local y 0.82), so it rides the bounce arc, the breath and the fight-stage scale.
- Opacity follows `row84FlashK`, so the flash starts brightest and fades out over 450 ms.
- When the flash is spent, the sprite hides and the record clears. The record is also cleared when the mesh is removed.

What the player sees: the struck Bouncer's body burns red (the shared S-DANGER heat, unchanged) and, around it, a brass halo flashes and fades within half a second, in the colour of his own scent class. Hitting any other kind gives no brass flash.

Rules kept:
- **Colour does not lie.** The hex comes from GROK-1B's table through `scentClassFor` and `SCENT_CLASSES`; no hex is written by hand. S-METAL is "spring, brass, peg", the same smell the Bouncer's resting halo and pad already speak.
- **Separate from S-DANGER, and added to it.** The halo is not in `mesh.userData.mats`, so the danger lerp never touches it and it never touches the body's emissive. Red and brass stand apart in space and never mix into an ember-like hue (S-EMBER). The flash is 450 ms, shorter than the 700 ms heat, so the brass beat reads as its own.
- **No light.** A sprite is not a PointLight or SpotLight; the L3 lit + standing ≤ 9 bound is untouched. PIN-R84-5 runs the step with a fake THREE whose light constructors throw.
- **No shape change.** A camera-facing glow disk is a halo, not a silhouette; no GROK-1C verb is used or added.
- **CPU at rest:** one Map read per visible Bouncer per frame. The sprite is made once per Bouncer and re-used.

## 3. The other five legs (re-verified on the base, unchanged by this item)

| Leg | Status | Where |
|---|---|---|
| Si | present | `tryStrike` F-GAME-122 bouncer branch aims at the visible body/head (`bouncerMeshYOffsetAt`); hit heat on the struck body |
| So | present | `m5Seam(84, "own")` on a landed Bouncer strike, beside shipped A1/A3 + `sfx.monsterHurt("bouncer")` |
| To | present | landed-strike `impactSound(materialForKind("bouncer") = M4, "A1"/"A3")` |
| Ta | present (census) | the struck Bouncer's silhouette response |
| Ti | present | the bounce arc the aim follows per frame; the new flash itself is also a timed decay |

With Sm landed, row 84 carries all six legs by this producer's reading. **The census re-score decides; this note does not claim FULLY PRESENT for it.**

## 4. Pins (pre-registered in `builds/demo346/row84sm-pins.mjs`, run by test3.mjs)

| Pin | Checks |
|---|---|
| PIN-R84-0 | the block and the row record exist |
| PIN-R84-1 | the class comes from GROK-1B: S-METAL, #ffa726, never S-DANGER; every other kind gives null |
| PIN-R84-2 | the event fires only for the Bouncer and arms its flash |
| PIN-R84-3 | the time law: peak 0.75, strictly falling, spent at 450 ms, distance law, cap, shorter than the 700 ms heat |
| PIN-R84-4 | the wiring: the single call site in `m5LandedStrikeRows`; both strike paths reach it only inside their landed branch; syncBouncer draws it |
| PIN-R84-5 | the runtime with a fake THREE: nothing drawn before a strike; a brass additive halo at k 0.75, outside the body's mats; fades, hides and clears at 450 ms; re-uses its sprite; no light |
| PIN-R84-G (GUARD) | the shared S-DANGER heat and row 84's So record are as shipped |
| PIN-R84-B / -BG | pristine demo345 fails 0–5 by name and passes the GUARD |

Mutation checks were run on a scratch copy; each mutation is caught:

| Mutation | Caught by |
|---|---|
| kind gate removed | R84-1, R84-2 |
| hand-written ember hex | R84-1, R84-5 |
| flash 900 ms | R84-3 |
| event call deleted | R84-4 |
| halo step deleted | R84-4 |
| opacity pinned to 0 | R84-5 |
| NormalBlending | R84-5 |

## 5. Not verified, named plainly

- **Rendering is unseen.** This seat has no browser; per the brief I ran no browser automation and no e2e. The 450 ms, 2.4-block halo and the 0.75 peak are DERIVED values, and their look against each realm's sky by day and night needs a consumer or Will look.
- **I did not play this build through the MCP play server.** The node's server serves the build it was started against, and no demo346 play session was run. Every leg above is read from code, plus the fake-THREE runtime pin.
- **Rule 15 note:** the brief names `nova-fox-restructure/immersion-census-ee3080/RESULT.md`, which is not on exo at `e52e4d5`. I worked from my own PACKET-4 return on this node (`~/claude-work/census-ee3080/PACKET-4.md`) and from GROK-1B on exo.
- **Pending decision on a GUARD in-flight.** My first build placed the event call inside `tryStrike`, which broke PIN-GUARDIAN-3 (tryStrike must stay byte-identical). I moved the call into `m5LandedStrikeRows`, and `tryStrike` is now byte-identical to demo345. I report this because the consumer should know the GUARD constrains future row-84 work.
- No platform permission prompt appeared.
