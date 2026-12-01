# Nova Fox Modularization — MAP Evidence (Worker Leg 1, Coordinator B)

- **EE stamp:** EE 1622 (computed at task start: unix 1796008306, EE = floor((1796008306 − 1795327200)/420)+1 = 1622)
- **Scope:** MAP ONLY. No code or design files were built or edited. This report is the only artifact written.
- **Source inspected:** hub `aletheia-core`, `~/nf-repo` (wbic16/nova-fox), via direct SSH from this VM. `git fetch origin` ran first.
- **Method:** read-only `git show origin/exo:<path>` extraction of `builds/demo135` sources to hub `/tmp/nf135src`, then symbol/section/grep analysis. No test suite was run (map leg); baselines below are from the DEV-LOOP-LOG consumer record for the same head.

## 1. Exact HEAD and tree/demo level

| Fact | Value |
|---|---|
| Current `origin/exo` HEAD | `4cb8b3ac5e66f7aa4844de0b4702bde4b171ed91` |
| HEAD commit | `demo135: stamp NF_SHIP_EE:1621` — 2026-11-29 21:03:46 −0600 |
| Parent land commit | `01c9a0958875fd2c456c7fb26507042b84490684` — demo135 consumer EE 1618 land (F-GAME-92 + F-GAME-95) |
| Prior stamp | `e63b21e324195fe35b9f1d90caf21d25129c533e` — demo131, NF_SHIP_EE:1616 |
| Current tree / demo level | `builds/demo135`, `NF_SHIP_EE:1621` (game3.js:23 `const NF_SHIP_EE = "NF_SHIP_EE:1621";`, page3.html title `Nova Fox (EE1621)`) |
| Hub checkout state (hazard for workers) | `~/nf-repo` itself is **not** on exo: checked-out branch is producer branch `ee1613-recoil-aggression` @ `b3de164924ffb2a2ffdb7d52ae04f4f491a8bb38` (demo130, F-GAME-96), with untracked `builds/demo28/`, `demo74/`, `demo75/`, `demo76/`. All mapping here is against `origin/exo`, not the working tree. Do not map or build from the bare checkout without checking out / worktree-ing exo first. |
| Remote | `git@github.com:wbic16/nova-fox.git` (SSH, fetch+push) |

Repo top level at exo: `art/ audio/ builds/ cadence/ docs/ engine/ media/ reports/ work-logs/` plus `BUILD-QUEUE.md`, `README.md`, `MR-ENTRY.md`, `JOY-BANTER*.md`, `LICENSE`. The game itself lives entirely inside per-demo trees under `builds/`; there is no shared top-level game source. Each demo tree is a full copy — modularization happens **inside one tree** (currently demo135) and is inherited by the next tree copy.

## 2. demo135 source layout — sizes (bytes / lines, at exo HEAD)

Game-relevant non-asset files in `builds/demo135/` (assets/ excluded — it carries ~30 historical `assets/<EE>/` snapshots of mp3/ogg/phext/intro film plus `three.module.js` 1,272,972 B):

| File | Bytes | Lines | Role (see §3) |
|---|---:|---:|---|
| `game3.js` | 652,145 | 14,148 | View + input + game loop (the monolith to modularize) |
| `world.js` | 278,574 | 5,370 | Subspace, generation, monsters, phext serialize (pure logic module) |
| `test3.mjs` | 781,114 | 13,271 | Unit suite (imports modules + source-text pins) |
| `page3.html` | 66,374 | 1,206 | Page shell; module injected at `/*__BUILT_MODULE__*/` (line 1202–1203) |
| `build3.py` | 26,844 | 564 | Assembler (Full + Lite) |
| `economy.js` | 52,635 | 957 | Entitlement, ledgers, faucets — 65 exports |
| `forms.js` | 41,551 | 1,033 | Player forms (svg/bitmap/turtle/shapes) — 29 exports |
| `banter.js` | 31,592 | 661 | Joy's banter lines + trigger engine — 6 exports |
| `gdial.js` | 24,125 | 642 | Gravity dial: Morse, magnitude, frequency — 67 exports |
| `solver.js` | 23,863 | 578 | Solver (contribute cycles → credits) — 36 exports |
| `identity.js` | 20,181 | 454 | Holographic player ID + home — 43 exports |
| `mp.js` | 14,156 | 331 | Multiplayer presence — 28 exports |
| `collectibles.js` | 13,072 | 281 | Homecoming chart logic — 25 exports |
| `speedrun.js` | 10,439 | 260 | Run recording/stream — 15 exports |
| `ideas.js` | 9,061 | 201 | Telling-door chart lines — 17 exports |
| `questgivers.js` | 8,385 | 184 | Shared giver loop — 17 exports |
| `xfactor.js` | 7,155 | 145 | Welcome + credit-flag surfaces — 8 exports |
| `scheme.js` | 3,327 | 76 | Control schemes WASD/AWEF — 8 exports |
| `shiplog.js` | 2,132 | 47 | Ship-log row helpers — 4 exports (data baked by build3) |
| `feedback.js` | 1,100 | 21 | Feedback-door URL — 2 exports |
| `loader3.html` | 10,012 | 233 | Lite loader (fetches + explodes the .phext.gz) |
| `lite.html` | 10,870 | 233 | Generated Lite loader artifact (build output, checked in) |
| `index.html` | 6,500,288 | 80,106 | **Build output** (Full), checked in |
| `_built_module3.mjs` | 6,433,934 | 78,900 | **Build output** (concatenated module), checked in |
| `nova_core_b64.js` | 2,157 | 3 | Embedded WASM core (base64); `nova_core.wasm` 1,496 B; `core.rs` 3,348 B / 115 lines |
| `cdp_test3.mjs` | 149,488 | 2,640 | Browser/CDP e2e harness (Jenkins `nova-fox-e2e`), plus ~25 `probe-*.mjs` / `diag-*.mjs` / `inv36-probe*.mjs` one-off probes (4–43 KB each) and `lite_e2e.mjs`, `menu_e2e.mjs`, `cdp_scheme_test.mjs` |

Total hand-written game JS in the tree: game3 + world + 16 extracted modules ≈ **1.09 MB**; test3 alone is larger than game3.

## 3. Responsibilities, from actual symbols/sections

### world.js (5,370 lines, 306 `^export` declarations, 185 top-level functions, `export class Subspace` at line 1592)
Pure logic, no coupling: grep counts — `document.` 0 real (2 hits are comment words), `window.` 0, `localStorage` 0, `fetch(` 0, Audio 0. Section banners in order: constants (33) → realms (55/60) → realm palettes (214) → quest/Deep Stone (341) → Fox Vision (358) → fight clock / monsters (494) → Joy's station (646) → placed things (699) → nature (761) → deterministic kernels, JS fallbacks bit-identical to WASM (784) → terrain noise (891) → coordinate-keyed terrain (1048) → ExoSand thermal (1126) → ExoSand melt + Sand Power (1248) → nature generation (1461) → scroll coordinates (1574) → **the Subspace class (1587–3246, ~1,660 lines — the single biggest internal block)** → gravity scrolls (3247) → wormhole tunnels (3366) → brush (3552) → mutable geometry (3561) → fight skills tier 2 (3674) → chords/teleport (3974) → realmgen (4039) → generation `genChunk` (4246; function at 4466) → scoring (4729) → daily pocket (4781) → loading trail (4810) → phext write-out `phextImplode` (4905; function at 4917) → sky: atmosphere/stars/galaxies (5049) → subspace viewpoint (5152).
Only two mutable module-level lets: `_monsterCeilingMode` (431, with exported `setMonsterCeilingMode`/`monsterCeilingMode`) and `_subStars` cache (5191). Everything else is const/function/class — world.js is already a model module.

### game3.js (14,148 lines, 471 top-level functions, 243 top-level `let`/`var`/`const`)
The view/controller monolith. Its own header (lines 1–10) states the split: *"This file holds no world truth: terrain, features, gravity, monsters, and the quest all live in the Subspace; the view meshes what genChunk() derives…"*. Couplings (grep counts): `THREE.` 277, `document.` 121, `addEventListener` 145, `fetch(` 22, `window.` 30, `localStorage` 11 (via an `LS` wrapper), `requestAnimationFrame` 6.
Section banners (~100) in order, with line anchors: ship stamp (13) → Full boot progress (27) → boot (80) → helpers (188) → audio synth (202) → music (611) → narration (1295) → unwatched tab (1682) → persistence helpers (1764) → banter glue (1782) → economy glue (2076) → identity glue (2084) → bindings+settings store (2262) → phext.tech backend (2362) → login (2412) → loading trail (2489) → license (2556) → gravity-on-chart (2880) → collectibles glue (2945) → quest-giver glue (3196) → X-factor glue (3288) → wormholes-on-chart (3392) → shaped world (3440) → realmgen-on-chart (3478) → solver session (3509) → textures/atlas (3858) → Heart drawing (3897) → THREE scene (4139) → sky view (4276) → Arrival screen (4424) → telling door (4512) → crafting tables (4593) → chunk store/meshing (4665) → monsters in the view (4927, ~850 lines) → gummies view (5780) → placed things view (5851) → Joy present (5933) → way to the Hall (5958) → player physics (6116) → damage/death/combat (6477) → death/identity act (6519) → strike hint (6616) → fight skills (6947/6989) → Sand Power view (7027) → chisel (7369) → placing (7504) → Fox Vision (7612) → instrument/teleport (7646) → rifts (7682) → walk-through rift (8118) → Workshop viewports (8419) → inversion wooze (8690) → warp text (8731) → gravity dial glue (8786) → guide (9110) → HUD (9419) → hall air/charge (9643) → readout (9794) → board/leaderboard (9815) → purse panel (9966) → board identity (9998) → ladder shop (10154) → telling-door panel (10225) → ship-log panel (10270) → road ahead (10286) → player forms glue (10463) → form editor (10661) → saving (11007) → realms panel (11094) → Esc menu (11121) → Hardcore in settings (11236) → New Game (11269) → multiplayer glue (11293) → LAN/save/merge/quit/bindings/video-audio/feedback/load panels (11594–11845) → input (11845) → mouse gestures (11954) → touch (12417) → frame loop (12633) → frame (12771) → subspace physics tick (12782) → load-time sign-in (12806) → **go (12861)** → economy accrual (12900) → test console (12952) → console readouts/checks/traversal probes (13053–13333) → speedrun glue (13333–14148).
Public surface: `window.NOVA_FOX3 = {…}` at 13695 and `window.NOVA_FOX3.nfConsole = {…}` at 14140 — the probe/e2e interface.

### Already-extracted modules (all ES modules with `export`, all pure by their own headers and verified by grep: `document.`=0, `window.`=0, `fetch(`=0 in every one)
`economy.js` (65 exports: `newEconomyState`, `accrue`, `convertTokens`, `flightUnlocked`, gift keys, `LANCE`…), `identity.js` (43: `holographicCoordinate`, `playerIdFor`, `registerHome`, `currentEE`…), `solver.js` (36), `forms.js` (29: `parseForm`, `compileTurtle/Shapes/Bitmap`, `sanitizeSvg`…), `mp.js` (28: `mpEncodeHello/State/Pulse/Room`…), `collectibles.js` (25: `collectCellFor`, `placementsForRealm`, `nearestMeeting`…), `questgivers.js` (17: `QUEST_GIVERS` registry, `newQuestGiverState`, `qgApproach/Accept/Complete`, `qgNearestGiver`, `qgEdgeStep`…), `ideas.js` (17), `gdial.js` (67: `MAG_STOPS`, Morse deck/dial persistence shapes…), `speedrun.js` (15), `banter.js` (6: `BANTER_LINES`, `createBanter`, `banterEvent`…), `scheme.js` (8: `resolveScheme`, `schemeBeatId`…), `xfactor.js` (8: `parseXFactorAnswer`, `applyXFactorAnswer`…), `shiplog.js` (4), `feedback.js` (2: `WIKI_FEEDBACK_URL`, `feedbackUrl(shipEe)`).
The pattern is consistent and stated in-module (e.g. feedback.js, questgivers.js, xfactor.js headers): *"this module is pure — no DOM, no storage, no clock, no network… The game glue (game3.js) owns persistence, the meshes, the beats, and the HUD; tests drive this file directly."* Only exceptions: `identity.js`/`gdial.js`/`scheme.js` mention `localStorage` in comments/keys only (grep hits 1–2, no calls); `economy.js`/`solver.js` use `new Date`/`Date.now` defaults (3 and 1 hits) passed-in-able; `ideas.js` has 1 `Math.random` default parameter path.

## 4. build3.py assembly — exactly

File: `builds/demo135/build3.py` (564 lines). Run in-tree: `python3 build3.py` (Full) or `python3 build3.py --lite` (Full + Lite in the same run).

**Inputs read from the tree:** `assets/three.module.js`, `nova_core_b64.js`, `world.js`, `economy.js`, `identity.js`, `solver.js`, `forms.js`, `speedrun.js`, `banter.js`, `scheme.js`, `ideas.js`, `collectibles.js`, `questgivers.js`, `xfactor.js`, `gdial.js`, `feedback.js`, `shiplog.js`, `mp.js`, `game3.js`, `page3.html`, `SHIPLOG.md`, `loader3.html` (Lite only). **Inputs from repo root:** `audio/narration-audio-joy/*.mp3` + its `MANIFEST.md`, `audio/music/*.ogg` (12 tracks, Lite/asset copy + manifest), `media/video/phext-intro.mp4` + poster (named for Lite asset copy only — embed is gated OFF, `intro_js` is a null assignment, per Play 1 EE 1232).

**Transformations, in order:**
1. three.js: regex-extract the trailing `export { … };` block, rewrite it as `const THREE = { alias: local, … };` (vendored r160 becomes a namespace const).
2. Each extracted module: `re.sub(r"^export ", "", src, flags=re.M)` — a line-anchored export-strip. No other rewrite. (This is why every module must keep `export ` at column 0 and why cross-module imports do not exist — see §6.)
3. Narration: every Joy mp3 base64-embedded as `NARRATION_AUDIO` keyed by beat ID (`beat_id_for`: `n-`→`N-`, `beat-`→`BEAT-`, `banter-`→`JOY-###`); fail-closed asserts — manifest beats must all exist, and non-JOY embedded beats must equal the 28-entry `EXPECTED_BEATS` list exactly. `NARRATION_MANIFEST` parsed from `MANIFEST.md`.
4. Ship log: `SHIPLOG.md` table parsed fail-closed (first row must be EE `this` → baked as 0; remaining EEs strictly descending) → `const SHIP_LOG = …;` prepended to stripped `shiplog.js`.
5. Ship EE: regex `NF_SHIP_EE:(\d+)` from game3.js, overridable by env `NF_EE`. `stamp()` rewrites every `NF_SHIP_EE:\d+` in outputs.
6. Music: the 12 OGGs are **not** embedded — copied to `assets/<EE>/music/` with a sha256 `manifest.json`; `const MUSIC_MANIFEST = …;` (or `null` if the source set is missing) is prepended directly to game3.js in the parts list.

**Concatenation order (`parts`, 21 named parts — this is the load order):**
`three` → `wasm-core` (nova_core_b64.js) → `narration` (generated) → `intro` (null stub) → `world` → `economy` → `identity` → `solver` → `forms` → `speedrun` → `banter` → `scheme` → `ideas` → `collectibles` → `questgivers` → `xfactor` → `gdial` → `feedback` → `shiplog` (generated data + shiplog.js) → `mp` → `game` (`MUSIC_MANIFEST` + game3.js verbatim, **not** export-stripped).
Joined with `"\n"`, asserted to contain no `</script`, written to `_built_module3.mjs`, then substituted for `/*__BUILT_MODULE__*/` in page3.html and stamped → `index.html`. Verified in the shipped artifact: `_built_module3.mjs` banner comments sit at lines 1 / 53464 / 53469 / 53473 / 53477 (world) / 58849 (economy) / … / 64751 (game).

**Lite (`--lite`) additionally:** narration replaced by `NF_LITE` asset manifest (audio rides as raw files); full-line `//` comments stripped by a hand-written tokenizer (`strip_full_line_comments`, string/template/regex-aware), fail-closed via `node --check` on the stripped module and a per-part reassembly equality assert; the module is split into phext scrolls — `PART_NAMES = [three, wasm-core, narration, intro, world, economy, identity, solver, forms, speedrun, banter, scheme, ideas, collectibles, questgivers, xfactor, gdial, feedback, shiplog, mp, game]` at coords `1.1.2/1.1.<i+1>/1.1.1`, shell at `1.1.1/1.1.2/1.1.1`, assets manifest at `1.1.1/1.1.3/1.1.1`, map scroll at `1.1.1/1.1.1/1.1.1` — imploded, round-trip asserted (`phext_explode(phext_implode(x)) == x`), gzipped (mtime 0) to `assets/<EE>/nova-fox.phext(.gz)` with sha256 manifest; `loader3.html` + config → `lite.html` (asserted < 100,000 B and exactly one `NF_SHIP_EE:` in loader and in the whole phext package).

## 5. test3.mjs — how it loads code, invocation, baseline

- **Invocation:** `node test3.mjs` in-tree (header comment still says "Run: node test2.mjs" — stale comment, not the command). Harness: `let pass = 0, fail = 0; function check(name, cond, extra)` at lines 168–169; final line 13270 prints `` `${pass} passed, ${fail} failed` ``. `check(` call sites: **2,164** grep hits (includes definitions/usages in strings; the executed count is the printed total).
- **Direct ES imports (lines 3–166)** from every extracted module plus world: `import { … } from "./world.js"` (lines 6–50, ~200 named symbols), `import * as WORLD from "./world.js"` (51), then economy (67), identity (81), solver (90), forms (98), speedrun (103), banter (107), scheme (111), gdial (125), ideas (133), collectibles (141), questgivers (147), xfactor (152), shiplog (155), feedback (158), mp (166). Also `node:fs`, `node:zlib`, `node:crypto`.
- **WASM:** line 182 reads `./nova_core.wasm` and inits the real kernels — tests exercise the production core, not a stub.
- **game3.js is never imported** (it is not a module: top-level `await`, DOM, THREE). It is tested two other ways: (a) **source-text pins** — `readFileSync("./game3.js")` at 60+ sites (also page3.html, index.html, lite.html, world.js, feedback.js, SHIPLOG.md, NARRATION.md, `assets/<EE>/manifest.json` + phext.gz), slicing between marker strings and asserting substrings/order; (b) **block extraction** — the MUSIC-CORE block is cut out by `indexOf("// MUSIC-CORE-BEGIN")` / `indexOf("// MUSIC-CORE-END")` and evaluated (test3.mjs:9721–9729, and a second extraction site at 10107).
- **Baseline at this HEAD (from DEV-LOOP-LOG EE 1618–1621 consumer gates, not re-run in this map leg): unit 2205 passed / 0 failed** (= 2177 demo131 baseline + 17 F-GAME-92 + 11 F-GAME-95), run on landed, gates, and stamped trees — all 2205/0. Jenkins `nova-fox-e2e` #126 on demo135: **265 passed / 0 failed**. Earlier anchor points: demo126 baseline 2121/0; demo131 2177/0.

## 6. Shared globals, ordering dependencies, load side effects, couplings

- **One flat namespace by design.** After export-stripping, all 21 parts share a single module scope in build order. Modules therefore **cannot import each other** — they may only reference symbols defined in earlier parts, and game3.js (last) may reference everything. Name collisions across parts are load-fatal (duplicate `const`/`function` in one scope); the export-strip also means a module file is simultaneously a valid ES module for test3 and a fragment for build3 — any extraction must preserve both.
- **Ordering dependencies that matter:** world before everything game-related (game3 uses ~200 world symbols); economy before identity/solver consumers in game3 glue; `SHIP_LOG` data is generated *inside* the shiplog part, so shiplog helpers cannot move earlier than their data; `MUSIC_MANIFEST` is prepended to game3, and game3's music object reads it defensively (`typeof MUSIC_MANIFEST !== "undefined"`); `NARRATION_AUDIO`/`NARRATION_MANIFEST` (part 3) are read by game3's narration section; THREE (part 1) is used by world? No — world is THREE-free; THREE is consumed by game3 only, but world *is* consumed by the WASM kernels init order in game3 boot.
- **Load-time side effects:** the extracted modules and world.js are side-effect-free at load except world's two lets (ceiling mode default `"normal"`, star cache null). **game3.js is all side effects:** line 24–25 reads the stamp and sets `document.title` immediately; boot section (80) does top-level `await kernels.init(wasmBytes)` (line 85 — this is why the built module and page script are `type="module"`), constructs `new Subspace()` and the giant `state` object; the "go" section (12861) calls `initThree()`, pre-generates the arrival neighborhood, restores identity/guide, and starts the frame loop. Any game3 extraction that moves top-level statements changes boot order.
- **DOM/audio/render couplings are concentrated, not diffuse:** they live almost entirely in game3.js (counts in §3) plus page3.html's DOM (the `#aggrodiag`-style panels, GTM script at page3.html:5–6) and loader3.html (fetch + `DecompressionStream` + phext explode + blob-URL module injection, loader3.html:161–225). The pure modules' only environmental reaches are passed-in values: storage keys as constants (`QG_LS_KEY`, `MORSE_LS_KEY`, `DIAL_LS_KEY`, `SCHEME_PREF_KEY`, `MP_LS_KEY` — the *glue* does the `LS.get/set`), clocks passed as arguments, and gateway answers passed as data (xfactor, collectibles).
- **Persistence seam:** game3 owns an `LS` wrapper and all `persist*` functions (`persistEco` 2082, `persistIdentity` 2094, `persistDial`/`persistMorse` 2140/2144, `persistQuestGivers` 3216, `collectPersistQueue` 2975…), each a one-liner serializing a pure module's state object. This is the established boundary line: **state shape + transitions in the module; storage, meshes, HUD, fetch in game3.**
- **Backend seam:** game3 owns all 22 `fetch(` calls (phext.tech chart/gateway: backend 2362, collect 2997–3116, quest/xfactor reads) — modules receive parsed answers (`applyCollectAnswer`, `applyXFactorAnswer`, `qgComplete` inputs) and return decisions.

## 7. Module boundaries the code itself suggests

1. **The established pure-module ring (already done, keep extending it):** every `// ---------- <name> ----------` banner in game3 that has a matching pure module follows the same split — module = registry + state constructors/loaders + pure transitions/predicates; game3 = LS persistence + THREE meshes + HUD + fetch + beats. questgivers is the freshest template (EE 1576): module 184 lines vs game3 glue ~90 lines (3196–3287: `qgState`, `qgMeshes`, `giverTick`, `syncGiverMeshes`).
2. **world.js internal seams** follow its banners: sky (5049–5151) is explicitly written as *"Pure module — no DOM, no THREE, no storage"* inside world.js and is independently imported by test3 (`skyStopsFor`, `starField`, `galaxyPoints`…); gravity-scroll parsing (3247), tunnels (3366), geometry (3561), realmgen (4039), and phext write-out (4905) are likewise self-delimiting parse/serialize blocks. The Subspace class (1587–3246) is the counter-example: it is the shared mutable core everything else orbits.
3. **game3.js marker-delimited pure block:** `// MUSIC-CORE-BEGIN` (619) / `// MUSIC-CORE-END` (664) — see §8.
4. **game3.js banner seams that are NOT pure** (do not mistake banner for boundary): monsters-in-view (4927), chunk store (4665), HUD (9419), input (11845), frame loop (12633) all read/write the shared `state`, `scene`, and module-scope lets directly.

## 8. Single most self-contained extraction candidate

**The MUSIC-CORE block in game3.js, lines 619–664 (46 lines) → a new `music.js`.**

Why it wins over every other candidate:
- **The code already declares the boundary.** Line 619: `// MUSIC-CORE-BEGIN — pure helpers; test3.mjs extracts this block verbatim and pins the values, so keep it free of DOM/Audio refs.` Line 664: `// MUSIC-CORE-END`. No inference needed — the seam is inscribed.
- **Contents are closed and pure:** constants `MUSIC_BUS_GAIN 0.20`, `MUSIC_DUCK_DB −9`, `MUSIC_DUCK_ATTACK_S`, `MUSIC_DUCK_RELEASE_S`, `MUSIC_XFADE_S`, `MUSIC_TRANSIT_XFADE_S`, `MUSIC_SUSTAIN_DB`, `MUSIC_TRACK_BY_REALM` (10 realms), `MUSIC_FIGHT_FILE`, `MUSIC_TRANSIT_FILE`; functions `musicTrackForRealm`, `musicResolveState` (FIGHT > TRANSIT > BASE), `musicDuckDbFor`, `musicBusGainFor`, `musicDbToGain`, `musicBarPhase`, `musicStem`. Zero references to `state`, `THREE`, `document`, `AudioContext`, `MUSIC_MANIFEST`, or any game3 let — the impure music engine object (`const music = { bus, duck, slots, buffers… }`) starts *after* the END marker and would stay in game3, consuming the module exactly as economy/questgivers glue does.
- **The test already treats it as a module:** test3.mjs:9721–9760 extracts the block by markers, evaluates it, and pins track mapping, null for unknown realms (`"trust"`, `"nowhere"`), and `musicDbToGain(−9) ≈ 0.3548`. Extraction converts two fragile text-extraction sites (9721, 10107) into an ordinary `import { … } from "./music.js"` like the other 16 modules — a strict simplification of the test, not new test surface.
- **Blast radius is enumerable:** consumers are the music engine object and `musicState()`/`applyMusicVolume()` wrappers in game3 (998, 1282) plus build3 (one new part) — no world.js, no other module, no page3.html change.

**Hazards specific to this extraction:**
- **build3.py Lite bookkeeping is positional:** adding a part means appending `"music"` to `PART_NAMES` and to the `parts` list in the *same relative position* (before `game`, after the part game3's preceding sections expect), or the Lite phext scroll map (`module_coords`, the `_ci == len(PART_NAMES)` assert) and the per-part strip reassembly assert fail closed — good, but the producer must update both lists and the banner comment, and the Lite package's scroll count changes (assets manifest + loader pins in test3 read `assets/<EE>/…` — source-text pins may count scrolls).
- **Flat-namespace collision discipline:** the extracted file must keep every symbol name identical and game3 must not retain duplicates; the export-strip turns `export const MUSIC_…` back into the same top-level consts, so any leftover copy in game3 is a duplicate-declaration load failure in the built module while test3 (importing the module) would still pass — the build + a built-artifact pin is the real gate.
- **Marker pins:** test3's two extraction sites and any pin asserting the markers' presence in game3.js must be retired/replaced in the same delta, or the suite fails on the old seam.
- **Tree discipline:** the change lands in the *next* demo tree copy, not by editing demo135 in place (demo135 is the stamped EE 1621 ship tree).

## 9. Coordination with pending MR footprints (DEV-LOOP-LOG, targeted reads)

Current exo (demo135) already contains F-GAME-92 and F-GAME-95. **Pending / REBASE-NEEDED onto demo135** (EE 1618–1621 consumer record) — a modularization delta must not collide with these footprints:

| Item | Status at EE 1622 map time | Footprint (files in its producer tree) | Collision note for modularization |
|---|---|---|---|
| F-GAME-93 F1 aggro diagnostic (demo129, branch `ee1610-f1-diagnostic` @ `af503684…`) | REBASE-NEEDED — test3.mjs (1 hunk: its test block and the EE 1609 PRESENCE block share the anchor after the ExoSand melt-cue block); game3.js/page3.html merged clean but rolled back whole | game3.js, page3.html, test3.mjs (+ build outputs) | Touches game3 HUD/frame region + test3 anchor zone. Keep music extraction away from test3's melt-cue/PRESENCE anchor; the test3 edit for music is at the import block (lines 3–166) and the 9721/10107 extraction sites — distinct anchors, low overlap. |
| F-GAME-94 HP bars (demo128, `ee1610-hp-bars` @ `7950bdad…`) | REBASE-NEEDED — world.js (spawn hp line: stack keeps inline hp ternary, F94 wants `hp: spawnHp, maxHp: spawnHp`) + test3.mjs (same PRESENCE anchor) | world.js, game3.js, page3.html, test3.mjs | world.js spawnMonster line is hot. A world.js-internal split (e.g. sky) must not be scheduled in the same window as F94's rebase. Music candidate touches neither world.js nor spawn. |
| F-GAME-96 recoil + per-hit aggression (demo130, `ee1613-recoil-aggression` @ `b3de1649…` — the hub checkout's own branch) | REBASE-NEEDED — world.js (adds `hitsTaken` to the same monster field line F95 added `strikeFlinchTicks` to) + test3.mjs (2 hunks at the F95/F96 shared anchor) | world.js, test3.mjs (game3.js byte-identical to demo126 in its delta) | Same world.js monster-record line as F94's conflict — F94 and F96 rebases will contend with each other there first. Music candidate is clear of it. |
| F-GAME-97 threat presentation (demo132, producer in `~/nf-threat-ee1616`) | REBASE-NEEDED — game3.js (1 hunk: stance lean `-=` at `mesh.rotation.z` where F95 now assigns `sfPose.tilt`; composition requires the post-F95 base) | world.js, game3.js (`syncMonsterMeshes`, `cuteMotion` gate), test3.mjs | Its game3 hunk is in monsters-in-view (~4927+), far from the music block (611–664) and from the stamp/boot region. No overlap with the music candidate. |
| Also pending, outside the brief's four | F-GAME-52 portal Slice 1 (demo133) — not in the EE 1618 queue; F-GAME-92/95 CLOSE ticks remain producer work | demo133 tree | Portal delta was verified (EE 1617 design) to not intersect F93/94/95/96/97 footprints; it touches the rift/arrival region of game3, also clear of music. |

General merge mechanics (consumer record): merges are per-file three-way `git merge-file` with per-feature snapshot/rollback; `index.html` and `_built_module3.mjs` are **never merged** — always regenerated by build3.py. A modularization MR should therefore ship only source files (new `music.js`, game3.js, build3.py, test3.mjs) and let the consumer regenerate outputs.

## 10. Risks / hazards for any modularization leg

1. **Dual-representation trap:** every module must parse as a standalone ES module (for test3 imports) *and* survive the `^export ` strip into a single shared scope (for build3). Top-level `import` statements inside an extracted module would break build3 (nothing strips them, and relative imports are meaningless in the concatenated scope) — cross-module references must go through the flat namespace and build order, as the existing 16 modules do.
2. **Build outputs are checked in and pinned:** test3 reads `index.html`, `lite.html`, and `assets/<EE>/nova-fox.phext.gz` as text/binary pins. Any source extraction without a full `build3.py` + `build3.py --lite` regeneration leaves the suite red; any regeneration changes index.html (6.5 MB) and _built_module3.mjs (6.4 MB) wholesale — expect giant but mechanical diffs, never hand-merge them.
3. **Lite positional bookkeeping:** `PART_NAMES`, `parts`, phext scroll coords, and the exactly-one-`NF_SHIP_EE:` asserts are all order/count sensitive (§4, §8).
4. **Source-text pin fragility:** 60+ `readFileSync` pin sites slice game3.js/world.js by marker strings. Moving a banner, marker, or function across files invalidates pins even when behavior is unchanged — budget test3 edits into every extraction delta and grep the moved symbol across test3 first.
5. **Boot-order sensitivity in game3:** top-level `await` (line 85), immediate `document.title` write, and the "go" section's init sequence mean extractions from game3 must move *declarations only* (consts/pure functions), never statements.
6. **Hub working-tree trap:** `~/nf-repo` sits on the F-GAME-96 producer branch (§1); a worker who edits there contaminates a pending MR. Work in a fresh worktree off `origin/exo`.
7. **Pending-MR contention:** F93/94/96/97 rebases onto demo135 are queued ahead; world.js's monster-record line and test3's PRESENCE anchor are the two hottest seams. The music candidate (§8) avoids both; a world.js split does not.
8. **No long-run verification was done in this leg:** unit/E2E baselines are the consumer's recorded gates for this exact HEAD (§5), not a fresh run.

## 11. Evidence index

- Hub: `~/nf-repo` @ `origin/exo` `4cb8b3ac5e66f7aa4844de0b4702bde4b171ed91`; extracted sources examined at hub `/tmp/nf135src/` (ephemeral).
- Local: `~/workspace/nova-fox-restructure/DEV-LOOP-LOG.md` targeted sections — EE 1610–1612 MRs (F-GAME-93/94/95), EE 1613 (F-GAME-96 design+MR), EE 1616 (F-GAME-97 design+MR), EE 1618–1621 consumer record (demo135 ship + REBASE-NEEDED verdicts).
- Key line evidence: build3.py `parts`/`PART_NAMES`/export-strip; game3.js:23–24 (stamp), :85 (top-level await), :619/:664 (MUSIC-CORE markers), :13695/:14140 (NOVA_FOX3); world.js:1592 (Subspace), :4466 (genChunk), :4917 (phextImplode); test3.mjs:3–166 (imports), :168–169 (harness), :182 (WASM), :9721–9760 + :10107 (MUSIC-CORE extraction), :13270 (result line).
