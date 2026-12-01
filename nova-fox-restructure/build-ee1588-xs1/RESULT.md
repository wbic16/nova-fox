# ExoSand XS-1 — WARM SAND (F-GAME-77) — BUILD RESULT

- **EE span:** dispatched EE 1588; built and pushed EE 1588–1590 (clock formula EE = floor((unix − 1795327200)/420)+1, verified hub-side and locally at each step).
- **Producer stance:** hub-side build only on aletheia-core. NO staging, NO NF_SHIP_EE stamp (demo117 carries the inherited `NF_SHIP_EE:1581` exactly as demo116 did), NO merge to exo, NO awsbox contact, NO Jenkins trigger (e2e is the consumer's gate).
- **Delta base:** `e80a801fff42f893792ab9974c368d66479e51d4` (demo116, THE MESA, unit 2025/0) — exo head at dispatch, fetch-verified hub-side; head had not moved.
- **Tree / branch / worktree:** `builds/demo117` (verified absent: no exo tree, no worktree, no remote branch before the build), branch `ee1588-exosand-xs1`, worktree `~/nf-xs1-ee1588` on aletheia-core. demo117 is a `cp -a` copy of the demo116 head tree; no staged/live tree was edited.
- **Commit:** `d5d22ce2e6e32fe626054283107d2d9cb40f716b` — "demo117: EXOSAND XS-1 WARM SAND (F-GAME-77) — build, unit 2046/0" — 1,452 files (the new demo117 tree), pushed; `git ls-remote origin ee1588-exosand-xs1` == HEAD == d5d22ce, verified in commit.out.

## What was built (design §6 XS-1, §2.1, §2.6)

1. **The thermal field (world.js, new XS-1 section beside the sand-cue helpers).** Session state living beside the world the way monster state does: `newThermalField()` → `{ realmId, cells: Map "x,z" → warmth, sawWarm }`; `thermalTick(field, sub, realmId, foxX, foxZ)` computed per tick for cells near the fox, forgotten with distance (`THERMAL_FORGET_RADIUS = 8`, and at zero warmth), NEVER written to the shared geometry record, NEVER into generation — `heightAt`/`genChunk` untouched and pinned pure with the field live. The architecture carries the design's three states (`thermalStateOf`: cold / warm / melt, `THERMAL_MELT_AT = 1.5`); XS-1's ambient cap (`THERMAL_AMBIENT_CAP = 1`) sits below melt, so XS-1 exercises cold/warm only — no melt, no verbs, no geometry change.
2. **Warmth render (game3.js glue).** The recon found the renderer's seam: chunk meshes are `MeshLambertMaterial({ vertexColors: true, color: paletteFor(realm).tint })` with per-face vertex colours holding the standing FACE_SHADE values. Warmth therefore rides the standing **vertex colours, rewritten in place** from a preserved base copy (`xsBaseColors` WeakMap) with `color.needsUpdate` — **never a remesh** (the glue calls neither `buildChunkMesh` nor `ensureChunk`; pinned by inspection). Only top faces (normal +Y) of warmed columns are tinted, in the chunks the field currently touches plus the previously tinted set (so fading chunks restore their standing shades). Field step is throttled to 120 ms in `animate()`.
3. **Tint target (world.js `warmTintFor`).** Derived, never tabled: the realm's wg7 accent (`derivedPaletteFor(realmId).accent` — itself a pure function of the realm's 9-component rift coordinate) hue-normalised to full brightness. `thermalWarmMultiplier(realmId, warmth)` is identity at ambient and leans toward that hue with a small luminance lift as warmth rises. The pin recomputes the expected tint from `realmCoord` by the wg7 k() rule independently — ashfall 0xFFFF1A vs elven 0xFF1A1A, distinct.
4. **Sand-bearing judgement (world.js `isSandBearingAt`).** Read from the standing block: the surface cell (y = `heightAt`) as `baseBlockAt` dresses it === `BLOCK.SANDSTONE` — the REALM_GEN mix/strata vocabulary (mix "sand"/"pale" realms whole; meadow dry flats). No new generation rule.
5. **Cooling.** `THERMAL_WARM_PER_TICK = 0.25`, `THERMAL_COOL_PER_TICK = 0.05`, `THERMAL_RADIUS = 3` (centre distance). Footprints of warmth fade behind the fox by the tick math — pinned exactly (1 → 0.95 after one cool tick → 0.5 after ten).
6. **Teaching leg (§2.6, recognition).** At the FIRST warm sand, `thermalTick` returns `firstWarm` — exactly once per field (`sawWarm` latch). The game3 glue fires it in the guide chain's event-beat idiom: `playBeat("BEAT-warmsand")` + `toast(BEAT_LINES["BEAT-warmsand"], 5000)`, new line: "The sand is warming under your paws, Fox — this ground notices you." No new panel, no menu text, no verb taught. (No recorded voice asset exists for the new beat; as with every beat whose voice is unavailable, the toast text carries the moment and `playBeat` is a no-op until a recording lands.)

## Must-not-breaks (§4) — held

Generation purity (pinned with the field live); shipped carve behaviour (no carve code touched); the shared record's one-path discipline (XS-1 writes NOTHING to it — pinned by write-path inspection of both the world.js thermal section and the game3 glue: no `geometryLine`, no outbox, no `LS.set`, no `sub.log`); the accel/cell monster model (untouched); stand paths (`standFeetY`/`surfaceStandY` untouched).

## Pins (test3.mjs, new XS-1 section, +21)

Field locality (warmth only within THERMAL_RADIUS, none at distance); tint target derives from the realm coordinate by the wg7 rule (two realms → two different warm tints, recomputed in the pin, not tabled); cooling by the field's own tick math + forget-radius forgetting; non-sand surfaces do not warm (isolated Nova grass cell stays cold; every warmed Logos cell is sand-bearing); teaching edge fires exactly once at first warm sand and not before any warm sand exists (behavioural at the field level; the game3 fire site is pinned by source inspection in the chain's idiom); generation purity (heightAt grid identical with the field live); field state absent from the shared record/outbox (write-path inspection — no behavioural surface exists for an absence; this is stated as the inspection it is); three-state architecture with the ambient cap below melt; warm multiplier identity at ambient.

## Test evidence

- Baseline at delta base (demo116, hub-side, BEFORE edits): **2025 passed, 0 failed**.
- First XS-1 run: 2045 passed, 1 failed — the failure was in the new forget-radius pin itself (it asserted the whole field empty after the fox moved 30 cells, but the new position in all-sand Logos correctly warms its own neighbourhood; the old cell WAS forgotten). Pin corrected to assert the old cell's absence from the field; no game code changed, no assertion weakened (the corrected pin asserts the same forgetting, precisely).
- Final (demo117, hub-side, after `python3 build3.py` rebuild): **2046 passed, 0 failed** (2025 + 21 XS-1 pins). No existing pin weakened or deleted; no re-pins were forced.
- `node --check world.js` clean; build3.py exit 0 (narration 38 beats embedded, as at baseline).

## Delta footprint (vs demo116, `diff -rq` verified)

Hand-edited: `world.js`, `game3.js`, `test3.mjs`. Rebuilt by build3.py: `_built_module3.mjs`, `index.html`. Nothing else differs; nothing exists only in demo117.

## Played-path check (restated for the consumer / Will)

Stand in sand-bearing ground → the sand around the fox warms visibly, its tint shifting toward the realm's derived accent; walk away → it cools behind him. At the first warm sand, Joy names what he is seeing, once.

## Deviations / seam conflicts

None. The vertex-colour seam the current renderer actually supports carries warmth within the HARD COST RULE (material tint via standing vertex colours, in place, never per-tick remeshing), so no seam conflict had to be named. XS-2 stacks on this delta.
