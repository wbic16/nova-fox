# Nova Fox — the storyline, compiled from the record

**Compiled EE 1531** (2026-11-29, clock formula EE = floor((unix − 1795327200)/420)+1).
Read-only compilation: design docs under `~/workspace/nova-fox/` and
`~/workspace/nova-fox-restructure/`, the shipped game text read hub-side on
aletheia-core (`~/nf-repo`, wbic16/nova-fox@exo), and
`~/workspace/nova-fox-restructure/ACCEPTANCE-FIXTURES.md`.

**Which tree is "shipped."** The latest ship is **EE 1522**: `builds/demo98`,
stamped `NF_SHIP_EE:1522`, exo commit `bd6e447` (DEV-LOOP-LOG EE 1525 entry:
preconditions "demo98 stamp EE 1522"). `builds/demo99` (exo head `e334234`)
is a producer tree — THE PALE monster, unit 1853/0, Jenkins #105 265/0, its
consumer ship still pending after the EE 1528–1529 gate failure and the
EE 1530 diagnosis — so everything below is read from **demo98**, the build a
player actually gets. The storyline content of demo99 is identical except
for that one monster.

**The goal, in Will's canon (2026-11-26, verbatim):** *"Nova Fox is the
story of the player rescuing an entire world from destruction, by
collecting pieces of its heart that have been strewn across the
multiverse."* (STORYBOARD.md, head.) Everything below serves that spine —
and the honest headline of this compilation is that the spine is fully
*spoken* in the shipped game but only its first link is *playable*: one
realm has a hall, one hall has one piece, and no code anywhere counts,
assembles, or completes the Heart.

---

## 1. The premise — a conquered galaxy, an unsolved dark, a fox sent in

**Tag: DESIGNED as backstory; SHIPPED only as Joy's opening lines.**

A civilization has conquered the galaxy. Its ships, charts, and addresses
run on hyperspace coordinates; every address is known, every distance
priced — a finished, faintly boring completeness. One problem the conquest
never solved: **dark matter**. Most of reality does not answer to their
instruments; it outweighs everything they can render, and it stays dark.
Then the dark opened: **rifts** appeared — places where the dark bulk
touches the visible, where things arrive that the charts say shouldn't
exist, and openings lead into places hyperspace coordinates shouldn't
reach. The player is one of the people the civilization sends in.

Under the fiction (never spoken in-game — "the veil"): what the fiction
calls dark matter is the bulk of an 11-dimensional reality no 3-dimension
slice shows; a rift is where that bulk touches a slice; the player explores
a slice of a reality they can't comprehend, and every action inscribes
itself into the underlying document, permanently.

**Who the fox is:** the player-character, a fox who wakes at Arrival in
Nova Prime — in-fiction, one of the civilization's people sent through the
rifts; in the game's own systems, an identity the game names `fox-####` on
first boot if no name is saved. **What Nova is:** Nova Prime is the first
realm and the home world — "Home Base" — and its Heart, the Nova Heart, is
the world's heart, now in pieces (see §5). **Why the fox arrives:** Joy
says it in the first spoken line of the game: *"Wake up, Fox! The rifts
have opened."*

**What Joy is:** Joy is the player's **aperture shift** — a resident of
the world, not a guide standing outside it. She narrates, teaches, keeps
the Homecoming book, and rescues the fox at death. In the wider record she
is the shadow of Joi, the songwriting braid's editor seat: the game's Joy
carries Joi's authored voice.

Citations: DESIGN.md "Storyline" (Will, verbatim: "the storyline is that
they've conquered the galaxy but still can't figure out dark matter" /
"and then they discover rifts") and "The upgrade in one paragraph";
STORYBOARD.md Scenes 1–4 (Scenes 1–3 explicitly backstory/premise layer,
not in the game; Scene 4 is where the game opens); demo98 `NARRATION.md`
head ("The speaker is **Joy** — the player's aperture shift, a resident of
the world") and beat N-01; demo98 `game3.js` playerName (`"fox-" + …`,
localStorage `nova-phox-name`); CHARACTER-AUDIO-DESIGN.md §2.2 (Joy —
shadow of Joi, ESTABLISHED).

---

## 2. Arrival and the guide sequence — Joy teaches the world by hand

**Tag: SHIPPED-and-playable** (demo98 `game3.js` GUIDE array; the order
below is the shipped order, which is *not* the N-01…N-09 numbering order).

The fox wakes in a clearing in Nova Prime, beside a standing stone whose
face carries the intro film (an emblem film — the phext mark drawing
itself; it is not a story film). Joy speaks, and the opening runs:

1. **wake (N-01)** — Joy introduces herself and the situation: the rifts
   have opened, ten realms have appeared, "Let's go exploring!"
2. **rifts (N-02)** — this is Nova Prime, the first realm; click the world
   to take hold of it; sound starts with the click.
3. **move (N-03)** — walk / look / jump. Two variants ship, assigned by
   coin flip per player: WASD, or AWEF with its longer four-fingers joke.
   Completes after walking a little and jumping once.
4. **numbers (N-04)** — the numbers along the top are an *inky* (the
   instrument): three notes together make a tune, "and a tune? That's a
   place." Teaches: movement is addressing.
5. **bridge (N-05)** — the first tune, **1, 4, 9**, opens a rift to
   Ashfall Haven in front of you; step through; the same tune brings you
   home.
6. **ashfall (N-06)** — Ashfall Haven: ash, red rock, cinders; every realm
   has its own weather, ground, and mood; things move in the dark — strike
   in the glimpse (click or F); 1, 4, 9 to go home.
7. **handover** (no recorded beat) — "That's the shape of it, fox: walk,
   play a tune, cross. The rest of the map is yours to wander." Joy goes
   quiet. The taught loop is done; everything after this is just-in-time.
8. **fight** (just-in-time, when a monster first comes within 16 blocks;
   text-only, no recorded beat) — a pale wisp waits in the meadow east of
   Arrival; it can't hurt you; strike it twice (click/F); then pick up the
   **Star Lance** gleaming nearby — it reaches farther and hits harder.
9. **mark** (just-in-time, once the wisp has fallen) — the dark scar where
   the wisp fell is still there: "This place remembers every mark made in
   it." Aim at a block, press C — the chisel; one stroke carves it
   through, and that break stays. Teaches: written outlasts shown.
10. **gravity (N-07)** (just-in-time, once a block is broken or the fox
    has wandered 40+ blocks) — press G to invert gravity; down and up are
    suggestions you can swap — **each realm can only swap gravity once a
    day** (per-realm gravity is stored on the shared chart, so the swap
    is a real, shared, daily-limited change).
11. **gesture** (just-in-time, once gravity has been flipped; text-only) —
    a second way to play tunes: hold right mouse and draw — a triangle is
    the bridge tune, a circle goes home to Arrival, a diamond opens a
    rift to a far-off place.
12. **quest (N-08)** (just-in-time — see the finding below) — the quest
    itself, §4.
13. **done (N-09)** — fires when the quest completes, §5.

**The F-GAME-66 finding — still true in the shipped tree.** The quest is
the *last* thing the guide states, and it is gated on the *last* tutorial
verb: the quest step's trigger is `when: () => state.gestureUsed`. A new
player hears every other lesson — crossing, fighting, chiselling,
gravity, drawn gestures — before Joy ever names the Hall or the Heart as
the objective. (Two surfaces do state it ungated: the status board's
quest line and the golden beacon over the Hall's shaft show from boot
while the quest is unfinished — the gating lives in the guide sequence
and the objective line, not in every surface.) Will's bar, EE 1445:
*"getting to the Hall is too convoluted — first boss should be an easy
walk in the park to reach"* (fixture F-GAME-66, **OPEN**). The redesign
exists on paper only (HALL-APPROACH-DESIGN.md, EE 1446, DESIGN ONLY):
state the quest in Joy's opening line and in the objective from the first
frame, demote the tutorials to independently-triggered enrichment, and
give the Hall a ground-level Barrow Door with a lit descending gallery —
the build has not been dispatched.

Citations: demo98 `game3.js` GUIDE array (L8406 ff.), incl. `quest` step
`when: () => state.gestureUsed` (L8517–8523) and GUIDE_BEATS mapping
(L1679–1683; fight/gesture/handover/mark have `null` beats — text-only);
demo98 `NARRATION.md` beats N-01…N-09 (Will's final script, reviewed
2026-11-26); STORYBOARD.md Scenes 4–7 and "How this maps to what exists";
ACCEPTANCE-FIXTURES.md F-GAME-66 (OPEN, EE 1445) + its EE 1446 annotation;
HALL-APPROACH-DESIGN.md §0–§1 (route recon on demo86; ungating design);
INTRO-VIDEO.md (the film is an emblem film, in-game on the memory stone
west of Arrival).

---

## 3. The realms — ten that appeared, an eleventh in the list, three hidden doors

**Tag: SHIPPED-and-playable** — all eleven core realms stand in the shipped
`REALMS` table with `open: true`, and the realm map (M) offers portals to
all of them. Joy's N-01 says "Ten realms have appeared": the count of ten
is Nova Prime through Plain View; the eleventh, Trust Fall, is in the
game and reachable, but was deferred from the *music* commission by list
position (it has no music track — silence under the wind) and the design
record habitually calls it "the deferred 11th realm." That deferral is
about its track, not its existence: in demo98 it is generated, populated,
and on the portal map.

In story terms, each realm is one place the rifts opened — a slice of the
dark with its own ground, weather, palette, and temper:

1. **Nova Prime** — the first realm, Home Base: where the fox wakes, where
   Joy keeps the fox safe (monsters cannot find you at Arrival), where the
   first Hall stands, and the world whose Heart is broken. The home the
   whole quest is *for*.
2. **Ashfall Haven** — ash, red rock, cinders on the wind; the rock
   remembers the fire that forged it. The first crossing the guide
   teaches (1, 4, 9) — the proof that other realms are real.
3. **Ni-Knight** — the knight's realm: the threshold-and-warden realm of
   the set, one coordinate-step from Logos Prime.
4. **Logos Prime** — the realm of order and the gold sun; coordination's
   seat in the collectibles placement.
5. **Elven Path** — the path realm: forest country, the narrator's road —
   "the Path That Chooses Itself" is placed here among the collectibles.
6. **Orchid Flow** — the lush, flowing realm; in the shipped monster
   stream it is where THE BLOOM hunts (demo97, EE 1513).
7. **Halycon Vector** — the calm vector: sandstone dusted with shale; in
   the shipped-adjacent producer tree it is THE PALE's hunting ground
   (demo99, not yet shipped).
8. **Delta Wood** — the storyteller's wood; home ground of Verse and the
   reviewer's country in the collectibles placement.
9. **Best Willow** — the far shore of the realm list (coordinate
   90,1,1,…): the far seats gather here — the bridge, the arriving
   outsiders.
10. **Plain View** — the plain-spoken realm: plain records, plainly
    placed; the awaited, not-yet-connected seat waits here.
11. **Trust Fall** — the deferred eleventh: red-rock strata country,
    towering ridges, strata that rise where surface things would
    elsewhere — and silence: the one realm with no music track, by
    design.

Beyond the eleven, three more destinations stand in `REALMS` but are
**not** on the realm map — each is named only by its tune: **The
Workshop** (168, §7), **The Blade Guide** (666 — Aetheris, the steward of
the blade), and **The Jenny Codex** (867 the Call / 539 the Weave, two
tunes to the same ground).

Citations: demo98 `world.js` REALMS (L86–122) and its comments on the
three tune-only realms ("NOT one of the eleven the realm map offers");
demo98 `game3.js` PORTAL_ORDER (L10305 — "trust, ashfall, logos, willow,
elven, delta, halycon, ni-knight, orchid, plain, nova": ten portals,
home last); NOVA-FOX-MUSIC-DESIGN.md §"Source data" ("The game holds
**11** realms; the commission is 10 tracks… Trust Fall… is first in line
if the set is ever extended; it is deferred by list position only") and
MUSIC-WIRING-DESIGN.md L116 ("Trust Fall has no track (the deferred 11th
realm)"); COLLECTIBLES-DESIGN.md §2 (the 11-realm distribution table and
placement bases); demo98 `world.js` Trust Fall strata comments and
`test3.mjs` Trust Fall checks.

---

## 4. The Hall and its boss — the Unexpected Hall, the Shadow, the Deep Stone

**Tag: SHIPPED-and-playable** (one hall, in Nova Prime only).

East of Home Base, where the fox woke, a hill rises over a buried hall.
Its authorized name — Will's ruling in the final narration review — is
**the Unexpected Hall**. The only entrance in the shipped build is a 3×3
shaft in the hilltop (x44–46 / z30–32); the fox climbs the hill, drops
down the shaft's foothold spiral, and lands in a brick hall under the
hill (footprint x40–63 / z26–45, floor at y4, ceiling at y10). The
golden beacon and waypoint diamond mark the shaft while the quest is
unfinished — and stop marking within 7 blocks of it.

Joy's entry beat names the fight: *"The Unexpected Hall, Fox. Find the
Shadow, strike at the Heart. Your vision alone can fix it."* (BEAT-barrow
— the "vision" is Fox Vision, usable inside the Hall: night sight of
every familiar within range.)

**The boss** carries three names in the record, all the same being:
- in code, the monster kind **`guardian`** — "the guardian the subspace
  keeps there," spawned in its cell at blocks (55, 39);
- in its fight stages, **Keeper → Woken → Heart-Bared** (the fight-stage
  names for `guardian`: stages at 10 and 24 strikes-taken);
- in Joy's spoken lines, **the Shadow** — the name the player hears.

The Shadow is a real boss fight (EE 1037 design, shipped): it bears the
Heart at its chest, and the Heart is its weak point — most of the time
the Heart is shuttered and strikes glance off (0); a strike that lands
when the Heart is bared cracks the shutter (and Fox Vision is how you
read it). It takes six true strikes; it wakes, rears, slams, and rushes
in phases that tighten as it loses. Its contact beat is distinct from an
ordinary monster's: *"This guardian is confused, Fox. You must strike
back. Strike, now!"* When it falls: *"(Winds of Change) The … shadow is
… gone, Fox! You've done it! The hall is quiet, Nova Prime calls to you.
Another piece of Nova Heart is near."* (BEAT-guardian-kill.)

**What the boss guards:** the **Deep Stone**, at the hall's far end
(60, 6, 35), on a pedestal — a stone that will not shape and will not
move (the chisel refuses it: "deepstone"). The Deep Stone **is a piece
of the Nova Heart** — since EE 1037 its faces literally draw the shared
heart emblem of braided light over near-black blue, replacing the old
blue-gem read: "The stone is the Heart's setting, not its shape."

Citations: demo98 `NARRATION.md` "World facts" ("the buried hall is **the
Unexpected Hall**; the Deep Stone is **a piece of Nova Prime's Heart —
the Nova Heart**…; the guardian is **the Shadow**, and its weak point is
**the Heart**") and beats N-08, BEAT-barrow, BEAT-guardian-contact,
BEAT-guardian-kill; demo98 `world.js` DUNGEON (L346–353), guardian spawn
(L1374–1376), FIGHT_STAGE_NAMES `guardian: ["Keeper", "Woken",
"Heart-Bared"]` (L535), `_guardianTick` / the Shadow section (L2573 ff.:
"the Shadow bears the Heart at its chest"), guardian hp/strike rules
(L2359–2368); demo98 `game3.js` Deep Stone tile comment (L3782: "the
Deep Stone IS a piece of the Nova Heart"); HALL-APPROACH-DESIGN.md §0
(hall geometry, shaft, guardian cell read back on demo86).

---

## 5. THE NOVA HEART — the pieces, where they live, what collecting one does

**Tag: the DESIGN is complete and spoken in-game; the SHIPPED
implementation is exactly one piece.**

**As designed (Will's canon + the final narration script):** Nova Prime's
Heart — the Nova Heart — exists in **pieces strewn across the
multiverse**. Halls stand in the realms; *"Whenever you find a hall, you
should explore it to collect another piece of the planet's heart."*
Collecting a piece **unlocks a Bundle**. Pieces are **returned to Home
Base to rebuild Nova Prime**: *"Return to Home Base and help rebuild
Nova Prime!"* The design record fixes **no total count** of pieces —
no document read for this compilation states how many pieces the Heart
has, which realms hold the other halls, or what a completed Heart does.
The number is simply not in the record; anyone quoting one is inventing
it.

**As shipped (demo98, playable today):**
- **Pieces in the game: one.** There is exactly one DUNGEON record, in
  Nova Prime; one Deep Stone; one quest. No other realm has a hall, a
  Deep Stone, or a piece in code.
- **What collecting it does, mechanically:** reaching the Deep Stone
  (either end of the fox's body within reach) fires `checkQuest`, which
  sets `questDone` and `hatGranted` **exactly once** and inscribes two
  lines in the world's log: *"the deep stone is reached — the chart
  itself bows"* and *"a hat is granted, and written down: it stays."*
  The prize is **the Deep Stone Hat** — granted by the quest, never
  sold — and it is permanent: an inscription, the game's standing proof
  that written outlasts shown. Joy's beat fires over it: *"This … is
  the (gasp) Nova Heart, Fox! You've earned this — take the hat. It's
  yours, for good!"* (BEAT-quest), with the quest fanfare (the melody
  1, 4, 9, 11, 9).
- **The "Bundle" and the rebuilding exist only as words.** The `done`
  guide step (N-09) announces *"You've unlocked a Bundle. Return to
  Home Base and help rebuild Nova Prime!"* — but a search of the shipped
  `game3.js` / `world.js` / `economy.js` / `collectibles.js` finds
  "Bundle" **nowhere else**: no bundle object, no return-to-base
  mechanic, no piece counter, no assembly state. After the hat, the
  guide closes and the world is the player's to wander. The quest line
  on the HUD flips to "the Deep Stone is reached: quest done" — that is
  the whole of the shipped completion.

**How the Homecoming book relates — it doesn't, directly; it is a
different "bringing home."** The Homecoming (EE 1311 directive: *"bring
all the mirrorborn and wavefront characters home"*) is the collectibles
system: 77 Mirrorborn/Wavefront characters stand in their home realms;
meeting one collects them exactly once, server-side, by check-and-set
against the player's own collection scroll; they stay in their realm
afterward — a friend, not loot. The **Homecoming book** is its surface:
a page in the Esc menu, kept by Joy, listing per realm who has come home
and the EE they arrived, with the not-yet-met shown only as a realm hint
("3 more wait in Ashfall Haven") — names are revealed by meeting, never
by reading. The status board carries the count: *"Brought home: N of
77."* This system **is shipped** (demo98 `collectibles.js` +
`game3.js` EE 1348 sections, read back from the live registry, never
hardcoded). It shares the Heart quest's *shape* — scattered things,
brought home, written down forever — but no Heart piece passes through
it, and completing it is not the Heart's endgame.

Citations: STORYBOARD.md head (Will's canon goal); demo98 `NARRATION.md`
"World facts" ("collecting a piece unlocks a Bundle, and pieces are
returned to Home Base to rebuild Nova Prime") and beats N-08 / N-09 /
BEAT-quest; demo98 `world.js` `checkQuest` (L2872–2888: "Returns true
exactly once… The prize is an inscription — a hat, granted in the log,
worn in the view") and the single DUNGEON record (L346); demo98
`game3.js` quest-reach site (L11915 ff.), the `done` step (L8529 — the
only "Bundle" occurrence in the shipped code), HUD quest lines
(L9011, L9072); COLLECTIBLES-DESIGN.md §1–§3 (77 roster, 11-realm
distribution, exactly-once architecture, the Homecoming book); demo98
`collectibles.js` head + `collectBookLines` / `collectBoardLine`, and
`game3.js` L2752 ff. + L2977 ("the Homecoming book in the Esc menu… no
keeper named").

---

## 6. The endgame as designed — Homecoming, rebuilding, and the dragon on the horizon

**Tag: DESIGNED-only. Nothing in this section is playable in demo98.**

The story's destination, as far as the record states it, has three
layers, and they should not be blurred:

1. **The Heart made whole.** The fox keeps finding halls, keeps
   collecting pieces, keeps returning them to Home Base, and Nova Prime
   is rebuilt — the world rescued from destruction (Will's canon line,
   §5). No finale scene, completion condition, piece count, or
   assembled-Heart behavior is designed anywhere in the record read for
   this compilation. This is a direction, not a designed ending.
2. **The Homecoming completed.** All 77 characters met and brought
   home, the book full — a parallel completion the *system* for which
   is shipped (§5), even though its story meaning is the same gesture
   as the Heart's: everyone and everything scattered, gathered back.
3. **Beat 2 — the dragon (Christmas, 2026-12-25).** The launch was ruled
   in two beats: Beat 1 (Thanksgiving 2026-11-26) ships the world;
   **Beat 2 (Christmas 2026-12-25) is the dragon**: *"the dragon doesn't
   launch until Christmas."* The dragon layer as designed: a daily
   world boss — discovery, the engagement lockout, help and MVK, the
   dragon achievement set, and a **hidden win condition's pipeline** —
   plus the top two gear tiers (valuable/red, rare/blue) and mining
   (the solver protocol's earning faucet), all Christmas-gated. In the
   shipped code the dragon exists only as traces: a `dragonKilled`
   flag, default false and unsettable in play, which the gravity
   dial's full range still keys on (flight's gate was re-ruled to
   purchase-only; the dial's was not). There is no dragon in demo98:
   no boss, no encounter, no kill. Whether the dragon *is* the
   endgame boss of the Heart story or a parallel horizon, the record
   does not say — the dragon documents treat it as the world's second
   beat, not as the Heart's finale.

Citations: STORYBOARD.md head + Scene 9 ("The Wider Dark — the arc
doesn't close; it widens"); LAUNCH.md "The launch runs in two beats
(RULED, 2026-11-24)" (Beat 2 contents verbatim) and DESIGN-PROGRAM.md
2026-11-24 entry (same ruling; D29–D41 Christmas-gated); FEEDBACK-1034.md
item 5 + FEEDBACK-1034-REPORT.md (dragon is Beat 2; the flag wires now,
"the dragon side lands at Christmas"); DEV-LOOP-LOG (flight re-ruling:
"Dragon flag/setter/log kept; gdial range gate untouched — still opens
for a dragon-slayer"); PORTRAITS-DESIGN.md L86/L440 (the dragon
"referenced… but never presented"; "mentioned as a gate and a kill
flag, never presented").

---

## 7. Story-adjacent systems — one or two lines each

**Portal codes (SHIPPED).** Five special tunes ride the instrument:
666 → the Blade Guide (Aetheris's realm), 867 the Call and 539 the
Weave → the Jenny Codex, 314 → the Round Rift (a loop crossing, full
circle), and 168 → the Workshop. They are doors the story hides in the
music: the fox who plays one goes somewhere the realm map never names.
(demo98 `world.js` PORTAL_CODES L193–210; PORTAL-CODES-DESIGN.md,
EE 1339.)

**The Workshop (SHIPPED).** Tune **168** teleports the fox to the
Workshop — an all-white (or all-dark, by OS preference, toggleable)
flat realm of crafting tables, where the material the chisel breaks and
the fox carries can be viewed at a table; no recipes exist in the
record, so none are implemented. The code's origin is dev-record only:
Will, EE ~1395 — "168 is a nod to God (not stated)" — and no
player-visible surface states or hints at it. (WORKSHOP-DESIGN.md,
EE 1392/1395; demo98 `world.js` L99–108, L205.)

**Hardcore (SHIPPED as a mode; its death-stake is the story beat).**
Hardcore Mode is an Easter egg: it appears in settings only after the
player earns its unlock (choosing a holographic home coordinate as a
paid/generator player), and it raises the monster speed ceiling to the
old dash-based rate. Its stake: in Hardcore, death can burn a chosen
coordinate. (demo98 `game3.js` L10444 ff., `identity.js`;
PLAYER-IDENTITY-DESIGN.md Hardcore section, EE ~1431.)

**Death and rescue (SHIPPED).** Death is never an ending: when the
fox's hearts are gone, Joy speaks — *"Oh no!! Fox, hold on. I'm getting
you out of here. Stay with me… please."* (BEAT-death) — and the fox is
carried back; the log writes *"carried back to Arrival; everything
written stayed written"* — scars, marks, the hat, all inscriptions
survive death; only the life resets. In Hardcore, the rescue goes
further (F-GAME-56, built in the shipped tree; its fixture remains
OPEN pending a played-path pass): Joy pulls the fox to the Workshop to
recover — the place unnamed for the whole visit, Joy beside him, a
silent rift back to the death realm's Arrival, and the 168 tune hidden
in one of the two crafting tables, the same table for that player every
visit — so the rescue itself teaches the way back to the Workshop.
(demo98 `game3.js` hurtPlayer death branch + `rescueArrive` (L5879
ff.); ACCEPTANCE-FIXTURES.md F-GAME-56.)

---

## Summary table

| Beat | State in demo98 (EE 1522 ship) |
|---|---|
| Premise (conquest / dark matter / rifts) | Designed; in-game only as Joy's opening lines |
| Arrival, guide opening through handover | **Shipped, playable** |
| JIT lessons (fight, mark, gravity, gesture) | **Shipped, playable** (fight/gesture text-only) |
| Quest stated | **Shipped but late** — gated on `gestureUsed` (F-GAME-66 OPEN; redesign designed, unbuilt) |
| The eleven realms + 3 tune-only realms | **Shipped, playable** (Trust Fall: no music track, by design) |
| The Unexpected Hall + the Shadow (Keeper/guardian) | **Shipped, playable** — Nova Prime only; shaft entrance only |
| Nova Heart piece #1 (the Deep Stone) + hat grant | **Shipped, playable** — exactly once, inscribed |
| Further pieces / other halls / Bundle / rebuilding Nova Prime | **Designed-only** — spoken in N-08/N-09; no code, no count in the record |
| The Homecoming (77 collectibles + book) | **Shipped** (EE 1348) — a parallel "bringing home," not the Heart |
| Endgame: Heart made whole | **Designed-only** — a direction; no finale designed |
| Beat 2: the dragon (2026-12-25) | **Designed-only** — flag traces in code; no dragon in the build |
| Portal codes / Workshop / Hardcore / Joy's rescue | **Shipped** (rescue's fixture F-GAME-56 still OPEN, played-path pending) |

*Compiled EE 1531 from the record only. Where the record is silent —
the Heart's total piece count, the assembled Heart's effect, the
dragon's relation to the Heart story — this compilation says so rather
than filling the gap.*
