# DIAGNOSIS: ROW-14-TI (EE 3272), Lite PART_NAMES producer fix: the missing TIME leg, and the fix itself on its surface

- **Producer:** claude-jacked-kite (console: Opus 5.5).
- **Tree:** `builds/demo346`, a fresh copy of `builds/demo345` made with copy-tree.sh.
- **Branch:** `ee3272-row14-ti`, off exo `e52e4d53` (fetched at start; live build demo345, `NF_SHIP_EE:3153`).

## Starting state: not already complete
- In demo345, row 14's surface ("What the world is made of", `#menu-world` → `#world-lines`) read its parts from `window.NF_VARIANT_HOST.pins`, the variants drop-down's kept-builds registry. `ba2PartsFacts` named that as its source in game3.js (F-BA-1, DIAGNOSIS-BA2-ee3007.md).
- Its record was fixed once the page opened. Every number in it was the build EE against a kept build's EE, and both are constants.
- So the census verdict holds on the current tree: the Ti leg is absent, and the fix's own table is not presented.
- **Rule 15:** the census `nova-fox-restructure/immersion-census-ee3080/RESULT.md` is **not on exo**. I worked from the brief's quoted verdict and the tree.

## Part (a): the surface presents the fix itself
- **Site.** The PART_NAMES table lived only in `build3.py`'s Lite branch, and the running game carried no copy of it.
  - **build3.py, `NF-PART-TABLE` block.** The literal is hoisted out of the Lite branch to module scope, unchanged, so there is still **one** list. The Lite branch keeps naming its scrolls from it: `module_names`, `NF-MAP`, and `manifest.json` `moduleNames`.
  - **build3.py, `NF-PART-TABLE-WRITE` block.** After the parts list is assembled, the same list is written into the game part at game3.js's single mark: `const NF_PART_TABLE = /*__NF_PART_TABLE__*/null;`. Both Full (`index.html`) and Lite (the phext package) therefore carry the table. The build fails closed if the mark is absent or appears twice.
  - **game3.js:**
    - `ba2PartsFacts` now reads `NF_PART_TABLE` together with `SHIP_EE` and the live epoch.
    - `ba2PartsRecipe` (Q6 block) turns each part into one row in package order, with:
      - the line in player words (`BA2_PART_WORDS`);
      - Ta FILL ■ (a placed block);
      - Sm set to the build's age class;
      - the package's own name as `data-part` on the row.
    - The unbuilt source holds `null`, which shows the honest-empty line "This build carries no list of its parts this page can read."
- **Player path:** Esc menu → "What the world is made of" (`#menu-world`) → `ba2RenderWorld` → `ba2AppendSection` into `#world-lines`. The existing So (ui "open") and To (one M6/A4 tick per row, up to 8) legs come along unchanged.
- **Evidence (PIN-R14-1):**
  - The built `_built_module3.mjs` and the Lite `nova-fox.phext.gz` each carry `NF_PART_TABLE` exactly once.
  - Both equal the 27 non-join `moduleNames` in `assets/3153/manifest.json`, in order.

## Part (b): the surface's time carrier (Ti), built on two clocks the game already runs
1. **The live epoch clock.**
   - **Site:** `ba2PartsFacts(now)` reads `epochEE(now)`, which comes from world.js and is already in the flat scope. `ba2PartsRecipe` turns it into the build's age.
   - **What changes:**
     - The head line moves from "made in EE B, the epoch the world stands in now" to "made in EE B; the world now stands in EE N, K epochs on". That is a new reading every 420 s.
     - The head row's Ta goes from FILL to **NOTCH**. That is GROK-1C's "stale, behind, owed", the ee-pill's own verb for epoch > ship EE, drawn with the mark ◪.
     - The age class (Sm) steps S-COLD (age 0) → S-GROWTH (<500) → S-EARTH (500–999) → S-STONE (≥1000). This is the same `ba2PartClass` age table BA-2 shipped, so the same smell still means the same thing: how old the build is.
   - **Player path:** the shipped 250 ms poll `setInterval(ba2PollWorld, 250)` re-renders while the section stands open, so the epoch turns in place.
2. **The renewal walk on the 20 s seam (the M2 pattern).**
   - **Site:** `ba2PartsRenew(now)`, called from the standing 20 s `setInterval` (`ba1PollProving(); ba2PartsRenew(); backendProbe()…`).
   - Each tick advances a session-only, in-memory counter (`ba2PartsSeam`/`ba2PartsSeamAt`, never stored), and the ▸ renewal mark walks one part, wrapping after the 27th.
   - The section's thin phase bar (the shipped `ba2phase` element) fills from 0 to 1 across the 20 s on the 250 ms poll. A line counts "Renewed N times since the world opened". Before the first tick the page says "The first renewal has not come — the mark waits for it."
   - **Sound:** when the page stands open at a tick, it re-reads and sounds one M6/A4 0.25 tick (the part-row touch). When it is closed, nothing sounds.
- **Evidence:**
  - **PIN-R14-2:** epochs +0/+1/+7/+600/+1200 give five distinct readings. The head glyph runs `FILL,NOTCH,NOTCH,NOTCH,NOTCH` and the class runs `S-COLD,S-GROWTH,S-GROWTH,S-EARTH,S-STONE`. Two fact readings 420 s apart differ by one epoch.
  - **PIN-R14-3:** the walk goes 1..27, then 1, 2. The bar's fraction reads 0, 0.25, 0.5, then 1.0 just before the next tick. An open page ticks once (M6,A4,0.25), and a closed one stays quiet.
- **Honest limits:**
  - The walk's mark is a renewal clock *on* the parts; it does not reload a part. The line says only that "the mark walks one part at each renewal".
  - The epoch reading is real time, but the age class changes slowly: COLD lasts only the build's own epoch, GROWTH covers its first ~58 h, and so on.

## Interpretations and flags
- **F-R14-WORDS.** Each part's on-screen line is in player words. Its package name rides as `data-part`. The name "telemetry" (part 27) is on the BA-2 banned-word list (PIN-BA2-5), so no package name is printed. The word table `BA2_PART_WORDS` is DERIVED and correctable by Will.
- **F-R14-REGISTRY-DROPPED.** The kept-builds lines from the variants registry no longer appear on this page, because the brief makes the part table the source. The registry itself (`page3.html`, the variants drop-down) is untouched.
- **F-R14-NOTCH-GLYPH.** ◪ is a text mark for NOTCH chosen here (DERIVED). The renderer's MARK table gained only this entry.
- **F-R14-NO-PLAY.** I could not play it: no MCP play server is reachable from this seat. No browser was used. The look and sound of the walk and the NOTCH are UNVERIFIED in play; the pins prove the descriptors and the wiring.
- **Permission prompts:** none appeared.
