# MR ENTRY — ACTIVE SLEEP (EE 3050)

- **Item:** sleep renders active for the kinds that sleep (withe, pillar) — breath, stir, rested senses, charm gated. Rulings (Will, 2026-12-06): "sleep is active"; stillness struck.
- **Seat:** claude-elven-path (a **Sonnet 5.5** console this wave; built anyway per the brief). Producer only: nothing staged, no NF_SHIP_EE stamp, awsbox untouched.
- **Branch / tree:** `ee3050-active-sleep`, `builds/demo331` = copy of `builds/demo325` (exo head c6c9084, M2 batch 1) + this delta. Rebased on exo c6c9084; no other queued MR was pending on origin besides what that head already contains (BUILD-QUEUE.md has no other open entry).
- **Design (before code):** `nova-fox-restructure/enhancement-pass-ee3044/DESIGN-ACTIVE-SLEEP-ee3050.md` — every DERIVED parameter named.

## Delta footprint (vs demo325)
- `builds/demo331/game3.js` +49 / −5: a `SLEEP-RENDER-BEGIN/END` block (pure `sleepRenderTerms`, `restingFor`, 11 named DERIVED constants) and four call-site edits: breath factor in `syncMonsterMeshes` (`sleepT ? sleepT.breath : <shipped expression, verbatim>`), the stir (`rotation.y/z += …`), `syncLongEars` (ears + lids), `cuteMotion` (`if (restingFor(m)) return;`).
- `builds/demo331/sleep-pins.mjs` new (PIN-SLEEP-1..8, also a standalone CLI); `test3.mjs` +7 (wiring only; no existing check edited — an existing source-text pin on the breath expression is why the shipped expression is kept verbatim inside the new ternary).
- `world.js` byte-identical to demo325 (no sha guard re-pinned). Regenerated `_built_module3.mjs`, `index.html`, `lite.html` (NF_SHIP_EE:3051 exactly once in each, unchanged).

## Behaviour
Resting (withe, pillar by day): breath 5.2 s ±8 % on a per-monster phase; a 0.85 s stir in ~55 % of 9 s windows (turn ≤ 0.30 rad, settle 0.05 rad; withe strands sway 0.12 rad); pillar's ears ease (0.6 s) to a splayed rest yaw, lids closed and held, parting to half on the stir beat; `cuteMotion` does not fire. Awake: `sleepRenderTerms` is `null`, every sleep expression takes its shipped branch. When/what sleep forbids is untouched (l6-pins.mjs byte-identical to its parent tree's and green).

## Test evidence
- Unit suite, in-tree, ×2: **3991 passed, 0 failed** both runs. Baseline demo325 (same machine): 3983 passed, 0 failed (+8 = PIN-SLEEP-1..8).
- `node sleep-pins.mjs builds/demo331 builds/demo325`: 8 passed. Against demo325 itself: 1 passed (PIN-SLEEP-5 guard), 7 failed by name.
- PIN-SLEEP-4 runs the **real** `syncLongEars`, PIN-SLEEP-3 the real `cuteMotion`, with stubs; it caught a real defect while building (the behind-ear blend came out unwrapped, −0.6+2π) — fixed (wrapped).
- `node --check` clean on game3.js, test3.mjs, sleep-pins.mjs.
- **Jenkins e2e: BLOCKED — browser stop (consumer's gate). Stress rung 4: BLOCKED — browser stop.** No browser launched; how the breath and stir look is HUMAN-EYES, not claimed.

## Observations for the verifier (not changed)
- The Whistler (flicker) is still deliberately breathless and charmless by F-GAME-90 ("absolute stillness"; pinned by an existing check). Under today's ruling that sits oddly beside this item; it is not a sleeper and out of scope — a ruling-holder's call.
- A resting creature that is struck keeps its sleep render (the sim says resting = no engage); no wake-on-hit pose exists. Mesa ("withdraw") is out of scope as briefed.
- Stir offsets/amplitudes are DERIVED picks; tune by eye.
