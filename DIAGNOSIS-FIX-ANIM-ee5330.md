# DIAGNOSIS — FIX-ANIM (EE 5330): enemies animated, keyframe/kinematics (F-GAME-148)

Seat claude-ni-knight (Opus 5.5 console). Branch `ee5330-fix-anim` off origin/exo c0c98018878c080093b0539234145fcc57f52cde (NF_SHIP_EE:4517). Tree builds/demo369.
Will, 2026-12-16 21:28 CST, verbatim: "enemies aren't animated - we need keyframe/kinematics". Earlier, 2026-12-06: "enemies should use keyframe animation to appear more life-like." Stillness bound, 2026-12-06: "stillness is exiled in all reference frames - stillness is death".

## 1. What Will saw, and why
The KEYFRAME-ANIM system (EE 3052, claude-elven-path) is ALREADY IN exo: `builds/demo369/keyframes.js` (cycle data + the one law KF-COS), the `KEYFRAME-ANIM-GAME` block in game3.js (`syncWithe`), and `keyframe-pins.mjs` (PIN-KF-1..10). They shipped at EE 3074 (ship 27). But by its own scope it keyed **one kind, the withe** ("the rest of the roster is follow-on work, NOT this item"; `kfCyclesFor(kind)` was `null` for the other 17). Every other kind rendered through the generic path: the shared brick body plus four **legs that never moved**, a ±5% breath, and the F-GAME-127 interpolated base position. So a hunter crossing the ground was a rigid block sliding on still legs. That is exactly "static shapes that slide". F-GAME-148 is the follow-on the EE 3052 design named.

## 2. What was ported, and the forced changes
- **Branch `ee3052-keyframe-anim` @ 694d8fe is not on origin.** `git ls-remote` shows no such ref, and the commit is in neither local clone. The system it built is already in exo's tree byte-for-byte, though: demo368's keyframes.js equals exo's demo369 copy. So no file-level port was needed. The design was read from `DESIGN-KEYFRAME-ANIM-ee3052.md` at the repo root.
- **Idiom preserved:**
  - A cycle is data: named keys, with pose parameters at named beats.
  - There is one pure law (KF-COS), a function of cycle phase only.
  - The phase offset is a hash of the monster id, so no two creatures move in unison.
  - Action cycles are additive one-shots over the looping base.
  - The stillness bound and eps are unchanged: 400 ms, 0.03 of scale.
  - `KF_PARAMS` is unchanged: scaleY, leanFwd, bob, swing.
- **Extensions (named; none change the law or the withe):**
  - `kfLoop4(periodMs, names, plant, push)`: the trot form. Beats 3-4 are beats 1-2 with the swing reversed.
  - `kfShot(periodMs, names, wind, strike, recover)`: the withe's action shape (rest, then wind at 0.3, strike at 0.5, recover at 0.75, back to exactly zero at 1). Both builders emit ordinary named-key cycles.
  - `KF_ROSTER` is merged into `KF_CYCLES`, so the withe's literal stays byte-identical and first.
  - `KF_LEG_SIGN = [1,-1,-1,1]`: the trot's diagonal pairs.
  - `swing` keeps its design meaning ("strand/appendage sway"). The legs are appendages.
- **Engine-extraction placement:** ENGINE-EXTRACTION.md is not committed to exo. keyframes.js is already a pure, bundled helper module (build3.py line 412, unchanged), which is the package the design chose. It stays there and build3.py is untouched (PIN-KF-10 holds).
- **Forced change (sandbox):**
  - The new attack-event line in `stepFightEvents` reads `typeof kfCyclesFor === "function" && …`.
  - The suite evaluates a slice of that handler in a sandbox without the keyframe module (F-GAME-44 (EE 1446) (a)). Without the guard it threw a ReferenceError.
  - The `typeof row125ThreatFire === "function"` line in the same tree is the precedent.

## 3. Per-kind cycle coverage (every kind buildMonsterMesh renders — FIGHT_STAGE_NAMES, 18)
Periods in ms. Locomotion is a 4-beat loop. Action is an additive one-shot started by the kind's attack event (lunge / spit / shadow-spit). Sleep applies to kinds that rest by day (`nocturnalStateFor .resting`).

| kind | locomotion | action | sleep |
|---|---|---|---|
| withe | 840 (gather/reach/gather2/reach2) | 700 (windup/spit/recover) | 5200 (exhale/drift-in/inhale/drift-out) |
| surface (Honeybear) | 1150 (amble/lift/amble2/lift2) | 700 (rear/lunge/settle) | — |
| husk | 1100 (stomp/heave/stomp2/heave2) | 760 (heave/spit/slump) | — |
| flicker (Whistler) | 800 (lope/rise/lope2/rise2) | 600 (coil/dart/unwind) | — |
| bracehold | 1000 (brace/shift/brace2/shift2) | 720 (crouch/shove/reset) | — |
| undercut | 720 (skim/carve/skim2/carve2) | 600 (draw/cut/follow) | — |
| stratum | 960 (settle/shear/settle2/shear2) | 800 (fault/slip/lock) | — |
| thicket | 1180 (rustle/sway/rustle2/sway2) | 760 (gather/lash/rest-in) | — |
| bloom | 1300 (close/open/close2/open2) | 700 (swell/burst/fold) | — |
| reach | 880 (plant/push/plant2/push2) | 640 (extend/cross/return) | — |
| pale | 1040 (drift/lift/drift2/lift2) | 700 (gather/spit/scatter) | — |
| pillar (Long-Ears) | 1400 (post/shift/post2/shift2) | 760 (rise/strike/settle) | 4800 (settle/drift-in/lift/drift-out) |
| mesa (Prince) | 1200 (pace/carry/pace2/carry2) | 760 (draw/strike/compose) | — |
| moss | 1500 (spread/creep/spread2/creep2) | 820 (swell/smother/ebb) | — |
| bouncer | 940 (squash/spring/squash2/spring2) | 600 (coil/launch/land) | — |
| smallone | 520 (scurry/hop/scurry2/hop2) | 480 (tuck/nip/scamper) | — |
| guardian (Captain) | 1400 (roll/peg/roll2/peg2) | 900 (draw/spit/rock) | — |
| wisp | 2400 (hover/rise/hover2/rise2) | — (never attacks: MONSTER_ACTIONS.wisp = []) | — |

Amplitudes and periods are DERIVED from each kind's shipped character:
- body scale and accel set the period;
- the epithet sets the beat names, so heavy kinds are slow and deep while small and fast kinds are quick and shallow.

How it is wired (game3.js):
- **Legs:** `buildMonsterMesh` tags the shared brick legs (`g.userData.kfLegs`), keeping only legs still parented after a whole rebuild.
- **Player:** `syncKeyframed` (marked `FIX-ANIM-GAME-BEGIN/END`) is called once per monster in `syncMonsterMeshes`, after every per-kind sync and before the charm motion. It composes additively (scale.y ×, rotation.z −=, position.y +=) and assigns the leg rotations.
- **Attacks:** `stepFightEvents` starts each kind's action on its attack.

## 4. Kinds not fully reached, and why (nothing silently scoped down)
- **Every kind's body is keyed.** No rendered kind is left static.
- **Captain, Honeybear, Whistler: body keyed, legs not.** Their shapes are rebuilt whole (`g.clear()`) on their own legs, which their bespoke syncs already pose (captainLegs / honeybearLegs / whistlerLegs). The roster player keys their body (squash, lean, bob, action) and leaves their legs to their syncs. Keying their limbs means re-authoring those syncs as cycle data, which is a follow-on. `syncWhistler` is untouched (PIN-KF-8).
- **The withe:** unchanged; she keeps her own player. Her strands are her keyed limbs, and her four brick legs stay unposed as shipped (she "hangs in the strands").
- **Pillar asleep:** `scaleY` is keyed at 1 in its sleep cycle, because its breath is `sleepRenderTerms`' (the shipped ACTIVE-SLEEP breath). Keying it again would double-breathe, the defect DIAGNOSIS-KEYFRAME §5 retired for the withe. Its keyed rest is lean, settle, and a leg drift in quadrature: 0.054 worst window, above the 0.03 bound.
- **Bouncer:** `bob` is keyed 0 in every cycle, since his arc is `syncBouncer`'s and a keyed bob would double it. Squash, lean and legs are keyed.
- **Wisp:** no action cycle, because it never attacks.
- **Withdrawing / sluggish nocturnals** (mesa by day; flicker, thicket sluggish): they keep their locomotion loop. Only `resting` switches to a sleep cycle, as in the design.

## 5. The stillness bound carried
- Values: `KF_STILLNESS_BOUND_MS = 400`, `KF_MOTION_EPS = 0.03`, unchanged.
- How PIN-ANIM-2 measures it: through the real players, over a full cycle of every kind's locomotion, every sleeper's sleep, and across every action.
- Result: the worst window over the roster is **0.040**, which is the withe's shipped sleep cycle. Every new cycle is at or above it; the new minimum is pillar sleep at 0.054.
- The pin caught one real violation during authoring. Pillar sleep at 5600 ms with ±0.04 lean measured 0.020. It was re-authored at 4800 ms with ±0.06 lean / ±0.05 settle / ±0.2 drift.

## 6. Pins (fixanim-pins.mjs; PIN-KF-1..5 of the ee3052 brief, adapted)
- **PIN-ANIM-1** (played-path cycle visibility, unit-level): for each of the 18 kinds, the real player wears every named locomotion key in sequence, and the limbs stride (the legs trot in diagonal opposition, or the withe's strands sweep).
- **PIN-ANIM-2:** the stillness bound, measured as in §5.
- **PIN-ANIM-3:** each of the 17 attackers' action fires on its attack event:
  - it departs at least 1 scale unit mid-action;
  - it returns to the locomotion-only pose exactly;
  - no frame freezes across the start or the end;
  - the event wiring holds, and the wisp has no action.
- **PIN-ANIM-4:** wired into the shipped render path after the per-kind syncs and before cuteMotion, with the legs tagged and mesh-only (no sim-field write).
- **PIN-ANIM-G** (GUARD, both trees): the EE 3052 system is unchanged — law, bound, eps, params, the withe's three cycles key for key, her player, call site and attack line, the 18-kind roster, and the sleepers withe + pillar.
- **Baseline (test3.mjs):**
  - **PIN-ANIM-B:** on demo368, PIN-ANIM-1, -2, -3 and -4 **FAIL by name**.
  - **PIN-ANIM-BG:** on demo368, the guard holds.
- **Named re-pin, PIN-KF-7:**
  - It asserted "exactly the withe has cycles", which was the EE 3052 item's scope. It now asserts the withe's own shape (first in `KF_CYCLES`, with exactly locomotion, action and sleep; a sleeper and a hunter) and that every listed kind has a locomotion loop.
  - Coverage moved to PIN-ANIM-1..3. The re-pinned PIN-KF-7 still passes on a withe-only tree.
- PIN-KF-1..6 and 8..10 are unchanged and green. world.js and build3.py are untouched.

## 7. Claims
- Unit suite: pristine exo c0c9801 is **4742/0**. The final tree is **4749/0 ×2** (+5 PIN-ANIM, +PIN-ANIM-B, +PIN-ANIM-BG).
- `node --check` is clean on game3.js, keyframes.js, test3.mjs, fixanim-pins.mjs, keyframe-pins.mjs and _built_module3.mjs.
- `python3 build3.py --lite` exited 0, and the lite.html loader hash was regenerated.
- NF_SHIP_EE:4517 appears exactly once in game3.js, index.html and lite.html, unstamped.
- Producer only: nothing was staged, stamped, deployed or touched on awsbox, and Jenkins was not fired.

## 8. Not claimed
- **Played-path legs (MCP play server, real input):** no MCP play server is reachable from this seat and no browser is allowed. PIN-ANIM-1..3 run the real render-path functions against stub meshes, not live input.
- **How the gaits look** is human-eyes evidence; one example is that the legs pivot at the leg box's centre. F-GAME-148 closes only on Will's played verdict on a carrying build.
