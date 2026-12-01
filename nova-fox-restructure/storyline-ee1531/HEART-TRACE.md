# Nova Fox — HEART TRACE: the first Nova Heart piece, in the SHIPPED game

- **Trace stamp:** EE 1531 (task epoch; final hub read-back clock read EE 1532).
  EE = floor((unix − 1795327200)/420)+1.
- **Question traced (Will, EE 1522 playtest, recorded in
  `~/workspace/nova-fox/FEEDBACK-PLAY-EE1522.md:196-197`):**
  > "once I collect the first piece of nova heart, what am I supposed to do next?"
- **Method:** read-only, hub-side on aletheia-core (`~/nf-repo`, wbic16/nova-fox@exo).
  No file in the shipped tree was edited. Evidence class: **read-back** (source
  lines quoted below, hashes re-verified this trace).
- **Answer in one line:** The shipped game contains exactly **one** Nova Heart
  piece, **one** hall, and **one** quest flag. The only place that names a next
  step is Joy's final guide panel — *"Return to Home Base and help rebuild Nova
  Prime! Press M to view available realms."* — and that step is **not
  implemented as a mechanic**: there is no Bundle object, no rebuild action at
  Home Base, no second piece, no new beacon, and the HUD objective that replaces
  the quest objective says only *"The map is yours now. Explore."*

---

## 0. Which tree is "the shipped game" (EE 1522)

From `~/workspace/nova-fox-restructure/DEV-LOOP-LOG.md`, EE 1522 entry
(lines 22768–22776):

- THE REACH shipped at EE 1522 as tree **`builds/demo98`**, stamp commit
  **`bd6e4471250c2527cd42304d9e3e07a67adad1`** ("demo98: stamp NF_SHIP_EE:1522"),
  staged to awsbox and installed into the webroot by Will during the
  EE 1528–1529 window (DEV-LOOP-LOG line 22844). That is the build Will played.
- The later `builds/demo99` tree (THE PALE, commit `e334234…`) is a producer
  tree carrying the *unstamped* token `NF_SHIP_EE:1522` (DEV-LOOP-LOG
  EE 1525–1528); it was **not** the EE 1522 ship. All line numbers below are
  from `builds/demo98` at the stamp commit.
- Read-back verification this trace: `builds/demo98/index.html` sha256
  `54981ed8e79da75bb2836e5d789a3693d67cf9562e65227120289660fff916d9` —
  identical in the working tree and in `git show bd6e447:builds/demo98/index.html`;
  exactly 1× valued `NF_SHIP_EE:1522`. `game3.js` sha256
  `50e9e4950cf1c6138d9cd10fac79e567c6f2b15c479ead82a31d3afba4701702` both ways.

All paths below are relative to `builds/demo98/` unless stated otherwise.

---

## 1. The first piece: where it is, what collects it, the exact code path

### 1.1 It is not a boss drop and not a pickup item — it is a place: the Deep Stone

- The piece **is** the Deep Stone block in the Unexpected Hall.
  `game3.js:3782-3783` (comment on the tile drawing):
  > "EE 1037 (item 1): the Deep Stone IS a piece of the Nova Heart, and its faces now say so"
- `game3.js:3612-3624` (the Heart drawing): the Heart is drawn once, as braided
  light, and "every surface that shows the Heart (the Deep Stone's tile, the
  heart floating at the stone, the Shadow's chest) draws from this one canvas".
- `game3.js:4937-4951` (`buildStoneHeart`): a sprite of that drawing floats over
  the stone at `DUNGEON.deepStone + (0.5, +1.7, +0.5)`, scale 1.15.
- There is **no drop table entry, no item kind, and no pickup call** for a heart
  piece anywhere in `world.js` / `game3.js` / `collectibles.js` (full-text sweep
  for `nova heart|novaHeart|heartPiece|heart piece` returns only the narration
  lines, the Deep Stone comments, and `speedrun.js` — see §3.3). The Hall boss
  does **not** drop it.

### 1.2 Location

`world.js:341-353`:

```js
// ---------- the quest (Nova Prime): the Deep Stone ----------------------
// A generated dungeon pocket inside scroll (0,0) of Nova Prime:
// a hall under the hill, a glowing deep stone at its far end, and a
// guardian the subspace keeps there.
export const DUNGEON = {
  realm: "nova",
  x0: 40, x1: 63, z0: 26, z1: 45, // footprint (blocks, inclusive)
  floorY: 4, ceilY: 10,
  shaftX: 44, shaftZ: 30,        // entrance shaft (3x3), from the surface down
  deepStone: { x: 60, y: 6, z: 35 }, // the goal block (on a pedestal)
  guardianCell: { gx: 27, gy: 19 },
};
```

- The stone block itself is generated at that cell on a pedestal:
  `world.js:3958-3962` — at `(deepStone.x, deepStone.z)`, `y = deepStone.y - 1`
  is `BLOCK.STONE`, `y = deepStone.y` is `BLOCK.DEEPSTONE`.
- The guardian ("the Shadow" / "THE KEEPER OF THE DEEP ROOM",
  `game3.js:4862`) is spawned for this hall at `world.js:1374-1376`
  (Nova scroll 0,0 only).

### 1.3 What the player does: walk into the near-box. No button, no boss-kill gate

`world.js:2867-2883` — the entire collection mechanism:

```js
// Returns true exactly once: the moment the player first reaches
// the deep stone. The prize is an inscription — a hat, granted in
// the log, worn in the view.
checkQuest(bx, by, bz) {
  if (this.questDone) return false;
  const d = DUNGEON.deepStone;
  const near =
    Math.abs(bx - d.x) <= 2 && Math.abs(bz - d.z) <= 2 && Math.abs(by - d.y) <= 3;
  if (!near) return false;
  this.questDone = true;
  this.hatGranted = true;
  this.log("quest", "the Deep Stone",
    "the deep stone is reached — the chart itself bows");
  this.log("grant", "the Deep Stone",
    "a hat is granted, and written down: it stays");
  return true;
}
```

- Proximity only: |Δx| ≤ 2, |Δz| ≤ 2, |Δy| ≤ 3 from (60, 6, 35).
- **The guardian's death is not a condition.** `checkQuest` reads nothing about
  the guardian; a fox that reaches the near-box with the guardian alive collects
  the piece. Beating the Hall boss first is the *played* route (and the route
  the lines are written for), not a code gate.
- Unit pin, `test3.mjs:821-833`: "quest not done from afar" /
  "reaching the deep stone completes the quest" / "hat granted, once" /
  "grant is in the inscription log".

### 1.4 The caller — per-frame, in `animate()`

`game3.js:11915-11943`:

```js
// The quest: reaching the stone is checked against the subspace.
if (!sub.questDone) {
  ...
  if (sub.checkQuest(bx, Math.floor(state.pos.y), bz) ||
      sub.checkQuest(bx, Math.floor(state.pos.y + state.gravDir * PHEIGHT), bz)) {
    playBeat("BEAT-quest");
    banterFire({ type: "quest", hallTimeMs: ... });
    sfx.chime();
    sfx.melody([1, 4, 9, 11, 9], { gap: 130 }); // v5: the quest fanfare (#13)
    flashPortal();
    toast(BEAT_LINES["BEAT-quest"], 9000);
    guideNotify("quest");
    syncHud();
    syncReadout();
  }
}
```

Reach is judged at **either end of the body's span** (feet row, or feet row +
gravity × height) — comment at `game3.js:11926-11930`.

---

## 2. What fires on collection — every beat, verbatim

In firing order at the collection frame (`game3.js:11931-11942`, plus the
state change inside `checkQuest`):

| # | Effect | Evidence | Verbatim / detail |
|---|--------|----------|-------------------|
| 1 | Quest state flips | `world.js:2876-2877` | `questDone = true; hatGranted = true;` (initialised `false` at `world.js:1255-1256`). Exactly once — later calls return `false`. |
| 2 | Inscription log (WAL) gains 2 segments | `world.js:2878-2881`, log fn `world.js:1280-1282` | op `quest` @ "the Deep Stone" — "the deep stone is reached — the chart itself bows"; op `grant` @ "the Deep Stone" — "a hat is granted, and written down: it stays" |
| 3 | Score +750 | `world.js:4280-4283` (`SCORE_WEIGHTS`: quest 500, grant 250), pinned `test3.mjs:906-909` ("quest + grant score 750") | Derived from the two WAL segments by `computeScore` (`world.js:4284-4298`). |
| 4 | Joy event beat **BEAT-quest** (voice) | `game3.js:11933`; line at `game3.js:1703`; script at `NARRATION.md:113-114` | **"This ... is the (gasp) Nova Heart, Fox! You've earned this - take the hat. It's yours, for good!"** |
| 5 | Toast (same line, 9 s) | `game3.js:11939`; `toast()` at `game3.js:191-197` writes the `#comms` element | Same verbatim text as #4. This is the **only popup at collection time**. It names the hat; it names **no next step**. |
| 6 | Joy ambient banter (one of two, by hall time) | `game3.js:11934-11935` → `banter.js:497-502` → lines `banter.js:117-118` | hallTime < 60 s: **"A piece of the Heart. Smaller than the sound it made."** (n=87) · hallTime ≥ 60 s: **"That whole enormous hall, and the bit we came for fits right there."** (n=88). Neither names a next step. |
| 7 | Sound | `game3.js:11936-11937` | `sfx.chime()` + fanfare melody `[1, 4, 9, 11, 9]`, gap 130. |
| 8 | Screen flash | `game3.js:11938`, `flashPortal()` at `game3.js:7934-7942` | White flash fading over 0.9 s. No text. |
| 9 | Guide notification | `game3.js:11940` → `guideNotify` at `game3.js:8639-8644` | Advances the guide **only if the current guide step's `until()` is true** — i.e. only if the player is standing on the `quest` step at that moment. See §4(b). |
| 10 | HUD refresh | `game3.js:11941-11942` | `syncHud()` + `syncReadout()` — consequences in §4(a). |
| 11 | The hat appears | `world.js:2877` → portrait `game3.js:8757-8763`; HUD brim `game3.js:8957` (`#hatbrim` display block iff `hatGranted`); ladder rung, below | A blue hat (brim + crown + band) is drawn on the fox's portrait from now on. |
| 12 | Ladder/economy record (on the next eco tick) | `game3.js:12123-12129` | If `sub.hatGranted`, `grantRung(eco, "deep-stone-hat", …)` + `persistEco()`, and the note **"the Deep Stone Hat is written on your ladder — granted, and it stays."** The hat also cannot be bought: `game3.js:9416` — "the Deep Stone Hat is granted by the quest, not sold." |
| 13 | Heart sprite at the stone dims | `game3.js:4952-4959` (`stepStoneHeart`) | `claimed = sub.questDone` → opacity 0.22 (from ~0.78–1.0 pulsing), scale 1.15 → 0.8. Comment, `game3.js:4940-4941`: "Claimed, it dims to an ember: the piece is taken, the place remembers." |
| 14 | Hall beacon + waypoint switch **off** | `game3.js:5343-5355` (`stepWaypoint`) | `show = state.realm === "nova" && !sub.questDone && !playerInHall()` — post-collection the golden pillar over the Hall shaft and the on-screen waypoint diamond are hidden. **Nothing replaces them** (no beacon to Home Base, Arrival, or any next place). |
| 15 | Speedrun finish (if armed) | `speedrun.js:16-19, 39, 54-56` | The Deep Stone near-box is also the speedrun finish line; `questDone` "never un-fires". |

### 2.1 The beat just before it — the boss kill (separate event, separate line)

If the guardian is killed first (Will's played route), the kill path
(`game3.js:6459-6477`, mirrored at `game3.js:6596-6612`) fires
**BEAT-guardian-kill** — voice + toast, line at `game3.js:1706`,
script at `NARRATION.md:137-138`:

> "(Winds of Change) The ... shadow is ... gone, Fox! You've done it! The hall is quiet, Nova Prime calls to you. Another piece of Nova Heart is near."

Note what this line actually points at: the piece that is "near" is **this same
first piece**, steps away in the same hall. It is a pre-collection pointer, not
a post-collection direction — after the piece is collected, no line re-aims it.

### 2.2 Save-record change — precisely what is and is not persisted

- **In-session (Subspace):** `questDone`, `hatGranted` (booleans), and the two
  WAL segments above. The exported world file's inscription log carries them:
  `world.js:4508-4515` writes the header line
  "Quest done: yes · Deep Stone Hat granted: yes" followed by every WAL segment.
- **Persisted across loads:** the **hat**, via the economy ladder
  (`nova-phox-economy`, `persistEco()`, `game3.js:12126-12128`) — the rung
  `deep-stone-hat` stays in the save.
- **Guide position** is persisted (`nova-phox-guide`, `saveGuide()`,
  `game3.js:8601-8606`) — so a completed guide stays completed.
- **Not persisted as its own record:** there is **no localStorage key and no
  server scroll for `questDone` itself** (full sweep of `questDone` references:
  `world.js` ×4, `game3.js` ×7, tests/probes only). The quest flag lives in the
  live Subspace of the session; the durable residue of collection is the WAL
  segments (in an exported/shared world) and the hat rung (in the local save).
- **Homecoming collection state is untouched:** `checkQuest` writes nothing to
  `collectState` / `collectState.grants` (`collectibles.js`, `game3.js:2770`).

---

## 3. The designed next step after piece one

### 3.1 What the design/script layer intends

The design intent lives in the narration script — Will's final reviewed script,
shipped in the tree as `NARRATION.md`, and in the guide data built from it:

1. **Pieces exist across the multiverse, in halls generally.**
   `NARRATION.md:32-38`:
   > "the Deep Stone is a piece of Nova Prime's Heart — the Nova Heart, which exists in pieces strewn across the multiverse; … collecting a piece unlocks a Bundle, and pieces are returned to Home Base to rebuild Nova Prime."
2. **The pattern taught to the player before collection** (guide step `quest`,
   = beat N-08), `game3.js:8520-8524`, script `NARRATION.md:72-73`:
   > "East of Home Base, where you woke up, rises the Unexpected Hall. Deep inside lies a piece of Nova Prime's Heart. Whenever you find a hall, you should explore it to collect another piece of the planet's heart. The journey will be dangerous, but Nova Prime will reward you every time."
   - hint: "East, to the Unexpected Hall. Reach the Deep Stone."
3. **The stated next step after a piece** (guide step `done`, = beat N-09),
   `game3.js:8526-8532`, script `NARRATION.md:75-76`:
   > "Good, Fox: you've found another piece of Nova Heart. You've unlocked a Bundle. Return to Home Base and help rebuild Nova Prime! Press M to view available realms."
   - button: "Explore" (clicking it ends the guide: `game3.js:11604-11611`).
   - Pressing M opens the map of realms / portal panel (`game3.js:11433`,
     `renderRealms` at `game3.js:10307-10321`): the ten portals in rainbow
     order plus Nova, every realm "open", each row reading "you are here" or
     "bring up its portal". It names **no target realm, no hall, no piece**.

So the *designed* loop, as written, is: **collect a piece → return to Home Base
(Arrival, Nova Prime) to rebuild Nova Prime → press M, travel, find the next
hall, collect the next piece.**

### 3.2 What the design docs under `~/workspace/nova-fox/` add

- `~/workspace/nova-fox/SCRIPT-INSCRIPTION-REPORT.md:35-37` restates the same
  world facts (Deep Stone → a piece of the Nova Heart "in pieces across the
  multiverse"; guardian → the Shadow).
- `~/workspace/nova-fox/HEART-AND-EXO-DREAMS.md:137-138` designs the *look* of
  later pieces ("Heart pieces across the multiverse … each realm tinting the rim
  by its ROYGBIV colour while the gold core stays constant") — a rendering
  treatment for pieces that, in the shipped code, do not exist yet (§3.3).
- `~/workspace/nova-fox/integration/NARRATION.md` is the same script as the
  shipped `NARRATION.md` (same N-08 / N-09 / BEAT lines at the same numbers).
- No design doc names a specific second hall, a specific next realm, a route,
  a portal code, or a rebuild interaction at Home Base. The next step in every
  design source is the generic loop of §3.1, never a located piece two.

### 3.3 What the shipped code actually contains beyond piece one: nothing

- **One DUNGEON, one realm:** `DUNGEON.realm = "nova"` (`world.js:347`), and
  every hall-generation / hall-route path is gated on that one realm
  (e.g. `world.js:3295` "if (realmId !== DUNGEON.realm) return null";
  `world.js:3735`, `3813`, `3950-3968`). No other realm generates a hall or a
  Deep Stone.
- **One quest flag:** the only heart/quest state in the game is the single
  boolean pair `questDone` / `hatGranted`. There is no piece counter, no
  piece list, no per-realm quest.
- **No "Bundle":** a full sweep for `bundle` in the shipped tree returns only
  `NARRATION.md:37`, `NARRATION.md:76`, and `game3.js:8529` — the line itself.
  No Bundle object, inventory entry, unlock flag, or UI exists.
- **No "rebuild Nova Prime":** a sweep for `rebuild` in game code returns only
  chunk/mesh rebuilding and scroll rebuilding. Returning to Arrival/Home Base
  after the quest triggers no rebuild interaction, no deposit, no new beat
  (the home-crossing beat BEAT-cross-nova, `game3.js:1696` — "Nova Prime! Home
  Base and safety. The monsters cannot find you here." — fires on *crossing
  into* Nova from another realm, quest or no quest, and says nothing about the
  piece).

**Designed next step, stated exactly:** return to Home Base and help rebuild
Nova Prime, then (M / realms panel) travel on and find another hall with
another piece. **Implemented next step:** none of those three verbs —
return/rebuild, bundle, next piece — has a mechanic behind it in the shipped
build. The game after piece one is open exploration (see §4(a)).

---

## 4. THE SURFACING VERDICT — surface by surface, post-collection

### (a) Quest surface / HUD objective text — **NO** (it closes the quest; it does not name a next step)

Three distinct HUD/status texts flip on `syncHud()` at collection:

- **Objective line** — `updateObjective()`, `game3.js:8645-8649`:
  ```js
  if (sub.questDone) {
    el.textContent = "The map is yours now. Explore.";
    return;
  }
  ```
  Post-collection it reads, verbatim: **"The map is yours now. Explore."**
  (Before collection, on the quest step: "Objective: the Deep Stone, east of
  Arrival", `game3.js:8665`.) This branch runs **before** the guide-step text,
  so even while the `done` guide panel is up, the objective line does not carry
  the return-home instruction.
- **Quest line (HUD)** — `game3.js:9011-9013`:
  > "The Deep Stone — reached. The hat is yours."
- **Status/board line** — `statusBoardText()`, `game3.js:9071-9073`:
  > "Quest — the Deep Stone is reached: quest done."
  (followed only by the unrelated Homecoming character count, if any, and the
  X-factor line — `collectBoardLineNow()` / `xCopyLineNow()`).

All three are *completion* statements. None says return home, rebuild, press M,
or find another piece.

### (b) Joy's lines at or after collection — **PARTIAL / CONDITIONAL** (one line names the next step; it is not fired by the collection code, and it can be missed entirely)

- **Fired by collection itself:** BEAT-quest (voice + toast, §2 #4/#5) —
  "…take the hat. It's yours, for good!" — **no next step**. Banter n=87/88
  (§2 #6) — **no next step**.
- **The one line that names the next step** is the guide's final step,
  `done` / N-09 (`game3.js:8528-8529`, quoted in full in §3.1):
  > "Good, Fox: you've found another piece of Nova Heart. You've unlocked a Bundle. Return to Home Base and help rebuild Nova Prime! Press M to view available realms."
  It is rendered as guide **panel text** and spoken as beat N-09
  (`GUIDE_BEATS.done = "N-09"`, `game3.js:1682`; `renderGuide` plays the step's
  beat and writes its lines, `game3.js:8571-8584`).
- **Why it is conditional, in code:**
  1. Collection calls `guideNotify("quest")` (`game3.js:11940`), and
     `guideNotify` advances **only the current step, only if its `until()`
     is already true** (`game3.js:8639-8644`). The `quest` step's `until` is
     `() => sub.questDone` (`game3.js:8523`). So the `done` panel surfaces at
     the collection moment **only if the guide is sitting on the `quest` step**
     when the stone is reached.
  2. If the fox reached the stone while the guide was on an earlier step
     (the `quest` step itself is just-in-time gated on `state.gestureUsed`,
     `game3.js:8518-8519`), nothing surfaces at collection; the chain advances
     step-by-step later as each earlier `until()` is satisfied (frame-loop
     poll, `game3.js:11957-11959`), and the `done` panel appears only when the
     chain finally walks through `quest`.
  3. If the player dismissed the guide (guide-dismiss sets
     `state.guideDone = true`, `game3.js:11612-11619`), `renderGuide` hides the
     panel outright (`game3.js:8541-8544`) and the N-09 line **never surfaces
     at all** — while the objective line still flips to "The map is yours now.
     Explore."
- Even when it does surface, its two concrete claims are unbacked (§3.3):
  there is no Bundle to have unlocked, and no rebuild to perform at Home Base.
  Its one actionable instruction, "Press M to view available realms", opens a
  portal panel that lists all realms with no target (§3.1.3).

### (c) The Homecoming book — **NO** (it is not about Heart pieces at all)

- The Homecoming book (Esc menu) is the **collectible-characters** book:
  `collectibles.js:249-281` (`collectBookLines`) and `game3.js:2976-2999`
  (`renderCollectBook`). Per realm it lists characters who "came home at EE …",
  who are "met, coming home", or a count of how many "wait in" the realm.
- It contains **no Heart-piece entry of any kind**: no Deep Stone line, no
  piece count, no quest record (full sweep: `collectibles.js` never references
  `questDone`, the Deep Stone, or the Nova Heart). Collection of the piece
  changes nothing in the book (§2.2).
- Its fallback line, when the registry has not answered, is verbatim
  (`game3.js:2990-2991`): "The book waits for the shared chart to answer — meetings on this machine are kept. "
- The similarly-named status count, "Brought home: N of T"
  (`collectibles.js:245-248`), likewise counts characters, not pieces.

### (d) Beacon / waypoint system — **NO** (the only beacon in the game turns OFF at collection; nothing points anywhere next)

- The game's one beacon/waypoint is the Hall beacon: golden pillar + turning
  gem over the Hall entrance shaft (44, 30) and the on-screen diamond with
  distance (`game3.js:5317-5355`, design comment at `game3.js:5317-5320`).
- Its visibility condition is `state.realm === "nova" && !sub.questDone &&
  !playerInHall()` (`game3.js:5345`). The moment `questDone` flips, the pillar
  is hidden and the waypoint element is display:none'd (`game3.js:5354-5355`).
- There is **no second waypoint target anywhere in the system** — no beacon to
  Arrival/Home Base, no beacon to a next realm or hall, in `stepWaypoint` or
  elsewhere. Post-collection the player has *less* directional guidance than
  before collection, by design of the flag: the guidance system's only job was
  getting the fox to piece one.

### (e) Any popup at collection time — **NO next step in it** (one popup exists; it is about the hat)

- The sole popup is the toast at `game3.js:11939` (9 s, `#comms` element):
  > "This ... is the (gasp) Nova Heart, Fox! You've earned this - take the hat. It's yours, for good!"
- Plus a textless white flash (`flashPortal`, §2 #8) and the fanfare.
- No other toast, modal, or panel is triggered by the collection code path.
  (The `done` guide panel in §4(b) is a guide-chain surface, not a collection
  popup, and is conditional as documented there.)

### Verdict summary

| Surface | Tells the player the next step after piece one? | What it actually shows post-collection |
|---|---|---|
| (a) HUD objective / quest line / status line | **No** | "The map is yours now. Explore." / "The Deep Stone — reached. The hat is yours." / "Quest — the Deep Stone is reached: quest done." |
| (b) Joy's lines | **Conditional — the only yes, and a fragile one** | At collection: BEAT-quest (hat only). The return-home line (N-09) surfaces only if the guide chain is on / reaches the `quest` step and was not dismissed. |
| (c) Homecoming book | **No** | Unchanged; it tracks collectible characters, never Heart pieces. |
| (d) Beacon / waypoint | **No** | The Hall beacon and waypoint switch off; no replacement target exists. |
| (e) Popup at collection | **No** | One 9-second toast about the hat; no direction. |

---

## 5. THE GAP — named precisely (finding only; no fix made, no code changed)

**The next step after piece one is implicit/unsurfaced in the shipped game.**

- **The designed instruction exists in exactly one place** — the guide's final
  panel (N-09, `game3.js:8528-8529`): return to Home Base, help rebuild Nova
  Prime, press M to view realms. Every other surface that the collection
  actually touches either celebrates completion (toast, HUD quest line, status
  line), removes guidance (beacon/waypoint off), or is unrelated (Homecoming
  book).
- **The surface that should carry it at the moment of collection is the
  collection toast / objective pair** — the two surfaces the collection code
  itself updates (`game3.js:11939` toast; `updateObjective`,
  `game3.js:8647-8649`). What they currently show instead:
  - Toast: the hat line — "…take the hat. It's yours, for good!"
  - Objective: "The map is yours now. Explore."
  Neither carries the return-home / rebuild / realms instruction, so a player
  who is not standing on the guide's `quest` step at the collection frame —
  or who dismissed the guide — is told, in effect, that the storyline is
  *finished*, at the exact moment the design intends it to *continue*.
- **The deeper gap underneath the surfacing gap:** even the one line that does
  name the next step promises mechanics the shipped build does not contain —
  no Bundle is unlocked (no Bundle exists in code), no rebuild interaction
  exists at Home Base, and no second piece / second hall exists in any realm
  (§3.3). So the honest answer to Will's question, from the shipped code, is:

  > After piece one, the game intends you to go back to Home Base (Arrival,
  > Nova Prime) and explore onward via the realms map (M) — but it only says
  > so in Joy's final guide panel, under the conditions in §4(b); there is
  > nothing to do at Home Base when you get there, and there is no second
  > piece to find yet. What the game guarantees you keep is the hat, the
  > +750 score, and the inscription — "written down: it stays."

---

## Appendix — evidence index

- Shipped-tree identification: DEV-LOOP-LOG EE 1522 (lines 22768–22776);
  demo98 index.html sha256 `54981ed8…16d9` read back hub-side this trace.
- Piece/place: `world.js:341-353, 3958-3962`; `game3.js:3612-3624, 3782-3783, 4937-4959`.
- Collection: `world.js:2867-2883`; caller `game3.js:11915-11945`; pin `test3.mjs:821-833`.
- Boss kill beat: `game3.js:1706, 6459-6477`; script `NARRATION.md:137-138`.
- Collection beats: `game3.js:1703` (BEAT-quest), `banter.js:497-502, 117-118`;
  script `NARRATION.md:32-38, 72-76, 113-114`.
- Guide: steps `game3.js:8516-8533`; beats map `game3.js:1679-1683`;
  advance/notify `game3.js:8615-8644`; render `game3.js:8538-8594`;
  button/dismiss `game3.js:11604-11619`; persistence `game3.js:8601-8614`.
- HUD surfaces: `game3.js:8645-8667` (objective), `9011-9013` (quest line),
  `9059-9073` (status line).
- Beacon: `game3.js:5317-5360`.
- Homecoming book: `collectibles.js:241-281`; `game3.js:2752-2765, 2976-2999`.
- Realms panel (M): `game3.js:10304-10327, 11433`.
- Save/score: `world.js:1280-1282, 4280-4298, 4508-4515`;
  `game3.js:12123-12129`; score pin `test3.mjs:906-909`.
- Absences (Bundle / rebuild / second piece): full-text sweeps over
  `builds/demo98/*.js` for `bundle`, `rebuild`, `nova heart|heartPiece` —
  results as quoted in §3.3; single-DUNGEON gating at `world.js:3295, 3735, 3813`.
