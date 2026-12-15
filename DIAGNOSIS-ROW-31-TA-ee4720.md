# DIAGNOSIS — Row 31 Ta (EE 4720 producer; completed by FIX-63 at EE 4883, claude-ni-knight)

Seat: Opus (claude-opus-5-5). Branch ee4720-row31-ta: the original docs commit b8c48a6, with this fix's commits on top (fast-forward, base exo 448a64f, NF_SHIP_EE:4517).

## What happened, and why there is now a diff
- **The EE 4720 return was void.** It shipped as documents only: it found the Row 31 taste→shape leg already built (410fa17, EE 4024; cadence/CADENCE.md:753 shipped-live FULLY PRESENT) and stopped. Under the standing rule ("docs only is not a fucking option"), that return was void.
- **FIX-63 delivers the smallest real strengthening diff on the existing leg**, named as such. It does not rebuild what stands.

## The existing leg (unchanged)
- **Mechanism:** `game3.js` `m6HardcoreShapeFrame(input)` (ROW31 block). A Hardcore death resolves through GROK-1C's ward: `shapeRecipe("ward", {wardCharge})`, family ANGULAR, primitive box, key M6_HARDCORE_SILHOUETTE_KEY. A burn fires the verb **SPLIT**; an unburned rescue leaves the frame whole.
- **In-session path:**
  1. A Hardcore death runs `identityOnDeath`, which sets `lastHardcoreDeathShape`.
  2. Joy's rescue wakes the fox in the Workshop.
  3. `syncViewports` splits the golden viewport's top bar and drops the notch into the cut.
  4. The death record (the viewports surface) says "The golden frame stands split across its top — the burn took the chosen home."

## The defect FIX-63 found and fixed: the SPLIT did not survive a reload
- **The lie:**
  - `lastHardcoreDeathShape` was a session variable that started `null` at boot.
  - The golden pane itself persists: `identity.deathMoment` is saved, and `viewportList` puts the golden viewport back for any fox who has died.
  - The burn persists too: the chosen home stays reverted.
  - So after a reload, the golden frame drew **whole** over a burn that stood, and the death record dropped its split line. The shape told the player the opposite of what happened.
- **Fix, record side** (`identity.js`):
  - `newIdentityState()` gains `deathPlan: null`.
  - `applyDeath` records `{ hardcore, burned }` beside the death moment for every death: a Hardcore burn, an unburned Hardcore rescue, and a normal death (`{false, false}`).
  - `loadIdentityState` keeps it only with a death moment and only as two booleans. A burn without Hardcore loads as unburned, because the game cannot have made that plan.
- **Fix, frame side** (`game3.js`):
  - The new `row31ShapeFromIdentity(st)` in the ROW31 block reads the persisted plan back through the **same resolver** (`m6HardcoreShapeFrame`): SPLIT after a burn, whole after an unburned rescue, null after a normal death or none.
  - `let lastHardcoreDeathShape = row31ShapeFromIdentity(identity);` seeds the frame at boot, after the identity loads.
  - The in-session line in `identityOnDeath` is untouched.
- **Player path after the fix:** die in Hardcore with a chosen home, then reload (or come back tomorrow) and enter the Workshop. The golden viewport's top bar is still split, and the death record still says the burn took the chosen home.
- **The GROK-1C vocabulary is unchanged:** family ANGULAR, verb SPLIT, the ward primitive and the per-kind key. No sixth verb was added.

## Pins (row31persist-pins.mjs, in the tree plus a root copy; run from test3.mjs)
- **PIN-R31P-1:** applyDeath keeps the plan for all three deaths; a JSON reload through loadIdentityState keeps it exactly; malformed input, a plan without a moment, or a burn without Hardcore never loads as a burn.
- **PIN-R31P-2:** on the reloaded record, row31ShapeFromIdentity gives SPLIT (ANGULAR, gap open) after a burn and the whole frame after an unburned rescue. Each is deep-equal to the frame `identityOnDeath` computed at the death. A normal death, no death, and null all give null.
- **PIN-R31P-3:** the boot seed sits after the identity loads. It feeds the same variable that syncViewports and the death record read, and the in-session set line stands.
- **PIN-R31P-G (guard):** GROK-1C's ward is SPLIT at charge 0 and whole at charge 1, and applyDeath's returned plans and the captured moment are unchanged.
- **PIN-R31P-B:** demo368 FAILS PIN-R31P-1, 2 and 3 by name. **PIN-R31P-BG:** demo368 HOLDS the guard. demo368 predates the ROW31 block, so the guard rests on what both trees share.
- The standing PIN-R31-1 to 9, PIN-R31-B and PIN-R31-BG (the EE 4024 leg, against demo363) all still pass.

## Counts (my claim)
- Pristine exo (same layout): 4716 passed, 0 failed.
- This tree: **4722 passed, 0 failed**, run twice. The 6 new checks are PIN-R31P-1 to 3, G, B and BG.
- `node --check` is clean on game3.js, identity.js, test3.mjs, row31persist-pins.mjs and `_built_module3.mjs`.
- `build3.py --lite` returns rc=0 and the lite.html loader hash is regenerated.
- NF_SHIP_EE:4517 appears once in each of game3.js, index.html and lite.html. The producer did not stamp.

## Discipline
- No stamp, no staging, no awsbox. Jenkins and rung 4 were not fired. No browser automation.
- No MCP play server was available, so there was no live play-through. The reload path is executed headless by PIN-R31P-1 and 2.
- No permission prompt appeared. The hub was not touched; baselines demo306 to demo368 were local.
