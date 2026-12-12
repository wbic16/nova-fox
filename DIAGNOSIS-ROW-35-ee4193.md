# DIAGNOSIS — Row 35 all six legs (EE 4193 producer, claude-halycon-vector)

Model note: this seat ran on Opus (claude-opus-5-5), as the brief asks.

## Census and what the current tree held
Census (EE 3080, PACKET-2, demo333), Row 35 "crossHomeToNova timeout follow-up": NOT. All six legs missing. "none in the game: the follow-up exists only in the e2e harness (cdp_test3.mjs:282 crossHomeToNova); M4_ROWS[35] seam null (game3.js:438); the M2 §2.4 in-game carrier (crossingRetryAt) is absent from demo333."

I re-checked the current tree (origin/exo 23e5cd63, demo369 source = archive demo411, NF_SHIP_EE:4190) before building:
- `crossingRetryAt`: no hits in any game file. It appears only in the design record `nova-fox-restructure/immersion-gate-program-ee2816/DESIGN-M2-TIME-ee2972.md` §2.4.
- M4_ROWS[35] still read `seam: null, why: "no timeout-landing event located"`.
- The harness follow-up is still harness-only: `cdp_test3.mjs` `crossHomeToNova` (now at :501) retries up to 3 times. It retries on a "folded" rift, a dead fox, or a 30 s timeout. `walkThroughRift` (:414) retries once on an aborted transit.
- One near-miss, NOT credited: TRAVEL-VOCAB (EE 3272) pins `transitPitchFor` as "row 35's carrier" (PIN-TV-7). That is the bore's pitch rising during every walk. It has no stall and no retry, and it is the transit feature's own sound. Under the strict reading that is neighbouring-feature spillover. It stays untouched and still passes PIN-TV-7, and Row 35 does not claim it.

So the row was genuinely empty. This item builds all six legs.

## The carrier (M2 §2.4, built)
§2.4 (verbatim core): "A failed or timed-out home crossing arms an in-game crossing state (`crossingRetryAt`) in game3.js's travel seam: the travelline's approach progress … decays back toward the origin cell over ticks instead of vanishing, and the retry fires on a gated cadence in the frame loop — the auto-capture retry law (1300 ms cooldown / 500 ms retry, rows 85/107) applied to the crossing verb."

Built as:
- **Stall (fire seam, player path):** `transitStep`, the walked-back-out / strayed-out branch. This is the in-game event where a walk through the bore is unmade. `row35CrossingStall(T, p.along, a ? a.along : null)` is called on the line before `endTransit()`, while `T` is still alive. It acts only on a walk HOME: `row35IsHomeCrossing(state.realm, T.other.realmId)`, meaning the far end is `nova` and the fox stands elsewhere. A walk anywhere else arms nothing.
- **Kept progress → decay:** the best progress of the walk is kept in twelfths of the crossing span (`TUNNEL_LEN - 3`). Best means whichever of the two frames went further: the bore frame `tunnelProgress` or the approach frame `approachProgress`, the same two frames transitStep crosses on. `row35TwelfthsAt` drains one twelfth per `ROW35_RETRY_MS` = 500 tick.
- **crossingRetryAt:** a module variable in the ROW35-RUNTIME block. It is null until a home stall, then set to stall + `ROW35_COOLDOWN_MS` = 1300.
- **Retry (frame loop):** `row35StepRetry(now)` rides `animate()` beside `row10StepPortal`. It fires once `crossingRetryAt` passes, provided no walk is under way and the same home link (`link.id === row35LinkId`, far end `nova`) still stands. The fire does three things:
  - sets `r.armed = true`, so the ring re-arms on the clock with no step-clear needed. This is "the crossing itself retries": a fox standing in the disc re-enters the walk on the next riftStep.
  - calls `m4Touch(35, {block})` (To).
  - calls `playRow35Voice(sfx)` (So).

  If the ring folded first, or the link changed, the retry **lapses**: silent, and recorded as a lapse.

## Per-leg evidence (named site → player path)
| Leg | Mechanism (file : symbol) | Player path that invokes it |
|---|---|---|
| **Si** | game3.js `row35RenderRetry` (ba2-35-glyph + ba2-35-time line + ba2-35-phase bar in #topleft, `dataset.row35scent`) and `row35RenderArc` (a THREE.TorusGeometry arc of fill·2π in the class hex, added to the home ring's own `state.rift.mesh`) | The walk home is unmade → `transitStep` → `row35CrossingStall` draws. Every frame after that, `animate` → `row35StepRetry` re-draws: the countdown "The way home stalled - retrying in N s" while pending, then the record line. The arc on the ring drains as the progress decays. |
| **So** | game3.js `playRow35Voice(kit)`: `kit.impactSound(materialForBlockName("CRYSTAL") /*M8 glimmer*/, "A10", 0.35)`, counted in `sfx.stats.crossRetries35` | `animate` → `row35StepRetry` → the retry fires at `crossingRetryAt` (home ring still standing) |
| **To** | game3.js `M4_ROWS[35]` = `{ action: "A4", mat: "block", force: 0.4, seam: "row35StepRetry: … crossingRetryAt …" }`. `m4Touch(35, { block: row35RingBlockName() })` in `row35StepRetry` | Same fire. The ring is "set down again" on the ground block it stands on, resolved through `materialForBlockName`. This is a real seam call, not just a table entry, and PIN-M4-source sees `m4Touch(35,` in the source. |
| **Sm** | game3.js `row35ScentClass(block)` / `row35Hex(block)`: `scentClassForBlock` → `SCENT_CLASSES[cls].hex`, state-marked classes refused | The block is read at the stall by `row35RingBlockName()` (the home ring's own column, `sub.groundHeightAt` + `baseBlockAt`). It colours the glyph fill (through `scentUiAccent`) and the ring arc. |
| **Ta** | game3.js `row35ShapeFrame({block, twelfths})`: `shapeRecipe("credit", {twelfths})` → ANGULAR / shield-hex / FILL | The stall's kept twelfths, draining per tick. It is drawn as the glyph's fill height and the arc's sweep. |
| **Ti** | game3.js `row35RetryRecord(prev, nowMs, kind)` (opens at the first home stall, then renews per stall / retry / lapse) + `row35TimeFrame(rec, nowMs, epochEE)` (opening EE, ageS, stall/retry/lapse counts, pending, countdown phase across 1300 ms, nextMs) + `crossingRetryAt` itself | `row35StepRetry` each frame. The record ages, a retry clears `retryAt`, and the next home stall renews it. This is the record as carrier, not a toast. |

Play hooks: `NOVA_FOX3.crossRetryShape35()`, `crossRetryTime35()`, `crossingRetryAt35()`.

## Derivations (all DERIVED; §2.4 is silent on these)
1. **What a stall is:** a walk home unmade in the bore (the walked-back-out / strayed branch).
   - Rejected: a no-progress timer inside the bore. A fox standing still mid-walk is the player's choice, and a timer would fire on a pause.
   - Rejected: the leash fold, `riftStep`'s `closeRift`. The fox never entered the crossing, and auto-reopening a folded rift would fight Will's leash rule.
   - Rejected: death in transit. That belongs to the death/rescue path.

   The harness's three failure reasons are named in Deviations below.
2. **What the retry does:** re-arms the same home ring on the clock. Rejected: re-opening a rift, i.e. replaying the tune as the harness does. That would plant doors the player did not ask for.
3. **Home** = realm `nova`, the destination `crossHomeToNova` crosses to.
4. **1300 / 500:** `AUTO_CAPTURE_COOLDOWN_MS` / `AUTO_CAPTURE_RETRY_MS`, as §2.4 names. The 500 ms tick is used as the decay step of the kept progress.
5. **Sm from the ring's ground block** (Row 10/119 derivation: the ground under the event names its scent). Rejected: S-GLIMMER from the rift. The census refused rift tints as the rift machinery's own on Row 10, and claiming them would be spillover. **To reads the same block,** so touch and smell agree.
6. **So on M8 glimmer A10:** the rift's own material in the Q2 table (CRYSTAL → M8) with the held envelope. The re-armed door hums on. Force 0.35 is in the glimmer seams' neighbourhood.
7. **To A4 placement at force 0.4:** the door set down again. This mirrors M4_ROWS[10]'s A4 / 0.4.
8. **Ta FILL on the credit shield-hex:** the kept walk progress is a measure (GROK-1C: ANGULAR = hold/measure, FILL = a measure). Rejected: NOTCH ("owed"). Its only shipped carrier is the ROUND ee-pill, which would put a crossing in the give/heal family.
9. **Both voices sound at the retry, none at the stall.** This keeps TRAVEL-VOCAB EE 3272's walk-back silence: "an abort still sounds nothing".

## Deviations, named
1. The harness's other failure reasons ("folded", "dead", the 30 s "timeout") are not stalls in game, per derivation 1. The in-game follow-up covers the case where a crossing home was begun and then unmade. A fold or link change while a retry is pending is recorded as a lapse.
2. The ring's own re-arm rule (`dist2 > 4`) often re-arms the ring within a frame of an abort anyway. The retry still guarantees the armed ring at `crossingRetryAt`, re-arming it if the fox stands within the step-clear radius, and the retry's sound, touch and record fire every time.
3. The glyph and time line stand in #topleft as added children (the Row 9/10 idiom). The progress arc stands on the home ring itself, which is the row's own surface.
4. Session-only record, never persisted. A reload restarts it (Row 9/10/109 idiom).
5. No MCP play server was available in this session (no play tools were exposed). The player-path evidence is therefore the source seams plus PIN-R35-1..7, which run the real ROW35-RUNTIME block against stubs: stall → not due at +1000 ms → fires at +1300 ms (armed, touch, sound) → drains → renews → lapses. No browser automation was used.
6. e2e note for the consumer: `walkThroughRift` in cdp_test3 polls `riftArmed === false` after an aborted transit, every 250 ms. On a walk home the ring is now re-armed by 1300 ms at the latest. The harness's existing poll window is far shorter, and harness changes are not this item.

## Build tree
Built and tested in **builds/demo412** (the next free tree after demo411; demo412 = demo411 + this item). The source files were then copied into the committed source path builds/demo369 (the Row 9/10 file set). demo412 itself is never committed.
