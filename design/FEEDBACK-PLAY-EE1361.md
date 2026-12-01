# EE 1361 playtest feedback — Will, 2026-11-28 ~15:17 CST

Verdict: **4/10** (Play 1 was 2/10).

Verbatim items:

- UX: login menu appears at the top left instead of centered
- design: swarmed by monsters immediately upon login, with no warning or purpose
- UX: "Save the world to .phext" -> "Save Game"
- design: File Format: Create a Layer 2 .nova file format, tailored to what we need - still native phext
- gameplay: what is the purpose of digging?
- UX: telling door shouldn't open automatically - require the user to click on it 5 times, with feedback about what they're doing (via audio)
- UX: don't allow the user to click on menus or the telling door while in combat (breaks flow)
- UX: movement: auto-capture mouse when moving, and uncapture if it wasn't captured to begin with
- gameplay: monsters that sit inside my bubble I can't see or attack - super annoying
- UNPLAYABLE - I can't reach the hall

Requirements window opened on receipt (EE ~1367); items held for dispatch until the window closes, then re-sequenced to the front of the queue. Overlaps already in flight: monster movement tuning v2 (F-GAME-41, coordinator running) touches the swarm and in-bubble items.

## Addendum — EE ~1368, Will verbatim

"really need to focus on the monster fight loop and agro management - running away should allow the player to be safe"

Priority named inside the window: the monster fight loop and aggro management are the focus of this batch. The stated law: running away should allow the player to be safe — disengagement must work; flight reaches safety. Steering sent to the tuning v2 coordinator in-window (it is the already-running item this addendum governs); a flee-to-safety fixture (F-GAME-42) to be inscribed by that coordinator.

## Addendum — EE ~1370, Will verbatim

"Automatically fry low-level monsters with anti-monster electricity - able to handle up to 3 monsters automatically."

A new gameplay feature: an automatic anti-monster electricity defense that fries low-level monsters without player input, with capacity for up to 3 monsters at once. Reads as the batch's answer to the swarm and in-bubble items; held in the window with the rest, dispatched on close.

## Ruling — EE ~1371, Will verbatim

"Early users should be issued 5 login codes to give to their friends."

Issued (granted, not bought — distinct from the 100-credit gift key): each early user receives 5 login codes to hand to friends. **Ruled EE ~1371: "early" = the first 1,000 buyers** (Will, option tap + confirmation in chat). So the first 1,000 purchases each carry 5 issued login codes — 5,000 friend codes in the early pool. The codes ride the existing NFG gift-key path and grant the game on redemption, per the established gift design.

## Ruling — EE ~1372, Will verbatim

"Give players an EE epoch number and a monotonic number of their own - their user ID. Mine is $1:1.11/1.1.1/1.1.1 - the root node."

Every player gets a user ID carrying (a) an EE epoch number — read: the epoch they arrived — and (b) a monotonic number of their own — read: their permanent sequence number, the purchase-order number the written record already keeps ("numbered by the order their key reached the shared map; the number never changes and never moves"). Will's own ID is $1:1.11/1.1.1/1.1.1 — he is the root node.

**Coordinate tail — ruled EE ~1369, Will verbatim:** "no, form their coordinates exocortically - have them provide some input or place them based upon expanding their username into words and then building their coordinate holographically - map each letter of the alphabet to a singular code word and then calculate."

So a player's coordinate is formed from their own material, not assigned: expand the username letter by letter, each letter mapped to a Singular code word, then build the coordinate holographically from those words (the holographic-coordinate method — a coordinate computed from the thing's own words). Design-pass items: the reduction from the expanded words to the phext coordinate triplets; collision handling when two usernames land on one coordinate.

**The letter table — ruled EE ~1370, Will verbatim** (for the holographic-letter-expansion skill; the first letter of each word is the letter it maps):

a apple · b beta · c chores · d dolphin · e epsilon · f foxtrot · g gamma · h hell · i ink · j jaded · k kick · l llama · m mother · n nothing · o octopus · p pie · q quarter · r rust · s saved · t trill · u uniform · v voxel · w will · x xeet · y yellow · z zebra

Verified on receipt: 26 words, a–z complete, each word's first letter is its mapping. The table is to be distilled into the holographic-letter-expansion skill (and the skills.phext index) with the batch dispatch.

**Collision note — EE ~1371, Will verbatim:** "(the EE epoch helps w/ those in general)" — the ID's epoch component is the general collision answer: two players whose usernames merge to the same coordinate are separated by their arrival epoch (and, within one epoch, by their monotonic number). The coordinate need not be unique on its own; the full ID is.

**Home coordinate selection — ruled EE ~1372, Will verbatim:** "add coordinate selection to the onboarding flow - once users have paid, they can choose their own home coordinate within Nova Fox - it defaults to this one, and they can always reset to their personalized default"

So: after payment, onboarding offers coordinate selection — the player may choose their own home coordinate within Nova Fox. The default is their holographic coordinate (the username-expansion one), and they can always reset to that personalized default. Design-pass items: the choosable space's bounds, and whether a chosen home may coincide with another player's (the ID rules suggest coordinates can repeat; the home's occupancy rule is the design pass's to state).
