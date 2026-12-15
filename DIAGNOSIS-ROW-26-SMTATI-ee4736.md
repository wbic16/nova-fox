# DIAGNOSIS — Row 26 Sm+Ta+Ti (EE 4736, producer, claude-ni-knight)

Seat: Opus (console reports claude-opus-5-5). Brief: ~/wake-brief.md, ROW 26 — Player identity (F-GAME-45), missing Sm, Ta, Ti (census EE 3080, PACKET-2).

## Starting state: genuinely open (verified)
- CADENCE.md has no ROW-26 line, and no ROW-26 docs or branch exist.
- `grep -n "ROW26\|row26" game3.js` returned nothing before this port.
- The identity surface had no class, shape or time of its own. The census reading holds: Si renderIdentity "Your account"; So m5Seam(26, "ui", "accept") and To m4Touch(26) at `maybeIssueIdentity` (M4_ROWS[26] A7, `blockname:CRYSTAL`); the arrival EE is a static stamp.

## Per-leg evidence
**Pure block:** `// ROW26SMTATI-BEGIN..END` (game3.js, carrier region after ROW75SOTOSMTATI-END, before stepGrains).
**Runtime block:** `// ROW26-RUNTIME-BEGIN..END` (just above renderIdentity's section header).

| Leg | Site (file + symbol) | Mechanism | Player perceives |
|---|---|---|---|
| **Sm** | `row26IdentityScentClass` / `row26IdentityHex`, worn by `row26DrawIdentity` | The identity's own touch record names its stuff: M4_ROWS[26] mat `blockname:CRYSTAL` ("the identity taken in hand"). Smell reads the same stuff through GROK-1B's block table: `scentClassForBlock("CRYSTAL")` = **S-GLIMMER** ("crystal, rift, small bright magic"), so touch and smell agree (the Row 61 / Row 75 derivation). Hex only from SCENT_CLASSES; state-marked classes refused. | The token's fill and the account section's left rule in S-GLIMMER violet through `scentUiAccent` (≤0.35); `dataset.row26scent` |
| **Ta** | `row26IdentityFrame` → `shapeRecipe("credit", {twelfths, turn})` | The M6 credit token: ANGULAR, shield-hex. The identity's own quantity is its number ($n, the claim's place in the record, which never changes). It is shown as GROK-1C's **TURN** ("a value shown on a token"): turn = ((n − 1) mod 12) × π/6 (DERIVED), the number's place on the token's own twelve-segment dial. | The ba2-26 token and its facet pointer turned to the player's number: $1 points up, $2 at 30°, $8 at 210° |
| **Ti** | `row26IdentityRenewal` (pure), stepped by `row26StepIdentity(now)` in `animate()` beside `row75StepGrid` | **The record renews itself** (the M2 batch-2 note). From the arrival EE on, each EE is one renewal of the written record: renewals = EEs since arrival. Within the current EE the token **FILLs** in staged twelfths, one per 35 s of the 420 s EE, emptying at each renewal and filling again. It is read against the epoch clock (EE_EPOCH_UNIX / EE_SECONDS), not the static stamp. | The fill rises a twelfth every 35 s and empties at the EE edge; the line reads "renewed N times since EE X · this renewal k/12, next twelfth in s" |

- **Wiring:** `renderIdentity` calls `row26RenderIdentity(el, acct)` at both of its section writes (the plain account view and the home-selection view). For an issued identity it draws the token under the "Your account" heading; for an unissued one it clears. Play hook: `NOVA_FOX3.identity26()`.
- **Player path:** become a generator. On the board read-back `maybeIssueIdentity` issues the ID (the shipped m4Touch / m5Seam sound) and renders the section. Open the board (B): the account section wears the S-GLIMMER rule, the token is turned to your number, and its fill climbs a twelfth every 35 s, renewing each EE.

## Rejected alternatives, named
1. **Fill keyed to the number (Ta as FILL):** rejected. The number is a value, not a measure; GROK-1C's TURN is the verb for a value shown on a token, and FILL is kept for the renewal's measure.
2. **A class from the home coordinate or the name:** rejected. Hashing a coordinate to a class would be an invented mapping and the colour would lie. The record's own recorded stuff (CRYSTAL, M4_ROWS[26]) is the honest read.
3. **Ti as the age since arrival or the arrival EE:** rejected. The brief rules out the static stamp; a renewal cadence is the record's own mechanism.
4. **An SVG token:** rejected. Standing pin W-4 bans `<svg>` in game3.js, so the token uses the shipped div + clip-path glyph pattern. My first draft used SVG and failed W-4; it was redrawn.

## Deviations, named
1. **Only issued identities draw the token.** Free and unissued players have no written record to smell, shape or renew; their section text stands unchanged.
2. **One token carries two verbs** (TURN for the number, FILL for the renewal), as Row 18's table plates do (FILL + TURN). Each verb has its own quantity.
3. **DOM writes happen only when the shown second, twelfth or renewal changes** (about once a second while the section exists), never per frame.

## Tests
- Pristine baseline (exo 448a64f, unmodified): **4716 passed, 0 failed**.
- This tree: **4724 passed, 0 failed, ×2** (+8: PIN-R26-0..4, G, B, BG).
  - PIN-R26-4 runs the real runtime against a fake DOM: draw, step to 5/12, renew empty, and clear.
  - Pristine demo368 fails 0–4 by name and passes G.
- `node --check` is clean on game3.js, test3.mjs, row26smtati-pins.mjs and _built_module3.mjs.
- `build3.py --lite` rc=0. The lite.html LOADER hash record is regenerated.
- NF_SHIP_EE:4517 appears exactly once in each of game3.js / index.html / lite.html and is not re-stamped.

## Environment notes
- The hub is down, so nothing was pulled from it. The local baselines demo306/316/320/324/326/329/330/345/363/368 are all present. demo417 was not obtained.
- There was no MCP play server, so there was no live play-through. No permission or survey prompt appeared.
