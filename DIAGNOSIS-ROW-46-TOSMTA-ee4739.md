# DIAGNOSIS — Row 46 To+Sm+Ta (EE 4739, producer, claude-ni-knight)

Seat: Opus (console reports claude-opus-5-5). Brief: ~/wake-brief.md, ROW 46 — F-GAME-87 Joy hum cue, missing To, Sm, Ta (census EE 3080, PACKET-3). Ti (humPhraseStep) stands and was not rebuilt.

## Starting state: genuinely open (verified)
- CADENCE.md has no ROW-46 line, and no ROW-46 docs or branch exist.
- `grep ROW46|row46 game3.js` returned nothing before this port.
- The census reading holds:
  - Si: the BEAT-dance and "Joy is humming along" toasts in `humTick`.
  - So: `sfx.humTone(humNoteHz(...))` in `humTick`.
  - Ti: world.js `humPhraseStep`, where episodes start and end on the fox's own action deltas.
  - M4_ROWS[46] / M4B_ASSIGN[46] seam:null; no class, no shape.
  - Joy's 3D sway (Q5 `joyhum`) is a Si/Ti presentation, not a class or shape.

## Derivation: the cue's own stuff
Joy's recorded shape is the M6 `joy` recipe (Q4: octahedron core + torus ring, family **ROUND**, "give, heal, carry"). Her core is an octahedron, a crystal's form, so the cue resolves **CRYSTAL** through the shipped tables (**DERIVED**):
- `materialForBlockName("CRYSTAL")` = **M8 glimmer** (touch);
- `scentClassForBlock("CRYSTAL")` = **S-GLIMMER** ("crystal, rift, small bright magic") (smell).

Touch and smell agree (the Row 75 / Row 26 route). There is no new material, class or table row; the hex comes only from SCENT_CLASSES, and no state-marked class is used. Joy has no kind class (`scentClassFor("joy")` = null), so no neighbour's class was borrowed.

## Per-leg evidence
**Pure block:** `// ROW46TOSMTA-BEGIN..END` (game3.js, carrier region after ROW75SOTOSMTATI-END, before stepGrains).
**Runtime block:** `// ROW46-RUNTIME-BEGIN..END` (just above `humTick`).

| Leg | Site (file + symbol) | Mechanism | Player perceives |
|---|---|---|---|
| **To** | `row46HumTouch()`, called in `humTick` on the line after the shipped `sfx.humTone(...)` line, `if (humEpisodeNotes === 0)` | The hum cue's own contact: the moment Joy takes up the fox's movement, i.e. the first note of each sounding episode (the episode start humPhraseStep owns). Own record `ROW46_TOUCH` = `impactRecipe(M8, A7 pickup, 0.3)` (DERIVED: the lightest glimmer touch, below the glimmer seams' 0.4), counted in `sfx.stats.r46TouchRows`. | A soft glimmer touch with Joy's first note of each hum episode |
| **Sm** | `row46HumScentClass` / `row46HumHex`, worn by `row46StepHum` | S-GLIMMER via CRYSTAL; `scentUiAccent` (≤0.35) on the mark's fill and ring glow; `dataset.row46scent` | The hum mark glows S-GLIMMER violet |
| **Ta** | `row46HumFrame(notes)` → `shapeRecipe("joy")`; drawn by `row46StepHum(now)` in `animate()` beside `row75StepGrid` | Joy's own recipe, ROUND, octahedron-torus, with GROK-1C **FILL** on the episode's own measure: notes sung this episode over HUM_EPISODE_NOTE_CAP (16), in twelfths | While the hum sounds, a round mark in `#bottombar` (Joy's strip, above her guide) fills from its base as the phrase builds — "Joy hums · k/16" — standing full when she rests for the episode, hidden when the episode ends or she is hushed (Esc) |

Play hook: `NOVA_FOX3.humCue46()` returns `{ shape, touch }`.

**Player path:** with banter live, move and act. Joy starts humming (the shipped toast, then humTone notes). On the first note the glimmer touch sounds and the S-GLIMMER hum mark appears, filling a twelfth or so per note. It fills completely at 16 notes and disappears when the episode ends or on Esc.

## Rejected alternatives, named
1. **Editing M4_ROWS[46] / M4B_ASSIGN[46] to a landed seam:** rejected. Standing M4/M4B pins pin row 46 unseamed, and their whys ("no bubble-contact", "nothing the fox touches") stay true for those passes. The row's own record is the Row 7 / 37 / 103 route.
2. **Firing To at the BEAT-dance cue:** rejected. That cue is capped at 2 per session (DANCE_CUE_CAP), and `tryDance` (F-GAME-105) shares its toast — a neighbour's event. The episode's first note belongs to the hum cue every time.
3. **Firing To on every note:** rejected. That would be a nuisance; humTone is already the per-note So leg.
4. **Drawing on Joy's 3D mesh:** rejected. Q5 `joyhum` already owns her ring's sway (Si/Ti). A second mesh change would fight it, and the HUD strip is the cue's surface ("Joy is humming along").
5. **A class from Joy's teal/gold colours:** rejected. GROK-1B: "class sets hue; the eye table is not an input".

## Tests
- Pristine baseline (exo 448a64f, unmodified): **4716 passed, 0 failed**.
- This tree: **4724 passed, 0 failed, ×2** (+8: PIN-R46-0..4, G, B, BG).
  - PIN-R46-4 runs the real runtime with stubs. It is quiet at rest; the touch plays [M8, A7, 0.3] and is counted; at 8 notes the mark is half-filled ROUND in S-GLIMMER with "8/16"; it is full at 16; a hush hides it.
  - Pristine demo368 fails 0–4 by name and passes G.
- `node --check` is clean on game3.js, test3.mjs, row46tosmta-pins.mjs and _built_module3.mjs.
- `build3.py --lite` rc=0. The lite.html LOADER hash record is regenerated.
- NF_SHIP_EE:4517 appears exactly once in each of game3.js / index.html / lite.html and is not re-stamped.

## Environment notes
- The hub is down, so nothing was pulled from it. The local baselines demo306/316/320/324/326/329/330/345/363/368 are all present. demo417 was not obtained.
- There was no MCP play server, so there was no live play-through. No permission or survey prompt appeared.
- Branched from exo 448a64f, which does not carry my unmerged Row 26 branch. Both add a hook line beside gridShape75 and a step line after row75StepGrid, so expect a trivial textual neighbour conflict if both merge.
