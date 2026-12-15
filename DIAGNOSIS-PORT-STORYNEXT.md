# DIAGNOSIS — PORT-STORYNEXT (port-check #20, EE 4877)

**Producer:** claude-rock-mountain. The console reports **Opus 5.5**.
**Branch:** `ee4877-port-storynext` from exo `448a64f7fb848aeb0d98e184e67b1c2f7d0b4c91` (NF_SHIP_EE:4517). **Tree:** `builds/demo369`.
**Will (EE 3046, verbatim):** "storyline needs a direction after the first piece of nova heart".

## 1. What the old branch actually holds

The brief names PR #20 as `ee3051-story-next @ eca073b`. Here is what git shows:

| ref | what it is |
|---|---|
| `eca073b` (the brief's commit) | MR entry, on top of **`1776e26`**. That commit holds the code: `questgivers.js` +70, `game3.js` +29, `test3.mjs` +117, `melt-pins.mjs` +1, a regenerated build, and design. Its tree is `builds/demo338`, and its parent `3f227c9` copies demo326 to demo338. |
| `origin/ee3051-story-next` = `3765328b` | A **rewrite with the code dropped**. Its `ee7444f0` keeps 1776e26's commit message, but it carries only `design/design.6duml` +2 and `DESIGN-STORY-NEXT-ee3051.md`. |
| reachability | `git branch -a --contains` finds **no** ref holding `1776e26` or `eca073b`. They exist only as loose objects in this clone. |
| merge-base with exo | The brief says none. On this clone, `git merge-base origin/exo origin/ee3051-story-next` gives `7f4ad02d`. Either way the old tree is demo338, not demo369, so nothing was cherry-picked. The port was done by hand onto current code. |

## 2. What of it already lives on exo (searched first)

```
grep -n -i "storyState|STORY_LS_KEY|storyNextArrive|sand-weaving|sand weaving|HEART_PIECES|of 11|slidersPull|SLIDE-ON-PICKUP" \
  builds/demo369/{game3.js,questgivers.js,world.js}
```

**Present on exo:**
- **SLIDE-ON-PICKUP** (shipped neighbour):
  - `beginSlidersPull()` is called from the Heart-piece branch of `animate()` (`sub.checkQuest` true, game3.js ~:30608).
  - `onMonsterDefeated` no longer arms the pull (game3.js :20939).
  - `slidersPullCross()` lands the fox in willow through `doCross` (:20925).

**Absent on exo** (no hits): every story-record symbol, the landing handoff, the melt step, the story line in `updateObjective`, and the `nova-phox-story` new-game key.

**The gap as Will named it, located:**
- `updateObjective` (game3.js :25352 on exo) shows "The map is yours now. Explore." only while `sub.questDone` is true.
- `sub.questDone` is **not persisted** (world.js :3490 sets it to false at construction; :5485 sets it true).
- So after a reload the line falls through to the giver branch. With Joy's quest active, that is her first-link line, `giverObjectiveText`: "Objective: Joy — bring home friends while she walks with you: 0 of 2 met".
- Even before a reload, nothing names a direction.

**Conclusion:** everything except SLIDE-ON-PICKUP was missing. The full behaviour of 1776e26 is ported.

## 3. Where the old approach conflicts with current code, and how it was handled

1. **The trigger.**
   - Old: `storyNextArrive()` was written to be "trigger-agnostic", because SLIDE-ON-PICKUP was unfetchable at EE 3051.
   - Current exo: SLIDE-ON-PICKUP has shipped, so every Sliders landing carries the piece.
   - The `questDone` gate is kept. It keeps any other willow landing silent (for example a portal crossing before the piece).
   - The slide trigger is **untouched**. The F-GAME-136 P1/P3 pins and slide-pins still pass, and PIN-SN-G re-asserts this.
2. **Harness fallout.**
   - Old: it needed a `storyNoteMelt` double added to `melt-pins.mjs`.
   - Now: the two call sites are written `if (typeof storyNoteMelt === "function") storyNoteMelt();` and the same for `storyNextArrive`. The closed-scope melt, slide and row113 harnesses that lift those functions keep running unchanged.
   - **No existing harness or assertion was edited.**
3. **The `updateObjective` order pin** (F-GAME-84 S1 checks the order `sub.questDone` < `giverObjectiveText` < `guideCurrent()` inside a 700-character window).
   - The story line is 2 short lines placed first. The indices are now 215 / 392 / 489, so the pin still passes.
4. **Test placement.**
   - Old: the pins sat inline in `test3.mjs` and imported the new exports. On a pristine tree that dies at import.
   - Now: `storynext-pins.mjs` loads the tree's `questgivers.js` **as text**, so a tree without the story exports fails the pins **by name**.
5. **Play hook.** Added `storyNext` to the `NOVA_FOX3` hook object. It returns the story record plus the live `#objective` text, for an MCP play check.

## 4. Per-leg evidence (file + symbol + player path)

| Deliverable | File : symbol | Player path |
|---|---|---|
| Objective names the sand-weaving direction on landing | `questgivers.js` `storyObjectiveText`; `game3.js` `updateObjective` (story line first), `storyNextArrive` at the end of `slidersPullCross` | Take the Deep Stone piece, the pull rises (4 s), the fox lands in Best Willow. `#objective` = "Objective: Joy — in Best Willow, find sand and melt it [\\] to discover sand weaving, the way to the next Heart piece · Heart 1 of 11" |
| A real tracked quest state on arrival | `questgivers.js` `storyHandOverFires` / `storyHandOver` / `loadStoryState` / `storyRecordMelt`; `game3.js` `storyState`, `persistStory`, `storyNoteMelt` (in `trySandMelt`'s flowing branch), `NEW_GAME_KEYS` += `nova-phox-story` | On landing, `storyState = {pieces:1, quest:"sand-weaving", step:"find-sand"}`, written to LS `nova-phox-story`. A melt that flows in Best Willow moves it to `weave` and the line becomes "…Best Willow's sand flows: sand weaving is next…". Survives a reload (where `questDone` is lost). A new game clears it. |
| The 11-piece frame is legible at that moment | `questgivers.js` `HEART_PIECES_TOTAL = 11`, `storyHandOverText`; `banterSay({id:"STORY-next-handover"})` | **Mechanism: a line + a count + a place.** Joy, on her banter surface (it waits out the arrival toast), says "…1 of 11. There is one in every realm, and each realm's keeper guards its own. Best Willow pulled you here…". The objective then carries a standing "Heart n of 11" count and names Best Willow. |
| Pre-piece play unchanged | the story line is null until `storyState.quest` is set; the handover is gated on `sub.questDone` | Before the piece: the guide line "Objective: the Deep Stone, east of Arrival", Joy's first-link giver line, a Guardian defeat with no pull, and "The map is yours now. Explore." between the pickup and the landing all read byte-for-byte as shipped (PIN-SN-G, on both trees) |

## 5. Pins (storynext-pins.mjs, runStoryNext)

The played path runs through the tree's own lifted code:
- the pull block, from `PULL_DELAY_MS` to `trySandMelt`;
- `animate()`'s Heart-piece branch;
- `updateObjective`;
- the story glue.

It runs against a real `world.js` `Subspace`. Only the clock, `doCross`, LS, banter and `#objective` are stubbed.

| pin | this tree | pristine exo 448a64f (`base448`) |
|---|---|---|
| PIN-SN-1 objective turns on landing | PASS | **FAIL** (joy=0, objective "The map is yours now. Explore.") |
| PIN-SN-2 tracked state / persist / reload / melt step / no re-hand | PASS | **FAIL** (handed=false …) |
| PIN-SN-3 11-piece frame + outranks giver line | PASS | **FAIL** (total=undefined, framed=false) |
| PIN-SN-G GUARD pre-piece flow + shipped slide | PASS | **PASS** |
| PIN-SN-B / -BG (in test3.mjs, against `../demo368`) | FAIL: **demo368 is not present on this node** | — |

**The baseline, named:** demo368 cannot be obtained. It is not in the tree, the hub (aletheia-core) is down, and no other clone has it. Fail-on-base was therefore run against **pristine exo 448a64f**: `game3.js`, `world.js` and `questgivers.js` extracted by `git show origin/exo:…` into the scratchpad's `base448/`, with `game3.js` and `world.js` cmp-identical to exo. The in-suite B/BG checks are written against `../demo368` as the convention requires. They report the absence by name.

## 6. Suite (claim)

- **Pristine baseline:** a clean `git worktree` of origin/exo, after `build3.py --lite` → **4542 passed / 94 failed**. Recorded at the time; the stash was not used.
- **This tree, run 1:** **4546 passed / 95 failed**.
- **This tree, run 2:** **4546 passed / 95 failed**. The sorted failure lists of the two runs are byte-identical.
- **Delta against pristine:** +4 passes (PIN-SN-1, 2, 3, G) and +1 failure, PIN-SN-B (demo368 absent). No pre-existing pin changed state (`comm` of the sorted failure lists).
- `node --check` is clean on `game3.js`, `questgivers.js`, `test3.mjs`, `storynext-pins.mjs` and `_built_module3.mjs`.
- `python3 build3.py --lite` regenerated `index.html`, `_built_module3.mjs` and `lite.html`. The loader hash changed: phextSha256 `39df1df1…` became `ea0491fd…`, and packageBytes went from 1203755 to 1204816.
- **NF_SHIP_EE:** `NF_SHIP_EE:4517` appears exactly once in each of `game3.js`, `index.html` and `_built_module3.mjs`. Not stamped.

## 7. Not done / not verified

- **No played verification.** The MCP play server is not reachable from this seat. The handover is proven on the real lifted glue with a stubbed world (section 5), not in a live build. The `storyNext` hook is there for the consumer's play check.
- Jenkins e2e and stress rung 4 were not fired; they are the consumer's gate. No staging, no stamp, awsbox untouched. world.js is not edited.
- **Not built (beyond scope):**
  - the sand-weaving verb itself;
  - the quest past `weave`;
  - Best Willow's keeper and its piece;
  - pieces 2–11 (`pieces` holds at 1);
  - a recorded voice take for Joy's line (the id `STORY-next-handover` is where one attaches).
- No platform permission prompt was met.
