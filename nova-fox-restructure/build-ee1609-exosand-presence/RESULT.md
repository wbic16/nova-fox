# ExoSand PRESENCE FIX (F-GAME-77/78, EE 1609 brief B leg 1) — BUILD RESULT

- **EE span:** brief EE 1609; built, pushed and recorded EE 1610–1611 (clock formula EE = floor((unix − 1795327200)/420)+1).
- **Producer stance:** hub-side build only on aletheia-core. NO staging, NO NF_SHIP_EE stamp (demo127 carries the inherited stamp from demo126 exactly as copied), NO merge to exo, NO awsbox contact, NO Jenkins trigger.
- **Authorization:** Will's standing wbic16/* approval, quoted in the brief (his verbatim Nova Fox direction, 2026-11-28 23:46 CST: "gdi meta -- go ahead — work inside the wbic16/nova-fox clone").
- **Stack base:** origin/exo `e0d4a6702e30dc715cc02b3fa868ee9129982868` (demo126, stamp NF_SHIP_EE:1603) — fetch-verified at build start; exo had NOT moved.
- **Tree / branch / worktree:** `builds/demo127` (fresh `cp -a` of demo126 in the new worktree; demo127 verified free as a committed tree: absent from origin/exo, no remote branch, no committed worktree tree. One stray noted: an untracked pre-edit probe copy of demo127 sits in the concurrent `~/nf-moss-ee1608` worktree from that producer's setup probe — not a committed tree, not touched), branch `ee1609-exosand-presence`, worktree `~/nf-presence-ee1609` on aletheia-core. demo126 never edited.
- **Commit:** `9db96123f9be3415cac45878e612af1f7be773e8` — "demo127: EXOSAND PRESENCE FIX (F-GAME-77/78, EE 1609) — sand looks like sand, warmth reads as heat, no spend without flow, teaching names the key — build, unit 2129/0" — pushed; `git ls-remote origin ee1609-exosand-presence` == HEAD == 9db9612, verified.

## Diagnosis numbers carried in (EE 1609, diagnosis-ee1609-exosand/measure.mjs, shipped demo126 tree)

- (a) Nova Prime surface is 16.6% SANDSTONE (20.3% within r=16 of Arrival (8,8); nearest sand cell 4.2 blocks from spawn) — but SANDSTONE rendered with TILE.ASH_SIDE (#a9c6dc pale blue-grey ash), indistinguishable from ash. Ashfall is 100% ASH (zero sand-bearing cells); Logos 100% sand, Halycon 57.5%.
- (b) Nova's wg7 derived accent is rgb(17,17,17) (achromatic) → warmTintFor normalises to 0xffffff → old thermalWarmMultiplier("nova", 1) = [1.2, 1.2, 1.2] — uniform ≤+20% brightness, hue delta exactly 0. Logos under the same formula: [1.2, 1.2, 0.47].
- (c) First defeat → creditDefeatFlux (+10) → BEAT-sandskill toast (8 s) never named the verb's key (Backslash was named only in the board's field-guide row); and trySandMelt spent MELT_FLUX_COST (5) BEFORE applyMelt discovered whether any ground could flow.

## What was built (one fix per diagnosis leg)

1. **Sand looks like sand (game3.js only).** `TILE.SAND = 20` (atlas 6×4 = 24 slots, 0–19 were used; 20 < 24 pinned), drawn in the atlas builder via the tile() helper as warm sand — pale gold base `#e6c87c` with gold speckles (`#d9b25f`, `#f2dc9a`, `#c9a44a`). `BLOCK_TILES[BLOCK.SANDSTONE] = [TILE.SAND, TILE.SAND, TILE.SAND]`. Render-only: world.js generation, baseBlockAt, isSandBearingAt untouched.
2. **Warmth reads as heat in every realm (world.js thermalWarmMultiplier only).** The wg7 accent lean stays exactly as derived (warmTintFor untouched). The effective tint now also blends toward a universal heat tint by named constants: `THERMAL_ACCENT_LEAN = 0.85` and `THERMAL_LIFT = 0.2` (the existing terms, named), `THERMAL_HEAT_TINT = [1, 0.6, 0.26]` (amber register), `THERMAL_HEAT_LEAN = 0.6`, `THERMAL_HEAT_LIFT = 0.15`. Formula: eff = accent·(1−HEAT_LEAN) + heat·HEAT_LEAN; multiplier = 1 + w·(eff−1)·ACCENT_LEAN + w·LIFT·eff + w·HEAT_LIFT·heat. Pinned exact values: nova [1,1,1] / [1.175, 1.019, 0.8864] / [1.35, 1.038, 0.7728] at warmth 0 / 0.5 / 1; logos w1 [1.35, 1.038, 0.4796235294]; halycon w1 [1.014, 1.038, 0.3956235294]. Nova at warmth 1 is NOT a uniform scalar (channel spread 0.5772 ≥ 0.15, pinned). Derivation spirit holds: two realms give two different multipliers, recomputed from realmCoord in the pins.
3. **No spend without flow (world.js + game3.js).** New pure predicate `meltWouldFlow(layer, field, sub, realmId, x, z)` in world.js — applyMelt's own terms (same MELT_RADIUS candidates, same meltRefusal gate, same slump-toward-lowest-neighbour rule, same bedrock/deepstone yield check), mutating nothing (pinned pure: ground grid, layer, and field unchanged by asking; true on a meltable Logos slope, false on isolated non-sand Nova ground). trySandMelt order is now: skill gate → meltability check → spend → melt. A no-flow press leaves flux untouched and answers "the sand warms — but this ground will not flow — it takes sand under your paws to melt" (shipped first clause kept, second clause names sand as the requirement; the same extended line also replaces the post-spend fallback popup).
4. **The teaching names the key (game3.js).** New pure composition helper `sandSkillToastText()` = the shipped BEAT-sandskill line + " [" + keyName(BIND.sandMelt) + "]", composed at fire time from the BIND store the way updateSkillsLine / the field guide read live bindings (so a remap is named truly). onMonsterDefeated's teaching branch now toasts `sandSkillToastText()`. Pinned by source inspection, stated as such.

## The two named re-pins (no silent pin edits)

- **XS-1 multiplier re-pin:** the XS-1 pin "the warm multiplier is identity at ambient and leans toward the accent hue when warm" is re-labelled in test3.mjs as an EE 1609 RE-PIN (multiplier formula: accent lean + universal heat blend; assertions re-derived, same spirit) — its assertions were re-checked against the new formula and still hold (ashfall at warmth 1 under the new formula: [1.35, 1.038, 0.3956235294]).
- **XS-2 verb-order re-pin:** the XS-2 pin "the verb's order is gate -> spend -> melt" is re-labelled as an EE 1609 RE-PIN and now asserts gate -> meltability -> spend -> melt (index of `!xsSandSkill.held` < `meltWouldFlow` < `trySpendFlux` < `applyMelt`). The pin's intent — no melt without spend — survives; spend-without-melt was the defect being fixed.

## Pins (test3.mjs, new EE1609 section, +8)

Sand tile (source inspection, stated as such: SANDSTONE wears TILE.SAND on all faces, TILE.SAND drawn in the atlas builder, slot 20 < 6×4); exact multiplier values for nova/logos/halycon at warmth 0, 0.5, 1 plus the named constants; Nova warmth-1 non-uniformity ≥ 0.15; two-realms-two-multipliers derivation; meltWouldFlow true/false behaviour; meltWouldFlow purity; no-flow order + popup clause (source); toast composition from the live BIND store (source inspection, stated as such).

## Test evidence

- Baseline at the stack base (demo127 pre-edit copy of demo126, in the new worktree): **2121 passed, 0 failed** (brief expected ≈2121 — matched).
- Final (demo127, hub-side, after `python3 build3.py` rebuild, exit 0; narration 38 beats embedded as at baseline): **2129 passed, 0 failed** (2121 + 8 EE1609 pins, minus zero). No existing pin weakened or deleted; the only existing-pin changes are the two named re-pins above.
- `node --check` clean on world.js, game3.js, test3.mjs.

## Delta footprint (vs demo126, `diff -rq` verified)

Hand-edited: `world.js`, `game3.js`, `test3.mjs`. Rebuilt by build3.py: `_built_module3.mjs`, `index.html`. Nothing else differs. Generation purity: the world.js diff touches only the thermal-multiplier section and adds meltWouldFlow (read-only reads of groundHeightAt/baseBlockAt/heightAt); heightAt/baseBlockAt themselves are byte-untouched. Shipped carve behaviour, slope-probe/stand pins, and the accel monster model untouched (full suite green is the evidence). F-GAME-86 cue discipline held: a real melt still fires sandMeltCue() through the same counter/cap; the no-flow press returns before any cue or spend.

## Played-path check (restated for the consumer / Will)

Stand on the now-visible sand near Arrival → it warms amber under his paws and cools behind him; after the first defeat the toast names the key; standing on sand the key melts and pools; standing off sand the press is free and says why.

## Build-process note

The first edit pass missed two dash encodings in the shipped sources (world.js comments store the em-dash as a literal `\u2014` escape; the melt fallback popup in game3.js stores an actual em-dash character). Both were diagnosed from the files' own bytes and the remaining edits applied as two small follow-up passes (edit2.py / edit3.py in this folder, alongside edit.py and the build scripts); no game code was changed by the recovery — the final tree is exactly the four fixes above.
