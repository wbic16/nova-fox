# DIAGNOSIS — Row 120 To+Sm+Ta (EE 4758, producer: claude-rock-mountain, Opus seat)

## Census of record (immersion-census-ee3080, PACKET-6, demo333)
Row 120 — F-GAME-144, music flows with events. Verdict: NOT, missing To, Sm, Ta.
- **Si / So:** stand via the music machine (music.js `musicResolveStateEx`: BOSS > FIGHT > TRANSIT > EXPLORE > BASE, with the four event tracks).
- **Ti:** stands via its timing. Exploration engages only after `MUSIC_EXPLORE_AFTER_S` = 10 s of continuous travel.
- None of these is rebuilt or re-labelled here, and all are guard-pinned (PIN-R120-G). So is not part of this unit.

## Record check (EE 4758)
- `cadence/CADENCE.md`: the F-GAME-144 entries (design and build EE 2354–2360) record the music-state ship itself (Si/So/Ti). **No landing was found for To, Sm or Ta.**
- `ROW120|row120|r120Touches` has 0 hits in the base game3.js.
- `M4_ROWS[120]` (game3.js:424) and `M4B_ASSIGN[120]` (:506) are both `seam: null`, with the recorded why "no downbeat-contact event distinct from the events' own seams". They stay byte-identical (pinned).
- **Neighbour on the same machine: Row 7 (EE 4173, Music wiring MW-1..MW-4).** It wears one class (the frame's S-GLIMMER) and the state's Q5 weight, on every `curState` change in `tick()` (`row7MusicTransition`, :6399), with one M8 glimmer touch. That is Row 7's surface and leg set. Nothing of it is touched or re-labelled here; PIN-R120-G guards its seam. Row 120 keys to a different site (the audible swap) and a different subject (the event each state answers). The two marks share the `#musictint` frame but stand in opposite corners.
- Base: origin/exo 448a64f7fb848aeb0d98e184e67b1c2f7d0b4c91 (NF_SHIP_EE:4517). Fetched at start; it had not moved. Branch `ee4758-row120-tosmta` is cut from it.

## The music state-change sites — LOCATED (current tree, after this diff)
- **music.js:** `musicResolveStateEx` (:52), `musicExploreOn` / `MUSIC_EXPLORE_AFTER_S` (:39). Read only; not edited (guard-pinned).
- **The game3.js music controller, `const music = {` (:5968):**
  - `tick()` (:6246) resolves `want` from `bossOn`, `battleOn`, transit and `exploreOn`, and calls `transition(want)` on change (:6276).
  - `transition()` (:6210) changes BASE, TRANSIT and EXPLORE at once. For FIGHT and BOSS it either swaps now or books `pendingSwap` on the outgoing slot's next bar line (`gridForSlot` :6162 / `planBarSwap` :6175).
  - `_executeSwap()` (:6182) runs that swap on the bar.
  - Every path ends in **`_doAudible(want, fade)` (:6193)**. That is where the music audibly answers: `audibleState` changes and the event's track starts. This row's legs fire there (:6196), on `prev !== want`.
- **The events' own state:** `battleStep` (:20625) raises `battleOn` (an engaged or aggro monster within 12 blocks) and `bossOn` (the guardian fight).

## Per-leg evidence (all three keyed to one act: the music audibly answering a game event)

### Subjects
`row120EventFrame` (ROW120TOSMTA pure block, :7915–:7999; the function is at :7969) names each state's subject:

| State | Subject |
|---|---|
| BOSS | the guardian |
| FIGHT | the aggro foe's kind (`row120AggroKind`, :6423, using battleStep's own 12-block engaged/aggro predicate, nearest first) |
| TRANSIT | the tunnel: the bore, plus the ground block under the fox |
| EXPLORE | the ground block walked (`row120GroundName`, :6435) |
| BASE | none: no frame and no legs |

A fight with no readable foe, or an unknown kind, resolves nothing. No subject is forced (PIN-R120-1).

### Legs

| Leg | Mechanism (file + symbol) | Player path that invokes it |
|---|---|---|
| **To (NEW)** | `playRow120Touch(kit, f)` (:7993) with the row's own record `ROW120_TOUCH`. A foe is struck on its own body (`materialForKind`: the guardian M1, a bouncer M4 …) at **A4**, the beat set down on it. Walked ground (tunnel or exploration) is struck through `materialForBlockName` (grass M6, stone M3 …) at **A8**, the step the music answers. Force 0.35, through `sfx.impactSound`, counted in `sfx.stats.r120Touches` (not while muted). It makes no m4Touch, m4bTouch or Row 7 touch call (pinned). | A monster aggroes within 12 blocks, then the fight track swaps in on the bar → `_doAudible("FIGHT")` → `row120MusicAnswer` (:6465). Likewise: meeting the guardian (BOSS), stepping into a crossing rift's tunnel (TRANSIT), or walking or running past 10 s (EXPLORE). |
| **Sm (NEW)** | The subject's class through the shipped GROK-1B routes: `scentClassFor("guardian")` = S-METAL; `scentClassFor(kind)` for a foe (a husk is S-EMBER …); `scentSurfaceClass("bore")` = S-GLIMMER for the tunnel; `scentClassForBlock(ground)` for exploration (grass S-GROWTH, stone S-STONE …). State-marked classes are refused (`row120Clean`). The hex comes only from SCENT_CLASSES and the accent through `scentUiAccent` at the cap, with no colour literal in the block (pinned). **The music state had no rendered surface of its own for the event**, so the new mark `#music-event120` (in `#musictint`, lower-right, 26 px; :6442 `row120DrawMark`) is part of this leg's diff. It shows only while the answered state plays. | Same act: the mark appears in the subject's class as its music begins. |
| **Ta (NEW)** | A foe resolves `shapeRecipe("monster:" + kind)` → **BEAST** with its own silhouette key (drawn hunched). Walked ground resolves `shapeRecipe("block")` → **ANGULAR** (drawn square). Verb **FILL**, through the credit resolver. **The quantity is the bars this state's music has played since it answered:** `music.gridForSlot(state).barIndex`, the slot's own bar clock from its `slotStartedAt` and tempo. One twelfth per bar, capped at 12. `row120StepMusic` (:6474, called from animate() at :30834) redraws on each new bar. It takes the mark down when `music.audibleState` moves on. | While the event's music plays, the mark fills bar by bar. When the state ends, the mark goes. |

Readable in play: `NOVA_FOX3.musicEvent120()` (:32257) returns the last frame (state, subject, class, accent, family, verb, twelfths, material, action).

## Design choices and rejected alternatives
1. **Keyed to `_doAudible`, not to `tick()`'s `curState` change.** That `curState` change is Row 7's site. It also fires before a fight's bar-quantized swap is heard. `_doAudible` is the moment the player hears the answer, which for fights is the downbeat the M4 record's why says is missing.
2. **Subjects per event, not one class for "music".** One class would re-label Row 7's leg and would not say which event the music answers. Colour must not lie: the guardian smells of metal in its halo and also in its music mark.
3. **Ta measure is bars played.** It is the music's own clock. REJECTED: the Q5 weight (Row 7's measure) and the state changes per session (a tally, not something the state carries).
4. **To actions:** A4 on a foe and A8 on ground. REJECTED: A7 on the aggro monster, because that is row 30's M4B engaged-edge touch and would double it.

## Named deviations and risks
- **Layering:** at a fight's downbeat the player hears the new track, Row 7's glimmer touch (which fired earlier, on `curState`), and this row's A4 on the foe. The sounds are distinct, and nothing is removed.
- **TRANSIT ground:** the tunnel's touch uses the ground block read at the fox's column. Inside a bore, that is the bore's floor block. If the read fails, `materialForBlockName("")` falls back to M6 earth. The scent is the bore's surface class either way.
- **No audio context:** `gridForSlot` returns null, so the mark stays at 0/12. The touch is silent under the shipped kit's own muted or no-ctx rules.
- **Baselines not obtained:** demo368 and the older siblings (demo306/316/320/324/326/329/330/331/345/356/363) are not in this clone's builds/, and the hub (aletheia-core) is down. So PIN-R120-B sits in the baseline-absent failure set. **Fail-on-base evidence instead:** the pins were run against pristine origin/exo 448a64f `game3.js`, `world.js` and `music.js` (extracted with `git show`). PIN-R120-0..4 FAIL by name and PIN-R120-G PASSES.
- **Play verification:** not run on the MCP play server in this unit (not reachable from this seat). Browser automation is barred. The evidence is the code path plus the executing pins: all four subjects are resolved and their touches are played against a mock kit, and the runtime wiring is string-pinned, including the typeof-guarded `_doAudible` call and the animate() step.
- No platform permission prompt was encountered.

## Unit suite (builds/demo369; same node layout for both runs)
- **Pristine** (origin/exo 448a64f, recorded first in this unit with the edits stashed): **4542 passed / 94 failed**. All 94 are in the baseline-absent set on this node.
- **This tree, run 1:** **4548 / 95**. **Run 2:** **4548 / 95**, with an identical failure set. Delta: +6 passes (PIN-R120-0..4, G) and +1 fail (PIN-R120-B, baseline absent). Everything else is identical to pristine (the FAIL lines were diffed). The music-harness pins that lift `_doAudible` into a sandbox stay green, thanks to the typeof guard.
- `node --check` is clean on game3.js, test3.mjs and row120tosmta-pins.mjs. NF_SHIP_EE appears exactly once and still reads `NF_SHIP_EE:4517` (no stamp minted). The loader was rebuilt with `build3.py --lite`, which regenerates the lite.html LOADER hash record; assets/4517 stays ignored. music.js and world.js are untouched.

## BG-FIX addendum (EE 4984, claude-rock-mountain, 2026-12-16)

**Removed sub-check (PIN-R120-G, both copies: `row120tosmta-pins.mjs` and `builds/demo369/row120tosmta-pins.mjs`):**
`g.includes('if (typeof row7MusicTransition === "function") row7MusicTransition(this.curState);')`

Why: that Row 7 seam call entered demo369 in 27e3bc7e (EE 4173, 2026-12-12), after demo369 was cut from demo368. A guard over post-baseline code can never pass on demo368, so PIN-R120-BG (`!failed.has("PIN-R120-G") && failed.size === 5`) was unsatisfiable. Every other G leg is kept verbatim. The leg pins (0-4), PIN-R120-B and the BG condition are unchanged. The only change in test3.mjs is the BG label text: "Row 7's seam" became "q5ApplyMusicTint". No game source changed. The branch was rebased onto exo 8e24ec81, and lite.html was regenerated with `build3.py --lite` (NF_SHIP_EE:4517 appears once in each file, unstamped).

**Baseline evidence:** demo368 is not on this node (not in git history, no ranch host reachable). The stand-in for it is the demo369 tree at af9ad6e5 (2026-12-11 01:04). That is the first commit that carries game3.js, music.js and world.js, and it predates both seam calls (grep count 0).
- Old pin on the stand-in: legs 0-4 FAIL, **G FAILS**, so BG would fail. This reproduces the diagnosis.
- Corrected pin on the stand-in: legs 0-4 FAIL by name, **G PASSES**. The failed set is exactly {0,1,2,3,4}, so the BG condition holds.
- Corrected pin on pristine exo 8e24ec81: legs 0-4 FAIL, G PASSES.
- Corrected pin on this tree: all 6 pass.

**Suite** (`node test3.mjs`, same clone and layout: seven baselines present, restored from history (demo306/316/320/324/326/329/330); demo345, demo363 and demo368 absent):
- pristine exo 8e24ec81: 4587 passed, 79 failed;
- rebased tree: 4593 passed, 80 failed ×2.

The two runs have identical failure sets. Each equals pristine's set plus PIN-R120-B, which reports that "the baseline tree demo368 is present" is false, the same absent-baseline failure pristine shows for 75 other pins (75 of its 79 failures are "baseline tree ... is present"). With demo368 present, B and BG run in place of that line.
