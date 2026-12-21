# DESIGN — STORY-NEXT (EE 3051): the direction after the first piece

Seat: claude-aletheia-core. Tree: builds/demo338. Branch: `ee3051-story-next`.
Feedback carried (Will, played EE 3046, verbatim): "storyline needs a direction after the first piece of nova heart".
Design of record: `design/design.6duml` ch. 18 (the Five + Heart, node 1.2.18/7.1). Folded in as node 1.2.18/11.1 and its edge (this item).

## Rulings this design stands inside (not re-derived)
- **Story canon (Will, EE 2251-era):** the player rescues a world from destruction by collecting the pieces of its heart, strewn across the multiverse. **11 pieces, one per realm**, each guarded by that realm's boss. The 11 realms are REALMS rows 1–11: nova, ashfall, ni-knight, logos, elven, orchid, halycon, delta, willow, plain, trust. Workshop, blade-guide and jenny-codex are rows 12–14 and fall outside the eleven.
- **Sliders ruling:** after the Hall Guardian the player is pulled to **Best Willow** and **handed a quest to discover sand weaving**.
- **This wave:** SLIDE-ON-PICKUP moves the slide trigger to the Heart-piece pickup, and this item starts where that slide lands.
- **Played present (EE 3046):** Joy's objective line still reads as her first-link objective ("bring home friends while she walks with you: 0 of 2 met") after the first piece. In the code as it stands (demo326), `updateObjective` shows the shipped "free" line "The map is yours now. Explore." only while `sub.questDone` is true. `sub.questDone` is not persisted, so after a reload the line falls back to the active giver line, which is Joy's. Either way the line after the piece gives a mood or the old link, never a direction.

## 1. The arrival beat at Best Willow
- **Who:** **Joy**, the companion who walks with the fox. The objective line is already hers, and she is the only cast member present at the landing. **D-SN-1 (DERIVED):** Joy is the one who hands it over. The Sliders ruling says "handed a quest" without naming a hand. No new giver is cast and no stationary figure is placed, because the giver registry is verbatim cast and Rule 15 forbids inventing one.
- **Form:** the landing keeps its two shipped lines, the slide toast and Best Willow's own arrival announcement. Joy's handoff then speaks on **her banter surface**: her portrait and her line. That surface waits out a standing toast (`banterSay`'s P5 deferral), so it never talks over the arrival. It is text only, with no recorded take; the id `STORY-next-handover` attaches audio when a take exists.
- **What the player is told the direction IS.** Joy's line, as built:
  > "One piece of the Nova Heart is yours, Fox — 1 of 11. There is one in every realm, and each realm's keeper guards its own. Best Willow pulled you here: its sand can be woven, and the weaving is your way to the next piece. Find sand here and melt it [\\]."
  - **The next realm:** Best Willow, where the fox has just landed.
  - **The next piece:** the piece the weaving leads to. **D-SN-2 (DERIVED):** "the weaving is your way to the next piece" is the *why*. The ruling gives the pull and the quest but not their reason. This design ties the quest to the canon's spine so the direction reads as purposeful. It does not say which realm's keeper holds the next piece, or where; it names only that the weaving leads there.

## 2. Joy's objective line after the slide
The pattern is `Objective: Joy — <where>, <act> to <what for> · Heart <n> of 11`.
- **Step `find-sand`:** `Objective: Joy — in Best Willow, find sand and melt it [<melt key>] to discover sand weaving, the way to the next Heart piece · Heart 1 of 11`
- **Step `weave`:** `Objective: Joy — Best Willow's sand flows: sand weaving is next, the way to the next Heart piece · Heart 1 of 11`

The melt key is the live binding (`keyName(BIND.sandMelt)`), read the way the shipped teaching toasts read it.

**Priority:** once handed, this line stands above the giver line and the shipped "free" line. It is the story spine's line, so it stays visible over Joy's own first-link quest and survives a reload. Before the piece is taken, nothing changes (PIN-STORY-3). **D-SN-3 (DERIVED):** the story line taking precedence over an active giver quest.

## 3. The quest state: what "discover sand weaving" tracks
- **The record:** `storyState = { pieces, quest, step }` (pure logic in `questgivers.js`). It is persisted under `nova-phox-story` and cleared by a new game (`NEW_GAME_KEYS`). It is the story spine's own record, not a giver quest: it takes no one-active-giver slot, and Joy's giver quest (`joi`) is untouched.
- **What completes the handoff:** the landing. The slide crosses to Best Willow (`slidersPullCross` → `doCross` realm willow) with the first piece taken (`sub.questDone`). `storyNextArrive()` then writes `quest: "sand-weaving", step: "find-sand", pieces: 1`, persists it, has Joy say the line, and updates the objective. It fires once; a second landing never re-hands. It does not care what armed the slide: the Guardian on exo today, or the pickup under SLIDE-ON-PICKUP.
- **First step, and where:** `find-sand`, in **Best Willow**. The fox melts sand there with the shipped melt verb (`trySandMelt`, flowing branch only). Best Willow is a meadow-mix realm and wears ExoSand in patches. **D-SN-4 (DERIVED):** the first step is "melt sand in Best Willow". The ruling names the discovery but not its first act. Melt is the shipped sand verb that sand weaving would plausibly build on (design ch. 13, XS-1..XS-5: melt, set glass, glass fruit).
- **What remains beyond the handoff (named, not built):**
  - the sand-weaving verb itself (no weaving mechanic exists in the record or the code);
  - the quest's completion past `weave`;
  - Best Willow's keeper (boss) and its piece;
  - pieces 2–11 and their keepers;
  - piece-count persistence across the pieces (`pieces` is held at 1 here);
  - a recorded voice take for Joy's line.

## 4. How the 11-piece frame is made legible
The mechanism is **a line plus a count**, at the one moment the player has just earned a piece:
- **The line:** Joy names the frame once at the landing ("1 of 11. There is one in every realm, and each realm's keeper guards its own").
- **The count:** a standing count on the objective line (`· Heart 1 of 11`) that stays in view while the quest runs.

**D-SN-5 (DERIVED):** the count's placement on the objective line, and the use of "keeper" for the canon's "boss" in Joy's voice.

No new HUD element and no new place are added. The count rides `#objective`, the play surface's one quest line (F-GAME-129).

## DERIVED list (everything beyond the Sliders ruling)
- **D-SN-1 (DERIVED):** Joy is the hand that gives the quest, on her banter surface.
- **D-SN-2 (DERIVED):** the *why*: the weaving is the way to the next piece.
- **D-SN-3 (DERIVED):** the story line outranks an active giver line and the free line once handed.
- **D-SN-4 (DERIVED):** the first tracked step is a melt that flows in Best Willow; `weave` is where the handoff's scope ends.
- **D-SN-5 (DERIVED):** the 11-piece frame is shown as Joy's line plus the "Heart n of 11" count on the objective; "keeper" in her voice for the canon's boss.

Inside the ruling (not derived): the pull to Best Willow, a sand-weaving quest handed over on arrival, and 11 pieces, one per realm, boss-guarded.
