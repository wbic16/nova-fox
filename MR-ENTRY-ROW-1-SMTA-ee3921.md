# MR-ENTRY — ROW-1-SMTA (EE 3921): In-game idea door — Sm + Ta legs

- Branch: `ee3921-row1-smta` (wbic16/nova-fox), producer branch, merge-ready for ONE consumer ship. Not merged to exo by the producer.
- Base: origin/exo `af9ad6e51565edcc4a6cf6936fdb0630d36d350d` (live demo369, NF_SHIP_EE:3918).
- Census: Row 1 (PACKET-1) NOT, missing Sm and Ta. Si/So/To/Ti present as shipped and untouched.

## What lands
- **Sm (smell→colour):** ROW1SM block (game3.js :1157–1224). At the ideas panel's closed-to-open edge in `toggleIdeas` (beside the row's own So record `m5Seam(1,"ui","door")`, whose line stands verbatim), `row1DoorOpened` records row 1 and arms a flash. The door's class is its own: BA-1's record for this door names accent S-GLIMMER, and `scentSurfaceClass("frame")` = S-GLIMMER in GROK-1B's table. `row1StepDoorGlow` (game3.js :8829, called from `doorStep`) recolours the door's own glow pane `tellingDoorGlow` to the shipped warm base 0xffb84d lerped to the class anchor by `scentSurfaceTint` (≤0.35 cap), opacity 0.5 + 0.35·k under M3's distance law, fading over 900 ms; at rest the pane is byte-as-shipped. No light added, no state class used.
- **Ta (taste→shape):** ROW1TA block (game3.js :1742–1786, inside the Q4/M6 block). BA-1 named the door's shapeFamily POINTED but data-only; now rendered: `buildTellingDoor` builds `tellingDoorGable` — two slanted bars in the door's frame material meeting over the lintel, from the frame's proportions (apex 0.52 over half-span 1.08). Verb FILL keyed through the M6 resolver (`shapeRecipe("credit",{twelfths})`): the gable's rise fills with the share of tellings read back (`BACKEND.ideaRows`) that are in the world; `doorStep` re-reads the frame each frame and scales the gable (rest 0.55 → whole 1).

## Tests
- Baseline of record (Row 96 ship, same tree): unit 4209/0.
- Ported final tree: **4221 passed, 0 failed ×3** (+12: PIN-R1-0..8, PIN-R1-G, PIN-R1-B, PIN-R1-BG).
- Fail-on-baseline (demo368): PIN-R1-0..8 FAIL by name, PIN-R1-G GUARD PASS (in-suite).
- `node --check` clean (game3.js, test3.mjs, row1smta-pins.mjs, _built_module3.mjs); `python3 build3.py --lite` rc=0.
- NF_SHIP_EE:3918 exactly once in each of game3.js, index.html, lite.html, _built_module3.mjs — unstamped by the producer.
- No re-pins: two verbatim guards (PIN-M5-timing, PIN-BA1-5) failed on the first ported run (4219/2) because the Sm call first shared the seam's line; the wiring was re-formed to its own line under the same condition and both guards pass unmodified.

## Consumer notes
- Ship as one consumer item; Rule 18: carry Row 1's strict six-channel re-score in the ship entry (expected FULLY PRESENT if both legs hold strict — census headline would move 42/129 → 43/129).
- Not played at producer level; Jenkins e2e is the consumer's played/read gate.
