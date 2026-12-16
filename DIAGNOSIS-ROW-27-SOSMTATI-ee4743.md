# DIAGNOSIS — Row 27 So+Sm+Ta+Ti (EE 4743 producer)

Seat: claude-quacked-hill (Opus). Base: origin/exo 448a64f7fb848aeb0d98e184e67b1c2f7d0b4c91 (NF_SHIP_EE:4517). Branch: `ee4743-row27-sosmtati`.

## Record check
- `cadence/CADENCE.md`'s only F-GAME-60 line is the EE 1427 playtest batch (demo88–91, shipped-staged). That shipped the climbable shaft itself, not these legs.
- There are no `*ROW-27*` docs at the repo root, and no exo commit names Row 27.
- `grep ROW27 game3.js` was empty before the port.

## Census of record
Row 27 — F-GAME-60 Hall boss exits (PACKET-2) — NOT, missing So, Sm, Ta, Ti. F-GAME-60 (ACCEPTANCE-FIXTURES.md): "after defeating the Hall boss, the player can climb out of the Hall dungeon and can port out — never stuck".
- **Si:** the exits (the shaft spiral, world.js; the port-out) and "The hall lets go…" at `slidersPullCross`.
- **To (thin):** `m4bTouch(27)` at slidersPullCross only.
- The sliders travelSound there is Row 54's (`m5Seam(54)`) and is not counted here.

## The exit event (one edge, all three exits)
`row27StepHall(now)` rides `animate()` beside `row69StepForm`. It reads the shipped `playerInHall()` (inTheHall: the footprint AND the Hall's own air, so the hill above never counts) and runs the pure `row27ExitEdge(prev, now, ctx)`. An exit is the **true → false** edge, classified as:
- **climb:** still in the Hall's realm (the shaft's spiral climb);
- **port:** another realm (a tune's rift, or any port-out);
- **pull:** the Hall letting go. `slidersPullCross` calls `row27NotePull()` after the shipped `m4bTouch(27)`, so the next frame's edge reads it as the Hall's own release.

It is a **boss exit** when the Hall boss is down (`row27BossDown`: the Hall's guardian in `sub.monsters` is not alive), or when the Hall lets go (the pull). The first read only records, and an entry never fires.

## Per-leg evidence (site + player path)
| leg | mechanism (game3.js) | player path |
|---|---|---|
| **So** | `row27SoundResolve()` (ROW27SOSMTATI block): the Hall's stone holding on past the contact. That is the shipped held-hum envelope **A10** ("hold") on `materialForBlockName("BRICK")` = M3, force 0.4. Played by `row27HallSound` (ROW27-RUNTIME) through `sfx.impactSound` and counted `sfx.stats.r27HallExits`. It is not the sliders travelSound (Row 54) and not the M4b touch. | Defeat the guardian, then climb the shaft out, or play a tune and port out → as the fox leaves the Hall's air, the stone hums once. Taking the Heart piece → the pull crosses to Best Willow → the same hum as the Hall lets go. |
| **Sm** | `row27HallScentClass()` = `scentClassForBlock("BRICK")` = **S-STONE**. Worldgen builds the Hall's walls, floor and ceiling of BLOCK.BRICK. Hex from SCENT_CLASSES; state classes refused. This is the same class Row 22's naming wears (one Hall, one smell). Drawn on the hall27 mark (fill + border) through `scentUiAccent` (≤0.35). | An ochre stone mark appears under the message line as the fox leaves. |
| **Ta** | `row27ReleaseFrame` → `shapeRecipe("block")` = ANGULAR / cube ("hold, guard"), verb **SHRINK**: the hold the Hall had on the fox shrinks as it lets go. The measure is the twelfths of hold remaining; the mark's `scale` is that measure, and the dataset carries family/verb/primitive/twelfths/scentClass/via. | The cube shrinks as the fox goes. |
| **Ti** | The release's own clock. **Constants:** `ROW27_STAGES` 12, `ROW27_STAGE_MS` 500, `ROW27_RELEASE_MS` 6000 (DERIVED: a named design value, the half-second idiom of Rows 22/44). Stage n leaves 12 − n twelfths, and the mark is removed at release. Stepped by `row27StepHall` in `animate()`. It uses neither the 8000 ms toast, nor `PULL_DELAY_MS` 4000, nor the crossing's transit. | Over six seconds the cube steps from full to gone. |

Hooks: `NOVA_FOX3.hallExit27()` (via + time) / `hallRelease27()`.

## Rejected alternatives
1. **So = the sliders travelSound:** Row 54's leg, census-refused.
2. **So = a second m4bTouch(27):** that is To, re-labelled.
3. **Firing only at slidersPullCross:** the census faults the thin To precisely because the climb and port exits had nothing. One `playerInHall` edge serves all three exits.
4. **Sm from the guardian's class (S-METAL) or the destination's ground:**
   - The guardian is the boss row's subject (Row 28).
   - The destination differs per exit (and is Row 113/119's landing read).
   - What the exit leaves is the Hall itself.
5. **Ta verb SPLIT/NOTCH:** the exit breaks nothing and owes nothing. The hold loosening is SHRINK.

## Deviations, named
1. **An exit while the boss still lives** (only possible before the fight is won) sounds and draws nothing. F-GAME-60 is about the exits after the boss. The pull is always the Hall's own release.
2. **The mark is a new element in #bottombar,** after #comms, removed at release. The page markup is unchanged.
3. **No MCP play pass:** the MCP play server isn't wired into this session. A stub smoke with the real Q4/Q2/world.js code gave:
   - exit with the boss alive → nothing;
   - climb with the boss down → one `impactSound(M3, A10, 0.4)`, a mark at scale 1 / via climb / `rgba(217,164,65,0.35)`, scale 0.5 at 3 s, removed at 6 s;
   - the pull (boss alive, realm changed) → a second hum, via pull, `r27HallExits` 2.
4. **Baselines:** the hub is down, so I used those in builds/: demo306, 316, 320, 324, 326, 329, 330, 345, 363 and 368. None were missing. No platform permission prompt appeared.

## Tests
- Pristine 448a64f: 4716 passed, 0 failed.
- Ported tree: **4724 passed, 0 failed ×2** (+8 = PIN-R27-0..4, G, B, BG). The leg pins fail by name on demo368 and the guard passes.
- `node --check` is clean on game3.js, _built_module3.mjs, test3.mjs and both pins copies.
- `build3.py --lite` rc=0, with the lite.html LOADER record regenerated.
- NF_SHIP_EE:4517 appears ×1 per file. The producer did not stamp.
