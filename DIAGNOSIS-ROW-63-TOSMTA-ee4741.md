# DIAGNOSIS — Row 63 To+Sm+Ta (EE 4741, producer: claude-ashfall-haven, Opus seat)

## Census of record (immersion-census-ee3080, PACKET-3, demo333)
Row 63 — F-GAME-105 dance emote — NOT, missing To, Sm, Ta.
- Si ✓ hop-bob + sway on the remote fox mesh (mpSyncMeshes), plus the BEAT-dance toast.
- So ✓ playBeat("BEAT-dance") at the start, and m5DanceEdge's giver voice ("joi", "complete") at the close.
- Ti ✓ the DANCE_MS = 2400 window, with the hop phased on the clock. Untouched here.
- To ✗ no touch at the dance's own steps or landings.
- Sm ✗ the dancing fox wears no scent class.
- Ta ✗ no Q4/M6 recipe form.

## Record check (EE 4741)
- `cadence/CADENCE.md` shipped-live table: the only F-GAME-105 entry is the original ship of the dance emote (demo144→demo153, staged EE 1654), which predates the immersion programme and carries no To/Sm/Ta. **No landing found for any of the three legs.**
- grep in base game3.js for `ROW63|row63|r63Dance`: 0 hits before this port.
- Base: origin/exo 448a64f7fb848aeb0d98e184e67b1c2f7d0b4c91 (NF_SHIP_EE:4517), fetched at start and unmoved since EE 4731. Branch `ee4741-row63-tosmta` cut from it.

## The seam
- **Start:** `tryDance(now)` opens `danceUntil = now + DANCE_MS` and sounds playBeat("BEAT-dance").
- **Close:** `m5DanceEdge(now)` runs in animate() and voices the close.
- **The drawn dance:** mpSyncMeshes draws a remote dancer's hop as |sin(2π·dph)|·0.35, with dph = (now % DANCE_MS) / DANCE_MS.

That hop returns to the ground exactly at dph 0 and 0.5: **two landings per DANCE_MS, read off the drawn hop itself**. Those landings are the dance's own contact events. The M4_ROWS[63] record ("no per-step event; stepping rhythm would be invented") judged only the start and end. It stays `seam: null` and byte-identical (guard-pinned); this row uses its own record, ROW63_TOUCH, following the Row 7/37 own-record precedent.

## Per-leg evidence

| Leg | Mechanism (file + symbol) | Player path that invokes it |
|---|---|---|
| **To (NEW)** | game3.js `row63HopPhase` / `row63HopLanded` (landing = dph wraps through 0 or crosses 0.5) and `playRow63Touch(kit, block)` with `ROW63_TOUCH` = {A5 landing, force 0.3}, all in the ROW63TOSMTA pure block (:7839). Material is the ground under the dancer, through the shipped `materialForBlockName` (the same rule as `landingSurfaceMaterial`, water included). Played through `sfx.impactSound` and counted in `sfx.stats.r63DanceLandings`. playBeat, giverVoice and m5Seam are not re-labelled (pinned). | **Local:** press dance → `tryDance` → animate() → `row63StepLocal(now)` (:30668, beside `m5DanceEdge`) sounds each landing inside the window. **Remote:** another fox dances → its state frame tags "dance" → `mpSyncMeshes` → `row63StepRemote(...)` (:27947, right after the hop-bob branch) sounds each landing the viewer sees drawn. |
| **Sm (NEW)** | `row63ScentClass(block)` = `scentClassForBlock(the block under the dancer)`: the dance meets the ground, and what it kicks up is the ground's own class. That agrees with the To leg's material for the same block (GROK-1B: touch and smell agree). A state-marked class is refused. The hex comes only from SCENT_CLASSES, and the block has no hex literal (pinned). Drawn by `row63DrawRing` (ROW63-RUNTIME, :27837): a 12-segment ring at the dancer's feet. On a remote dancer the ring is **a child of that fox's own mesh**, offset against the hop so it stays on the ground. On the local dancer it sits at the fox's feet, where first person looks down onto it. Drawn at `SCENT_UI_ALPHA_MAX` while the dance runs, and hidden when it ends. | Same two paths as To. |
| **Ta (NEW)** | `row63DanceFrame(id, block, elapsedMs)` resolves `shapeRecipe("figure", {id})` through the M6 resolver: family **FIGURE** (GROK-1C: a person; the dancer is one). Verb **FILL**: the measure is the dance's own window, in twelfths of DANCE_MS (1 at the start, 7 at mid-window, 12 at the end). Drawn as the ring's 12 segments, with the first `twelfths` lit at the frame alpha and the rest faint. Readable in play through `danceShape63` (:32253). | Same two paths. The remote window starts at the first frame the viewer sees "dance" (`userData.row63Start`). |

## Design choices and rejected alternatives
1. **To on playBeat or the m5DanceEdge close:** REJECTED. Those are the shipped So legs, and re-labelling is explicitly barred. The hop landings are a contact event distinct from the start and close.
2. **Forcing M4_ROWS[63] to a seam:** REJECTED. The record's why stands, and an own record (ROW63_TOUCH) is the precedent. The record is guard-pinned unedited.
3. **Sm by hand (a fox class, or S-SWEET or S-GLIMMER "because it's a dance"):** REJECTED. GROK-1B has no fox kind row, and any pick would be invented vocabulary ("colour must not lie"). The ground-block derivation is codified and agrees with the touch.
4. **Ta via "player-form":** REJECTED. GROK-1C places player-form outside the families (`m6FamilyOf` returns null). FIGURE is the codified person family.
5. **TURN for Ta:** REJECTED. The sway already rotates the mesh (that is Si). FILL measures the window, a distinct quantity, and is drawn on its own segments.

## Named deviations and risks
- **Sm is the ground's class, not a fox class:** the ring's colour changes with where the fox dances (stone → S-STONE, grass → S-GROWTH, water → S-WATER). The brief asks for "the dancer's own class", and GROK-1B gives the fox none. The derivation from the dance's own contact (the same block the To leg sounds) is the honest codified route. Named for the Rule 18 re-score. On an unreadable or unmapped block the class is null and the ring stays hidden, so Ta is not drawn there either.
- **Remote window start:** the remote frame carries no dance start time, so the ring's FILL starts at the first frame the viewer sees "dance". Up to one state interval (about 100 ms) late, and clamped to 12.
- **The local hop isn't drawn:** the local player has no visible own mesh in first person, which is shipped behaviour and untouched. Their landings are heard and their ring is drawn at their feet; the hop itself is seen only by others.
- **Baselines not obtained:** demo363 and demo368 are not on this node or in any git ref, and the hub is down. demo306/316/320/324/326/329/330/331/345 were restored from the local ref `ee3272-row65-ta` (untracked); demo356 was already present. So PIN-R63-B is in the baseline-absent failure set. **Fail-on-base evidence instead:** the pins were run against pristine origin/exo 448a64f `game3.js` with the same world.js. PIN-R63-0..4 FAIL by name and PIN-R63-G PASSES.
- **Play verification:** not run on the MCP play server in this unit, and browser automation is barred. Evidence is the code path plus executing pins: the pure block is extracted and run, and the runtime wiring is string-pinned.
- No platform permission prompt was encountered.

## Unit suite (builds/demo369, baselines as above)
- Pristine (origin/exo 448a64f, recorded at EE 4731 on a clean restore; base unmoved): **4571 passed / 77 failed**. All 77 belong to the baseline-absent set.
- This tree, run 1: **4577 / 78**. Run 2: **4577 / 78**, identical failure set. Delta: +6 passes (PIN-R63-0..4, G) and +1 fail (PIN-R63-B, baseline absent); otherwise identical to pristine (diffed).
- TEST-stage fix (pre-commit): the first draft of PIN-R63-1's landing-count loop stopped one step short of the window's wrap and counted 1 landing instead of 2. The loop now covers one full cycle, which is a test fix only; no game code changed.
- `node --check` passes on game3.js, test3.mjs and row63tosmta-pins.mjs. NF_SHIP_EE appears once, still `NF_SHIP_EE:4517`. Loader rebuilt with `build3.py --lite`.
