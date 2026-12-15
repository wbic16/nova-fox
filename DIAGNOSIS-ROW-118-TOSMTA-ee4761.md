# DIAGNOSIS — Row 118 Sm+Ta (To NOT-LOCATED under W-2) (EE 4761 producer)

Seat: claude-quacked-hill (Opus). Base: origin/exo 448a64f7fb848aeb0d98e184e67b1c2f7d0b4c91 (NF_SHIP_EE:4517). Branch: `ee4761-row118-tosmta`.

## Record check
- `cadence/CADENCE.md` line "F-GAME-142 (demo263→demo264) … shipped-staged EE 2340" is the stored-flux melt feature itself, not these legs.
- There are no `*ROW-118*` docs at the repo root.
- `grep ROW118 game3.js` was empty before the port.

## Census of record and the live sites (this base)
Row 118 — F-GAME-142, stored flux speeds the melt (PACKET-6) — NOT, missing To, Sm, Ta.
- **The press:** `trySandMelt()` (game3.js). It reads `cap = meltDeltaCap(eco.tokens)` and `flow = meltFlowOpen(eco.tokens, …)` from the same purse read, checks `meltWouldFlow`, spends, then calls `applyMelt(…, MELT_FLOW_FIRST)` and arms `xsMeltFlow = flow`.
- **Si:** applyMelt + the chunk rebuild; `stepMeltFlow()` continues the depth on the 120 ms thermalTick (inside stepThermal).
- **So:** `sfx.meltVoice({ cells, deltaSum, cap })`, Row 105's voice, sized by this row's cap. Untouched.
- **Ti:** world.js `meltFlowFor` / `meltFlowOpen` / `meltFlowTick` (M2). Untouched.
- **Sm ✗:** the thermal tint is a warmth multiplier. **Ta ✗:** M6_VOXEL_VERBS has no melt verb.

## W-2 — what it retired, and To
The comment beside `sfx.meltVoice` in trySandMelt reads: *"Consumer composition (EE 2919): W-2 supersedes M4/M5 at this site — row 118's M4 touch call and M5 seam call and the M5 duration line stood here until this ship; the melt press now sounds ONLY through this voice (PIN-MELT-1/-9), cap flux-carried."*

So W-2 (Row 105, the melt's own voice) retired `m4Touch(118)`, `m5Seam(118, …)` and the M5 duration line at the press. The press is meant to sound once, through the melt voice, and the melt pins (PIN-MELT-1: impactSounds 0 on a melt; PIN-MELT-9: no masking) enforce it. `M4_ROWS[118]` (A6 / blockname:EMBER) stands as a record with no call.

**To — NOT-LOCATED.**
- Search: `grep -n "m4Touch(118\|m4bTouch(118\|m5Seam(118"` returns nothing.
- Every call site of the melt machinery: `trySandMelt` (the retired press), `stepMeltFlow` (a thermalTick step, not a player act), `meltWouldFlow`'s refusal breath (Row 105's warm/refuse voice), the sand set (`applySet`, XS-3's own verb and rows), and wading in the melt (`MELT_WADE_FACTOR`, movement physics with no contact event).
- The only player contact that engages the flux-fed melt is the press W-2 retired. Re-adding a touch there would undo W-2 and break PIN-MELT-1.
- No distinct contact exists, so To is not forced. PIN-R118-G pins that no Row 118 touch or seam call exists and that `M4_ROWS[118]` stands.

## Per-leg evidence (site + player path)
| leg | mechanism (game3.js) | player path |
|---|---|---|
| **Sm** | `row118MeltBlock(realm, x, z)` (ROW118-RUNTIME) reads **what is melting**: the pressed cell's standing surface block, judged as `meltRefusal` judges it (a session override first, then `chiselYield`'s standing block). It is called in trySandMelt **before** `applyMelt` yields that block. `row118MeltFrame` (ROW118SMTA block) → `scentClassForBlock(block)`: SANDSTONE/DIRT/ASH → S-EARTH, GRASS → S-GROWTH, and so on. Hex from SCENT_CLASSES; state classes refused; a classless block draws nothing (no hand class, not the warmth tint). Drawn as the melt118 sprite's fill through `scentUiAccent` (≤0.35). | With sand power and flux, press the melt key on sand → over the pressed cell a mark appears in the melting block's class (ochre-earth on sandstone). |
| **Ta** | `row118MeltFrame(block, cap, applied)` → `shapeRecipe("block")` = ANGULAR / cube, verb **SHRINK** (GROK-1C's block rule: SHRINK for dug). **The quantity:** the flux-fed flow's column standing share, `(cap − applied) / cap` in twelfths, where `cap` = meltDeltaCap(stored flux) (2–4) and `applied` is the depth the shipped M2 flow has yielded. `row118StepMelt(now)` rides `animate()` beside `row69StepForm`, reading the flow (never driving it: no `meltFlowTick` call), and redraws the sprite's fill when the twelfths change. It holds `ROW118_HOLD_MS` 800 (DERIVED) after the flow ends, then hides. | The mark steps down as the column yields: with more stored flux, the cap is deeper and the steps come faster (the flow's own rate). |

`row118MeltOpen(flow, block)` is called after `xsMeltFlow = flow` only when the press changed cells. Both new calls in trySandMelt are `typeof`-guarded, so the melt pins' stub scope runs unchanged.

Hook: `NOVA_FOX3.melt118()`.

## Rejected alternatives
1. **Re-adding m4Touch(118) at the press:** this would undo W-2 and break PIN-MELT-1/-9. Refused by the brief and by the tree.
2. **Sm = S-EMBER via M4_ROWS[118]'s EMBER material:** EMBER is the retired touch's DERIVED material, not what is melting. The ground that melts is sand-bearing ground, read at the press.
3. **Ta = a new "melt" verb:** no sixth verb exists. SHRINK is GROK-1C's dug verb, and the column does yield blocks.
4. **Ta keyed to elapsed time:** the flow's depth is the melt's own quantity, and its rate is already Ti (standing).

## Deviations, named
1. **A press that changes no cells draws no mark** (the shipped "will not flow" popup stands).
2. **The sprite stands at the pressed cell over the ground** (2.2 above the standing height, read each frame), in the world. page3.html and world.js are unchanged.
3. **No MCP play pass:** the MCP play server isn't wired into this session. A stub smoke with the real world.js flow code (`meltFlowOpen(120)`: cap 4, rate 0.75) gave:
   - melting SANDSTONE → S-EARTH, SHRINK;
   - open 9/12 → ticks 9 → 6 → 3 → 0 as applied went 1 → 4;
   - still visible 500 ms after the end, hidden at 900 ms;
   - the sprite stood over the pressed cell.
4. **Baselines:** the hub is down, so I used those in builds/: demo306, 316, 320, 324, 326, 329, 330, 345, 363 and 368. None were missing; there was no baseline-absent failure set on this node. No platform permission prompt appeared.

## Tests
- Pristine 448a64f: 4716 passed, 0 failed.
- Ported tree: **4723 passed, 0 failed ×2** (+7 = PIN-R118-0..3, G, B, BG). The leg pins fail by name on demo368 and the guard passes. The PIN-MELT set is unchanged (same lines, all ok).
- `node --check` is clean on game3.js, _built_module3.mjs, test3.mjs and both pins copies.
- `build3.py --lite` rc=0, with the lite.html LOADER record regenerated.
- NF_SHIP_EE:4517 appears ×1 per file. The producer did not stamp.
