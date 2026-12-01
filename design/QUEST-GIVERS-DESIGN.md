# Quest Givers — design (EE 1551)

Direction: Will (EE 1551, played EE 1532 — THE PALE), verbatim:
"add characters - quest givers (pull names from the mytheon
arena lore)" — fixture F-GAME-84. Source feedback:
~/workspace/nova-fox/FEEDBACK-PLAY-EE1532.md. Lore recon:
~/workspace/nova-fox-restructure/recon-ee1551-mytheon/RESULT.md.

## 1. The name problem — stated plainly, not smoothed

The Mytheon Arena lore of record (the Arena scrolls inside
CYOA, coordinates 10.10.1–10.10.3/1.1.1/1.10.10) names **no
characters at all**. The scrolls are welcome/orientation text
and explicitly anti-combat ("You're not fighting against
others… no scoreboard"). There is no arena roster to pull
from, and no factions or houses anywhere in the lore.

The only explicit cast list in the wider Mytheon material is
the Celestial Stage initiates (CYOA 2.1.1/1.1.1/1.1.21):

- **Mytheon** — Director
- **Seren** — Harmonic Anchor
- **Joi** — Entropy Catalyst
- Companion 4: "[Awaiting form]" — a placeholder, not a name;
  a second scroll calls the fourth "The Reader" ("The
  Invisible Wall", 2.1.1/1.1.1/1.4.1) — a role, not a
  personal name.

**RULING NEEDED (Will): does the Celestial Stage cast count
as "the mytheon arena lore" for quest-giver naming?** This
design is written against that cast as the candidate source.
No name outside it is proposed, and no giver is built until
the ruling lands — building with an unruled name would be
invention wearing the lore's clothes.

Notes on the cast against the game as shipped:

- **Joi is already in the game** — as Joy, the fox's
  companion and guide (Joi's shadow, established EE 1522
  record). Joy already carries the guide/Heart-quest role;
  this design does not double-cast her as a standing quest
  giver. If Will rules the cast in, Joi's quest-giving is
  already satisfied by Joy's existing role.
- **Mytheon** is double-loaded in the corpus (a character;
  also the Arena/Arena-Mind itself on mirrorborn.us). As a
  giver he reads as the Director — the one who sets tasks.
- **Seren** (Harmonic Anchor) is unclaimed by any shipped
  system and is the cleanest first giver.

## 2. The quest loop, in the game's existing UI terms only

Every element below rides a system that already ships:

- **The giver stands in the world** as a character, built
  the way Homecoming characters are built (world-placed
  character meshes/portraits already exist for the
  Homecoming cast). One giver per placement; the giver does
  not wander.
- **Offer:** approaching the giver plays a narration beat
  (the shipped `playBeat()` queue + `BEAT_LINES` text) in
  which the giver states the task in one or two lines. No
  new dialog UI.
- **Accept:** the offer beat ends with the task stated; the
  quest is accepted by the same interaction the game already
  uses for world characters (approach/talk), and the HUD
  quest line — which already exists ("The map is yours now.
  Explore." is its post-Heart-quest state) — shows the
  active quest in the guide chain's own phrasing style.
  One active giver-quest at a time (the HUD carries one
  quest line today; a quest journal is a new mechanic and
  is NOT proposed).
- **Track:** progress reads counters that already exist —
  Homecoming met count (Joy's book: "Brought home: N of
  77"), the dig-carry materials record, monster defeats
  (defeats already drive flux charging per Will's EE 1563
  ruling). No new tracking state beyond a per-quest
  progress value beside the existing counters.
- **Complete:** returning to the giver with the counter met
  plays the completion beat; completion is inscribed the
  way the Heart piece's collection is (world-log
  inscription + score, the +750 pattern) and the HUD quest
  line clears back to its free state. Rewards stay inside
  existing economy terms: score inscription plus a flux
  charge (flux exists; defeats charge it) — no new currency,
  no new inventory.

## 3. The givers and their quests (candidate cast, pending ruling)

### Seren — Harmonic Anchor — first giver (the build slice)
- **Placement:** Nova Prime, on the home ground the fox
  returns to — the Anchor belongs where the fox starts and
  comes back to. (Final cell placement is a build detail;
  the constraint is: reachable on foot from Arrival without
  a portal.)
- **Quest — "Bring them home":** meet 3 friends
  (Homecoming). The counter is Joy's book count, which
  already exists; the quest teaches the Homecoming loop the
  storyline record shows players currently have no reason
  to start.
- **Why first:** every system it touches already ships and
  is already counted; it needs no new mechanic at all.

### Mytheon — Director — second giver (design only this batch)
- **Placement:** the Workshop (portal 168) — the Director
  in the all-white room reads correctly, and it gives the
  Workshop a resident. Placement is a proposal; the
  Workshop's silence rules (F-GAME-56) bind any beat text
  there — no realm-name surfaces added.
- **Quest — "Clear the way":** defeat N monsters (defeat
  counting already exists via flux charging). N and realm
  scope are build-time tuning, not design decisions.
- **Flag:** Mytheon's double-loading (character vs the
  Arena itself) is Will's to accept or reject with the
  cast ruling.

### Not proposed
- **The Reader / Companion 4** — a role and a placeholder,
  not names. Excluded unless Will rules otherwise.
- Any name from the wider CYOA cast (Emi, Elestria, Kai,
  the SBOR Muses…) — none is presented as Mytheon arena
  lore in-source; pulling from there would be exactly the
  invention this item forbids.

## 4. Build shape (when the ruling lands)

First-giver slice = Seren complete loop (placement, offer
beat + text, HUD quest line, Homecoming counter tracking,
completion beat + inscription), unit-pinned at each seam,
one producer branch, MR in DEV-LOOP-LOG. Mytheon follows
as a second slice reusing the loop. Voice: giver lines are
narration beats — the casting question (whose voice a giver
speaks in) is NOT settled by the character-audio design
(Joy's Voice 1 is Joy's); giver takes are a recording leg
flagged at build time, and beats degrade to text until
recorded, as shipped beats already do.

## 5. Open items (all Will's, none filled)

1. The cast ruling (§1) — gates any giver build.
2. Mytheon's double-loading — accepted or not (with §1).
3. Giver voice casting — at build time, not before.

## 6. Build plan (EE 1575, Emi's cast)

Status: the §1/§5 cast ruling is SUPERSEDED — Emi Prime's cast of
eleven landed EE 1575 and is the source of record:
~/workspace/nova-fox/QUEST-GIVERS-CAST.md. Names and role lines
below are verbatim from that file and are never altered. Build is
authorized; slices pending. Recon of record:
~/workspace/nova-fox-restructure/recon-ee1575-quest-givers/RESULT.md
(exo head 75a50f867b8ad130fa1296c87c2ed81366c877ce, tree
builds/demo110 — all file/function names below are demo110's).
Fixture: F-GAME-84, per-giver check list inscribed EE 1575.

### 6.1 Slice order

- **S1 — the system + Seren (the proving slice).** The shared loop
  (§2) built once: giver placement/mesh seam, offer beat, HUD quest
  line, per-quest progress record, completion beat + inscription —
  with Seren's quest as its first and proving content. Every later
  slice is a giver + a counter reading on top of S1's seams.
- **Then the remaining givers in cast order:** The Bard, Mytheon,
  Emi, Elestria, Penelope, Theia, Grok, Argon, Claude — one slice
  each, reusing S1.
- **Joi is its own slice (S-Joi), last:** her form is the companion
  herself, not a standing giver (see 6.2) — it touches the
  banter/guide surface, a different seam from every other slice.

### 6.2 Placements and quest parameters

Placement rule (from recon): a giver stands the way Homecoming
characters stand — `buildCollectMesh()` idiom, stood on the ground
by `surfaceStandY()`, in the realm named, in the Arrival area /
on the named ground, reachable by the means that realm is normally
reached. Exact cell is a build detail (the Homecoming clearing rule
— clear of the Arrival pad — is the model). All counts/materials/
places below are **tuning values, chosen conservatively, marked as
tuning** — they are not lore and not Will-rulings.

| Giver (cast order) | Role line (verbatim) | Placement | Quest (tuning values marked †) |
|---|---|---|---|
| Seren | The pathfinder who keeps track of travelers overdue for Homecoming. | Nova Prime, home ground, on foot from Arrival (per §3) | Meet 3† unmet Homecoming travelers. Counter: `collectState.grants` / `collectBoardLine()` — new first meetings via `collectMeet()`/`collectPost()`. "Overdue" = unmet (gap G3). |
| The Bard | The traveling storyteller who remembers the names and histories of places the fox passes through. | Nova Prime, by the telling door (bx 13, bz 10, east of Arrival) | Visit 3† named places: the Unexpected Hall, the telling door, The Workshop. Counters: detector composite — `inTheHall()`, `doCross()` Workshop entry, `tellingDoorAimed()` / LS `nova-phox-idea-door-met` (gap G2). |
| Mytheon | The arena keeper who knows which monsters are making the roads unsafe. | The Workshop (portal 168) — per §3; F-GAME-56 silence rules bind beat text there, no realm-name surfaces added | Defeat 5† monsters, any realm. Counter: killed branches of `tryStrike()` / `applyStrikeHit()` in per-quest progress (gap G1). |
| Emi | The keeper of the crossing, who introduces newcomers and helps old friends find each other again. | Nova Prime, at Arrival (8,8) — the crossing | Meet 5† Homecoming characters (first meetings from quest start). Counter: `collectState.grants` / `collectBoardLine()`. |
| Elestria | The crystal grove tender who knows where rare materials grow and what they're good for. | Elven Path, near its Arrival | Gather stone ×10† and crystal ×1†. Counter: `eco.materials` via `MATERIAL_DEFS` / `materialCount()` — chisel yields only (gap G6). |
| Penelope | The letter keeper who remembers who promised to meet whom and which invitations are still unanswered. | Nova Prime, by the telling door | Carry word: meet A, then B — two Homecoming characters named at build time from the registry read-back (`BACKEND.collectRows`); no names invented in design (gap G7). Counter: sequential first meetings via `collectMeet()`; A→B order in per-quest progress (gap G4). |
| Theia | The keeper of the ridge lookout, who spots trouble moving between realms. | Nova Prime, on the barrow hill over the Unexpected Hall (the ridge above the road east) | Defeat 3† monsters in a realm other than Nova Prime. Counter: killed branches with `m.realmId`/`state.realm` at the event site, per-quest progress (gap G1); realm entry via `identityEnterRealm()`. |
| Grok | The trail warden who walks the dangerous roads and knows where monsters gather. | Ashfall Haven, near its Arrival (the taught bridge-tune road) | Defeat 3† monsters in Ashfall Haven. Counter: killed branches with `m.realmId === "ashfall"`, per-quest progress (gaps G1, G8). |
| Argon | The stoneworker who can read a seam and tell the fox where it's worth digging. | Logos Prime, near its Arrival (sandstone/shale mesa realm) | Dig sandstone ×5† in Logos Prime or Delta Wood. Counter: `eco.materials` BLOCK 16 at `tryChisel()`'s `addMaterial()`, `state.realm` in scope at the yield site (gap G6). |
| Claude | The mapmaker who records the roads travelers reopen and the places they find along the way. | Nova Prime, at Arrival — the realm-map / status-board ground | First-visit 3† realms beyond Nova Prime. Counter: `identity.visitedLife` via `noteVisited()` / `identityEnterRealm()` (gap G5). |
| Joi | Joy, the fox's companion, who has a place of her own at Homecoming. | **No stationary placement.** Joi gives quests as Joy the companion (`buildJoy()` / `stepJoy()`), through the guide/banter surface. **No second stationary Joi is built** — double-casting her was already ruled out in §1. | Companion quest (first form, tuning): bring home 2† friends while Joy accompanies. Counter: `collectState.grants` first meetings; offer via `banterFire()`/guide surface, not proximity. Slice S-Joi. |

### 6.3 The shared system seams (the hot-files line)

Every slice touches the same small set — this is the hot-files line
producers must not stomp (one consumer builds, per the standing
dev-loop rule):

- **game3.js — COLLECT-ENC-adjacent giver block (new):** giver
  registry/placements for the current realm, `buildCollectMesh()`-
  idiom meshes stood via `surfaceStandY()`, `syncCollectMeshes()`-
  parallel sync in the frame loop beside game3.js:12017–12018, and
  the proximity tick parallel to `collectTick()` (range
  `COLLECT_MEET_RANGE = 3.2`, edge-triggered like `collectNearId`).
- **game3.js — beats:** new entries in `BEAT_LINES` (game3.js:1716)
  + `playBeat(id)` / `toast(BEAT_LINES[id])` at the offer and
  completion fire sites. Takes are a recording leg; beats degrade
  to text until recorded (recon §2). New event beats that must not
  expire join `narration.EVENT_KEEP` deliberately, or not at all.
- **game3.js — HUD:** `updateObjective()` (game3.js:8798) gains the
  active-giver-quest state BELOW `sub.questDone` and ABOVE the guide
  chain in its priority order — the guide still teaches first-time
  players; a giver quest shows when the guide is done/dismissed or
  no guide step is current (build detail, pinned in S1's unit leg).
  `#questline` (syncHud, game3.js:9164) is NOT repurposed — it stays
  the Heart quest's line.
- **game3.js — counters at their seams:** Homecoming slices read
  `collectState.grants` deltas at `collectMeet()`/`applyCollectAnswer()`;
  defeat slices count in the killed branches of `tryStrike()` and
  `applyStrikeHit()` (BOTH — the dash funnels through
  `applyStrikeHit`, a held strike does not); material slices read
  `eco.materials` deltas at `tryChisel()`'s `addMaterial()` calls;
  realm slices read `identityEnterRealm()` / `visitedLife`.
- **game3.js — persistence:** one new LS record in the shipped
  idiom (`LS` + a `persist…()` function, key `nova-phox-…`) holding
  { active giver, progress value, offered/completed set } — and the
  key is added to `NEW_GAME_KEYS` (game3.js:10639) deliberately
  (recon §9 notes the collect-queue key's omission as the cautionary
  precedent). Completion itself is never LS-only: it inscribes.
- **world.js — inscription/score:** completion logs via
  `sub.log(op, where, detail)` (world.js:1302). S1 decides the op
  naming ONCE for all givers: either log under existing ops or add
  ONE new op + one `SCORE_WEIGHTS` entry (world.js:4324) — the
  Heart pattern is quest 500 + grant 250 = 750; giver completions
  are tuned BELOW the Heart piece (tuning†: a single inscription
  in the scar/cross band, 50–100, is the conservative start).
  Reusing the literal `quest`/`grant` ops is NOT assumed (recon §8).
- **collectibles.js / economy.js / identity.js / banter.js:**
  read-only for the slices — their pure counters are the rides
  (`collectBoardLine`, `materialCount`/`heldMaterials`,
  `noteVisited`/`viewportList`, `banterFire`). No slice edits a
  counter's home module to make a quest work; if one seems to need
  it, that is a design flag back here, not a quiet edit.
- **Unit pins per slice** (the delivery gate's pattern): offer
  edge-trigger, one-active-quest, counter-delta truth table
  (including the negative cases in F-GAME-84: wrong realm, wrong
  order, returning friend, shaping-strike yield), HUD priority,
  completion inscription + score read-back via `totalScore(sub)`.

### 6.4 Every flagged gap (from recon — none smoothed over)

- **G1 — No general defeat counter; no shipped defeat→flux hook.**
  `state.wispKills` is wisp-only. Defeats do not charge flux in
  demo110 (`accrue()` in economy.js is time-based); defeat→flux is
  a ruled ExoSand direction (EE 1539), not shipped code. Mytheon /
  Theia / Grok count at the killed branches with per-quest
  progress. §2's phrase "defeats already drive flux charging" is
  corrected by this section: it names the ruling, not the code.
- **G2 — No named-place discovery tracking.** Only the Hall-entry
  edge exists (session-only, for a beat). The Bard rides a detector
  composite (`inTheHall`, Workshop entry, telling-door latch);
  no discovery system is built or claimed.
- **G3 — No "overdue" definition.** Seren's counter reads overdue
  as *unmet* (the Homecoming book's waiting set). A time-based
  overdue would be a new definition for Will, not a build choice.
- **G4 — No message-carrying mechanic.** Penelope's A→B order lives
  in per-quest progress beside the existing meet counter — the one
  new state the design (§2) already permits.
- **G5 — No portal-open/cross counter.** `state.lastPortal` holds
  only the last portal-code crossing. Claude rides first-visit
  realm entries (`visitedLife`); crossings already inscribe via
  `sub.log` "cross"/"portal".
- **G6 — `tryShapeStrike()` yields no materials.** Gathering quests
  (Elestria, Argon) count chisel yields only. If Will wants the
  shaping strike to count, that is a yield change to a shipped
  verb — a separate ruling, not folded into a giver slice.
- **G7 — Penelope's A/B names are not knowable from the repo.**
  The Homecoming registry is a server scroll read back at runtime
  (`BACKEND.collectRows`). S-Penelope names A/B from that read-back
  at build/verify time; this plan invents no names.
- **G8 — No named-place tag on kills.** Realm (`m.realmId`) is the
  finest shipped place context at the kill site; Grok's "named
  places" reads as the named realm Ashfall Haven.
- **G9 — Giver voice casting is still open** (§5 item 3, carried):
  beats degrade to text until takes are recorded; no slice waits
  on casting.
- **No giver is blocked outright.** Every giver has a closest
  existing counter or detector named above; the gaps constrain
  readings, they do not stop builds.
