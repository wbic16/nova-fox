# DIAGNOSIS: CAND-LEGS-1, the cheap completions (EE 3007; built EE 3009)

**Producer:** claude-halycon-vector.

**Seat model, for the record.**
- At the EE 3007 brief the console reported **Sonnet 5.5**, not Opus, and that was said in the first line.
- The block was cleared at EE 3009. The build itself ran on **Opus 5.5** (`claude-opus-5-5`), after the user switched models.

**Evidence of record.**
- `nova-fox-restructure/enhancement-pass-ee2972/INKLING-RESULTS.md`, Job 2 (cheap-completions audit) and Job 3 (M6-candidate verification slice), at exo `7e9d2a7`.
- The gap table behind Job 2 (`gap_table.md`) is **not in the repo**. Row names and missing legs are taken from INKLING-RESULTS.md, and from the M4/M4b record tables in game3.js, which carry the same row numbers and feature names.

**Tree.**
- `builds/demo326` is a copy of `builds/demo320`.
- Base: exo `80250d3` (wave open), fetched. `7e9d2a7` is the follow-up head. It adds input documents only and touches no build tree.

## The finding that shapes every Sm row

Job 2 lists rows 12, 108 and 111 as "Sm missing". But the M3 pass (EE 2869, consumer-composed at demo310 `cef035c`) **already put the M3 class value at each row's own site**, and tagged it with the row number:
- game3.js:4963: `coinFloater(meetFloater, scentSurfaceClass("collectible")) // M3 (EE 2869, row 12)`
- game3.js:9562 (purse glyph glow, `rows 89/108`)
- game3.js:12332: `scentBlockGlow(… ) // M3 (EE 2869, row 111)`

Line numbers here are demo320's.

What M3 did **not** leave is a per-row assignment record. M4 has `M4_ROWS`, M4b has `M4B_ASSIGN`, and M5 has `M5_SEAMS`/`m5Seam`, but M3 has nothing row-keyed. So the leg cannot be accounted for by row: an audit that looks for the row's assignment finds none. That is the most likely reason the audit scored these legs missing. It is DERIVED, because the gap table is not available to confirm it.

**Consequence, stated plainly.**
- For rows 12, 108 and 111, this item adds **no new colour**. It adds the row's assignment record beside the shipped M3 value at the shipped site, and pins that adjacency.
- If Will rules that M3's tagged sites already completed these legs, this item only makes them accountable. Nothing about what the player sees changes for 12, 108 or 111.
- Row 109 is different. Its Sm leg was truly unmapped (no class at any 109 site), and this item puts a visible S-METAL accent on it.

## Per-leg site table

Every leg in the batch is listed: wired (site named) or not located (reason named).

| Row | Feature | Leg | Outcome | Site (demo326) | Vocabulary value at the site |
|---|---|---|---|---|---|
| 12 | Collectibles encounter | Sm → M3 | **WIRED (record beside the shipped M3 value)** | `collectMeet`, the first meeting's floater: the line after the shipped `coinFloater(meetFloater, scentSurfaceClass("collectible"))` | `scentSurfaceClass("collectible")` = **S-GLIMMER** (#b8a0ff). It sits beside Q2's M8 glimmer tick, so sound and smell name the same "small bright magic" line. |
| 108 | Coin/credit audio + collection identity | Sm → M3 | **WIRED (record beside the shipped M3 value)** | The mint arrival in the economy step: two records after the shipped coin line (`coinFloater(… "coin") + sfx.coinDrop`) and credit line (`coinFloater(… "credit") + sfx.creditFanfare`). Each fires only when its own arrival happens. | `scentSurfaceClass("coin")` = `scentSurfaceClass("credit")` = **S-METAL** (#ffa726). The collection's standing identity, the purse glyph glow `q4TokenGlyphHtml`, already wore S-METAL (M3) and is untouched. |
| 111 | F-GAME-134 click to place blocks | Sm → M3 | **WIRED (record beside the shipped M3 value)** | `tryPlace`'s success path: the line after the shipped `scentBlockGlow(tx, ty, tz, …)` | `scentClassForBlock(<placed block>)`, the block's own 1b class (STONE S-STONE, DIRT S-EARTH, GRASS S-GROWTH, CRYSTAL S-GLIMMER …). An unclassed block records `null`, and the shipped glow shows nothing for it, as before. **† Ti credit not claimed** (audit-thin). Only the Sm leg is this item's. |
| 109 | F-key map + action buttons + quick recall | Sm → M3 | **WIRED (new accent: the recall key)** | `#btn-recall`: a text-shadow glow set on the line after its shipped M4b listener, plus the bar's recall slot in **both** `renderBar` loops (desk slots and the touch mirror). The other action buttons are not tinted (see the referent judgment below). | **S-METAL** via `scentUiAccent` at the 0.35 UI-accent cap: `0 0 5px rgba(255, 167, 38, 0.35)`. This is the purse glyph's own idiom (a text glow, never a fill). The shipped green `box-shadow` in page3.html is kept. |
| 28 | F-GAME-61 Hall boss challenge | So → M5 | **WIRED (M5 "own" record; no new sound)** | `stepFightEvents`, the guardian roar branch: `sfx.captainRoar(); m5Seam(28, "own");` | The shipped `captainRoar` (its own pitch, `captainRoarHz`). See the row 28 judgment below. |
| 54 | F-GAME-92 post-boss sequence | So → M5 | **WIRED (M5 "own" record; no new sound)** | `beginSlidersPull`: the line after the shipped `sfx.travelSound("sliders")` | The shipped Q3 travel entry `"sliders"` (the pull's rise; its land thump stays in `slidersPullCross`). See the row 54 judgment below. |
| 29 | F-GAME-62 Joy stays in view | So → M5 | **NOT LOCATED: uncompletable as designed. Left unwired.** | none (record: `site: null` + reason) | n/a |

## The design judgments the brief asked for

### Row 28: the roar IS this row's sound leg, by M5's rule
- **The rule.** It is in the M5 block of game3.js (`// M5-BEGIN`, the `m5Seam` comment):
  - "every row rides a shipped Q3/Q2 entry at the feature's own event site";
  - and the `"own"` family "records ONLY … the shipped … sound that fires beside it is the row's So leg, and playing a second one would double it."
  - Precedents: rows 45 (the half-size swing) and 55/57/58/84 (the landed strike, V1).
- **The site is the challenge's own act.**
  - In world.js the guardian's fight repertoire is `["shadow-spit", "roar"]`.
  - The roar branch of the fight step is `this.fightEvents.push(ev); // no damage: the sound of growing bolder`.
  - The roar therefore has no mechanical effect at all. It exists **only** to voice the Captain's escalation, which is the boss presenting itself as a real challenge (F-GAME-61: "the boss fight must read as a real challenge").
  - Its toast says the same in-game: "the Shadow roars — bolder now".
- **The other candidate edge has no sound.** `setGuardianEncounter(true)` shows the strike hint and plays nothing, so it has no shipped sound to ride. Adding one would be a NEW sound, which M5b already declined to force.
- **What was wired.** `m5Seam(28, "own")` beside `sfx.captainRoar()`. It is a record only. PIN-CL1-own proves that the `"own"` family plays nothing.
- **Fit with existing legs.** M4b's row 28 To leg (the first landed hit) is unchanged (GUARD G3).
- **Caveat.** The roar fires on each turn of the guardian's two-verb cycle, not once per encounter, so the record counts roars, not encounters. That is the shipped cadence, and no change is made to it.

### Row 54: the sliders rise IS this row's sound leg, by the same rule
- **The fixture.** F-GAME-92 bars "whatever sequence plays" after the first boss falls: it plays once, its purpose is clear in the moment, and its cancel is obvious.
- **The mechanism has moved since.** The sequence at the time was Joy's hum (bounded by the EE 1611 fix; the hum's sound is row 46's, not this row's). In the current tree, the sequence that follows the guardian's defeat is the Sliders pull (EE 2281):
  - `onMonsterDefeated` → `beginSlidersPull`;
  - a 4 s rise, `travelSound("sliders")`;
  - then `slidersPullCross` (the land thump, the crossing).
- **It fits the bar.** The pull sounds once per defeat. Its purpose is carried by the BEAT-guardian-kill line (the 4 s delay exists so it can be read) and by the crossing's toast ("The hall lets go …"). If the pull is cancelled (death or transit), `travelStop` cuts its rise.
- **Same site as M4b.** M4b already chose `beginSlidersPull` as row 54's site for the To leg (the grip).
- **What was wired.** `m5Seam(54, "own")` beside the shipped rise. No second sound. The count of sliders travelSound calls stays at two (GUARD G3).

### Row 29: uncompletable as designed (named, not forced)
- **The feature is a continuous property.** F-GAME-62 is "Joy stays in view": she is stationed at `joyAnchor` (front quarter) and `stepJoy` follow-lerps her there every frame.
- **The tree has no "stay" act.** I read all of `stepJoy` (talk pulse, flare, the Q5 sway). Every quantity in it is continuous.
- **Possible edges, and why each fails:**
  - **(a) Leaving the anchor, or the frustum.** If Joy's distance from her anchor (or the view frustum) crossed a threshold and came back, that edge only happens when the feature *fails* (she fell behind). A sound there would announce the symptom, not the feature.
  - **(b) Her lag after every turn.** The lerp lags on every turn, so any threshold low enough to fire in play would fire constantly: a nuisance, the M4b row 68 precedent ("a contact sound per packet would be a nuisance, not the feature's touch").
  - **(c) `rescueArrive`.** M4 used it for row 29's To leg (A7, Joy's rescue contact). It is the rescue visit's moment, and it only runs on a rescue death. Giving it Joy's voice would be wiring another feature's event and calling it "stays in view". (I also note, observation only, that M4's own choice of that site is a stretch for the same reason. It is not this item's to change.)
- **Outcome.** The row stays uncompleted. The record carries `site: null` and the reason. PIN-CL1-29 pins that no `m5Seam(29…)` exists and that `stepJoy` calls no sound.
- **What would make it completable.** A designed mechanism, for example a discrete "Joy re-stations" event when the fox teleports or crosses, after which she re-enters view. That is a later-batch design question (like rows 5/13/24/…), not an assignment.

### Row 109: the referent's class
- **The recall key.**
  - M4b's touch record names the key **metal** (`mat: "recallmetal"`).
  - The shipped M3 rule for block rows is that "touch and smell agree on what a [thing] is" (world.js, above `SCENT_BLOCK_CLASS`).
  - So the key's class is **S-METAL**, the same class as the purse's coin and credit metal.
  - Recall is not S-GLIMMER: the rift class marks a crossing, and a recall "crosses nothing" (Q3's own V5 note: "a return, nothing crossed").
  - The judgment is DERIVED. It is recorded in `CANDLEGS1_RECALL_CLASS` with its reason.
- **The other action buttons.**
  - They fire verbs (jump, strike, place, lamp …) or powerups (sword, lance, charms).
  - No M3 table classes a verb. The powerup items are in neither `SCENT_KIND_CLASS`, `SCENT_BLOCK_CLASS` nor `SCENT_SURFACE_CLASS`, and only the muffin has a class-bearing act (its pickup pad).
  - Classing them would be **adding vocabulary**, which this item does not do. They stay untinted.
- **Verdict on the row.** I consider the row's Sm leg wired at the one referent the shipped tables can class (the recall key). Will rules whether that completes row 109.

## Pins (candlegs1-pins.mjs, run from test3.mjs)

**Wired-leg pins.** Each FAILS on pristine demo320 (PIN-CL1-B proves it by name):
- **0:** the block exists, with exactly 7 records.
- **1:** the recorder returns the class unchanged.
- **2:** the record shapes.
- **12, 108, 111:** the record is adjacent to the shipped M3 call, plus the class value.
- **109a:** the glow string equals the S-METAL accent at 0.35.
- **109b:** `#btn-recall`, plus both renderBar loops, and only the recall slot.
- **28, 54:** the `"own"` record is adjacent to the shipped sound, once each.
- **29:** no wiring, and the reason is recorded.

**GUARD pins.** Each PASSES on both trees (PIN-CL1-BG proves it):
- **own:** the M5 `"own"` family plays nothing.
- **G1:** the M3 values these rows ride (hexes, surface/block table sizes, the resolver answers).
- **G2:** the shipped M3 site lines are verbatim.
- **G3:** the M4b records and touches for 28/54/109 are verbatim. captainRoar has one call site, and sliders travelSound has two.
- **G4:** Q3_UI keeps exactly its 11 shipped keys, and the recall key's shipped green box-shadow is untouched.

## Test evidence

| Run | Result |
|---|---|
| Baseline (pristine demo326 = demo320 copy, before any edit) | **3926 passed, 0 failed** |
| After, run 1 | **3944 passed, 0 failed** |
| After, run 2 | **3944 passed, 0 failed** |

- **The 18 new checks:** 16 PIN-CL1 pins + PIN-CL1-B + PIN-CL1-BG.
- **Fail-on-baseline:**
  - The same pin module run on demo320 fails exactly the 11 wired-leg pins and passes the 5 GUARDs.
  - Nothing is added to demo320. The comparison reads it in place (the PIN-L6-g precedent).
- **`node --check`** is clean on game3.js, test3.mjs and candlegs1-pins.mjs.
- **`NF_SHIP_EE:`** appears once in game3.js (`NF_SHIP_EE:2992`, inherited, **not restamped**).
- **Environment completion.** The fresh clone lacked the git-ignored `assets/2992/` package. It was regenerated with `python3 build3.py --lite` (56 files + manifest; before the edits the three page outputs were sha256-identical to the committed ones) and it is not committed (GATE-RULES rule 6).
- **Generated outputs.** After the edit, `build3.py --lite` regenerated `index.html`, `_built_module3.mjs` and `lite.html`. lite.html changes only in its `LOADER` line (package size and sha), because the package contains the changed game3.js. This is a correct consequence, unlike the biolum MR's byte-identical lite.

## Blocked by name (producer level)
- **Jenkins e2e:** not run (consumer gate).
- **Stress rung 4:** not run (consumer gate).
- **Played check:** none. I made no browser or MCP play on this item: no browser automation, per the brief.
- **Platform permission prompts:** none were encountered.
