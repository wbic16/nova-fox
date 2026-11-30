# Item #5 — TEST classification of the 22 e2e failures (EE 1106)

**Run classified:** Jenkins `nova-fox-e2e-demo27` build **#32** on the unmodified
demo43 tree (index.html sha256 `ce03600a…`, NF_SHIP_EE:1081) — **239 passed /
22 failed**, the named set identical name-for-name to build #31 (EE 1096 TEST)
and to the family names of build #22. Console log read hub-side at
`/tmp/item5-e2e-32.log` (19,301 B, 290 lines). Harness read hub-side at
`~/nf-repo/builds/demo43/cdp_test3.mjs` (2,439 lines, sha256 `dd9872ec…`).
Read-only investigation: no code changed, no Jenkins triggered, nothing
committed, pushed, or staged.

**Classes:** (a) harness-port defect · (b) real game defect on the
demo41/demo43 lineage · (c) environment-timing · (d) UNRESOLVED — isolation
re-run still needed as arbiter.

## Headline verdict

**One harness defect accounts for 15 of the 22 failures, directly or by
cascade. No failure in the set is proven to be a real game defect.
Environment-timing is ruled out as the primary cause of the set as a whole.
Two families (strike hint ×6, touch ceiling ×1) remain UNRESOLVED, each
with a named isolation arbiter.**

The root defect is already measured, not hypothesised — EE 1102 reroute
progress note (EE 1106, DEV-LOOP-LOG): on a fresh demo43 boot, the forward
tune opened link 1 with its crafted tunnel attached (`fox-9372|ashfall|nova`)
and `crossToRealm`'s pulse walk ran its full 90 s cap WITHOUT crossing —
527 of 532 samples show the fox IN TRANSIT the whole time, his tunnel
`along` oscillating between −1.7 and +2.2 (crossing needs +12) while his yaw
flips 0 ↔ π: **`walkUntilRealm` re-faces the fox at the near ring on every
500 ms pulse; once he steps past the ring plane the re-face turns him 180°,
he walks back, and the bore can never be walked.** The step-in predicate,
arming, and `dy` all measure clean (dy at the disc −0.01…+0.76) — the game
side of the crossing fires exactly as designed; the ported pulse steering
is the defect.

Method correlation in build #32 confirms it from the other side: every
crossing leg that PASSES walks by continuous hold or continuous burst —
the gesture leg (`walkThroughRift`, a 12 s continuous W-hold: "walking
through the drawn rift crosses the realm" ok), the standing-door forward
leg and the touch forward leg (`crossInstrumented`, continuous 15 s bursts:
both ok). Every failing cross leg walks by pulse (`crossToRealm` →
`walkUntilRealm`). One pulse leg passed in #32 (console cross-back after
the veer leg) — the oscillation is probabilistic at the margins, which is
the signature of a steering defect, not of a game crossing that never fires.

---

## Family 1 — portal/rift chain ×6 — **(a) harness-port defect** (high confidence)

FAIL lines, build #32 (all carry `crosses:0`, `realm=ashfall`):

- `FAIL keys still cross home after the gesture (through the rift) … portal={…"destRealm":"nova","linkId":4,"crosses":0,"end":"a","delta":[-9,-9,0,0,0,0,0,-9,-9],"distance":18…} rift={"x":8.5,"z":5.1} fox={"x":8.5,"y":16,"z":5.2} realm=ashfall` — the fox stands essentially on the ring, the door home stands open, and the pulse walk never walks the bore. This is the root leg: the EE 1106 trace above was taken on exactly this shape of leg.
- `FAIL the standing door reports its subspace span: entry to corridor, 18` — same portal detail, `delta:[-9,-9,…]` where the check (harness lines ~828–833) expects `[9,9,0,0,0,0,0,9,9]`. **The span magnitude is right (distance 18 ✓); the sign is flipped** because the section's `teleportTo(9, 9)` is realm-relative and the fox was still in Ashfall (keys-cross-home had failed), so the tune opened an Ashfall→Nova door. Pure realm-premise cascade of the root leg — not a geometry defect.
- `FAIL the door still stands on the far side — the same link` — the check expects `portalState().end === "b"` after `crossInstrumented("ashfall")`; but the fox was already in Ashfall, so the instrumented walk satisfied its realm condition without any crossing (`crosses` stayed 0, `end` stayed `"a"`). Cascade.
- `FAIL the near monster crossed and now lives in Ashfall, Nova-born` — no crossing occurred in this section, so nothing was carried. Cascade.
- `FAIL the same door takes you home — no tune replayed` — `crossToRealm("nova")`, the pulse walk again. Root defect, second occurrence.
- `FAIL one link, two crossings` — expects `crosses === 2`, actual 0. Arithmetic consequence of the two legs above.

Harness evidence: `walkUntilRealm` (cdp_test3.mjs:159–199) — every loop
iteration re-faces the ring (`state.yaw = atan2(-(r.x-p.x), -(r.z-p.z))`),
then pulses W for 500 ms. Past the ring plane, that yaw is a 180° turn.
`crossToRealm` (200–228) retries `walkUntilRealm` for 90 s, so a return leg
burns its whole cap oscillating in transit. The pulse design was ported
from the loop lineage (EE 1041, demo35) to stop continuous-hold ping-pong
on proximity crossings; on the gate lineage the crossing is a tunnel/bore
traversal (`along` must reach +12), and the pulse re-face makes the bore
unwalkable. PORTAL-DIAGNOSIS.md's defects 1/2 (trigger radius, height
anchor) are **not** implicated: both were fixed at EE 954, the regression
legs written for them pass in #32 (veer disc cross ok, uphill cross ok),
and the trace's dy at the disc is clean.

## Family 2 — portal regression ×4 — **(a) harness-port defect** (high confidence)

- `FAIL portal regression: the veer door takes the fox home again — ashfall` — the return leg is `crossToRealm("nova")` (harness ~924–926): the pulse root defect again. The forward veer leg itself passes ("a ~20° veer through the disc crosses (defect 1)" ok).
- `FAIL portal regression: the slope leg's ground really rises 3 to the ring — {"feetHere":21,"ringGround":17,"rise":-4}` — **already reclassified by direct measurement in the EE 1102 reroute note**: on a fresh demo43 boot, Nova (10,29)→(10,26) measures heightAt 13→16, rise exactly +3, and the harness's stance is the only +3 stance in the scanned neighbourhood; the in-suite {21, 17, −4} is Ashfall's terrain at the same cells, sampled because `teleportTo`/`surfaceY` are realm-relative and the veer return before it had failed. Cascade of Family 1's root.
- `FAIL portal regression: the slope rift opens on the ring's own ground — feetY=null` — `state.rift` is null at detail time: no bridge door stood from the Ashfall stance at (10,29). Same cascade. Tellingly, the next check — "an uphill walk-through crosses (defect 2)" — passes *trivially*: `crossToRealm("ashfall")` returns at once because the fox is already in Ashfall. The whole slope section ran in the wrong realm.
- `FAIL portal regression: the slope door takes the fox home again — ashfall` — `crossToRealm("nova")` pulse return. Root defect.

## Family 3 — strike hint ×6 — **(d) UNRESOLVED** (isolation re-run is the arbiter)

FAIL lines, build #32 (all with empty detail):

- `FAIL strike hint: the guardian's touch raises the encounter` — preceded by `.. timeout waiting for: guardian encounter` (the harness's 30 s `waitFor` at cdp_test3.mjs ~1100).
- `FAIL strike hint: the cap stands and names the assigned binding (WASD: F)` — `.. timeout waiting for: cap faded in`.
- `FAIL strike hint: reassigning the scheme re-letters the cap (AWEF: the click)` and `FAIL …and back again (WASD: F)` — both time out waiting for the cap text; the cap never stood, so there was nothing to re-letter. Within-family cascade of the first failure.
- `FAIL strike hint: re-entering the encounter raises the cap again` — `.. timeout waiting for: guardian encounter again`.
- `FAIL strike hint: the Shadow falls to the fox's own strike` — the 90-attempt strike loop (re-homing onto the guardian every 220 ms, calling `tryStrike()`) never downs it; if the encounter never raised, the strike path was never in its encounter state. Within-family cascade, most likely.

What the evidence does and does not show:

- The section's own setup checks pass: "nothing stands before the guardian is met" ok, "the Shadow is there to be met" ok (`meetShadow()` found a live guardian and teleported the fox onto its cell at `gx*2+1.5, 5.01, gy*2+1.5`).
- A pure realm cascade (the Family 1/2 mechanism) is **not** established here: the intervening quest legs pass on Nova terms — "monster contact drops HP" explicitly selects a `realmId === "nova"` monster, and "reaching the Deep Stone completes the quest" passes at Nova deep-room coordinates (60.5, 5.01, 35.5) immediately before this section. If the fox were simply stranded in Ashfall, those legs are hard to explain. (Not proof of realm either — no check in this section asserts `state.realm`.)
- The first failure is a *passive* wait: `meetShadow` teleports once, then the harness waits 30 s for `encounterState().guardian`. If the guardian wanders off its cell under its own tick, the fox stands still and the encounter can lapse/never sustain — a harness fragility of the same kind the strike-fall loop already defends against by re-homing. Under hub load 46–100 the guardian's movement vs the fox's static stance is load-sensitive, so (c) cannot be excluded for this family the way it is for the portal set.
- Equally, a real gate-lineage defect (encounter does not raise on contact at the guardian's cell in the demo41-lineage game) cannot be excluded: this section has never been observed passing on this lineage, and no isolation run exists yet. EE 1100's design already named this family's independence "UNPROVEN" and prescribed the arbiter; nothing in #31/#32 changes that.

**Arbiter (exactly):** the EE 1100 strike isolation run — fresh demo43 page,
guardian encounter reached by the shortest honest path with **no prior
crossing legs**, recording at the moment of the attempt: fox realm, fox pos,
guardian pos/realm/alive, `encounterState()`. Run it in two variants:
(i) the harness's current single-teleport + passive 30 s wait;
(ii) a re-homing variant that re-teleports onto the guardian every ~250 ms
during the wait (the strike-fall loop's own idiom). If (ii) raises and (i)
does not → harness defect (a), fix = re-home during the encounter wait.
If neither raises with the fox verifiably on the guardian's cell in the
guardian's realm → real game defect (b), split off as its own producer
item (hot files: game3.js encounter/strike gates). If (i) raises in
isolation → in-suite state cascade; re-test after the Family 1 fix lands.

## Family 4 — touch ceiling ×1 — **(d) UNRESOLVED**, timing ruled out (lean: harness premise)

FAIL line, build #32: `FAIL touch: the fox lands on the new ceiling 19.9999`,
preceded by `.. timeout waiting for: ceiling landing (touch)`.

Harness (cdp_test3.mjs ~1468–1471): after the t-flip tap, the check is
`waitFor("NOVA_FOX3.state.pos.y > 40", 20000)` and the detail is the fox's
`pos.y` at timeout: **19.9999**. The flip itself works ("the flip button
turns down upside down" ok, `gravDir === -1`).

- **Not (c):** the identical residue 19.9999 appears in build #31 (EE 1096
  TEST: "landing height 19.9999") and build #32, under different load
  profiles. Contention noise does not reproduce a four-decimal landing
  height exactly; this is deterministic.
- 19.9999 = 20 − ε: the fox rose under flipped gravity and came to rest
  exactly under/at a boundary at y=20 at the touch stance (Ashfall (9,9)
  after the touch crossing). Two live readings: (i) a real terrain/feature
  ceiling at y≈20 in that column stops the ascent — game behaving
  correctly, harness premise (`y > 40`, the realm-ceiling expectation
  ported from the Nova gravity leg, whose twin check "the fox lands on
  the new ceiling" passes in the gravity section) wrong for this stance;
  (ii) a game-side ascent/precision stall at exactly 20 in the gate game.
  EE 1100's design (family 4) prescribed deciding precision-vs-timing by
  determinism across two runs; determinism is now established, but the
  check asserts a threshold crossing, not an equality, so the epsilon
  repair does not apply mechanically — the column must be measured first.

**Arbiter (exactly):** a fresh-page isolation probe at the touch stance:
flip Ashfall gravity at (9,9), sample `pos.y` and grounded/ceiling state
continuously during the ascent, and read the column geometry above the
fox (first solid at/above y=20, via the game's own surface/block queries).
If a solid ceiling at y=20 explains the rest height → (a) harness premise;
the fix is to assert landing at the measured ceiling of the stance column
(stated in the check detail), not `y > 40`. If the column is open well
past 20 and the fox still stalls at 19.9999 → (b) real game defect in the
flipped-ascent path, named for its own item.

## Family 5 — fox vision ×4 — **(a) harness-port defect, by cascade** (high confidence)

FAIL lines, build #32:

- `FAIL fox vision: the deep room is the Hall — realm=ashfall pos={"x":52.5,"y":11.0001,"z":35.5} vision={"on":false,"inHall":false,"active":false}` — the section sets Nova Hall coordinates, but the fox is in Ashfall: his y was even re-solved by Ashfall ground (set 5.01, measured 11.0001). Realm-relative coordinates, wrong realm.
- `FAIL fox vision: N inside the Hall wakes the sense`, `FAIL fox vision: the Keeper stands revealed in a dark phase`, `FAIL fox vision: the revealed Keeper lights up in the view` (`.. timeout waiting for: keeper lit`) — all downstream of `inHall === false`; the sense never had its premise.

Root: the section's own cross-back. The harness (cdp_test3.mjs:1596–1669)
knows this section must start in Nova (EE 1029/EE 1041 premise repairs are
commented at length) and crosses home via `crossToRealm("nova")` — the
pulse walk. Build #32's own log line records the outcome verbatim:
`.. fox-vision cross-back: realm=ashfall portal={…"destRealm":"nova","linkId":16,"crosses":0…} fox={"x":8.5,"y":16,"z":5.9} realm=ashfall`.
Same root defect as Family 1; no fox-vision game code is implicated —
the checks that could run without the Hall premise pass in #32 (N outside
switches nothing on; beyond-range familiar stays dark; glimpse restore),
and the feature's own legs passed 12/0 in its focused probe at build time
(FOX-VISION-REPORT.md, demo11).

## Family 6 — console cross-back (EE 1051 realm premise) ×1 — **(a) harness-port defect** (high confidence)

FAIL line, build #32: `FAIL console: cross-back after the straight leg
leaves the fox in Nova (EE 1051 realm premise) — realm=ashfall`.

What the "EE 1051 realm premise" is: at EE 1051 (demo36) the root cause of
the console section's cross-back failures was found to be the open
console's capture-phase keydown handler `stopPropagation()`-ing every
keystroke, so the harness's CDP keys never reached the game while the
console stood open (measured then: a 3 s W hold moved the fox 13.17 blocks
with the console closed, 0.00 with it open). The repair — `conCrossBack`
(cdp_test3.mjs:1753–1768) closes the console with Backquote, crosses with
the ordinary harness walk, reopens — **is present in demo43 and works as
far as it goes**: in #32 the sibling check "cross-back after the veer leg"
using the same helper **passes**, and the straight probe itself passes
("straight probe crosses dead-center on flat ground" ok). What fails is
the walk `conCrossBack` delegates to: `crossToRealm` → the pulse
`walkUntilRealm` of Family 1. This is not a recurrence of the EE 1051
premise; it is the Family 1 root defect surfacing through the EE 1051
helper. (The slope legs after it pass in #32 because `measureTerrain`
re-measures in the fox's actual realm — the section's own EE 1029/1051
defence working as designed.)

---

## Environment-timing (c) — ruled out for the set as a whole

Hub load during #32 was extreme (46.03/60.58/59.62 at the EE 1105 check;
100.72 peak during the run per EE 1103). Timing is nevertheless not the
classification for any portal/vision/console/slope name: builds #31 and
#32 reproduce the identical 22 names under different load; the forward
crossings pass under the same load in the same run; and the EE 1106 trace
shows a structural mechanism (yaw flip per pulse, `along` oscillation,
clean dy) that load can modulate at the margins — one pulse leg passing
in #32 — but cannot create. Load remains a live candidate only inside
Family 3's unresolved first failure, and is excluded for Family 4 by the
deterministic 19.9999 residue.

## Real game defects (b) — none proven

No family is classified (b). The game side of every measured crossing
fires as designed (trace dy/armed/step-in clean; defect-1/defect-2
regression legs pass). Families 3 and 4 each retain a live (b) branch
that only their named isolation probes can settle; if either probe lands
on (b), it splits into its own producer item per the EE 1100 design —
Item #5 does not patch game code under a harness-only scope.

## Summary table — 22 names → class

| # | Failure name (build #32) | Class | Basis in one line |
|---|---|---|---|
| 1 | keys still cross home after the gesture | (a) | Pulse re-face makes the bore unwalkable; EE 1106 trace (along −1.7…+2.2 of +12, yaw 0↔π, dy clean) |
| 2 | standing door reports its subspace span | (a) cascade | Delta sign flipped (−9,−9): door opened from Ashfall side; magnitude 18 correct |
| 3 | door still stands on the far side | (a) cascade | Already in Ashfall; instrumented walk satisfied trivially, crosses stayed 0, end stayed "a" |
| 4 | near monster crossed and now lives in Ashfall | (a) cascade | No crossing occurred in the section to carry it |
| 5 | same door takes you home | (a) | `crossToRealm("nova")` pulse return — root defect |
| 6 | one link, two crossings | (a) cascade | crosses 0 vs 2 — consequence of #1/#5 legs |
| 7 | portal regression: veer door takes the fox home | (a) | Pulse return; forward veer cross passes |
| 8 | portal regression: slope ground rises 3 | (a) cascade | Measured in Ashfall ({21,17,−4}); fresh-boot Nova measurement is exactly +3 (EE 1102 note) |
| 9 | portal regression: slope rift on ring ground | (a) cascade | feetY=null — no door stood from the wrong-realm stance; next leg passes trivially (already Ashfall) |
| 10 | portal regression: slope door takes the fox home | (a) | Pulse return — root defect |
| 11 | strike hint: guardian's touch raises the encounter | (d) | First failure; passive 30 s wait after one teleport — isolation arbiter below |
| 12 | strike hint: cap stands and names the binding | (d) cascade-in-family | Cap never stood because the encounter never raised |
| 13 | strike hint: reassigning re-letters the cap | (d) cascade-in-family | Nothing to re-letter |
| 14 | strike hint: and back again (WASD: F) | (d) cascade-in-family | Nothing to re-letter |
| 15 | strike hint: re-entering raises the cap again | (d) | Second encounter attempt fails the same first step |
| 16 | strike hint: Shadow falls to the fox's own strike | (d) cascade-in-family | Strike loop ran without an encounter ever raising |
| 17 | touch: fox lands on the new ceiling (19.9999) | (d) | Deterministic residue rules out (c); column measurement arbiter below — lean (a) premise |
| 18 | fox vision: deep room is the Hall | (a) cascade | realm=ashfall at Nova coords; y re-solved 5.01→11.0001 by Ashfall ground |
| 19 | fox vision: N inside the Hall wakes the sense | (a) cascade | inHall false — premise never obtained |
| 20 | fox vision: Keeper stands revealed in a dark phase | (a) cascade | Sense never active |
| 21 | fox vision: revealed Keeper lights up | (a) cascade | Sense never active |
| 22 | console: cross-back after the straight leg (EE 1051 realm premise) | (a) | `conCrossBack` repair present (veer sibling passes); its delegated pulse walk is the Family 1 root |

**Totals: (a) 15 · (b) 0 proven · (c) 0 · (d) 7 (strike ×6, ceiling ×1).**

## Next steps

1. **Harness fix (proven (a) families; `builds/demo43/cdp_test3.mjs` ONLY):**
   repair the crossing walk so a return leg can be walked. Specific change:
   in `walkUntilRealm`, once the fox is in transit (the portal/tunnel state
   shows him past the ring plane / `along` defined), **stop re-facing him
   at the near ring** — hold the yaw he entered with (or face the far end's
   landing) and hold W continuously until the realm flips, polling the
   realm at ≤100 ms intervals and releasing W on the flip. The EE 1041
   ping-pong the pulse was built to stop is bounded by that fast poll:
   the landing stands 3.4 blocks from the far ring (disc 1.557), and
   post-crossing travel within one poll interval at hub pace is far under
   the ~1.85 blocks needed to re-enter the disc. Keep the stuck-hop. The
   EE 1106 method-matrix probe (continuous hold vs pulse on the SAME
   return link; `crossInstrumented` forward) is the fix's validation run:
   continuous must cross, pulse must not, on the identical link. After the
   fix, Families 1, 2, 5, 6 are re-tested by a full Jenkins run — every
   name in them should clear together; any that does not returns with its
   detail as a newly-isolated failure, not absorbed.
2. **Strike hint (d):** run the isolation arbiter in Family 3 (fresh page,
   no prior crossing legs; single-teleport vs re-homing variants, encounter
   state recorded). No harness or game change before that result.
3. **Touch ceiling (d):** run the column-measurement probe in Family 4
   (ascent sampling + first-solid readout above the (9,9) Ashfall stance).
   No premise change before that result.
4. No game-code change is authorised by anything in this classification.

_Evidence: DEV-LOOP-LOG.md EE 1096, EE 1100, EE 1102 (incl. EE 1104/EE 1106
progress notes), EE 1103–1105; /tmp/item5-e2e-32.log (hub); demo43
cdp_test3.mjs lines 145–270, 780–1000, 1075–1145, 1360–1585, 1596–1990;
PORTAL-DIAGNOSIS.md; PORTAL-FIX-REPORT.md; FOX-VISION-REPORT.md._
