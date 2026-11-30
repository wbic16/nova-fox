# Nova Fox — Digging's Purpose: the Loop, Made Felt

Will's feedback, twice: EE 1361 batch, "what is the purpose
of digging?"; EE 1522 build (received EE 1530, verbatim):
"digging still serves no purpose" — a REPEAT, annotated
against the EE 1361 item in ACCEPTANCE-FIXTURES.md (the
item was never assigned its own fixture number; none is
invented here).

The game's own shelf already claims the purpose
(page3.html:964, the board's "What you dig — material and
placing" section): "Digging has a point now: what the
chisel breaks, you carry. Place a carried block and it
stands in the world for every fox, for good — the same
shared record as a carve, spent from your pack. What you
cannot use, the world buys back at the rates below." The
played experience does not bear the claim out. This design
works out why, from the code, and specifies the loop the
claim describes — what is buildable now, and what waits
on Will.

DESIGN ONLY (EE 1531). No code, no build, no staging. The
build dispatches separately, after this pass.

Sources, all read back this pass (evidence class: read-back),
hub ~/nf-repo/builds/demo99 (the current tree), plus
WORKSHOP-DESIGN.md (portal 168, the crafting tables).

---

## 1. The loop exists in code — every leg of it

Read back this pass; none of this is proposed, all of it
is shipped machinery:

- **Dig → yield.** tryChisel (game3.js:6664ff): a block
  shapes down a level per stroke (world.js chiselBlock:
  "the third stroke breaks it"). On a break, the yield is
  judged by the block that STANDS at the cell (chiselYield,
  world.js:3278 — a placed block yields its placed type,
  never the buried base), addMaterial (economy.js:828)
  puts it in the pack, and the yield is shown as it lands:
  coinFloater "+N <name> — in your pack" (game3.js:6748).
- **The pack.** eco.materials, persisted with the purse
  (persistEco). The purse HUD element — always on screen —
  carries the pack line: "pack: ▸stone ×7 · dirt ×12"
  (game3.js:9014ff), the ▸ marking the placing selection.
- **Carry → place.** tryPlace (game3.js:6819ff): the
  chosen carried block (matCycle chooses, BIND.place sets)
  goes into the world through the shared geometry record —
  the same geoEditRefusal check, the same outbox, the same
  scroll as a carve — so a placed block stands for every
  fox, permanently, spent from the pack. Exactly what the
  shelf claims.
- **Buyback.** The board's materials page (renderMaterials,
  game3.js:9183ff) lists every diggable type with its use,
  its rate, what you hold, and sell 1 / sell all buttons;
  sellMaterial (economy.js:843) moves count → flux into
  the purse in one exact-once step, and the purse's track
  is the road from flux toward the next whole credit —
  buyback feeds the same purse the ladder shop spends
  from.
- **Carry → table.** The Workshop's crafting tables
  (portal 168) open the crafting panel (renderCrafting,
  game3.js:4325ff): the materials the fox carries, "×N in
  your pack" — the dig-carry record, at the bench, as
  WORKSHOP-DESIGN specified. **And there the leg stops:**
  the panel is a list. No recipes are implemented, because
  none are in the record (the code says so at both sites).

## 2. Why it still feels purposeless — the diagnosis

The machinery is complete; the PURPOSE is invisible at
the moments that matter. Four grounded failure points:

1. **The yield hides behind the third stroke.** Strokes
   one and two only "shape" — the popup reads "shaped ·
   N of 3" and yields nothing. The guide's mark lesson
   teaches exactly one shaping stroke (over the wisp's
   scar), so a player can learn the chisel, dig
   exploratorily for a whole session, and never once see
   the pack exist. The loop's first leg fires only on a
   third stroke on the same block, and nothing at the dig
   site says that is where the point lives.
2. **The yield floater names the gain, not the purpose.**
   "+1 stone — in your pack" says what happened; what the
   stone is FOR (its use line: "trench walls, bridges,
   stairs — the builder's block") lives only on the
   board's materials page, a panel away from every dig.
3. **The spending verbs are undiscoverable from the dig.**
   Placing needs matCycle + place; buyback needs the
   board. Both are taught only by the board's own
   materials page (renderMaterials' placing row reads the
   live bindings). At the dig site — where the question
   "what is this for?" is actually asked — no surface
   names the next step.
4. **The table leg terminates in a list.** The Workshop
   is the loop's stated destination ("the bench is where
   carried material is worked"), and today the bench
   shows the pack and stops. Until recipes are ruled,
   the felt purpose of digging can only be carried by the
   place and buyback legs — which makes §2.1–2.3 the whole
   game: if those legs are not legible in play, digging
   reads as purposeless even though every system works.

## 3. What digging yields — the record, stated whole

Yield is per broken block, of the standing type
(chiselYield). The types and buyback rates are
MATERIAL_DEFS (economy.js:804–820) — 15 types, each with
its use line already written:

grass 2 · dirt 2 · stone 4 · wood 6 · leaf 1 · ash 3 ·
redrock 5 · basalt 5 · ember 12 · brick 8 · crystal 20 ·
vault 15 · sandstone 3 · moss 3 · shale 4 (flux each).

BEDROCK and DEEPSTONE refuse by name and never break —
they yield nothing, by design. SCAR is an override mark,
never a material. A shaped-but-unbroken block yields
nothing until its third stroke — that rule is §2.1's
subject, not a defect in the yield table.

## 4. The design — buildable NOW, no recipes ruling needed

Four changes, all on surfaces that exist. None invents a
system; each makes a shipped leg legible at its moment.

### 4.1 The shaping strokes name the road to yield

At tryChisel's existing popup sites (game3.js:6754ff):
the non-breaking popup gains the aimed material's name
and the yield at the road's end — the shape is "shaping
stone · 2 of 3 — one more breaks it into your pack". The
material name is already judged per cell at the dig site
(chiselYield / baseBlockAt are computed in the stroke
loop); the popup reads the stroke's judged type. The
breaking popup and the "broken through" effect are
untouched (F-GAME-71's cap is a separate item and this
design does not reopen it).

### 4.2 The break floater carries the running count

The yield floater (game3.js:6748) gains the pack's new
total for that type: "+1 stone — in your pack (×7)". The
count is materialCount(eco, block) after addMaterial —
already the pack's own truth. A player digging a trench
now watches a number grow, which is the loop's first
felt fact.

### 4.3 The first break teaches the whole loop, once

A one-time, just-in-time guide enrichment in the
HALL-APPROACH pattern (independent trigger, gates
nothing): the first time any block breaks into the pack,
Joy's line names the loop once, in the game's own words
and with the live key names (the keyName(BIND.*) idiom
renderMaterials already uses): what you broke is in your
pack; <place key> sets the chosen block in the world for
every fox; <matCycle key> chooses what you carry; the
board buys back what you cannot use, at the rates on its
materials page. Trigger: the first addMaterial success.
Persistence: the guide's own keeping (the saveGuide
idiom — completed steps stay completed; a resumed save
does not re-teach). Final wording is a build detail
inside this shape.

### 4.4 The bench reads as a work surface

renderCrafting's rows (game3.js:4325ff) gain, per held
material, the two fields the board's page already shows
for the same record: the use line and the buyback rate
("sells for N flux"). heldMaterials already returns them
(it spreads the MATERIAL_DEFS record — name, use, flux —
into every row); the panel simply doesn't print them.
No recipes are implied by this: the bench shows what you
carry AND what each thing is for, which is the truth of
the table today. The F-GAME-56 tune row and the panel's
open/close machinery are untouched.

### 4.5 What is deliberately NOT in this pass

- **No recipes.** Recipes remain Will's to rule (§5).
  Nothing in §4 requires, implies, or pre-shapes one.
- **No shelf-text change.** §6 gives the verdict and the
  flag; the copy is not touched here.
- **No new currency, no new sink.** Buyback flux already
  feeds the purse's road to credits; §4 spends nothing
  that does not exist.

## 5. What waits on Will

- **RECIPES — the named dependency.** What, if anything,
  the Workshop's tables make from carried materials is
  Will's ruling (WORKSHOP-DESIGN: "recipes are a ruling
  Will can give"). Until he rules, the carry → table leg
  is display-complete (§4.4) and craft-empty, and this
  design does not paper over that: the loop's felt
  purpose until then is place + buyback, made legible by
  §4.1–4.3.
- **The yield-behind-three-strokes rule itself.** §4.1
  makes the rule legible; whether a block should yield
  on fewer strokes (or shaping should yield a fraction)
  is a game-feel ruling this design does not make — it
  teaches the rule that exists.

## 6. The shelf text — verdict and flag

page3.html:964's claim, leg by leg against §1: carry —
true in code (addMaterial, the pack, the purse line).
Place — true (tryPlace, the shared record, "for every
fox, for good"). Buyback — true (renderMaterials' rates,
sellMaterial). **With §4 landed, the played experience
bears the claim out: the claim is not false, it is
unfelt** — each leg exists but is invisible at its
moment (§2), and §4 is precisely the making-visible.
This design therefore proposes NO copy change.

The flag, as required: changing shipped copy is a
ruling-adjacent act. If Will plays the §4 build and
digging still reads purposeless, the remaining gap is
the table leg (recipes, §5) — or his judgment that the
shelf overclaims until recipes exist, in which case the
copy change is his to direct, not this design's to make
quietly. Either way the sentence at page3.html:964 does
not move in this pass.

## 7. Hot files

- `game3.js` — tryChisel popup sites (6754ff: shaping
  popup gains material + road-to-yield; yield floater
  gains the running count at 6748); the first-break
  teaching (guide/JIT machinery beside the GUIDE block;
  trigger on first addMaterial success in tryChisel);
  renderCrafting rows (4325ff: use + rate per held
  material).
- `economy.js` — NO change expected: MATERIAL_DEFS,
  addMaterial, heldMaterials, sellMaterial already carry
  every field §4 reads. Named so the build does not go
  looking for work there.
- `world.js` — NO change expected: chiselYield and
  chiselBlock are the standing judges §4 reads.
- `page3.html` — NO change: the shelf text stands (§6);
  the crafting panel's markup already renders realmrow
  rows of the shape §4.4 extends.
- `test3.mjs` — pins: shaping popup names the judged
  material; floater count equals materialCount after the
  break; the teaching fires exactly once (first break,
  not the second; not re-fired from a resumed save);
  crafting rows carry use + rate for held materials and
  no row for unheld ones.
- Built artifacts regenerate via build3.py as usual.

## 8. The played-path check

Fresh profile, on the shipping build: take the chisel to
one stone block. Stroke one: the popup names stone and
the count ("1 of 3"). Stroke two: "2 of 3 — one more
breaks it into your pack". Stroke three: the block
breaks; the floater reads "+1 stone — in your pack
(×1)"; Joy's one-time loop line fires, naming the place
key, the choose key, and the board's buyback. The purse
shows "pack: stone ×1". Choose stone, place it: it
stands in the world, the pack empties; reload — it still
stands (the shared record). Dig three more stone, open
the board: the materials page shows stone ×3 at 4 flux;
sell 1 — "+4 flux", the purse moves. Dial 168, use a
crafting table: the panel lists the held stone with its
use line and its rate. Second session: the teaching does
not fire again. That closes the EE 1361 digging item as
far as the buildable-now loop reaches; the table leg
stays open on the recipes ruling, named in §5, not
smoothed over.

## 9. Open questions for Will — flagged, not decided here

1. **Recipes.** The ruling itself: what the Workshop's
   tables make from carried materials — or that they
   make nothing and the loop's purpose is place +
   buyback alone, stated as settled. The design's §4
   stands either way; the table leg's completion waits
   on this word.
2. **The shelf sentence.** Keep page3.html:964 exactly
   as shipped (this design's recommendation, on §6's
   verdict) — or soften it until recipes exist. His
   call; the copy does not move without it.
3. **Three strokes to yield.** §4.1 teaches the rule;
   if Will wants the yield itself earlier (a block
   yields on the second stroke, say), that is a feel
   ruling the build should receive before, not during,
   its pass — the teaching copy in §4.1/§4.3 is written
   against whichever number he rules.
