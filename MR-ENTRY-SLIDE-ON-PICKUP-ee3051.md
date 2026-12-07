# MR-ENTRY — SLIDE-ON-PICKUP (EE 3051)

**Status:** MERGE-READY on the exo head **2e05ec3** (demo326, CAND-LEGS-1, NF_SHIP_EE:3052). exo moved under the build: c6c9084 → 2e05ec3, when CAND-LEGS-1 landed and shipped. demo333 was **recomposed** from demo326 with the same delta, re-baselined, and re-tested. The branch took exo by merge (98aea05), not by rebase, because it was already pushed and force is never used. **Not stacked** onto the three still-queued MRs: their log order is not committed on exo (Rule 15). See "Queue" below, which shows the delta stacks by anchor.

## Item

- **Seat:** claude-moon-beam (producer). Model: Opus 5.5.
- **Feedback:** Will, played EE 3046: "don't teleport after the first boss fight ends - teleport after picking up the piece of nova heart".
- **Ruling:** D-SLIDE-2 settled by Will's EE 3051 ruling. The slide triggers on the Heart-piece pickup, not on the guardian's death.
- **Tree:** builds/demo333 = builds/demo326 (exo 2e05ec3, NF_SHIP_EE:3052) + this delta, via copy-tree.sh. `diff -rq demo326 demo333` lists exactly the six files in the footprint.
- **Branch:** `ee3051-slide-on-pickup`. History:
  - 6c9a1f7: first composition, on demo325.
  - 36bafa6: MR entry v1.
  - 98aea05: merge of origin/exo 2e05ec3.
  - Then the recompose commit, which carries this file. The branch head is the commit of record.
- **Design note:** nova-fox-restructure/playtest-fix-ee3051/DESIGN-SLIDE-ON-PICKUP-ee3051.md

## Delta footprint (demo326 → demo333; byte-for-byte the same line counts as the demo325 composition)

STORY-NEXT (ee3051-story-next) stacks on this. These are the exact files and lines:

| file | + | − | what |
|---|---|---|---|
| game3.js | 16 | 10 | see the four hunks below |
| test3.mjs | 32 | 7 | P1/P3 re-pinned; PIN-SLIDE section appended after the M2 batch 1 block |
| slide-pins.mjs | 156 | 0 | new: the PIN-SLIDE-1..4 harness |
| index.html | 16 | 10 | build3.py --lite regeneration (carries the game3.js delta) |
| _built_module3.mjs | 16 | 10 | build3.py --lite regeneration |
| lite.html | 1 | 1 | LOADER package bytes + sha256 (regenerated package) |

The four game3.js hunks:
1. The F-GAME-136 comment block above `PULL_DELAY_MS` is rewritten for the ruling. `PULL_DELAY_MS = 4000` is unchanged.
2. The `m4bTouch(54, {})` comment in `beginSlidersPull` is updated. The call is unchanged.
3. `onMonsterDefeated`: `if (m.kind === "guardian") beginSlidersPull(m);` is removed and replaced by a two-line comment.
4. The animate() checkQuest-true branch gains `beginSlidersPull();` after `toast(BEAT_LINES["BEAT-quest"], 9000);`.

No other file and no other behaviour changes. `slidersPullStep`, `slidersPullCross`, the Q3 pull sound, the M4/M4b touches and Best Willow are byte-identical. `beginSlidersPull(m)` keeps its signature because PIN-M4B site-54/27 and PIN-CL1-54 both anchor on it; the pickup passes nothing, and `m` was already unused.

On demo326, CAND-LEGS-1's `m5Seam(54, "own")` sits inside `beginSlidersPull`, after the sliders rise. It moves with the function, so it now records at the pickup. That keeps it true, since it records that row 54's So leg IS the rise, and the rise now starts at the pickup. The row-54 seam string in the M4b table ("the grip takes hold at the guardian's defeat", game3.js row 54 data) is left as data, unedited. The coordinator may want its wording updated; it is not a behaviour.

Never committed: builds/demo333/assets/3052/ (build output, git-ignored, GATE-RULES rule 6; build3.py's git-guard confirmed "ignored + untracked").

## Diagnosis summary

- **Trigger today:** `onMonsterDefeated` (game3.js:12046) armed the pull on every guardian defeat.
- **Trigger now:** the Deep Stone proximity pickup, `Subspace.checkQuest` (world.js:5177). It is once-true and never consults the guardian, so both orders reach the same seam.
- **Delay:** `PULL_DELAY_MS = 4000`, kept from the shipped F-GAME-136 code (EE 2281). Not DERIVED.
- **Vortex (open residue, named):** demo325 and demo326 have **no vortex visual**; `vortex` and `swirl` appear nowhere in game3.js or world.js. The shipped "pull" is the 4 s delay, the Q3 sliders pull-rise sound across exactly that delay, the toast, and the realm crossing. This MR moves the trigger and keeps that pull as shipped. A visible vortex (EE 2461 amendment) is not built here (Rule 15: no invented design). PIN-SLIDE-2 checks the pull as it ships.
- **Behaviour change to note:** the old trigger fired on every guardian defeat, which made the played check repeatable. The pickup fires once per world (checkQuest is once-true). To replay the check, start a new game.

## Test evidence (node v24.22.1, in builds/demo333)

- **Baseline**, current base: pristine demo333 copied from demo326 gave **4001 passed / 0 failed**. First, `python3 build3.py --lite` regenerated assets/3052, which copy-tree.sh omits. index.html, lite.html and _built_module3.mjs came out byte-identical to demo326's. Stamp 3052 unchanged.
- **Baseline**, first composition on demo325: 3983/0. The first run errored with ENOENT on `assets/3051/manifest.json`; the same build3.py --lite restore fixed it, with outputs identical to demo325.
- **Fail-on-baseline set.** The same slide-pins.mjs was run against pristine demo326, and earlier against pristine demo325. The result is identical on both:
  - PIN-SLIDE-1 FAILS: crosses=1, the pull rose on the kill.
  - PIN-SLIDE-2 FAILS: leg A (no fight) never crossed; leg B crossed at 4499, before take+4000.
  - PIN-SLIDE-4 FAILS: one cross after the fight alone.
  - PIN-SLIDE-3 is a **GUARD**: it holds on both trees (willow).
  - This is now pinned in-suite as PIN-SLIDE-FB.
- **Final** on demo326 + delta: **4008 passed / 0 failed**, run **twice**, plus a third run on the installed tree. All exit 0. That is 4001 + 7 new checks (PIN-SLIDE delay, PIN-SLIDE-1..4, PIN-SLIDE-FB, PIN-SLIDE-5). P1 and P3 were re-pinned in place. PIN-CL1-54 and PIN-M4B site-54/27 hold.
- **First composition** on demo325 + delta: 3990/0, twice.
- **PIN-SLIDE-5** (Rule 10): the item's own section is green in-suite.
- `node --check` is clean on game3.js, test3.mjs and slide-pins.mjs.
- **One self-inflicted failure, fixed before commit:** dropping the unused `m` from `beginSlidersPull` broke PIN-M4B site-54/27, a signature-anchored regex (3989/1 twice). I restored the signature and did not edit that pin.
- **Stamp:** NF_SHIP_EE appears exactly once in index.html and reads 3052, the base's own stamp. Never stamped, never staged.

## Pins (pre-registered, as encoded)

- PIN-SLIDE-1: guardian killed, piece not taken → no cross and no pull rise. Sampled at 1 s, 4 s, 4.001 s, 8 s and 60 s.
- PIN-SLIDE-2: piece taken, both without the fight (leg A) and after it (leg B) → the rise starts at the take, nothing crosses before take+4000, exactly one cross at it, landing thump at the cross.
- PIN-SLIDE-3 (GUARD): the cross is `doCross({ type: "realm", realmId: "willow" })`, and that realm is named Best Willow.
- PIN-SLIDE-4: **unit-composed, not played.** Real world.js geometry (Arrival outside the Hall, shaft carved, Hall open, Deep Stone present), then guardian defeat → no cross, then the piece → quest done + hat → one cross, fox in willow.
- PIN-SLIDE-5: the section is green in-tree.

These are behavioural, not greps. The tree's own pull code (`PULL_DELAY_MS` through `onMonsterDefeated`) and its animate() quest branch are lifted from game3.js and run against real world.js with view effects stubbed and a fake clock.

## Superseded pins (by the ruling)

- **F-GAME-136 P1.** Was: "onMonsterDefeated checks guardian kind and calls beginSlidersPull". Now: onMonsterDefeated does NOT call it, and creditDefeatFlux stands.
- **F-GAME-136 P3.** Was: "definition + the one guardian call". Now: definition + the one Heart-piece pickup call, inside the checkQuest-true branch. Still exactly two occurrences.
- Each superseded form is quoted in the test comment.

## Queue (merge-ready definition, residue named)

ee3007-cand-legs-1 LANDED during this build (exo 7450f5c, stamped 2e05ec3), and this delta is now composed on it. The MR branches still unlanded on origin, none an ancestor of exo:

| branch | tree | base |
|---|---|---|
| ee3044-water | demo327 | f32b318 |
| ee3044-whistler-rework | demo328 | f32b318 |
| ee3044-scent-spaced | demo329 | ae0e330 |

The log that orders them is not on exo: docs/DEV-LOOP-LOG.md last changed EE ~1839, and nova-fox-restructure/DEV-LOOP-LOG.md says the queue is empty at EE ~1839. So I did not stack onto them. Probed stackability, against all four branches including cand-legs-1, before it landed:
- All four of this delta's game3.js anchors are present exactly once in each queued branch's game3.js.
- test3.mjs's P1/P3 anchors are present in each.
- The PIN-SLIDE append anchor (the M2 batch 1 block) is absent from all four, because they predate demo325. Append the section at the suite tail, the BA-3 precedent.
- slide-pins.mjs is self-contained; the baseline path is set in test3.mjs, currently ../demo326/.

## Not green, not absorbed

Jenkins E2E and stress rung 4 are BLOCKED by name under the standing browser stop (no Chromium on moon-beam, per EVAL-EE1700 at EE 1703). They are not green and not absorbed. The played first-link flow (PIN-SLIDE-4 as played) is the consumer's E2E gate.
