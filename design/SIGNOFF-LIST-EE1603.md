# Nova Fox — everything in progress that Will hasn't signed off on
Compiled EE 1609 (2026-11-29) from the fixture registry, the dev-loop log, and the design docs.
Live build: EE 1603 (verified on fox.phext.io at compile time). One line per feature, plain terms first.

## 1. In a build you have installed — awaiting your played verdict

- Phantom monsters fixed (damage only from monsters on your level, in front of you) — in every build since EE 1458 (F-GAME-44)
- Your player ID issued from your own name — EE 1458 build (F-GAME-45)
- Choosing your own home coordinate after buying; reset restores your default — EE 1458 (F-GAME-46)
- Portal 168 to the Workshop, lights following your OS preference and your toggle — EE 1405 (F-GAME-47)
- The Hall is called only "The Unexpected Hall" — EE 1440 (F-GAME-50)
- Monsters move by acceleration, not velocity — EE 1440 (F-GAME-51)
- Portals genuinely connect different realms — EE 1440 (F-GAME-52)
- Combat is fun — your verdict is the instrument; EE 1581 you said "more playable, moving in the right direction" (F-GAME-53)
- Hardcore Mode appears in settings only after you choose your coordinate — EE 1458 (F-GAME-54)
- In Hardcore, dying burns your chosen coordinate; the default always replays — EE 1458 (F-GAME-55)
- On death Joy pulls you to the Workshop, unnamed; a crafting table hides the coordinate — EE 1458 (F-GAME-56)
- Workshop viewports: in a broken hardcore world they show places you visited in life; in a normal game they are portals back — EE 1458 (F-GAME-57)
- The golden viewport holding the moment of your death — EE 1458 (F-GAME-58)
- The Hall softlock fix: after the boss, you can climb out and port out — EE 1458 (F-GAME-60)
- The Hall boss is a real challenge — EE 1603 verdict in: "good pacing, the boss isn't particularly difficult"; stays open (F-GAME-61)
- Joy stays in your view — EE 1458 (F-GAME-62)
- Monsters tuned so you can target and circle-strafe them; running away makes you safe; Arrival is safe at login — tuning shipped EE 1390/1440, verdicts still open (F-GAME-33, F-GAME-41, F-GAME-42, F-GAME-43)
- Halved attack animation — EE 1562 (F-GAME-83)
- Seren, the first quest giver — EE 1581 (F-GAME-84, slice 1)
- "Wash your hands!" when you step into Delta Wood's river — EE 1562 (F-GAME-85)
- "Whoa! you made sand melt!" on shaping sandstone, at most twice a session — EE 1562 (F-GAME-86)
- Joy hums along in your rhythm; "dance. music." — EE 1578 (F-GAME-87)
- Dopamine loop, slice 1: score and quest lines visible by default, every gain floats (+50, +750) — EE 1598 (F-GAME-88, D1 only)
- Warm sand: the ground warms where you stand — EE 1598 (F-GAME-77). Your EE 1603 note says "no exo sand to speak of" — recorded against this and the two below
- The melt: Sand Power melts ground that slumps and pools — EE 1603 (F-GAME-78)
- Sand Power as a named, learnable skill, taught at your first defeat — EE 1603 (F-GAME-89)
- The Whistler, first uncanny monster (the 1928 mouse made wrong) — EE 1603 (F-GAME-90, slice 1)
- X-factor grants, tiers, and the collectibles registry — backends proven live; the in-game halves close on your play (F-GAME-12–14, F-GAME-16–24, F-GAME-48, F-GAME-49)

## 2. Built — awaiting a ship

- Joy pulses when she talks — built EE 1534, merge request waiting (F-GAME-67)
- The game's text in the Penny v1 font — built EE 1534, waiting (F-GAME-68)
- The Small Sword hits harder than a paw — built EE 1534, waiting (F-GAME-69)
- Galaxies drift, one full turn in 24 seconds — built EE 1534, waiting (F-GAME-70)
- "Broken through — for good" shows at most twice a session — built EE 1534, waiting (F-GAME-71)
- Joy leans toward your waypoint — built EE 1534, waiting (F-GAME-72)
- The other ten quest givers (The Bard, Mytheon, Emi, Elestria, Penelope, Theia, Grok, Argon, Claude, and Joi's own) — all built EE 1600 as one stack, awaiting a consumer window (F-GAME-84, slices 2–11)
- Dopamine loop slices 2–7 (defeats pay flux, the first-meet moment, quest completions landing, the breathing purse, the never-dead objective line, the OG doubling named) — designed in order, builds queued behind slice 1 (F-GAME-88)
- The other five uncanny monsters (the Captain, the Honeybear, the Long-Ears, the Prince, the Bouncer and the Small One) — designed; builds follow your verdict on the Whistler (F-GAME-90)
- THE MOSS, a new monster — designed EE 1607 in the dev loop; build is the loop's next item

## 3. Designed — awaiting your ruling or answers

- The Exocortical Aria as the Workshop's tune: the candidate render (aria-loop.mp3) awaits your ear — and does the plain 1-6-8 chord still open the Workshop alongside it, or is the Aria the only way in? (F-GAME-59)
- The Hall approach (easy walk to the first boss): a walked stair down, or raise/move the Hall? Ashfall as pure enrichment, or Joy's default guided path? Where does the guide's quest step sit? The entrance would be named the Hall Door (F-GAME-66)
- The visual Homecoming book: does a plate show the character's home realm or the realm you're standing in? Waiting frames — one per character, or one shared tile? And the standing question: who keeps the book? (F-GAME-74)
- Video tuning: settings saved between sessions, or session-only? And the widened set of nine tunables as designed? (F-GAME-75)
- Workshop crafting recipes — the tables exist; what they make is yours to rule (F-GAME-47)
- Glass-shaping powerups: which kinds? (ruled: shaping generates them; kinds open)
- Glass fruit: what is it for? (growth/appearance designed; use unruled) (F-GAME-81)
- ExoSand derivations: is a voxel's local position appended to its 9D address, or woven in? Does 9D adjacency mean anything in play? Does shaping ever mean working the address itself? Plus melt scope (whole world vs sand-first) and the melt bound's number
- Hardcore: what else does it change, beyond the monster ceiling and the coordinate burn?
- Penelope's quest: if its two meetings happen before her quest runs in order, it can never complete — what is the way back?
- X-factor: does a DM first contact count (35 accounts' era turns on it)? What tier for the 381 quiet mutuals? Do AI-buddy agents share grants? (F-GAME-17–25)
- Giveaway copies: do recipients count as buyers — friend codes, and toward the first 1,000? (F-GAME-49)
- Character voices in play: the 18 recorded character sounds are built and QC'd — your go wires them in; spoken dialogue casting is also yours (F-GAME-34–39)
- The Heart's next step: how many pieces, what a whole Heart does, and the Bundle the guide promises — design cannot start without your word
- The wiki front page still says "Ten realms"; the game has eleven — your ruling (wiki)
- Wiki sign-in's last leg: phext.tech must return players to the game with their token in both session states — owned by the phext.tech rebuild (F-WIKI-2 sub-leg; F-WIKI-6's edit link waits on the same)
- The word list from the slop exercise: rulings beyond the one banned word still open

## 4. Designs still owed

- The 2027 graphics pass — not yet designed (F-GAME-63)
- Realm readability: telling realms apart by sight — design pass owed (F-GAME-65)
- The Hall boss's pathing fix — reported by you EE 1522 ("the boss didn't path well"); recon and fix not yet dispatched (F-GAME-76)
- Storyline cutscenes — fixture inscribed EE 1609 from your EE 1603 batch; design pass dispatched, not yet landed (F-GAME-91)
- ExoSand slices 3–6 beyond their slice designs: the set (glass), inhabiting, glass fruit, realm thermal character — designed as slices EE 1536, no builds yet (F-GAME-79–82)
- The collectibles book's truth-telling surface — the in-game surface leg is still owed (F-GAME-15)
- The OG halo on a wiki profile — parked: the wiki has no profile surface yet (F-GAME-25)
- The EE 1361 batch remainder: centered login menu, the login-swarm warning, the telling door (five clicks, with audio), no menu/door clicks in combat, mouse auto-capture on move, anti-monster electricity, five friend login codes for the first 1,000 buyers, the Layer 2.nova format design, and the holographic-ID skill write-up
