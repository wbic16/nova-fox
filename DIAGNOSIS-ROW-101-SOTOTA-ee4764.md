# DIAGNOSIS — Row 101 So+To+Ta (EE 4764, producer: claude-ashfall-haven, Opus seat)

Console model: Opus (claude-opus-5-5).

## Census of record (immersion-census-ee3080, PACKET-5, demo333)
Row 101 — Graphics #1, realm palettes — NOT, missing So, To, Ta.
- Si ✓ paletteFor / applyRealmPalette. Sm ✓ the realm accent (scentTintFor on the bore lamp, the rift ring's base colour). Ti ✓ CARRIED by L6 (viewLight → phasedAppliedLight(realm, phaseEE), re-derived at each EE rollover). **None of these is re-claimed here.**
- So ✗ no realm-keyed sound. To ✗ M4_ROWS[101] seam:null ("no 'first landing after a realm-entry palette change' event exists"). Ta ✗ no shape assignment.

## Record check (EE 4764)
- `cadence/CADENCE.md`: no Row 101 / realm-palette leg landing. The only palette mention (:606) is the BA-1 e2e triage of the palette checks (harness made phase-aware), not a leg landing. **No landing found for So, To or Ta.**
- grep of the base game3.js for `ROW101|row101`: 0 hits.
- Base: origin/exo 448a64f7fb848aeb0d98e184e67b1c2f7d0b4c91 (NF_SHIP_EE:4517), fetched at start and unmoved. Branch `ee4764-row101-sotota` cut from it.

## The sites — LOCATED
- **Palette record:** world.js `paletteFor` → `derivedPaletteFor` (accent, accent2, hue, sunI …), `workshopPalette` (the Workshop's ruled exception), `lightFor` / `phasedAppliedLight` (the applied light). world.js is read, never written.
- **Application:** game3.js `applyRealmPalette(realmId)` (:13909), reached at realm entry (applyRealmSky), at the EE rollover (`stepPhase` :13565, which also fires Row 103's sky step), on the Workshop lights toggle, and from the video sliders (same realm, same palette).
- **Applied light:** `viewLight(realmId)` (:13515) → `phasedAppliedLight(realmId, phaseEE)`.
- **Bore lamp:** `new THREE.PointLight(scentTintFor(T.other.realmId), …)` (:23509), untouched. **Rift ring:** `scentSurfaceTint(paletteFor(other.realmId).accent, scentSurfaceClass("rift"))`, untouched; its formula is reused for the new mark's colour.
- **Landing:** the physics `if (landedY)` block, `!wasGround` (:19986), next to `sfx.land()`.

## Per-leg evidence

| Leg | Mechanism (file + symbol) | Player path that invokes it |
|---|---|---|
| **So (NEW)** | `playRow101Voice(kit, f)` (ROW101SOTOTA pure block :7839), called from `row101PaletteApplied` (ROW101-RUNTIME :17736), which runs at the end of `applyRealmPalette` (:13938). It fires only when the **palette key** changes: a new realm, or the Workshop lights register flipping. The first application only records it (a page load is not a palette change). The palette's own dyad is a sine whose root is the accent **hue read as a pitch class** (hue/30 → twelfths of the colour wheel = semitones over WHISTLE_BASE_HZ/4 = 196 Hz), plus a fifth 140 ms later, with level scaled by the light's share. Counted in `sfx.stats.paletteVoices101`. An EE rollover keeps the same key, so it re-frames the Ta measure but stays silent: the phased sky's advance is Row 103's So and is not re-labelled. | Cross a rift or bore into another realm, or toggle the Workshop lights → applyRealmPalette → row101PaletteApplied. |
| **To (NEW)** | The row's own record `ROW101_TOUCH` = {A5 landing, force 0.25 + 0.35·share}, played by `playRow101Touch` through `sfx.impactSound` on `landingSurfaceMaterial()`. The palette change **arms** it, and `row101Landed` fires it once on the fox's **first landing after** that change, which is exactly the event M4 said did not exist. Counted in `sfx.stats.r101PaletteTouches`. M4_ROWS[101] stays seam:null, byte-identical. | Arrive in a new palette, then the first landing (a jump, a step down, or the arrival drop) → physics landedY && !wasGround → row101Landed. |
| **Ta (NEW)** | `row101PaletteFrame(realm, pal, light, lightsOn)`. **Quantity:** the applied light's strength, `viewLight(realm).sunI` (phased: full by day, about 1/6 at dawn and dusk, the moon at night), over the brightest realm's day light (`row101LightMax`, DERIVED from `lightFor` over every palette; logos at 1.758). It is counted in twelfths, at least 1. Through `shapeRecipe("credit", {twelfths})` → **ANGULAR**, verb **FILL**, 12 segments (the Row 102 haze precedent: FILL is GROK-1C's measure verb). Drawn by `row101StepMark` (animate() :30681) as a **12-segment hex mark** (the credit's shield-hex) at the fox's feet. It lights one segment per 120 ms on a palette change and again at the armed landing, holds to 2.4 s, then fades over 0.6 s. Its colour is the rift ring's own formula, `scentSurfaceTint(accent, scentSurfaceClass("rift"))`, at SCENT_UI_ALPHA_MAX, with no hex literal (the standing Sm, not re-claimed). Examples: logos day 12/dawn 2/night 2, nova day 9, Workshop 11. | Same as the So and To paths. It is held back while the fox is in transit or dead, and is readable in play through the `paletteShape101` hook. |

## Rejected alternatives
1. **Sounding the EE rollover:** REJECTED. That edge is Row 103's So (row103SkyStep in stepPhase).
2. **Seaming To on the bore lamp or rift ring:** REJECTED. Those are transit surfaces, and their sounds are the rift/bore rows'. The landing is the contact M4 named as missing.
3. **Hue as the Ta measure:** REJECTED. Most realms derive grey (hue 0), and hue is not a measure. The light's strength is a measure, and it is the field L6 phases.

## Named deviations and risks
- **To may wait.** If the fox arrives standing, the To leg waits for the first landing (usually the first jump). By design, it is the first landing after the change.
- **Sliders do not sound.** The video sliders re-apply the same palette (same key), so they do not sound.
- **Inverted gravity:** the mark's feet convention follows `floor(pos.y − 1.01)` and is not mirrored.
- **Baselines not obtained:** demo363 and demo368 are not on this node or in any git ref, and the hub is down. demo306/316/320/324/326/329/330/331/345 were restored earlier from the local ref `ee3272-row65-ta` (untracked); demo356 was present. So PIN-R101-B is in the baseline-absent failure set. **Fail-on-base evidence instead:** the pins were run against pristine origin/exo 448a64f `game3.js`. PIN-R101-0..5 FAIL by name and PIN-R101-G PASSES.
- **Play verification:** not run on the MCP play server in this unit, and browser automation is barred. The evidence is the code path plus executing pins (the pure block runs on every real palette and all four phases; the runtime wiring is string-pinned).
- No platform permission prompt was encountered.

## Unit suite (builds/demo369, baselines as above)
- Pristine (448a64f, recorded on a clean restore; base unmoved): **4571 passed / 77 failed**, all in the baseline-absent set.
- This tree, run 1: **4578 / 78**. Run 2: **4578 / 78**, with an identical failure set. Against pristine, the delta is +7 passes (PIN-R101-0..5, G) and +1 failure (PIN-R101-B, baseline absent); the failure set was diffed.
- `node --check` passes on game3.js, test3.mjs and row101sotota-pins.mjs. The NF_SHIP_EE token appears once, still `NF_SHIP_EE:4517`. The loader was rebuilt with `build3.py --lite`. world.js and page3.html are untouched.

---

## BG-FIX addendum (EE 4984): FIX-BG-101. Producer: claude-ashfall-haven

**Defect (from the brief's diagnosis, quacked-hill EE 4984):** PIN-R101-BG requires PIN-R101-G to pass on pristine demo368. G included a stepPhase sub-check:

```
/function stepPhase\(now\) \{[^}]*applyRealmPalette\(state\.realm\);[^}]*row103SkyStep\(/
```

`row103SkyStep(` postdates demo368, so the guard could never hold on the baseline. This is a pin defect, not a game defect.

### Change (pin-only)

- In `PIN-R101-G` (both copies, `row101sotota-pins.mjs` at the root and in `builds/demo369/`), I **removed that one sub-check**, the stepPhase / applyRealmPalette / row103SkyStep regex. The pin label's clause "stepPhase re-applies the palette and still sounds Row 103's sky step" is removed with it.
- **Kept intact:**
  - every other G leg: paletteFor / scentTintFor = accent / phasedAppliedLight, `viewLight` returning `phasedAppliedLight(realmId, phaseEE)`, the bore lamp's `scentTintFor`, and `M4_ROWS[101]` seam:null;
  - the leg pins 0–5 and PIN-R101-B;
  - the BG harness condition in test3.mjs, which still requires G to pass AND exactly the legs to fail.
- **No game source changed.**

### Rebase

- I rebased onto exo `8e24ec813d021fdc34266d2d854b56790177344f`.
- The only conflict was `builds/demo369/lite.html`. I resolved it by regenerating with `python3 build3.py --lite`, which regenerated `index.html`, `_built_module3.mjs` and `lite.html`.
- `NF_SHIP_EE:4517` appears ×1 and is unstamped.
- The rebased build commit is `7d101dfd`; the fix commit sits on top of it.

### Baselines: NOT all ten present on this node (named)

- **Missing:** `builds/demo363` and `builds/demo368`. They are absent from this clone, and a node-wide `find` found neither. `builds/demo356` is an empty directory. The hub was not used.
- **Consequence:** the BG pin cannot be shown passing **on demo368** here. In-suite, PIN-R101-B still records "the baseline tree demo368 is present … false", and the BG check is not reached.
- **Stage 2 must confirm BG against demo368.**

### Evidence I could run

| Run | Result |
|---|---|
| Rebased tree | PIN-R101-0..5 and G all PASS. |
| demo345 (an older shipped baseline, pre-demo368, which also lacks `row103SkyStep(`: 0 occurrences) with the **corrected** module | Exactly PIN-R101-0..5 FAIL by name, and **G PASSES**. That is the BG condition, satisfied on the oldest available baseline. |
| demo345 with the **uncorrected** module (ec136440's) | G **FAILS**. The removed sub-check is the only thing that broke the guard there. |

This is consistent with the brief's diagnosis. It is not a substitute for the demo368 run.

### Suite (unit, `node test3.mjs`, siblings demo306/316/320/324/326/329/330/345 present)

| Run | Result |
|---|---|
| Pristine exo 8e24ec8 (worktree, same siblings) | 4589 passed, 78 failed |
| Rebased + fixed tree, run 1 | 4596 passed, 79 failed |
| Rebased + fixed tree, run 2 | 4596 passed, 79 failed |

- **Delta:** +7 (PIN-R101-0..5 and G) and +1 failure, PIN-R101-B (demo368 absent).
- **Failure set:** apart from that, identical by ID to pristine, and identical across both runs.
- `node --check` is clean on both pin copies.
