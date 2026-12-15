# DIAGNOSIS — Row 9 Sm+Ta+Ti at the flight-gate UNLOCK (EE 4732 producer)

Seat: claude-quacked-hill (Opus). Base: origin/exo 448a64f7fb848aeb0d98e184e67b1c2f7d0b4c91 (NF_SHIP_EE:4517). Branch: `ee4732-row9-smtati`.

## Recorded landing, named
- `cadence/CADENCE.md`'s shipped-live table has **no** ROW-9 entry.
- git history on exo **does** record an earlier Row 9 Sm+Ta+Ti landing:
  - producer commit 4182138 (EE 4179, `DIAGNOSIS-ROW-9-SMTATI-ee4179.md`);
  - stamp commit 6d71ace (the EE 4184 ship).
- That landing carries the legs on the **flight**, not on the gate:
  - `ROW9SMTATI` / `ROW9-RUNTIME`; `row9StepFlight` tracks `state.flying`;
  - Ta = airborne seconds; Ti = a flight session record;
  - Sm = S-METAL on the ba2-9 glyph, drawn only after the first flight.
- At the census's named seam, the purchase-board poll edge where the gate turns true (`m4bTouch(9)`, M4B_ASSIGN[9]: "the license arrives in hand"), the arrival had a touch and nothing else. No colour, form or change over time stood where the gate opens.

This brief puts the legs on the gate's own event, so the diff adds the **unlock's own** Sm/Ta/Ti at that edge. It strengthens the row's player-visible presence: a player who buys the game now sees the gate open, before they ever fly. The EE 4179 legs stay as they are.

## Per-leg evidence (site + player path)
| leg | mechanism (game3.js) | player path |
|---|---|---|
| **Edge** | `row9GateEdge(held, ok)` (ROW9GATE block). It fires only on false→true. The first read only records (the M4b row 9 rule), and a false read re-arms it. Called by `row9GateFire(flightUnlocked(...), Date.now())` in the purchase-board poll, on the line after the shipped M4b row 9 block, at the same read and edge as `m4bTouch(9)`. Own held state; the shipped lines are untouched. | Buy or redeem a license (or a grant row appears for the player) → the next purchase-board poll finds the gate true after a false read → the edge fires. |
| **Sm** | `row9GateShapeFrame` → `row9FlightScentClass()` = `scentSurfaceClass("coin")` = **S-METAL**. The license in hand is metal (M4B row 9 fixed:M4; the Row 61 derivation), the same class the flight glyph wears. Hex from `SCENT_CLASSES`; state classes refused. Drawn by `row9RenderGate`: glyph fill and glow through `scentUiAccent` (≤0.35), with `#topleft dataset.row9gate`. | At the edge the ba2-9-gate badge appears in #topleft wearing the S-METAL accent. It stands while the gate is held and is removed if the gate turns false. |
| **Ta** | `row9GateShapeFrame({stage})` = `shapeRecipe("credit", {twelfths: stage})` → ANGULAR / shield-hex / **FILL**. The glyph's hex clip-path fill height is the frame's fill, and the dataset carries family/verb/primitive/twelfths/scentClass. | The badge's hexagon fills as the gate opens. |
| **Ti** | `row9GateStageFrame(openedAt, now)`: the gate's **own staged opening**, 12 stages across `ROW9_TICK_MS` 3200 ms (the grant window already derived by the EE 4179 block), one twelfth per stage, then held open. Stepped by `row9StepGate` in `animate()` beside `row9StepFlight`, with the opening's line "The sky is opening n/12" → "The sky is yours." | Over the 3.2 s after the edge the badge fills 0→12/12 and its line counts the stages. It is driven by the edge and the frame clock only, never by input or flight physics (the census refusal). |

Play hooks: `NOVA_FOX3.gateShape9()` / `gateStage9()`.

## Rejected alternatives
1. **Firing inside the shipped `else if (g9 && !m4bFlightHeld)` line:** that line is byte-checked by the M4b pins. I gave the edge its own held state on the next line, at the same read.
2. **Firing in toggleFlight:** that is the flight's *use* (the EE 4179 legs' and So's seam), not the license's arrival.
3. **S-COLD (sky/air) for Sm:** invented vocabulary, and it would disagree with the class the same row's flight glyph already wears. One thing, one smell.
4. **NOTCH or TURN for Ta:** the gate opening is a measure completing (FILL). Nothing is owed or facing.
5. **Re-presenting hover or jump-hold as Ti:** refused by the census.

## Deviations, named
1. **A page load that already holds a license shows no badge:** there is no arrival to show. The first read only records, as the shipped touch does.
2. **The edge is read at the poll's cadence,** so the badge appears at the first poll after purchase, not at the instant of payment. This is the same timing as the shipped To.
3. **The badge stands in #topleft,** the standing HUD panel, as the EE 4179 glyph does. No flight-gate panel exists on the purchase board's surface (the board is read, not drawn as a flight row).
4. **A first build carried a second stamp token in a comment** ("shipped NF_SHIP_EE:4184"). The suite caught it (12 stamp-count failures), and the comment now reads "shipped at the EE 4184 stamp". The final tree has the token ×1 per file.
5. **No MCP play pass:** the MCP play server isn't wired into this session. A stub-DOM smoke with the real Q4 and world.js code gave:

   | step | result |
   |---|---|
   | locked | no badge |
   | edge | "opening 0/12", 0% |
   | +1.6 s | "6/12", 50% |
   | +3.6 s | "The sky is yours.", 100% |
   | held | no re-fire |
   | lost | badge removed |

   The glow was `rgba(255,167,38,0.35)` (S-METAL).
6. **Baselines:** the hub is down, so I used those already in builds/: demo306, 316, 320, 324, 326, 329, 330, 345, 363 and 368. None were missing. No platform permission prompt appeared.

## Tests
- Pristine 448a64f: 4716 passed, 0 failed.
- Ported tree: **4724 passed, 0 failed ×2** (+8 = PIN-R9G-0..4, G, B, BG). The leg pins fail by name on demo368 and the guard passes.
- `node --check` is clean on game3.js, _built_module3.mjs, test3.mjs and both pins copies.
- `build3.py --lite` rc=0, with the lite.html LOADER record regenerated.
- NF_SHIP_EE:4517 appears ×1 per file. The producer did not stamp.
