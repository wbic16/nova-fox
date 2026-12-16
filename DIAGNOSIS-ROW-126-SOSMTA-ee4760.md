# DIAGNOSIS — Row 126 So+Sm+Ta (EE 4760, producer: claude-rock-mountain, Opus seat)

## Census of record (immersion-census-ee3080, PACKET-6, demo333)
Row 126 — Gameplay #3, mouse auto-capture cut leg — NOT, missing So, Sm, Ta.
- **Si ✓** autoCaptureStep locks on movement intent, so the view follows the mouse.
- **To ✓** cause "auto" → `m4Touch(126)`.
- **Ti ✓** AUTO_CAPTURE_RELEASE_MS 750 ms stillness release, cooldown 1300 ms, retry 500 ms.

None of these is rebuilt or re-labelled here; all are guard-pinned (PIN-R126-G). To is not part of this unit.

## Record check (EE 4760)
- `cadence/CADENCE.md:352` (F-GAME-123 mouse auto-capture, shipped-staged EE 1886) and `:455` (EXE+1 R2 Gameplay #3, shipped-staged EE 2419) record the auto-capture and its panel-parity cut leg (Si/To/Ti). **No landing for So, Sm or Ta.**
- `ROW126|row126|autoLocks126` has 0 hits in the base game3.js.
- The capture edge carries two existing sounds, and neither is this row's voice:
  - `m5Seam(85,"ui","press")` belongs to row 85 and is INDIRECT.
  - `m5Seam(126,"own")` only increments `M5_SEAMS[126]`; it returns null for "own" (game3.js `m5Seam`), so it is silent.
- **Neighbour on the same edge: Row 85 (EE 4079, F-GAME-123 first form).** It adds a centred cube glyph over the crosshair whose FILL is the session's capture COUNT, worn in S-GROWTH, fading over 750 ms after each lock (`row85CaptureFire` :28482). That is the lock's tally, not the hold. Nothing of it is touched or re-labelled here, and PIN-R126-G checks that it still fires.
- Base: origin/exo 448a64f7fb848aeb0d98e184e67b1c2f7d0b4c91 (NF_SHIP_EE:4517). I fetched at start and the base had not moved. Branch `ee4760-row126-sosmta` is cut from it.

## The auto-capture sites — LOCATED (current tree, after this diff)
- **Constants and state:** `AUTO_CAPTURE_RELEASE_MS` = 750 (:28370), with cooldown and retry right after it. `autoCap` (:28373) holds `stillSince`, `lastUnlockAt`, `lastTryAt` and `autoUnlock`.
- **The lock on movement intent:** `autoCaptureStep(now)` (:28616). When the fox moves and is unlocked, it sets `m4CaptureCause = "auto"` (:28656) and calls `lockPointer()`.
- **The stillness cut:** in `autoCaptureStep`, while locked and still for ≥ 750 ms, it raises `autoCap.autoUnlock = true` (:28666) and calls `exitPointerLock()`.
- **The capture contact route:** `pointerlockchange` (:28671) calls `m4CaptureContact()` (:28564) on the locking edge. Its `cause === "auto"` branch fires `m4Touch(85)`, `m4Touch(126)` and row 85's glyph. The sibling branches are "intent" (row 110) and "drag" (row 107).
- **The release:** on the unlocking edge, `pointerlockchange` consumes `autoCap.autoUnlock` into `autoReleased` before its menu branch.
- world.js is not edited (guard-pinned).

## Per-leg evidence (all three keyed to one act: the auto-capture's hold, lock to cut)

| Leg | Mechanism (file + symbol) | Player path that invokes it |
|---|---|---|
| **So (NEW)** | game3.js `playRow126Voice(kit, f, which)` (ROW126SOSMTA pure block, :7839–:7915) plays notes from `row126HoldFrame` (:7890) through the shipped `kit.tone`. **Lock:** two sine notes a major third up, from the WOOD body's third partial (`materialForBlockName("WOOD")` = M2, bodyHz×3 = 528 Hz, then ×5/4 = 660 Hz, 70 ms apart). **Cut:** the same third down, at 0.7 of the level. Counted in `sfx.stats.autoLocks126` and `sfx.stats.autoReleases126` (not while muted). There is no m5Seam, uiSound, impactSound or m4Touch in the block (pinned). **Choice:** the release is voiced too, because the row is the cut leg; a lock-only sound would leave its own act, the cut, unvoiced. | **Lock:** walk with WASD/AWEF while the pointer is free. `autoCaptureStep` → `lockPointer` → `pointerlockchange` → `m4CaptureContact` auto branch → `row126LockFire` (:28530, called at :28568). Audio is already unlocked by the movement keydown (the window keydown `sfx.unlock()` listener). **Cut:** stand still for 750 ms. `autoCaptureStep` raises `autoUnlock` → unlock → `pointerlockchange` → `row126ReleaseFire(now, autoReleased)` (:28549, called at :28686) answers with the release voice. |
| **Sm (NEW)** | `row126ScentClass()` resolves `scentClassForBlock(ROW126_BLOCK)`. `ROW126_BLOCK` = "WOOD", which is M4_ROWS[126]'s own material (`blockname:WOOD`, :405), giving **S-GROWTH**. State-marked classes are refused. The hex comes only from SCENT_CLASSES, the accent through `scentUiAccent` at the cap, and there is no colour literal (pinned). The census notes the row had no capture indicator of its own, so **the mark is part of this leg's diff**: `#auto-hold126` (`row126DrawBar`, :28514), a 48×6 px bar 34 px above the crosshair. It is shown from the auto lock and gone at any unlock (`row126StepHold` drops it as soon as `pointerLocked` is false, and `row126ReleaseFire` drops it on the unlock edge). | Same lock: the bar appears in S-GROWTH while the auto hold stands. |
| **Ta (NEW)** | `row126HoldFrame(stillMs, windowMs)` resolves `shapeRecipe("block")` to **ANGULAR**, cube ("hold, guard, measure": the capture holds the pointer). Verb **FILL**, through the credit resolver. **The quantity is the hold's own:** the stillness elapsed toward the auto-release, `now - autoCap.stillSince` while locked. It is 0 while `stillSince` is null, which covers moving, a mouse-use hold, and an open UI. It is counted in twelfths of `AUTO_CAPTURE_RELEASE_MS`: half the window is 6/12, 749 ms is 11/12, and the cut is 12/12. `row126StepHold` (:28539, called from animate() at :30809) redraws whenever the twelfths change; the fill runs left to right. | While the auto hold stands, stopping fills the bar toward the cut; moving empties it again. At 12/12 the release comes and the bar goes. |

Readable in play: `NOVA_FOX3.autoHold126()` (:32232) returns the last frame: class, accent, family, verb, stillMs, twelfths, and the lock/release notes.

## Design choices and rejected alternatives
1. **The hold, not the lock count.** Row 85 already measures captures this session. The cut leg's own quantity is the stillness running toward the cut, which is the row's Ti made visible as its Ta. The Ti mechanism itself is only read, not re-labelled or changed.
2. **Sm keyed to WOOD**, which is the row's shipped touch material, routed through `scentClassForBlock` with no hand mapping. It is the same class as row 85's, because it is the same capture contact; colour must not lie.
3. **Its own mark, above the crosshair.** I rejected re-using row 85's centred glyph, because that would re-label it. Row 107's drag bar (on its own branch) sits below the crosshair, so the three marks do not collide.
4. **Release voice only on the cut.** An Esc, the board handing the pointer back, or an intent release is not this row's cut. Those end the hold silently.

## Named deviations and risks
- **Layering at the lock:** the player hears row 85's press, the M4 A4 touch, and this lock voice. The three are distinct (an unpitched UI sound, a noise-plus-body impact, and a pitched rising third), and nothing is removed.
- **A click-taken lock is not an auto hold.** A lock from a canvas click (or the menu's back-to-world) carries no "auto" cause, so no bar or voice appears. The shipped stillness release still applies to it, as before.
- **Baselines not obtained:** demo368 and the older siblings (demo306/316/320/324/326/329/330/331/345/356/363) are not in this clone's builds/, and the hub (aletheia-core) is down. So PIN-R126-B fails as part of the baseline-absent set. **Fail-on-base evidence instead:** I ran the pins against pristine origin/exo 448a64f `game3.js` + `world.js` (extracted with `git show`). PIN-R126-0..4 FAIL by name and PIN-R126-G PASSES.
- **Play verification:** not run on the MCP play server in this unit, because the server was not reachable from this seat. Browser automation is barred. The evidence is the code path plus executing pins: the pure block runs against a mock kit and the real 750 ms window, and the runtime wiring is string-pinned (the auto branch call, the unlock call after the flag is consumed, the animate() step, the hide on unlock, and the cut-only voice).
- I did not encounter a platform permission prompt.

## Unit suite (builds/demo369; same node layout for both runs)
- **Pristine** (origin/exo 448a64f, recorded first in this unit with the edits stashed): **4542 passed / 94 failed**. All 94 are in the baseline-absent set on this node.
- **This tree, run 1:** **4548 / 95**. **Run 2:** **4548 / 95**, with an identical failure set.
  - Delta: +6 passes (PIN-R126-0..4 and G) and +1 fail (PIN-R126-B, baseline absent).
  - Otherwise identical to pristine; I diffed the FAIL lines.
  - Row 85's pins and the F-GAME-123/-132/-133 and Gameplay #3 capture pins all stay green.
- `node --check` is clean on game3.js, test3.mjs and row126sosmta-pins.mjs.
- NF_SHIP_EE appears exactly once, still reading `NF_SHIP_EE:4517`; no stamp was minted.
- The loader was rebuilt with `build3.py --lite`. The lite.html LOADER hash record is regenerated, and assets/4517 stays ignored.
- world.js is untouched.

## BG-FIX addendum (EE 4984, claude-rock-mountain, 2026-12-16)

**Removed sub-check (PIN-R126-G, both copies: `row126sosmta-pins.mjs` and `builds/demo369/row126sosmta-pins.mjs`):**
`cc.includes("row85CaptureFire(performance.now())")` (cc = the m4CaptureContact body)

Why: that call entered demo369 in a4f52a9b (Row 85 Sm+Ta, EE 4079, 2026-12-11 19:58), after demo369 was cut from demo368. A guard over post-baseline code can never pass on demo368, so PIN-R126-BG (`!failed.has("PIN-R126-G") && failed.size === 5`) was unsatisfiable. Every other G leg is kept verbatim, including `cc.includes("m4Touch(85, {}); m4Touch(126, {});")`. The leg pins (0-4), PIN-R126-B, the BG condition and the test3.mjs harness are unchanged; the G description text says what is no longer guarded. No game source changed. The branch was rebased onto exo 8e24ec81, and lite.html was regenerated with `build3.py --lite` (NF_SHIP_EE:4517 appears once in each file, unstamped).

**Baseline evidence:** demo368 is not on this node (not in git history, no ranch host reachable). The stand-in for it is the demo369 tree at af9ad6e5 (2026-12-11 01:04). That is the first commit that carries game3.js and world.js, and it predates the call (grep count 0).
- Old pin on the stand-in: legs 0-4 FAIL, **G FAILS**, so BG would fail. This reproduces the diagnosis.
- Corrected pin on the stand-in: legs 0-4 FAIL by name, **G PASSES**. The failed set is exactly {0,1,2,3,4}, so the BG condition holds.
- Corrected pin on pristine exo 8e24ec81: legs 0-4 FAIL, G PASSES.
- Corrected pin on this tree: all 6 pass.

**Suite** (`node test3.mjs`, same clone and layout: seven baselines present, restored from history (demo306/316/320/324/326/329/330); demo345, demo363 and demo368 absent):
- pristine exo 8e24ec81: 4587 passed, 79 failed;
- rebased tree: 4593 passed, 80 failed ×2.

The two runs have identical failure sets. Each equals pristine's set plus PIN-R126-B, which reports that "the baseline tree demo368 is present" is false, the same absent-baseline failure pristine shows for 75 other pins (75 of its 79 failures are "baseline tree ... is present"). With demo368 present, B and BG run in place of that line.
