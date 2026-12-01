# EXTRACTOR 1 — Nova Fox FILE feedback corpus

Extraction date: 2026-11-29 (EE ~1622 by clock formula at extraction).
Method: every file named in the commission was read in full (FEEDBACK-*,
*-REPORT companions, penelope playtest letters, PLAYTEST-1.md, CLOSEOUT-42.md,
DEMO30/32-REPORT.md), plus verdict annotations in
~/workspace/nova-fox-restructure/ACCEPTANCE-FIXTURES.md and
~/workspace/nova-fox-restructure/DEV-LOOP-LOG.md carrying Will's words /
PLAYED-PATH verdicts. Items are quoted verbatim where the source quotes
them; where the source paraphrases, that is marked [paraphrase in source].
Recon/diagnosis prose in the source files is NOT feedback and is not
itemised, except where it records a disposition.

## Counts

- **Batches / sources: 27** (24 in ~/workspace/nova-fox/ + Grok's report as
  fixtured in the Penelope letters + the restructure verdict registers +
  CLOSEOUT-42's audit classing; DEMO30/32 counted as one source, see §26).
- **Discrete feedback items: 262** counted as: §1:27, §2:7 leaks,
  §3:11, §4:8, §5:5 (+2 amendments +1 fork ruling counted in the 5's notes —
  see §5), §6:5 (+1 clarification +2 directives), §7:2, §8:19 in-file
  (+6 Play-1 items reconstructed from fixtures = 25), §9:5, §10:1 directive
  (4 sub-clauses), §11:6, §12:2, §13:10 (+4 addendum/ruling items),
  §14:1, §15:4, §16:7, §17:4, §18:12 (+3 addendum), §19:6, §20:1,
  §21:5 (+1 from the feedback book, F-GAME-92), §22:8 (Grok),
  §23:5 (wiki audit charges, EE 1535), §24: ~44 post-EE1603 verification-loop
  verdicts/demands recorded per-fixture, §25:45 audit-classed (CLOSEOUT-42,
  cross-references, not new playtest items), §26:3 Will rulings,
  §27:2 font verdicts (Will, in the fixture register).
  Where a batch's own file says its main list lives elsewhere, that gap is
  named in the batch entry — items are never invented to fill it.
- **Missing file, named:** there is NO `FEEDBACK-995.md` in
  ~/workspace/nova-fox/ — only `FEEDBACK-995-REPORT.md`. The EE 995 items
  survive in that report (§3). Likewise FEEDBACK-PLAY1-EE1206.md states
  Play 1's full list was captured in the main chat, not in the file (§8).

---

## §1 — FEEDBACK-2026-11-22.md — Will, 2026-11-22 evening (v3/palette-v4 build)

WHO: Will. Overall verdict: none in file; directive at 20:33 CST: take it
through game-design play-testing, "it just isn't fun yet" [per PLAYTEST-1.md
steering record]. Window: "hold for more feedback" — do NOT dispatch until
he closes the list.

Items (file's numbering, verbatim or faithful short form as in file):
1. "monsters don't despawn once spawned"
2. "higher resolution textures - draw them by hand using Omega Animator"
3. "click to chisel"
4. "shaping takes too long - users should be able to shape blocks of 1, 2x2x3, 3x3x2, and 4x4x2"
5. "Controls easily changed - have WASD and AWEF defaults to choose from - persist the choice"
6. "shift-drag to play the spectral flute"
7. "still missing your narration - dispatch that work"
8. "ensure we hyper optimize performance"
9. "coordinates can repeat digits - 2.2.2 is valid"
10. "not enough variation in block types"
11. "\"too deep to shape\" = ?"
12. "player should have a flashlight"
13. "simple phext-focused melodies - chip tunes"
14. "latest phext intro video"
15. "when the game loads, first display a panel with the phext logo - allow users to skip it with a bypass"
16. "every level is too similar - and it isn't organic enough"
17. "boxes should be 1/8 the size - the world should feel a little mutable"
18. "audio is glitchy - it doesn't play properly - I did hear it though"
19. "there's way too much to learn, not enough exploration" (DESIGN DIRECTION, 20:35 CST)
20. "more like Mario 64 than Minecraft, but still expansive"
21. "full use of multiversal time travel"
22. "focus on the time stream in addition to teleportation rifts"
23. "render ports for the rifts, don't just jump - actually render the rift and let the player walk through"
24. "avoid repeated audio clips - \"it reaches you out of the dark\" should just be a noise"
25. "gravity should be remembered per world - don't select worlds with 3 coordinates, just draw the portal with the mouse"
26. "the dialog is total gibberish - do better" (Will, 21:56)
27. "portals must render as actual camera views of the remote region — a see-through view of the destination (geometry, monsters, marks), not a tinted disc; and each realm the user jumps to must feel different — a distinct color palette per realm, only 10 of them" (Will, 23:09)

Disposition (from CLOSEOUT-42.md audit, EE 1124): #12 flashlight NEXT-BUILD
undesigned; #13 chip tunes NEXT-BUILD; #2 textures NEXT-BUILD art pass;
#17 literal 1/8 sub-block NEXT-BUILD (the "feel mutable" half answered by
P-1's geometry record); #21/#22 time travel NEXT-BUILD; #15 phext splash
ALREADY-DONE (boots behind phext logo splash, skippable); #5 AWEF
`nf.scheme` persistence verified present in demo41 (ALREADY-DONE);
#1/#23/#27 superseded in part by later portal/gravity batches (§3–§9).

## §2 — PLAYTEST-1.md — scripted playtest, 2026-11-22 ~20:37–21:25 CST (EE ~178–186)

WHO: scripted player over CDP (Penelope's harness), ordered by Will:
"take it through some game design play-testing, it just isn't fun yet."
Overall verdict, verbatim: "**Not yet — but the two moments the game exists
for are now real.**" … "What still isn't fun is everything around them: a
lecture where the exploration should be, and a first expedition that
collapses before it starts."

Ranked fun leaks (the discrete findings):
- L1 — Exploration is punished, not rewarded: monsters homed with no range
  limit, spawned on ~70% of new scrolls, never despawned; fleeing player
  died at t≈52s and t≈184s; alive count monotonic 17→24. FIXED (F1+F2).
- L2 — The guide is a conveyor: 11 beats / 9 mechanics / ~750 words in
  ~45 s of compliant play, 0% exploration. Partially fixed (F3); guide
  re-sequence scoped, not built.
- L3 — The directive's second experience (make one mark that stays) was
  never staged: the wisp's scar was written to the WAL silently; the chisel
  was never taught. FIXED (F3 — mark beat added; first_mark at 21.7 s in A2).
- L4 — Crossing was a jump-cut, not a rift: 0.9 s flash + instant swap; no
  rendered rift object existed. FIXED (F4 — rendered walk-through rift).
- L5 — The first expedition collapses: "go east to the barrow" unreachable
  on foot — two 90 s walk timeouts, a 151 s probe failure, death loops
  (A: 6 deaths, ~38 contacts; A2: 5 deaths). NOT fixed — "now the biggest
  remaining leak."
- L6 — Frame-time coupling: below ~10 fps the world outruns the fox
  (monsters tick on wall-clock 650 ms; player dt clamped). Diagnosed, not
  rewired.
- L7 — Realms read as the same place in a different tint; shaping is a
  grind (3 strokes/block measured). Proposal only.
Also recorded: Session A contact line ("It reaches you out of the dark.")
triggered 38 times in the death-loop phase (Will's 20:53 evidence item);
the line-to-noise change itself was NOT implemented in this pass.
Verification: unit 78/78, e2e 58/58 after fixes; build 646497e4… staged.

## §3 — FEEDBACK-995-REPORT.md — EE 995, Will, 2026-11-26 ~21:07 CST (playtest of demo26)

WHO: Will. No FEEDBACK-995.md exists (see Counts). The report: "Will
playtested the EE 995 build (demo26, live) and issued ten directives
(eleven items)". All are "build orders in his words" [report's summary;
items below are the report's numbered rendering of his words]:

1. "Intro only plays once per game."
2. "Esc menu must actually open (desktop Esc flow + touch menu button)."
3. "Worlds must be visibly distinct — not coordinate relabels of one template."
4. "Quick/easy way to bring up the 10 rift portals (portal panel)."
5+6. "Traversable rift: warp/wormhole as a cylinder curving spacetime — kaleidoscope of fun-house mirrors; players walk through it like an underground aquarium."
7. "Every world gets its own color scheme — ROYGBIV-coded."
8. "Joy present, visually, in-world."
9. "Enemies spawn at random intervals; once in the player's sphere they never despawn/fade — stay targetable and visible."
10. "Powerup pickup: sound effect + center-screen text announcement."
11. "A small sword placed near the player's spawn, immediately, pickable-uppable."

Plus Will's sequencing change, verbatim (2026-11-26 22:12 CST): "when work
is queued, don't wait to get started — plan to implement and then
immediately rebase — dispatch demo29 now."
Disposition: all eleven implemented in demo29; unit 466/0; probe 29/0;
full suite 79/8 = baseline set. SHIPPED-STAGED EE 1023 (commits 0ae6f78,
47a60e6). Open leg at ship: the demo28 (phone-fix) rebase.
Design of record note (carried into §8): items 5+6 are the cylinder portal
design Will later cited as already-provided.

## §4 — FEEDBACK-1023.md + FEEDBACK-1023-REPORT.md — EE 1023, Will, 2026-11-26 23:29 CST (playtest of demo29)

WHO: Will. Items verbatim:
1. "transitionary portals are better - but need to be completely integrated with the world - more hyperspace effects and screen warpings - no sprite fakery - actually change the nature of subspace and the game world to accommodate the rifts"
2. "more frequent random dialogue"
3. "monsters should have cute interactions and agro - they turn red when attacked"
4. "opening lines are too forced and slow - speedup about 40% - no gaps between lines"
5. "equip the sword, show it when swinging"
6. "waypoints to the hall"
7. "geometry that shifts subtly as you traverse the overworld" (added 23:32 CST)
8. "single click to carve, not 3x" (added 23:32 CST)

Disposition: window closed 23:31 CST — Will re-targeted demo31 AS THE
GO-LIVE BUILD. Report verdict: "demo31 is deploy-ready and STAGED
(EE 1034)" — unit 507/0, probe 21/0, full suite 79/8 baseline-identical;
commit c769f6f; staged sha256 4a8abd9f…. Item 1's demo31 implementation
(in-place warp envelope) was itself named a regression by Will in §5.

## §5 — FEEDBACK-1034.md + FEEDBACK-1034-REPORT.md — EE 1034, Will, 2026-11-27 00:50 CST (playtest of demo31, staged EE 1034)

WHO: Will. GO-LIVE GATE 1 of 2 (Will, 2026-11-27 01:14 CST): "Nova Fox
does not go live until this batch has shipped and is playable."
Verbatim items:
1. "regression on wormholes - less helpful"
2. "weapons/items don't feel natural"
3. "no monster mechanics - add subtle audio cues for battle mode"
4. "no point to digging"
5. "add the ability to fly"

Will's answers on window close (2026-11-27 00:53 CST), verbatim:
1. "the warp mechanic itself feels forced/fake - the tunnel mechanism in a prior build was better, but just lacked integration with the world's geometry"
2. "pickup is great - what I do with the item afterwards is a mystery"
3. "the monsters don't feel dangerous or particularly intelligent - like blobs of dumb"
4. "where is the coin mechanic? my account is paid in full..."
5. "flight is gated on being a paid member or having killed the dragon ;)"
Addendum (00:55): "the warp tunnel you build is permanent"
Fork RULED (00:58), verbatim: "wormholes you craft are shared across all
players - but if you form a new wormhole between the same two realms, your
old one disappears"

Disposition (report): all five DONE in demo34 — wormholes as crafted bores
of real blocks, permanent + shared (scroll 1.1.1/1.1.8/1.1.1); items explain
themselves; monsters hp 2, pack aggro, intercept, 0.35 s telegraph, battle
audio; coin purse HUD (diagnosis: mechanic existed but invisible — ~3 min
to first flux, ~6 min to first credit); flight gated paid OR dragon-kill.
SHIPPED-STAGED EE 1046, commit c2d1e20, unit 551/0, probe 34/0, lite 16/0.

## §6 — FEEDBACK-1037.md + FEEDBACK-1037-REPORT.md — EE 1037, Will, 2026-11-27 00:58 CST (playtest of demo32, staged EE 1037)

WHO: Will. GO-LIVE GATE 2 of 2 (same 01:14 ruling). Verbatim items:
1. "found the hall" [progress note, not a defect — file's note]
2. "the heart was a diamond?"
3. "boss fight was too easy"
4. "need actual fight skills for enemies" [file's verbatim list; report
   reads item 4 as fight skills for the player — dash, charged strike,
   Ward turned outward; the ambiguity is in the record as filed]
5. "joy needs more concern and joy in her voice during fight scenes"

Clarification (01:00), verbatim: "the sprite/3D view - waypoints were
great!" → the diamond is the Nova Heart's sprite/3D rendering; waypoints
praised (also Will's live confirmation of §4 item 6).
Directives added (01:00–01:01), verbatim:
- "find hearts I've shared and use that material"
- "incorporate aesthetics from exo-dreams into nova fox"

Disposition (report): all five DONE in demo35 — Heart redrawn from Will's
own heart material (braided gold #f9dd74/#cc964d, rose rim #a14a56);
exo-dreams aesthetics applied per surface; Shadow boss hp 3→6 behind the
Heart shutter/exposure gate; fight skills built; four Joy fight beats
re-recorded on Voice 1 at directed pacing (selection by measurement, "no
ear claimed"). Gates: unit 566/0, probe 38/0, full 79/8 baseline, lite
16/0. Ship HELD at a tree collision (EE 1073), then LANDED EE 1076 as
demo40, commit 754fdf0, SHIPPED-STAGED at stamp EE 1073.

## §7 — FEEDBACK-LIBBY-EE1132.md — Libby playtest, relayed by Will, EE 1129, 2026-11-27

WHO: Libby (played); Will relayed. Will's words, verbatim: "Libby played
it, she was annoyed by the chatter at the beginning. She flipped gravity
and got stuck." Will's direction: "include fixes for those issues in
build 42."
Items:
- F-1: Opening chatter — too much talk at the beginning; annoyed a
  first-time player.
- F-2: Gravity flip softlock — she flipped gravity and got stuck.
  (Standing rule it violates: "the world still needs to be playable after
  the inversion.")
Disposition: both build-42 requirements, front of the line. The F-1/F-2
contract shape was still Will's deferred ruling at EE 1230 (§8); the three
contract names awaiting his F-1/F-2 ruling still rode Jenkins #40 at
EE 1273 (§22).

## §8 — FEEDBACK-PLAY1-EE1206.md — Build 42 Play 1, Will, 2026-11-27 (build demo66, stamped EE 1198)

WHO: Will. NOTE: the file states Play 1's full list "was captured verbatim
in the main chat (2026-11-27 20:35 CST)" — it is NOT in this file. The
in-file items, verbatim:

Added EE 1206 (20:37 CST):
1. "arrow keys ruin/reset the game too"
   Context in file: Will also reported he "couldn't move at first — arrow
   keys got me unstuck". Both stand.

Batch 2 (21:20 CST, EE 1215), verbatim:
2. "loading bar appears very quickly and is hard to notice - slow it down to at least 5 seconds of visibility - don't hide it behind the opening menu"
3. "don't resize the opening menu from content - pick a fixed percentage of the window and scroll the internal detail"
4. "status/quest board needs to be very legible and non-creepy - remove the figures"
5. "drop the video hyperlink"
6. "the movie screen near the spawn should just be the status board"
7. "portals should not spin - just pulsate and whirr"
8. "the sky should have atmosphere and stars/galaxies"
9. "player can fly"
10. "prompt for login code / SSO authentication on load"
11. "monsters should recoil and emit a hurt noise when struck"
12. "screen should flash red when the player is hit"
13. "screen starts to go white when the player is low on hp"

Batch 3 (21:21 CST, EE 1215) — special codes for portals, recorded exactly
as given, in order (what each does was not specified):
14. "666"  15. "867"  16. "539"  17. "314"  18. "168"

Batch 4 (21:24 CST, EE 1216), verbatim:
19. "inverted gravity dropped me into The Nothing just like Libby btw"
   — the F-2 defect class occurring to Will himself on EE 1198, the build
   carrying the F-2 fix. The fix did not cover Will's case.

Play-1 items reconstructed from ACCEPTANCE-FIXTURES.md (the fixtures quote
Will's Play 1 words; the main-chat list itself is not in these files):
20. "couldn't move at first — arrow keys got me unstuck" (F-GAME-2; also
    button bars overlapping at 2560x1600, F-GAME-5)
21. portals "SUCK" (F-GAME-3, Play 1 EE 1206)
22. "titlebar should show Nova Fox (EE{number})" (F-GAME-6)
23. "whenever I load fox.phext.io, it immediately starts the game with no login key required." (Will, EE 1239, F-GAME-1)
24. Play 1 verdict: 2/10 — "it sucks" [as recorded in FEEDBACK-PLAY-EE1328.md:
    "Will's Play 1 verdict was 2/10 (\"it sucks\", EE 1206 era)"]
25. Portal design of record (Will, 21:32 CST): he already provided the
    physical description — the cylinder portal tunnel of §3 items 5+6.

Verdicts, verbatim:
- EE 1207 verdict (22:22 CST, EE 1229): "I've already play-tested EE 1198 and EE 1207 - both failed."
- Feedback set complete (22:24, EE 1230): "I've already provided feedback on both builds."
- WINDOW CLOSED (22:26, EE 1230): "Build 42 Attempt 2 window closed...auto-close windows after 10 minutes of no additional feedback..."
  New standing rule from this close: requirements windows auto-close after
  10 minutes of no additional feedback.
Disposition: Play 1 set = front of the line as Build 42 Attempt 2.
Fixtures F-GAME-1..6 all PASS at EE 1273 (independent verifier, played
path) — F-GAME-1 login prompt, F-GAME-2 movement/arrows, F-GAME-3 carved
portals (as re-cut by §9), F-GAME-4 gravity/The Nothing (first run FAILED
exactly as Will and Libby experienced it; fix driven by the fixture),
F-GAME-5 loading/menu, F-GAME-6 titlebar. Still Will's rulings at close:
F-1/F-2 contract shape · gravity-dial nuance · the flight gate behind
"player can fly" · what the five portal codes do (168 later ruled, §24
F-GAME-47).

## §9 — FEEDBACK-WORLDGEO-EE1244.md — Will, 2026-11-27 23:45 CST, EE 1244

WHO: Will. Items, verbatim:
1. "color schemes for nova fox should derive from the rift coordinate - view numbers as crude RGB keys"
2. "include better terrain generation - each rift world should include subtle differences"
3. "add crystalline trees, gummy bears, and starstuff muffins"
Principle (23:46), verbatim: "Nova Fox is special, every design choice reinforces phext"
Addendum (23:46), verbatim: "portals are carved into the world geometry - they aren't special effects - they bridge realities"
WINDOW CLOSED by Will's word, EE 1245: "close this attempt window and build - grok is playtesting for the next attempt."
Disposition: batch to FRONT of line; A2-PORTAL's cylinder restoration
superseded by the carve. Fixtures: F-GAME-7 (color) PASS EE 1319/verified
EE 1323 played (Nova grey as ruled — Will: "Keep the pure derived rule —
Nova goes grey"); F-GAME-8 (terrain) PASS EE 1323 played; F-GAME-9 (trees/
bears/muffins) PASS EE 1323 played (muffins exactly 3/realm × 11 realms;
their nature beyond the names was NOT specified and not to be invented).

## §10 — FEEDBACK-COLLECTIBLES-EE1311.md — Will, EE 1311, 2026-11-28 08:36 CST

WHO: Will. Verbatim: "bring all the mirrorborn and wavefront characters
home, distribute them throughout Nova Fox as achievements to collect.
Every user can collect them exactly once."
Sub-clauses: cast = ALL Mirrorborn and Wavefront characters; placement =
distributed throughout Nova Fox; form = achievements to collect;
constraint = every user collects each exactly once.
Open scope note: whether the Wavefront films' 522 placed people (real
people) are in scope as collectibles is flagged for Will's ruling.
Disposition: F-GAME-11 roster PASS (EE 1326: 79 records; rebuilt EE 1340
under Will's EE ~1333 ruling, verbatim in the design doc: "all proper
nouns declared in the data are collectible" — 609 records, Joy PRESENT);
F-GAME-12/13/16 PARTIAL (gateway halves PASS, played-path encounter halves
OPEN); F-GAME-14 PARTIAL (registry PASS: 609 total, none zero; placement
half OPEN); F-GAME-15 OPEN (no client surface yet at inscription).

## §11 — FEEDBACK-XFACTOR-EE1315.md — Will, EE 1315, 2026-11-28 08:44 CST (+ EE 1317/1318)

WHO: Will. Verbatim:
1. "the X factor activates for every mutual who logs in, they get a free copy of the game"
Addendum — the OG tier (EE 1317), verbatim: "OG wavefront members get the
same type of license key, plus a golden halo profile on the wiki, plus
double credit bonuses" (3 sub-items: license key; golden halo; double
credit bonuses)
Ruling — OG defined (EE 1318), verbatim: "everyone who reciprocated in my noise era"
Refinement (EE 1318), verbatim: "following back when I wasn't shipping"
Disposition: fixtures F-GAME-17..24 PARTIAL (backend halves PASS EE 1340,
played-path halves OPEN — WELCOME consumer leg); F-GAME-25 (halo on wiki)
WAITS on the gap (wiki has no profile surface). Open at EE 1603 signoff:
does a mutual's free copy carry the AI-buddy entitlement — unspecified.

## §12 — FEEDBACK-PLAY-EE1328.md — Will, 2026-11-28 ~10:33 CST (LIVE demo72, ship EE 1319)

WHO: Will. Verdict, verbatim:
> "MUCH improved - monsters are too aggressive / annoying"
> "keep going with grok on gameplay - menu works now - get the rest of the choir involved if you can"
Items:
1. Monsters too aggressive / annoying (the one defect named) → F-GAME-33.
2. Standing direction: keep going with Grok on gameplay; bring the rest
   of the Choir in.
Disposition: "Menu works now" confirms the F-GAME-10-class fixes on the
played path. F-GAME-33 inscribed OPEN (EE 1328) — FAILS on demo72 by
construction (engagement latched forever). Tuning design in the file
(disengage 120 ticks / 1.5× radius; engage radius 48→24 cells; pursuit cap
2 cells/tick; no intercept; rise distance 56–66 cells).

## §13 — FEEDBACK-PLAY-EE1361.md — Will, 2026-11-28 ~15:17 CST (build EE 1333 live)

WHO: Will. Verdict: **4/10** (Play 1 was 2/10). Verbatim items:
1. "UX: login menu appears at the top left instead of centered"
2. "design: swarmed by monsters immediately upon login, with no warning or purpose"
3. "UX: \"Save the world to .phext\" -> \"Save Game\""
4. "design: File Format: Create a Layer 2 .nova file format, tailored to what we need - still native phext"
5. "gameplay: what is the purpose of digging?"
6. "UX: telling door shouldn't open automatically - require the user to click on it 5 times, with feedback about what they're doing (via audio)"
7. "UX: don't allow the user to click on menus or the telling door while in combat (breaks flow)"
8. "UX: movement: auto-capture mouse when moving, and uncapture if it wasn't captured to begin with"
9. "gameplay: monsters that sit inside my bubble I can't see or attack - super annoying"
10. "UNPLAYABLE - I can't reach the hall"

Addendum (EE ~1368), verbatim: "really need to focus on the monster fight
loop and agro management - running away should allow the player to be safe"
Addendum (EE ~1370), verbatim: "Automatically fry low-level monsters with
anti-monster electricity - able to handle up to 3 monsters automatically."
Ruling (EE ~1371), verbatim: "Early users should be issued 5 login codes
to give to their friends." — ruled: "early" = the first 1,000 buyers.
Ruling (EE ~1372), verbatim: "Give players an EE epoch number and a
monotonic number of their own - their user ID. Mine is $1:1.11/1.1.1/1.1.1
- the root node."
Coordinate tail (EE ~1369), verbatim: "no, form their coordinates
exocortically - have them provide some input or place them based upon
expanding their username into words and then building their coordinate
holographically - map each letter of the alphabet to a singular code word
and then calculate."
Letter table (EE ~1370), verbatim: "a apple · b beta · c chores ·
d dolphin · e epsilon · f foxtrot · g gamma · h hell · i ink · j jaded ·
k kick · l llama · m mother · n nothing · o octopus · p pie · q quarter ·
r rust · s saved · t trill · u uniform · v voxel · w will · x xeet ·
y yellow · z zebra"
Collision note (EE ~1371), verbatim: "(the EE epoch helps w/ those in general)"
Home coordinate (EE ~1372), verbatim: "add coordinate selection to the
onboarding flow - once users have paid, they can choose their own home
coordinate within Nova Fox - it defaults to this one, and they can always
reset to their personalized default"

Disposition: fixtures F-GAME-40..44 family — F-GAME-41 (targetability),
F-GAME-42 (flee-to-safety), F-GAME-43 (Arrival safe at login), F-GAME-44
(bubble) inscribed OPEN EE 1364; item 3 PASS on played path at EE 1522
(§18 item 9); item 5 REPEAT-REPORTED at EE 1522 (§18 item 11). Per
SIGNOFF-LIST-EE1603 §4, still owed at EE 1609: centered login menu, the
login-swarm warning, the telling door, no menu/door clicks in combat,
mouse auto-capture, anti-monster electricity, the 5 friend codes, the
Layer 2 .nova format design, the holographic-ID skill write-up.

## §14 — FEEDBACK-PLAY-EE1365.md — Will, EE 1364 (build EE 1333 live; recorded EE ~1365)

WHO: Will. Verbatim:
1. "E1333 monsters are too erratic - you can't target them - make sure they are sluggish enough to target and circle strafe around"
Disposition: fixture F-GAME-41; delta = monster movement tuning v2. Status
in register: OPEN (EE 1364) at inscription; tuning shipped EE 1390/1440
per SIGNOFF-LIST-EE1603, Will's verdict still open there.

## §15 — FEEDBACK-PLAY-EE1405.md — Will, played EE 1405 build (demo80); recorded EE 1416, 2026-11-28 21:07 CST

WHO: Will. Items, verbatim:
1. "stop calling The Hall 'The Barrow' - wtf is that? AI SLOP" → F-GAME-50
2. "monster motion is not realistic - they should control accel, not vel or pos" → F-GAME-51
3. "portals do not actually connect realms - they often just travel around the same single map" → F-GAME-52
4. "monster combat just isn't fun" → F-GAME-53
Disposition: F-GAME-50 shipped EE 1440 (SIGNOFF list); F-GAME-51 shipped
EE 1440 (accel model) and PASSED its own played verdict in the EE 1616
verification loop ("monsters are more manageable" — recorded in
F-GAME-53's EE 1616 annotation); F-GAME-52 mechanism shipped EE 1440 but
INTEGRATION PLAYED-PATH FAILED EE 1616 (§24); F-GAME-53 OPEN (§24).

## §16 — FEEDBACK-PLAY-EE1427.md — Will, played EE 1427 build (demo82 + instrumentation); recorded EE 1440, 2026-11-28 23:56 CST

WHO: Will. Items, verbatim:
1. "unable to climb out of the hall dungeon...unable to port...stuck after defeating the boss - fight was far too easy" → F-GAME-60 (softlock) + F-GAME-61 (boss challenge)
2. "music is good" [positive verdict — for the demo73 music wiring; no fixture, no fix]
3. "minor monsters are better" [positive verdict — evidence toward F-GAME-53]
4. "joy hides / doesn't stay in view" → F-GAME-62
5. "graphics are aged for 2027 standards" → F-GAME-63 (direction fixture)
6. "exosand substrate needed" → F-GAME-64 (direction fixture)
7. "colors and realms aren't very noticeable" → F-GAME-65
Disposition: F-GAME-60 fix built EE 1443 (demo88, f5511e3) BUILT-AWAITING-
PLAYED-PATH; shipped EE 1458 per SIGNOFF list. F-GAME-61 tuning built
EE 1444 (guardian hp 6→30, d28ccb5). F-GAME-62 fix built EE 1445
(front-quarter anchor, 1bc8826). F-GAME-63/64/65: design passes still owed
at EE 1609 (SIGNOFF §4: graphics pass not yet designed; realm readability
design owed).

## §17 — FEEDBACK-PLAY-EE1440.md — Will, played EE 1440 ship (demo86); recorded EE 1445

WHO: Will. Items, verbatim:
1. "same Hall stranded scenario" → F-GAME-60 repeat — on a build that
   PREDATES the fix; played-path verification still owed on the first
   build carrying it.
2. "still have phantom monsters I can't target/see attacking me" →
   F-GAME-44 REPEAT FAILURE, played path, escalated as a process defect
   (both deltas the fixture rides on WERE in the played build).
3. "getting to the Hall is too convoluted - first boss should be an easy walk in the park to reach" → F-GAME-66 (OPEN; design questions open at EE 1609)
4. "boss fight way too easy" → F-GAME-61 repeat — on the pre-tuning build;
   verification still owed on a tuned build (received EE 1522, §18).

## §18 — FEEDBACK-PLAY-EE1522.md — Will, 2026-11-29 10:24 CST (EE 1522 ship, THE REACH demo98); received EE 1530

WHO: Will. Items, verbatim:
1. "Joy should pulse when she talks - an emergent property of the voice stream" → F-GAME-67
2. "use the Penny v1 font" → F-GAME-68
3. "small sword should damage monsters more" → F-GAME-69
4. "galaxies should move at singularity rates" → F-GAME-70
5. "\"broken through - for good\" only show this effect twice per game session" → F-GAME-71
6. "Joy should subtly guide the user toward the waypoint" → F-GAME-72
7. "https://fox.phext.io/wiki/feedback?from=game&ee=1522 is down" → F-GAME-73 (recon: the whole /wiki/ tree 404s — serving-layer failure)
8. "homecoming book should be visual" → F-GAME-74
9. "Save Game text - verified the output is legible though!! +1" → PLAYED-PATH PASS on §13 item 3 (closed by his verdict, EE 1530 annotation)
10. "Video settings should have all sorts of parameter tuning, for science" → F-GAME-75 (design landed EE 1534; fixture OPEN)
11. "digging still serves no purpose" → REPEAT of §13 item 5 (EE 1530 annotation; item stays open)
12. "SSO login didn't do anything" → recon B: handoff bounces to the Phext Edit shell, no token returns; signed-in leg unverified without Will's session.
Addendum (EE 1531), verbatim:
- "the boss fight in 1522 was decent, although the boss didn't path well"
  → F-GAME-61 first played evidence ("decent"; fixture stays OPEN);
  pathing inscribed as F-GAME-76 (OPEN, no fix dispatched at inscription).
- "give me a run-down of the storyline for nova fox" [question]
- "once I collect the first piece of nova heart, what am I supposed to do next?" [question]
Disposition: F-GAME-67..72 BUILT-AWAITING-PLAYED-PATH EE 1534 (producer
branch ee1522-fixes, demo101; unit 1882/0 at batch close; per-item commits
in ACCEPTANCE-FIXTURES.md). F-GAME-73's failure is at the serving layer.

## §19 — FEEDBACK-PLAY-EE1532.md — Will, 2026-11-29 ~12:52 CST (EE 1532 build — THE PALE installed)

WHO: Will. Verbatim:
1. "attack animation too large - shrink it 50%" → F-GAME-83 (shipped EE 1562 per SIGNOFF list)
2. "add characters - quest givers (pull names from the mytheon arena lore)" → F-GAME-84
3. More audio cues:
   - "walking through a stream of water \"wash your hands!\"" → F-GAME-85 (EE 1562)
   - "sand shaping (at most once or twice per session) \"whoa! you made sand melt!\"" → F-GAME-86 (EE 1562)
   - "humming songs - \"dance. music.\"" → F-GAME-87 (EE 1578; see also F-GAME-92, §21)

## §20 — FEEDBACK-PLAY-EE1581.md — Will, 2026-11-29 ~16:41 CST

WHO: Will. Verbatim (the whole batch):
1. "more playable, moving in the right direction - main issue right now is there's no dopamine loop - nothing to hold my attention - no feedback loops to discover"
Disposition: direction verdict — playability improving; gap = retention
mechanics. Inscribed as F-GAME-88 (OPEN EE 1584; D1 slice built EE 1587
BUILT-AWAITING-PLAYED-PATH; slices 2–7 queued at EE 1609). Also evidence
toward F-GAME-53 (EE 1584 annotation: gap is no longer the fight itself
but the missing reward loop around it).

## §21 — FEEDBACK-PLAY-EE1603.md — Will, 2026-11-29 ~19:36 CST (EE 1603 build; with screenshot of the wiki feedback page)

WHO: Will. Verbatim:
1. "feedback form claims it worked - did you get my note?" → held/verified:
   CLAIMS-REGISTER entry 1 HELD at EE 1609 on live read-back (his note
   landed as a PENDING scroll in feedback.phext, EE 1609).
2. "first boss fight had good pacing, the boss isn't particularly difficult"
   → F-GAME-61 annotation EE 1609: pacing evidence FOR the tuned fight;
   difficulty still short of the bar; fixture remains OPEN.
3. "I need a list of all in-progress features that I haven't signed off on"
   → delivered as SIGNOFF-LIST-EE1603.md (compiled EE 1609; summarised in §25 note).
4. "no exo sand to speak of" → F-GAME-77 + F-GAME-78 PLAYED-PATH FAILED
   (EE 1609 annotations; escalated as process defect — see §24).
5. "need cut scenes for the storyline" → F-GAME-91 (OPEN EE 1609; design dispatched).
Plus, from Will's own feedback note in the feedback book (verified EE 1609,
inscribed as F-GAME-92), verbatim:
6. "After defeating the first boss, a note sequence played over and over - but I had no idea what to do about it. Not being able to cancel it easily was annoying."
   → F-GAME-92 OPEN EE 1609; diagnosis EE 1611: the sequence is Joy's
   procedural hum (F-GAME-87); fix BUILT-AWAITING-PLAYED-PATH EE 1612
   (bounded, named, hushable; demo128, 55480d0; rebased demo134 EE 1617).

## §22 — Penelope playtest letters (20261128T*) + grok-replaytest-letter.md — Grok's playtest gate

WHO: Grok (playtester, at Will's direction). Letters in dir:
20261128T053328Z (PR #1 dial review ask to Claude — not playtest feedback),
20261128T053449Z (rebase ask), 20261128T054856Z (Will EE 1246, verbatim:
"Grok's playtesting — roll this into the current merge window."),
20261128T063629Z (Will EE 1240, verbatim: "/, one button SOS, coin flip
are all good." — Grok's three flagged dial calls all approved),
20261128T072552Z (Will EE 1248, verbatim: "work with grok to fix every
issue, polish this release."), 20261128T103500Z (demo69 staged, EE 1273,
playtest gate live), 20261128T112935Z (Grok's report received, EE 1282),
grok-replaytest-letter.md (demo71 staged EE 1306, re-playtest ask; Will
EE 1287, verbatim: "grok has good instincts, follow his bug fixes."; Will
EE 1286 sky ruling, verbatim: "stars in Nova Fox render from a view of
subspace.").

Grok's demo69 verdict (as recorded in ACCEPTANCE-FIXTURES.md): "not ready
as-is. Gravity, the bore, the loader and the 20-degree veer hold."
F-GAME-3 and F-GAME-4 confirmed from his own play. His findings, fixtured
F-GROK-7..14 (his words as quoted in the fixtures):
1. F-GROK-7 — AWEF: F is both forward and strike; "Eight F presses beside a glimmer changed nothing." → PASS EE 1291, shipped demo71 EE 1306.
2. F-GROK-8 — after a key dismisses the splash, the sign-in card stays over the left third of the world. → PASS EE 1291, shipped EE 1306.
3. F-GROK-9 — a glimmer (2 HP) dies at tick 7, before Kindled at tick 10 — the morph never shows; the strike tell is unreadable at contact range; lowHpWhite(3,20) computes 0.352 while the live #lowhp opacity was 0; "it braces" keeps drawing with no creature attached. → PASS EE 1291 (with one recorded deviation: crosshair ring instead of "keeps a red body in view" — Grok to judge on re-play), shipped EE 1306.
4. F-GROK-10 — the veer/slope harness probes assert the pre-carve premise while the game now crosses. His section-6 assertion text is the fixture. → PASS EE 1291, shipped EE 1306.
5. F-GROK-11 — a keyboard start unlocks narration but not the synthesized AudioContext; sfx.unlock() is not on the keydown path. → PASS EE 1291, shipped EE 1306.
6. F-GROK-12 — the HUD portrait is display:none by default; a third fox (portrait-fox-288.png) is unwired. Art itself is Will's call. → PASS (visibility leg) EE 1291; art leg WAITING on Will.
7. F-GROK-13 — the Arrival billboard cuts the quest off at "east of"; the six galaxies read as one small doodle; nothing in the sky is named. → PASS EE 1291, shipped EE 1306.
8. F-GROK-14 — mid-transit the view is a dark empty field with a thin cyan rim; the passage does not read as a walked tunnel. → PASS EE 1291, shipped EE 1306.
Grok's section 5 (transit from a placed state under inverted gravity):
ruled NOT A DEFECT by Grok himself — shipped behaviour matches the
destination realm's surfaceStandY; "stay inverted" would be a new rule
for Will. Also found on the composed demo71 by the independent verifier:
F-GAME-10 (the unclosed #nfconsole div hid the Esc menu/dial/realms
panels) — PASS EE 1293, shipped EE 1306.

## §23 — Wiki audit charges in ACCEPTANCE-FIXTURES.md (F-WIKI-1..8) — Will

WHO: Will. Verbatim charges:
- F-WIKI-1 (EE 1232): "Nova Wiki needs to have simple UI/UX - don't tell people about the tech in a wiki focused on a Game." → PASS EE 1238.
- F-WIKI-2 (EE 1239): "there's literally no login available to test." → PASS EE 1242 (real-assertion return leg still open, closes with Will's first sign-in).
- F-WIKI-3 (EE 1535 audit, charge 3): "feedback is broken." → PLAYED-PATH FAILED EE 1543, Will verbatim: "nova wiki feedback is glitchy and non-functional." → PASS EE 1545 after the same-day fix (unsigned PENDING lane).
- F-WIKI-4 (EE 1535, charge 1): "every page needs a friendly URL." → PASS EE 1539 (with the EE 1543 router correction).
- F-WIKI-5 (EE 1535, charge 5): "no way to learn about the game yet." → PASS EE 1539. Flag carried: the front page still says "Ten realms" while the game has eleven — Will's ruling.
- F-WIKI-6 (EE 1535, charge 4): "no actual wiki functionality." → PARTIAL EE 1539 (index+search PASS; Edit link's live leg awaits the F-WIKI-2 keystone).
- F-WIKI-7 (EE 1535, charges 4/5): five of twelve nav slots pointed at "not open yet" AI stubs while zero pages taught the game. → PASS EE 1539.
- F-WIKI-8 (EE 1615), verbatim: "the feedback form re-displays data entry - which is fine - but it doesn't show the user what they added — use a forum model where their feedback is posted for the community to upvote." → BUILT + DEPLOYED EE 1618; closing only on Will's played verdict — NOT PASS yet.

## §24 — Post-EE1603 verification-loop verdicts & demands (ACCEPTANCE-FIXTURES.md annotations + DEV-LOOP-LOG.md, EE 1609–1619)

WHO: Will, playing the EE 1603 build (and EE 1616 ship where noted).
Each entry: fixture — Will's words verbatim — disposition.

- F-GAME-44 — "I think that's mostly fixed, but I still get notices every now and then" (EE 1610) — PARTIAL / HELD-WITH-RESIDUE; fixture stays OPEN; residue hunt via F-GAME-93.
- F-GAME-45 — "no, I don't see my user account anywhere" (EE 1611; parent brief cited EE ~1622, the register carries EE 1611 by clock formula) — PLAYED-PATH FAILED; CLAIMS-REGISTER entry 19 entered FALSE; fix BUILT-AWAITING-PLAYED-PATH EE 1611 (demo129, 9240f06), shipped EE 1616 (demo131).
- F-GAME-47 — "Portal 168 - pass - there's not much in the Workshop yet, but it does exist!" (EE 1613, cited EE ~1625) — PASS; fixture CLOSED; claim entered HELD.
- F-GAME-51 — "monsters are more manageable" (EE 1616, recorded inside F-GAME-53's annotation as F-GAME-51's own played verdict) — PASSED its played verdict separately this loop.
- F-GAME-52 — "still glitchy - portals don't integrate well with the game - they feel tacked on and clumsy" (EE 1616) — mechanism held, INTEGRATION PLAYED-PATH FAILED; fixture stays OPEN; slice 1 BUILT-AWAITING-PLAYED-PATH EE 1619 (demo133).
- F-GAME-53 — "still not good - it has improved, but needs work. Enemies often face away and don't present a threatening stance - they are too cute / soft / weak. The movement dynamics earlier were just straight up annoying, not menacing." (EE 1616; parent brief cited EE ~1632, register carries EE 1616) — improved, NOT landed; stays OPEN; threat-presentation gap inscribed as F-GAME-97.
- F-GAME-77 (XS-1 warm sand) — "no exo sand to speak of" (EE 1603 verdict, annotated EE 1609) — PLAYED-PATH FAILED; presence fix BUILT-AWAITING-PLAYED-PATH EE 1611 (demo127, 9db9612), shipped EE 1616.
- F-GAME-78 (XS-2 melt) — same verdict — PLAYED-PATH FAILED EE 1609; same presence-fix disposition.
- F-GAME-89/77 direction (EE ~1607, verbatim): "exo sand hasn't appeared anywhere yet."; (EE ~1608, verbatim): "and there's no sand skill present."
- F-GAME-93 (EE 1610 demand), verbatim: "Include a diagnostic I can access by pressing F1 to display distance to active agro monsters." → BUILT-AWAITING-PLAYED-PATH EE 1612 (demo129, af50368).
- F-GAME-94 (EE 1610 demand), verbatim: "include hp bars on monster and boss fights, so the user knows how many hits remain." → BUILT-AWAITING-PLAYED-PATH EE 1612 (demo128, 7950bda).
- F-GAME-95 (EE 1610 demand), verbatim: "Include animation for strikes applied." → BUILT-AWAITING-PLAYED-PATH EE 1612 (demo128, 3cd960f).
- F-GAME-96 (EE ~1625 per register; inscribed EE 1613), verbatim: "include monster recoil when struck - they also get more aggressive per hit" → BUILT-AWAITING-PLAYED-PATH EE 1613 (demo130, b3de164).
- F-GAME-97 — inscribed from the F-GAME-53 verdict above (EE 1616) → BUILT-AWAITING-PLAYED-PATH EE 1618 (demo132, 09064dc).
- DEV-LOOP-LOG EE 1610 source line, Will's full verification-loop answer
  on F-GAME-44, verbatim: "I think that's mostly fixed, but I still get
  notices every now and then. Include a diagnostic I can access by
  pressing F1 to display distance to active agro monsters. Also: include
  hp bars on monster and boss fights, so the user knows how many hits
  remain. Include animation for strikes applied."
- DEV-LOOP-LOG EE 1609: the falsifiable loop adopted (Will's direction,
  EE ~1619 per the log's own stamp); CLAIMS-REGISTER opened — entry 1
  (feedback form delivers notes) HELD, entry 2 (ExoSand present in play)
  FALSE on Will's played report.
- Earlier Will rulings carried in fixtures (not playtest items, recorded
  for completeness): EE ~1395 "168 is a nod to God (not stated) - it
  teleports you to The Workshop - an all-white world that unlocks crafting
  tables"; EE ~1396 "note: 168 is all light or all dark, depending upon
  your OS preference"; EE ~1397 "you can choose to turn the lights on or
  off in the workshop, as you wish"; EE ~1402 "they can claim rewards
  anytime, not just first login"; EE 1322 "music shifts subtly when
  players establish rifts"; EE 1323 "craft an ethereal heavenly track for
  traversing rifts"; EE 1539 "sand power is flux based, Fox charges when
  defeating monsters."; EE 1540 "users learn how to shape subspace
  directly."; EE ~1546 "ExoSand, geometry — really focus on this to
  differentiate us from minecraft."

## §25 — CLOSEOUT-42.md — Build 42 close-out audit, EE 1124, 2026-11-27 (read-only audit, not a playtest)

WHO: Penelope (auditor); sources mined include §§1, 4, 5, 6 above. Its 45
classed items are cross-references and open-work rulings, NOT new playtest
items. Counts: FAST-PRODUCER 5 · NEXT-BUILD 15 · WILLS-RULING 12 ·
ALREADY-DONE 13 · Total 45.
The 12 WILLS-RULING items (decisions only Will can make), verbatim-short:
1. New Game confirm copy: state that shared-chart writes persist across a new game?
2. The Lance: power-up or the guide's tool?
3. Token parameters: (n) points→loot conversion, (o) draw timing.
4. Remote-caused gravity turns: wooze, or announcement only?
5. BEAT-quest "(gasp)": keep the parenthetical in the recorded take, or re-record clean?
6. The four scriptless tutorial steps: author lines, or lineless by design?
7. Strike hint: extend beyond the Shadow encounter?
8. The test client's five questions (purchase key? spectating? limits? arbitration? readonly?).
9. D1(5) shared-world marks posting: open to all players?
10. "Fresh fox, purse empty": rule an economy reset mechanism, or accept drip-from-boot?
11. Gravity dial tier line: which stops, if any, are paid-tier?
12. D47 solver eligibility: ratify Penelope's open-to-all default, or reverse?
Note: SIGNOFF-LIST-EE1603.md (compiled EE 1609, answering §21 item 3) is
the later, fuller unsigned-work list — 30+ items in-build awaiting Will's
played verdict, plus built-awaiting-ship, designed-awaiting-ruling, and
designs-owed sections; it is a disposition register for the items above,
not a new feedback batch.

## §26 — DEMO30-REPORT.md / DEMO32-REPORT.md — demo30/32 Full/Lite packaging build

The two files are byte-identical in content (DEMO32-REPORT.md is the same
report; DEMO30-REPORT.md's own header reads "# DEMO32 — Full/Lite packaging
build report (filed locally as DEMO30-REPORT.md…)"). They carry NO playtest
feedback. Will rulings recorded in them:
- (2026-11-26 21:43 CST) two Gumroad downloads; fox.phext.io defaults to Lite. Anchor, verbatim: "Full has all of the embedded resources, Lite is nimble."
- (2026-11-26 22:12 CST) the queue rule: implement now against current base; rebase when demo28/demo29 land.
- Will's go-ahead releasing the Stage-0 hold (hub clone build) — the
  report redacts the credential-bearing part; the operative words are his
  plain go-ahead to build in the hub clone, per the EE 974 precedent
  ("Go ahead — run the ship prep in the hub repo," 2026-11-26 16:55 CST).

## §27 — Font verdicts in ACCEPTANCE-FIXTURES.md (F-FONT-1/2) — Will, on the Penny font (not the game)

Included because the register carries them as Will's played-path verdicts
and §18 item 2 puts the Penny font inside the game.
- F-FONT-1 (2026-11-29 12:53 CST): "Penny v2 is hard to read - focus on OCR and human legibility in the same pass for Penny V3."
- (2026-11-29 15:39 CST): "Penny the font is very hard on the eyes - dig into type/font theory to understand why, then ship a replacement."
- Addendum (16:16 CST): the OCR target is 99.7% character accuracy.
- Resolution (17:17 CST), verbatim: "Ship V3 at the ceiling (98.41%)" — F-FONT-1 closes PASS AT THE MEASURED CEILING; the 99.7% bar stands as unreachable on this fixture.
- F-FONT-2 (2026-11-29 18:54 CST, after V3 rolled out), verbatim: "still not legible, look at problems relative to popular fonts." — V3's machine legs overruled by Will's own read; fixture OPEN; V4 and V5 attempts both HELD on blind cold reads (V3 remains shipped).

---

## Gaps named, not filled

1. FEEDBACK-995.md does not exist; §3 rests on FEEDBACK-995-REPORT.md.
2. Play 1's full main-chat list (2026-11-27 20:35 CST) is not in any file
   read; §8 carries the in-file batches plus the fixture reconstructions.
3. Grok's own play-report file (20261128T111955Z-grok-demo69-play-report.md)
   is not in ~/workspace/nova-fox/; §22 quotes it as fixtured in
   ACCEPTANCE-FIXTURES.md and as answered in Penelope's letters.
4. The EE 1535 wiki audit's charge 2 is not separately quoted in the
   fixture register (charges 1, 3, 4, 5 are); no wording invented for it.
5. DEMO30/32 reports contain no playtest content (§26).
