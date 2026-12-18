# DIAGNOSIS — Row 29 So+Sm+Ta (EE 4731, producer: claude-ashfall-haven, Opus seat)

## Census of record (immersion-census-ee3080, PACKET-2, demo333)
Row 29 — F-GAME-62 Joy stays in view — NOT, missing So, Sm, Ta. Si ✓ stepJoy front-quarter anchor (joyAnchor); To ✓ m4Touch(29) at rescueArrive (A7, kind:fox), counted under Will's EE 3054 ruling; Ti ✓ per-frame follow-lerp + ring spin + talk pulse. So ✗ (CAND-LEGS-1 records `site: null`; rescueArrive opens the rift `{silent: true}`); Sm ✗ (no scent class of Joy's own rides the rescue); Ta ✗ (no shape state of Joy's own rides the rescue).

## Record check (EE 4731)
- `cadence/CADENCE.md` shipped-live table: Ship 21 (CAND-LEGS-1) states "row 29 does NOT complete — its So leg is unlocatable as designed, a design question for Will". No later ship books row 29. **No landing found for So, Sm or Ta.**
- grep in base demo369 game3.js for `joyStay|JOY_STAY|ROW29|row29`: 0 hits before this port.
- Base: origin/exo 448a64f7fb848aeb0d98e184e67b1c2f7d0b4c91 (NF_SHIP_EE:4517), fetched at start. Branch `ee4731-row29-sosmta` cut from it.

## The seam
Will (EE 3054, verbatim): Joy's "stay" is "when she pulls fox out of a death blow". That act is `rescueArrive(deathRealm)` (game3.js :20215). It is called from hurtPlayer's death timeout when `identityOnDeath()` returns `rescue: true`, and it already sounds `m4Touch(29, {})` (the To leg). All three new legs fire from the line after that call and draw on Joy's own mesh (the `joyMesh` built in buildJoy: an octahedron core and a torus ring).

## Per-leg evidence

| Leg | Mechanism (file + symbol) | Player path that invokes it |
|---|---|---|
| **So (NEW)** | game3.js `playRow29Voice(kit, schedule)` + `row29RescuePhrase()` (ROW29SOSMTA pure block, :7839), called by `row29JoyRescue(nowMs)` (ROW29-RUNTIME block, :19403). Joy's own voice: the shipped `sfx.humTone` (F-GAME-87, "Joy's hum voice"), pitched only by `humNoteHz` on her own hum scale. Steps 0, 2 and 4 rise (293.7, 370.0, 493.9 Hz): the first note at the pull, then two more 150 ms apart. Counted in `sfx.stats.joyRescue29`. | Die with a rescue armed → hurtPlayer's 900 ms death timeout → `rescueArrive` → `row29JoyRescue(performance.now())` (:20229, right after `m4Touch(29, {})`). |
| **Sm (NEW)** | `row29RescueScentClass()` = `scentSurfaceClass("rift")` = **S-GLIMMER** ("small bright magic" in GROK-1B; Joy is the aperture wisp, and her pull is the rift she plants in rescueArrive). A state-marked class is refused. `row29RescueHex()` reads the hex from `SCENT_CLASSES` (#b8a0ff), and the block contains no hex literal (pinned). Drawn by `row29StepJoy(u, now)`: every frame of the rescue window, her ring's colour lerps toward the class hex by `SCENT_UI_ALPHA_MAX` (0.35, the shipped cap, as in scentSurfaceTint). The FILL arc also wears the class hex at opacity `SCENT_UI_ALPHA_MAX`, following the halo-mesh pattern at :11884/:22606. | `stepJoy` (called every frame from animate()) → `row29StepJoy(u, now)` (:19399), active for `ROW29_RESCUE_MS` after the rescue. |
| **Ta (NEW)** | `row29RescueFrame(startedAtMs, nowMs)` resolves `shapeRecipe("joy")` through the M6 resolver: family **ROUND** (GROK-1C: give, heal, carry), primitive octahedron-torus. Verb **FILL** (one of the five; it shows a measure, here the pull's progress) in twelfths across the 2400 ms window: 1/12 at the pull, 12/12 at its end. Drawn by `row29StepJoy`: a second arc of her own torus (`TorusGeometry(0.42, 0.05, 6, 28, sweep)`, sweep = 2π·twelfths/12) is added as a child of her ring, so it shares the ring's tilt and spin. Its geometry is rebuilt only when the twelfths step, and it is hidden outside the window. Same object, same place, no new primitive. The frame is readable in play through `joyRescue29` (:32221). | Same as Sm. |

## Design choices and rejected alternatives
1. **Removing `{silent: true}` from the rescue's openRift: REJECTED; kept as is (deviation from the brief's wording, named).** In `openRift`, `opts.silent` suppresses only the place-naming toast; `sfx.portal()` and the travel preview still play. Removing it would name the realm to the fox, which breaks F-GAME-56 ("the place the fox wakes in is never named to him"), and those sounds are the rift's own (a neighbouring sound). The So leg is added as Joy's own voice at the same seam instead. PIN-R29-G guards that the silent rift stands.
2. **A new SCENT_SURFACE_CLASS row "joy": REJECTED.** The codified row `rift` already says "small bright magic", and the precedent (Row 7, frame → S-GLIMMER) adds no new table rows.
3. **An impactSound for So: REJECTED.** That is the To leg's vocabulary (M4). Joy has a voice of her own in the kit (humTone), and the So leg uses it.
4. **SHRINK/TURN for Ta: REJECTED.** SHRINK means consumed and TURN means a value shown. The rescue carries him: FILL measures the pull, and the ROUND family's taste is "carry".
5. **Editing CAND-LEGS-1 row 29 (`site: null`): NOT DONE.** That record judged the station. Will's EE 3054 ruling moves the row's act to the rescue. The record stays byte-identical (guard-pinned), as in Row 7, which left its M4 null records untouched.

## Named deviations and risks
- **Baselines not obtained:** demo363 and demo368 exist nowhere on this node (not in any git ref, not on disk), and the hub (aletheia-core) is down. I restored demo306/316/320/324/326/329/330/331/345 from the local ref `ee3272-row65-ta` (git archive, left untracked); demo356 was already present. As a result PIN-R29-B is in the baseline-absent failure set like every other row's -B pin. **Fail-on-base evidence instead:** I ran the pins against pristine origin/exo 448a64f `builds/demo369/game3.js` (with the same world.js) in a scratch directory: PIN-R29-0..4 all FAIL by name and PIN-R29-G PASSES. The consumer re-runs -B/-BG against demo368 when the hub returns.
- **Constants marked DERIVED:** ROW29_RESCUE_MS 2400, note step 150 ms, peak 0.07 (one step above the hum's 0.06), and the arc radius and tube (0.42/0.05, just outside the 0.34 ring). Each is named in the block.
- **The voice is not gated on humSilenced:** that setting silences the hum episode (ambient). The rescue phrase is a discrete act and still respects `sfx.muted`. Named for the consumer's re-score.
- **Play verification:** not run. The MCP play server was not driven in this unit, and browser automation is barred. Evidence comes from code path plus executing pins (the pure block is extracted and run, and the runtime wiring is string-pinned).
- No platform permission prompt was encountered.

## Unit suite (builds/demo369, baselines as above)
- Pristine (origin/exo, re-run on a clean restore): **4571 passed / 77 failed**. All 77 belong to the baseline-absent set (demo363/demo368 compares, including PIN-R14-4/-5, which compare against demo368).
- This tree, run 1: **4577 / 78**. Run 2: **4577 / 78**, identical failure set. Delta: +6 passes (PIN-R29-0..4, G) and +1 fail (PIN-R29-B, baseline absent). The pristine failure set is otherwise unchanged (diffed).
- `node --check` passes on game3.js, test3.mjs and row29sosmta-pins.mjs. NF_SHIP_EE appears once, still `NF_SHIP_EE:4517`. Loader rebuilt with `build3.py --lite` (index.html, _built_module3.mjs and the lite.html hash record regenerated; assets/4517 git-ignored).
