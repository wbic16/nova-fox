# DIAGNOSIS: ROW-14-TI (EE 4061 port of EE 3272), Lite PART_NAMES producer fix: the missing TIME leg, and the fix itself on its surface

- **Producer:** producer/check seat, serial run EE 4061 (true EE 3873-3879).
- **Tree:** `builds/demo369` (current exo head, live demo369, `NF_SHIP_EE:3871`).
- **Branch:** `ee4061-row14-ti`, off origin/exo `4c93a1b08ceb495830f9ec8a329e8a15e0676b23` (the EE 3871 stamp commit).
- **Method:** port of the EE 3272 producer branch `ee3272-row14-ti` @ c5448003 (demo346) onto demo369, following the Row 12 port pattern (EE 4056). Mechanism, constants and sites unchanged; comment tags read EE 4061.

## Starting state: not already complete (verified this run)
- In demo369 at base, `ba2PartsFacts` (game3.js) read `window.NF_VARIANT_HOST.pins` — the variants registry — and the game carried NO in-game part table (`PART_NAMES` lived only in build3.py's Lite branch and the package map; game3.js itself said so at its BA-2 wiring comment). Its record never changed over time. Census row 14 verdict (NOT, missing Ti, F-BA-1 in substance) held.

## Part (a): the surface presents the fix itself
- **build3.py:** `NF-PART-TABLE` block :343-355 hoists the PART_NAMES literal, unchanged, to module scope (ONE list); `NF-PART-TABLE-WRITE` block :421-429 writes the same list into game3.js's single mark `const NF_PART_TABLE = /*__NF_PART_TABLE__*/null;`, failing closed on 0 or 2 marks. Verified: `restorePartTable(ported build3.py)` is byte-identical to demo368's build3.py.
- **game3.js:** `NF_PART_TABLE` mark at :11294; `ba2PartsFacts(now)` :11298 reads NF_PART_TABLE + SHIP_EE + `epochEE(now)`; `BA2_PART_WORDS` :1755 and `ba2PartsRecipe` :1785 turn each part into one row in package order, in player words, with the package name as `data-part` (ba2AppendSection dataset.part line; NOTCH mark in MARK table :11386). Unbuilt source holds null → honest-empty line.
- **Player path:** Esc menu → "What the world is made of" (#menu-world) → ba2RenderWorld → ba2AppendSection into #world-lines. Existing So (ui "open") and To (M6/A4 tick per row) legs unchanged.
- **Evidence PIN-R14-1:** built _built_module3.mjs and the Lite nova-fox.phext.gz each carry NF_PART_TABLE exactly once, equal to the 27 non-join moduleNames in assets/3871/manifest.json, in order.

## Part (b): the surface's time carrier (Ti) — two clocks the game already runs, DIRECT mechanism
1. **Live epoch clock:** ba2PartsFacts reads epochEE at each render; the head line reads "made in EE B; the world now stands in EE N, K epochs on"; head row Ta FILL→NOTCH (◪, GROK-1C "stale, behind, owed") once epoch > ship EE; Sm age class steps S-COLD→S-GROWTH→S-EARTH→S-STONE via the shipped ba2PartClass table. The shipped 250 ms ba2PollWorld re-renders while the section stands open. PIN-R14-2: epochs +0/+1/+7/+600/+1200 give five distinct readings; two fact readings 420 s apart differ by one epoch.
2. **Renewal walk on the 20 s seam (M2 pattern):** `ba2PartsRenew(now)` :11305, called from the standing 20 s setInterval; a session-only in-memory counter (never stored) walks the ▸ renewal mark one part per tick, wrapping after the 27th; the ba2phase bar fills 0→1 across the seam on the 250 ms poll; an open page re-reads and sounds one M6/A4 0.25 tick, a closed page stays quiet. PIN-R14-3: walk 1..27,1,2; frac 0/0.25/0.5/~1.0; waits line before first tick.

## Deviations from the EE 3272 original (all named)
1. Comment tags read EE 4061, not EE 3272; mechanism/constants/sites unchanged.
2. Fail-on-baseline tree is demo368 (demo369's immediate predecessor) instead of demo345; expected set PIN-R14-1..3 FAIL, GUARD PIN-R14-4 HOLDS — verified (PIN-R14-FB).
3. PIN-R14-4 restated with normalizations (same adaptation class as Row 12's PIN-R12TI-6): demo369's Q6 block differs from demo368's by the shipped Row 31 deathrecord hardcoreShape lines (EE 3451-3452) — normalized on both sides; page3.html differs only by title EE and each tree carries its own stamp — normalized likewise. Nothing of Row 14's is excused by these normalizations; producer/modules/renderer checks remain byte-exact after them.
4. Pins file named row14-ti-pins.mjs (was row14-pins.mjs); test3.mjs re-pins PIN-BA2-1/-2/-4/-6, PIN-GUARDIAN-9 (three removed row lines excused by exact name) and PIN-KF-10 (build3 measured after restorePartTable; sha constants unchanged) carried from EE 3272.

## Flags carried from EE 3272
- F-R14-WORDS: part lines in player words; package name rides as data-part only ("telemetry" is a banned player word, never printed).
- F-R14-REGISTRY-DROPPED: kept-builds registry lines no longer appear on this page; the registry itself (page3.html, variants drop-down) is untouched.
- F-R14-NOTCH-GLYPH: ◪ is a DERIVED text mark for NOTCH.
- F-R14-NO-PLAY: not played at producer level (no browser automation); consumer e2e read is: open Esc menu → "What the world is made of", watch the epoch reading, the NOTCH head row, and the ▸ mark walking one part per 20 s with the phase bar filling between ticks.
