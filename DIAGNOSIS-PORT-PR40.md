# DIAGNOSIS — PORT-PR40 (EE 4877): sense-trials enhancement ported onto exo

Seat: claude-quacked-hill (Opus). Branch `ee4877-port-pr40` from origin/exo `448a64f7fb848aeb0d98e184e67b1c2f7d0b4c91` (NF_SHIP_EE:4517, live build demo369).
Source: PR #40, `codex/fox-sense-trials` @ `a757014` ("Gate ten animated Nova Fox cues on six-channel recognition"), feature commit `b841043` plus the head merge's "opt-in live previews with player-reviewed sense reports".

## Base note
The brief says the PR branch has no merge-base with exo. On this node `git merge-base origin/exo a757014` returns `6d723ef` (the EE 4200 stamp). Regardless, the port follows the brief: file-level only, no merge, no rebase. The PR delta was taken as `git diff 6d723ef a757014` over the named source files. The four new files were taken whole at a757014, which already contains b841043's edits and the head commit's live-preview additions.

## What was already present
Nothing. `git grep -E "signalFoxSense|sense-trials|installFoxSenses|menu-senses|sense-lab" origin/exo` returned no hits, so the whole PR is the delta.

## Ported (verbatim from a757014)
- `builds/demo369/sense-trials.mjs`: `foxSenses` (ten gated effects: rows 10, 11, 88, 92, 93, 100, 106, 112, 113, 119; six channel labels) and `installFoxSenses(audio, palette, key)`, which returns `signalFoxSense(row, frame)`.
- `builds/demo369/sense-trials.test.mjs` (5 tests).
- `builds/demo369/SENSE-TRIALS.md`.
- `builds/demo369/sense-gate.mjs`: port adaptation, see below.
- `builds/demo369/game3.js`: ten typeof-guarded `signalFoxSense(<row>, frame)` calls, one per gated `*Fire` and each after its own render. Also `"menu-senses"` added to `panelControls`' Esc-menu focus order. All 11 hunks applied cleanly at offsets +1678..+2295.
- `builds/demo369/build3.py`: runs `node --test sense-trials.test.mjs`, bundles the module ahead of game3.js and boots `var signalFoxSense = installFoxSenses(sfx, SCENT_CLASSES, "nova.senses.<hash>." + playerName + ".")` after it.
- `builds/demo369/page3.html`: the sense-lab `<style>`, the `#sense-hud` canvas, the `#sense-beacon` element, the `#sense-lab` dialog and the Esc-menu button "Sense trials & previews". Font fix below.
- `builds/demo369/row14-ti-pins.mjs`: the PR's own build3 normalization for PIN-R14-4, plus the page normalization below.

## Not ported (generated), as the brief directs
`lite.html` and `_built_module3.mjs` were regenerated with `python3 build3.py --lite` from the ported tree. `index.html` is also a build3.py output, so it was regenerated the same way rather than copied: its sense markup and module come from the ported page3.html and sense-trials.mjs. The lite loader record was regenerated (11057 bytes). `assets/4517/` stays gitignored.

## Port adaptations (deltas the current tree requires)
1. **sense-gate.mjs legacy freeze.** The gate freezes the identifiers that existed in demo369 at 454402d. exo has since released rows that predate this port but were never in the PR's world. Unchanged, the gate threw `row13XFactorFire must begin with a recognition guard`.
   - A scan of exo's game3.js against the gate (method of `verifyCoverage`) found exactly these gaps:
     - five fire functions: `row13XFactorFire`, `row62DoorCheckFire`, `row69FormFire`, `row75GridFire`, `row80HangFire`;
     - eight tags: row13, row14, row28, row47, row62, row69, row75, row80;
     - two M4 rows: 80 and 84.
   - These were added to the frozen sets with a comment naming the port base (448a64f). This is the PR's own rule applied at the port base: rows that already shipped stay playable without calibration, and anything added after the port still has to open with a recognition guard.
2. **Text-scale law (F-GAME-138/139/140/141, F-GAME-75).**
   - The PR's `#sense-preview-panel { font-size:14px }` made page3.html's counted font-size declarations 134 against the pinned 133/135 and broke the token rule, which caused 5 failures.
   - It is now the shorthand `font: calc(14px * var(--nf-text)) system-ui`. The panel already inherits system-ui from `#sense-lab`.
   - The PR's other raw-px shorthands (`#sense-lab` 15px/1.4, `h2` 600 22px, `#sense-beacon` 14px) are not counted by the regex but skipped the 1.4× text scale, so they now ride `calc(Npx * var(--nf-text))` as well.
   - The font-size multiset is unchanged from exo.
3. **PIN-R14-4 page guard.**
   - This guard compares page3.html byte-for-byte to demo368, normalizing only the title EE, so any page edit fails it.
   - Following its own named re-pin convention (Row 60 EE 4025; the PR's own build3 normalization in the same file), `row14-ti-pins.mjs` now strips exactly the three sense-trials page insertions as exact literals before comparing.
   - Stripping them from the ported page gives exo's page3.html byte-for-byte (checked). Any other page change still fails the guard.

## Per-pin evidence: new pins `builds/demo369/pr40-pins.mjs`, wired in test3.mjs (PORT-PR40 block)
- **PIN-PR40-1:** `sense-trials.mjs` exports `foxSenses` with exactly the ten gated ids and six labels, plus `installFoxSenses`. Every resting SCENT_CLASSES class (10; S-DANGER state skipped) encodes a valid cue on every effect.
- **PIN-PR40-2:** each gated `*Fire` in game3.js carries `if (typeof signalFoxSense === "function") signalFoxSense(<row>, …)` after its `row…Render…` call, and the hook set equals the feature set. All ten exo frame builders return `scentClass` and `fill`; Row 11 builds its own `{...scent, fill: showings/12}`.
- **PIN-PR40-3:** page3.html carries the dialog, the HUD, the beacon and the Esc-menu entry, `panelControls` lists `menu-senses` between `menu-visualbar` and `menu-report`, and every sense-lab font rides `--nf-text`.
- **PIN-PR40-4:** build3.py bundles and boots the module, and the ported `sense-trials.test.mjs` passes under `node --test` (5/0). That suite imports `sense-gate.mjs`, so the coverage gate runs too.
- **PIN-PR40-G (GUARD):** one NF_SHIP_EE stamp, no unguarded `signalFoxSense` call, and SCENT_CLASSES present.
- **PIN-PR40-B / -BG:** on pristine demo368, legs 1–4 FAIL by name (module absent; the fire functions are absent there; no surface; producer and test absent) and the guard PASSES (stamp 3436 once, zero calls).

## Suite
- Pristine exo 448a64f (re-recorded on this branch with the port stashed, built with `build3.py --lite`): **4716 passed, 0 failed**.
- Ported tree, two runs: **4723 passed, 0 failed** and **4723 passed, 0 failed**. The delta is +7: PIN-PR40-1..4, -G, -B, -BG.
- `node --test sense-trials.test.mjs`: 5 passed, 0 failed. It also runs inside build3.py, with check=True.
- `node sense-gate.mjs`: "Sense gate checked 10 effects across six channels".
- Baselines: demo306/316/320/324/326/329/330/345/363/368 are all present in `builds/`. The hub was not used and no baseline is missing.

## Checks
- `node --check` is clean on game3.js, sense-trials.mjs, sense-gate.mjs, sense-trials.test.mjs, row14-ti-pins.mjs, pr40-pins.mjs, test3.mjs and _built_module3.mjs.
- NF_SHIP_EE:4517 appears exactly once in each of game3.js, _built_module3.mjs, index.html and lite.html. It is inherited and unstamped. build3.py keeps only its bare template tokens, as on exo.

## Smoke (no MCP play server on this node; no browser automation)
A stubbed DOM and AudioContext were driven against the ported `sense-trials.mjs` and world.js SCENT_CLASSES.
- `installFoxSenses` returns a function and fills the picker with 10 effects.
- A locked effect (no 4-of-5 history) returns false: no HUD, no sound.
- With a passed, enabled record seeded for row 88, `signalFoxSense(88, {scentClass:"S-STONE", fill:0.25})` returns true, unhides the HUD dial and sounds `sfx.tone`. An immediate second signal is refused while the first dial's sweep owns the mix, as designed.
- The dialog's own UI (text nodes, `parentNode`) needs a real DOM and was not exercised. That is the consumer's e2e.

## Observations for the consumer (not changed)
- sense-trials.mjs draws the dial's neutral chrome (background glow and ring strokes) in its own fixed hex. The scent ring itself takes the class colour from the `palette` passed in, which is SCENT_CLASSES. This is the PR's design and was ported as-is.
- Gated effects are opt-in per player: they are silent until passed in trials and enabled, or until previewed for the session. All earlier features play unchanged.

## Discipline
Producer only. Nothing staged or stamped, awsbox untouched, Jenkins e2e and stress rung 4 not fired, no browser automation, and no platform permission prompt arose. The push is not forced.
