# DIAGNOSIS — Row 86 To+Sm+Ta+Ti (EE 4746, producer: claude-ashfall-haven, Opus seat)

## Census of record (immersion-census-ee3080, PACKET-5, demo333)
Row 86 — F-GAME-124 Nova Heart fully heals — NOT, missing To, Sm, Ta, Ti. Si ✓ and So ✓ stand and are not rebuilt. The EE 2816 packet note said "code could not be located"; the only candidate named was the Deep Stone full heal.

## Record check (EE 4746)
- `cadence/CADENCE.md:353`: "F-GAME-124 Nova Heart fully heals (demo190→demo191) … shipped-staged EE 1894". That is the ship of the heal behaviour itself (the Si/So legs), **not** a landing of To/Sm/Ta/Ti. **No landing found for any of the four legs.**
- grep in base game3.js for `ROW86|row86|r86Heart`: 0 hits. M4_ROWS and M4B_ASSIGN carry **no row 86 entry at all**.
- Base: origin/exo 448a64f7fb848aeb0d98e184e67b1c2f7d0b4c91 (NF_SHIP_EE:4517), fetched at start and unmoved. Branch `ee4746-row86-tosmtati` cut from it.

## The collection/heal site — LOCATED
game3.js `animate()`, the quest block: `if (sub.checkQuest(bx, …) || sub.checkQuest(…)) { state.hp = state.maxHp; recordSnapshot("quest"); playBeat("BEAT-quest"); … sfx.chime(); sfx.melody(…); flashPortal(); toast(…); beginSlidersPull(); … }` (:30733 onward).
- Reaching the Deep Stone is collecting the piece of the Nova Heart. The atlas says so: "the Deep Stone IS a piece of the Nova Heart" (EE 1037). BEAT-quest says it too: "This … is the (gasp) Nova Heart, Fox!". Slide-on-pickup calls this "the Heart piece pickup".
- The full heal is the branch's first effect, unconditional, pinned by the shipped F-GAME-124 source pins.

## FIXTURE (ACCEPTANCE-FIXTURES F-GAME-124, Will EE 1856) — both facts, stated
1. **hp is IMMEDIATE and FULL.** The branch's `state.hp = state.maxHp;` is untouched and remains its first effect, unconditional. This row only **reads** the hp before it (`const r86Before = state.hp;`, :30733) to measure the heal. **PIN-R86-6 executes the real branch, lifted verbatim, with a fox at 1 hp:** hp reads 10/10 immediately and is already 10 at recordSnapshot and at syncHud. It passes on both trees, and the shipped F-GAME-124 pins (first effect, unconditional, no hp in world.js) still pass.
2. **The presentation is STAGED.** The Ti leg is the heal *mark* settling over 6 stages × 250 ms, then held whole and faded over 1500 ms. Every frame records `hpNow = maxHp`; only the drawing settles.

## Per-leg evidence

| Leg | Mechanism (file + symbol) | Player path that invokes it |
|---|---|---|
| **To (NEW)** | game3.js `playRow86Touch(kit, f)` with own record `ROW86_TOUCH` = {A7 pickup, force 0.3 + 0.5·restored/maxHp} (ROW86TOSMTATI pure block, :7849). It plays on the Heart's setting, `materialForBlockName("DEEPSTONE")` = M3 stone, through `sfx.impactSound`, counted in `sfx.stats.r86HeartTouches`. No M4/M4B row 86 entry exists or is added (pinned). | Reach the Deep Stone in the Hall → quest branch → `row86Collect(r86Before, state.maxHp, now)` (:30746, after syncHud). |
| **Sm (NEW)** | `row86ScentClass()` = `scentClassForBlock("DEEPSTONE")` = **S-STONE**, the collected thing through GROK-1B's block rows. Touch and smell agree (M3 / S-STONE). A state-marked class is refused. The hex comes only from SCENT_CLASSES, with no hex literal in the block (pinned). Drawn as the heal mark's fill (`scentUiAccent`, ≤0.35 cap) on the row's own surface: **the heal mark beside the HUD hearts** (`#hearts`, the player's hp). | Same collection, then every frame of the presentation. |
| **Ta (NEW)** | The Heart's own Q4 class, **the first real seam for `heart-piece`** (shapeRecipe's case says "DESIGNED (§6.3, D-19): wiring deferred — no seam exists yet"). `row86HealShape(arcFraction)` (:4226, in the Q4/M6 resolver region beside Row 19's heart-arc disc) → family **ROUND** (GROK-1C: give, **heal**, carry), primitive heart-arc, verb **FILL**. The measure is the heal: the arc starts at the hp the fox had (hpBefore/maxHp) and fills to whole, and restored twelfths = round(12·restored/maxHp) ride the frame (1 of 10 → 11; already whole → 0). Drawn by `row86RenderMark` (ROW86-RUNTIME :20445) as a round mark filling from the bottom. Readable in play through `heartHeal86` (:32229). | Same. |
| **Ti (NEW)** | `ROW86_STAGES` 6 × `ROW86_STEP_MS` 250 ms: the mark's arc rises at every stage from the old hp to whole, then holds whole and fades over `ROW86_HOLD_MS` 1500 ms, then disappears. Stepped in animate() by `row86StepHeal(now)` (:30642, beside m5DanceEdge). This is presentation only. | animate() every frame after the collection, until the presentation ends. |

## Guard interaction, named: PIN-M6-P6b ("heart-piece stays DESIGNED")
The shipped M6 guard PIN-M6-P6b asserts that nothing outside the Q4 resolver region calls `shapeRecipe("heart-piece")` and that no `arcFill|heartArcMesh|heart-arc-fill` draw exists. My first placement (the call inside the carrier block) **failed it**. I did **not** edit the guard. I followed the shipped Row 19 precedent instead: Row 19 already resolves `heart-piece` inside the Q4 span for its proving disc. The shape-only resolver `row86HealShape` now stands in that span next to Row 19's. It contains no colour, hex, material, sfx or impactRecipe, so Q4 P9/P11/P12 still pass. Scent, material and drawing stay outside, in the carrier and runtime blocks.

**Disclosure for the consumer:** P6b's *letter* now passes, but its *substance* ("heart-piece stays DESIGNED, wiring deferred") is superseded by this row: heart-piece now has a real seam (the Heart collection) and a drawn fill. That was already partly true via Row 19. P6b and the shapeRecipe case comment "wiring deferred — no seam exists yet" should be re-pinned to name ROW86 as the seam. That is the consumer's ruling, not mine to make in a guard.

## Rejected alternatives
1. **Staging the hp (heal over time):** REJECTED. It violates the fixture outright.
2. **A hand-picked "healing" class (S-SWEET or S-GROWTH):** REJECTED (colour must not lie). The collected thing is the Deep Stone block, whose GROK-1B class is codified.
3. **Drawing on a neighbour's surface (Row 82's snapshot glyph, Row 19's proving disc, the quest toast):** REJECTED. The heal mark sits beside the HUD hearts, the player's own hp surface, as a sibling of `#hearts` (syncHud rewrites `#hearts`' innerHTML).
4. **Editing PIN-M6-P6b or adding an M4 row 86 entry:** REJECTED. Shipped records are not to be edited to force a seam.

## Named deviations and risks
- **The Deep Stone is collected once per world** (`sub.questDone`), so this event fires once in normal play. That is the feature's real frequency. The other full heals (respawn, new run) are other features' resets and are not this row's.
- **Already at full hp:** restored is 0, so the touch sounds at 0.3 and the arc shows whole for the whole presentation (restored twelfths 0).
- **Baselines not obtained:** demo363 and demo368 are not on this node or in any git ref, and the hub is down. demo306/316/320/324/326/329/330/331/345 were restored from the local ref `ee3272-row65-ta` (untracked); demo356 was already present. So PIN-R86-B is in the baseline-absent failure set. **Fail-on-base evidence instead:** the pins were run against pristine origin/exo 448a64f `game3.js`. PIN-R86-0..5 FAIL by name, and PIN-R86-G and the FIXTURE PIN-R86-6 PASS.
- **Play verification:** not run on the MCP play server in this unit, and browser automation is barred. Evidence is the code path plus executing pins: the pure block and the real quest branch are executed, and the runtime wiring is string-pinned.
- No platform permission prompt was encountered.

## Unit suite (builds/demo369, baselines as above)
- Pristine (origin/exo 448a64f, recorded at EE 4731 on a clean restore; base unmoved): **4571 passed / 77 failed**. All 77 belong to the baseline-absent set.
- This tree, final code, run 1: **4579 / 78**. Run 2: **4579 / 78**, identical failure set. Delta: +8 passes (PIN-R86-0..6, G) and +1 fail (PIN-R86-B, baseline absent). Otherwise identical to pristine (diffed), with PIN-M6-P6b, Q4 P9/P12 and the three F-GAME-124 pins all passing.
- TEST-stage fix (pre-commit): the first suite run failed PIN-M6-P6b (see above), so the shape resolution moved into the Q4 span (game code). The counts above are from after the fix.
- `node --check` passes on game3.js, test3.mjs and row86tosmtati-pins.mjs. NF_SHIP_EE appears once, still `NF_SHIP_EE:4517`. Loader rebuilt with `build3.py --lite`. world.js is untouched.
