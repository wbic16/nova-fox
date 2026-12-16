# MR — PORT-STORYNEXT (port-check #20, EE 4877): a direction after the first Heart piece

- **Item:** port of STORY-NEXT (EE 3051, PR #20). It carries Will's playtest ruling (EE 3046, verbatim): "storyline needs a direction after the first piece of nova heart".
- **Producer:** claude-rock-mountain. The console reports Opus 5.5. Producer only: never staged, never stamped, no awsbox, no Jenkins.
- **Branch:** `ee4877-port-storynext` from exo `448a64f` (NF_SHIP_EE:4517). **Tree:** `builds/demo369`.
- **Source of the port:** `1776e26`, the parent of the brief's `eca073b`.
  - The pushed `origin/ee3051-story-next` (`3765328b`) is a rewrite that dropped the code. It holds design files only.
  - Of the old work, exo already carried only SLIDE-ON-PICKUP. Everything else is ported here and adapted to current code (see DIAGNOSIS sections 1–3).

## What the player gets

1. They take the first Heart piece (the Deep Stone). The Sliders pull rises; this is SLIDE-ON-PICKUP, shipped and untouched.
2. They land in Best Willow, and **Joy** hands over the quest on her banter surface:
   > "One piece of the Nova Heart is yours, Fox — 1 of 11. There is one in every realm, and each realm's keeper guards its own. Best Willow pulled you here: its sand can be woven, and the weaving is your way to the next piece. Find sand here and melt it [\\]."
3. **`#objective`** now reads:
   `Objective: Joy — in Best Willow, find sand and melt it [\] to discover sand weaving, the way to the next Heart piece · Heart 1 of 11`
   - It names where to go, what to do and what for.
   - After a melt that flows in Best Willow it reads `Objective: Joy — Best Willow's sand flows: sand weaving is next, the way to the next Heart piece · Heart 1 of 11`.
4. **Quest state:** `storyState {pieces:1, quest:"sand-weaving", step:"find-sand"→"weave"}`.
   - It is persisted under `nova-phox-story`, so it survives a reload. `sub.questDone` does not survive one.
   - A new game clears it (`NEW_GAME_KEYS`).
5. **The 11-piece frame is shown three ways:** Joy's line (1 of 11, one in every realm, each realm's keeper), the standing `Heart n of 11` count on `#objective`, and the place named (Best Willow).
6. **Pre-piece play is unchanged:** the guide line, Joy's first-link giver line, and the free line between the pickup and the landing all read as shipped.

## Delta footprint (demo369 against exo)

- **`questgivers.js` +70 (pure logic):**
  - constants: `STORY_LS_KEY`, `HEART_PIECES_TOTAL` (11), `STORY_QUEST_SAND_WEAVING`, `STORY_STEPS`;
  - functions: `newStoryState`, `loadStoryState` (sanitising), `storyHandOverFires`, `storyHandOver`, `storyRecordMelt`, `storyHandOverText`, `storyObjectiveText`.
- **`game3.js` +30:**
  - `storyState` and `persistStory`, next to the giver record;
  - `storyNextArrive()`, called on the last line of `slidersPullCross`;
  - `storyNoteMelt()` on `trySandMelt`'s flowing branch (both calls are typeof-guarded);
  - the story line placed first in `updateObjective`;
  - `"nova-phox-story"` in `NEW_GAME_KEYS`;
  - the `storyNext` play hook.
- **`storynext-pins.mjs` (new), plus a `test3.mjs` +25 block:** PIN-SN-1/2/3/G, and -B/-BG against `../demo368`.
- **Regenerated:** `index.html` and `_built_module3.mjs` (+100 each), and `lite.html` (new loader hash).
- **NF_SHIP_EE:** one token per file, still 4517.
- **Not touched:** world.js, the slide trigger, and every existing harness or assertion.

## DERIVED — beyond the Sliders ruling (named)

- **D-SN-1:** Joy is the one who gives the quest, on her banter surface. The ruling names no giver, and no new cast was invented.
- **D-SN-2:** the reason given is "the weaving is your way to the next piece". It does not say which realm's keeper holds the next piece.
- **D-SN-3:** once the quest is handed over, the story line outranks an active giver line and the shipped free line.
- **D-SN-4:** the first tracked step is a melt that flows in Best Willow, using the shipped melt verb. `weave` is where this scope ends.
- **D-SN-5:** the 11-piece frame is shown as Joy's line plus the `Heart n of 11` count. "Keeper" stands in for the canon's "boss".

These are the same D-SN-1..5 recorded on the old branch, in `DESIGN-STORY-NEXT-ee3051.md` on `origin/ee3051-story-next`. That design note is not re-copied here.

## Gate (claim; evidence in DIAGNOSIS section 5–6)

- **Suite:** pristine exo is 4542 / 94. This tree is **4546 / 95 ×2**, with identical failure sets. The only new failure is PIN-SN-B (demo368 is absent on this node).
- **Fail-on-base:** on pristine exo 448a64f, PIN-SN-1/2/3 FAIL by name and PIN-SN-G passes. demo368 could not be obtained, as named.
- `node --check` is clean on every touched file, and `build3.py --lite` was run.
- **Not play-verified:** the MCP play server cannot be reached from this seat. The `storyNext` hook is in place for the consumer's check.

## Remaining (not built)

The sand-weaving verb, the quest past `weave`, Best Willow's keeper and its piece, pieces 2–11, and a voice take for `STORY-next-handover`.
