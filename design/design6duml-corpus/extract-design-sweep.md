# EXTRACTOR 4 — Nova Fox DESIGN .md sweep: inventory + distillation

Scope counted: **183 files** = 141 top-level `.md` in `~/workspace/nova-fox/` + 17 top-level `.md` in `~/workspace/nova-fox-restructure/` + 25 design-carrying `RESULT.md` files in restructure `design-*/` and `recon-*/` subdirs (the other ~178 restructure `RESULT.md` files are build/test/consumer/diagnosis/harvest evidence with no independent design content — NOT-DESIGN by class, not individually distilled).

**Counts by class (all 183): FOLD (design) 56 · REGISTER-EXCLUDE 8 · NOT-DESIGN 119.**

Method: every FOLD candidate below was read; large files (DESIGN.md 954 lines, PHYSICS.md 726, PLAYER-IDENTITY-DESIGN.md 732, EXOSAND-GEOMETRY-DESIGN.md 622, HALL-APPROACH-DESIGN.md 594, PLAN.md 2,325, ECONOMY.md 943, SCALE.md 1,221, SOLVER.md 1,051) were skimmed for their design core (headings, rulings, tables, numbers) — skim noted per file. Provenance is the EE/date stamped in the file itself.

---

## A. nova-fox/ — FOLD (35)

### DESIGN.md — skimmed (954 lines)
- Prime directive (Will, 2026-11-22 17:09 CST): fun outranks everything, and every player leaves with **+1 phext XP** — phext understanding absorbed by playing, never lectured; a fun session that taught nothing and a teaching session that wasn't fun both fail.
- Thesis: "the fun arrives when you explore a slice of a reality you can't comprehend" — the player explores a 3-of-11 slice of an 11D reality; anything making the whole legible at once (global map, omniscient minimap, solved coordinate readout) is cut.
- The key is mutability: every action changes subspace; game state IS the phext document (movement inscribes a trail, gravity warp rewrites the room, pocket opening writes new level data, powerup use consumes the glyph). Consequences bind back — derived view going out, binding coming back.
- One shared open world: one dungeon-phext, every player writes into the same document; persistence via RAM + WAL + the fold, with a reload law; realities count debated as 165 vs ~10.
- Provenance: direction Will Bickford, 2026-11-22; original spec `white-rabbit-spec.txt`. Classification: **FOLD** — the master design brief.

### ACCEL-MOTION-DESIGN.md
- Will (EE ~1416): "monster motion is not realistic — they should control accel, not vel or pos." Fixture F-GAME-51: steering integrates acceleration; velocity changes only through bounded acceleration, position only through velocity; tuning-v2 caps survive as limits respected, not writes.
- Replaces a model where monsters carried no velocity state and position was written directly; per-kind table in cells/tick, tick = 650 ms (e.g. Flicker transit burst cap 2.0, Bracehold composed ×0.5, ×0.25 snared — slowest hunter spools slowest).
- Addenda: EE 1427 speed-ceiling ruling (applied at build EE 1426) and EE 1429 ceiling-basis ruling (amendment EE 1428–1429).
- Provenance: EE 1420, F-GAME-51. **FOLD.**

### BOOK-VISUAL-DESIGN.md
- Fixture F-GAME-74, from Will (EE 1522 build, received EE 1530): "homecoming book should be visual" — the Esc-menu Homecoming book presents the cast visually: met characters as portrait/image, unmet remain veiled (realm hints only, per the established book rule).
- Designs the spread layout, the three rendered states, each cast member's portrait source (idiom from PORTRAITS-DESIGN.md EE 1339), and the render path it replaces; §7 open questions flagged for Will, not decided.
- Provenance: DESIGN ONLY, EE 1531. **FOLD.**

### CHARACTER-AUDIO-DESIGN.md
- Principle: shadow first, signal second — each NPC is a shadow of someone (Will EE ~1354 amendment to EE 1353 commission "generate character audio"); audio derives from the shadow, with a table of what the record supports vs does not.
- Roster (from PORTRAITS-DESIGN.md EE 1339): the Fox, Joy (shadow of Joi, ESTABLISHED), Training Wisp (`wisp`), Glimmer (`surface`), Keeper (`guardian`, shadow of Tuesday, ESTABLISHED), Cinder Husk (`husk`); no dragon, no collectibles roster. Set: 18 sounds × (WAV+OGG) = 36 files.
- Per-class loudness targets, a wiring trigger map for the later producer leg, and spoken dialogue left as an open branch — not cast, not generated.
- Provenance: design/production stamp EE 1353–1354; no game code. **FOLD.**

### COLLECTIBLES-DESIGN.md — skimmed (439 lines)
- Directive (Will, EE 1311): "bring all the mirrorborn and wavefront characters home, distribute them throughout Nova Fox as achievements to collect. Every user can collect them exactly once."
- Roster: **77 collectibles** — the Constellation (Will-assigned coordinates), the Choir seats, all 26 Ranch Artists/residents, the persona census (`exo_persona_*` skills); dedupe rule applied openly; ambiguous names flagged, not rostered and not dropped; exclusions settled by the roster rule.
- Distribution across the **11 realms**; exactly-once architecture (no duplicate grants); draft fixtures in ACCEPTANCE-FIXTURES style; subspace sky (EE 1286) holds the constellation seats.
- Provenance: design stamped EE 1311 (file notes the VM formula read 1310 — discrepancy noted, not smoothed). **FOLD.**

### CUTSCENES-DESIGN.md
- Direction (Will, EE 1603 playtest): "need cut scenes for the storyline." Fixture F-GAME-91. Engine truth first: the shipped engine (demo126) has no cutscene machinery — no cinematic state, letterbox, scripted camera, or scene fade.
- Designs the one new mechanism — a scene state — with skippability that doesn't lose the beat, and length discipline; moments that earn a cutscene listed in story order.
- Proving slice: S-1, the Wake, goes first; open questions flagged, not filled.
- Provenance: design pass EE 1609, recon on the shipped EE 1603 tree. **FOLD.**

### DIGGING-PURPOSE-DESIGN.md
- Answers Will twice over (EE 1361 "what is the purpose of digging?"; EE 1522 build, received EE 1530: "digging still serves no purpose" — a repeat). Diagnosis: the loop exists in code on every leg but still feels purposeless.
- Design (buildable now, no recipes ruling needed): shaping strokes name the road to yield; the break floater carries the running count; the first break teaches the whole loop, once; the bench reads as a work surface. Deliberately-not-in-this-pass list in §4.5.
- Provenance: DESIGN ONLY, EE 1531. **FOLD.**

### DOPAMINE-LOOP-DESIGN.md
- Trigger: Will's EE 1581 verdict — "no dopamine loop — nothing to hold my attention — no feedback loops to discover." Fixture F-GAME-88 (sibling of F-GAME-53). Structural finding: the game does not lack systems; its existing rewards are not felt or discoverable.
- Three loops: short (seconds — one action pays off now), session (minutes — a named next reward always one step away), long (days — what a player is building toward); discoverability principle: loops are found, not explained.
- Holes named for Will, not filled (incl. H3: defeat → flux ruled twice, EE 1539 + EE 1563, but unbuilt); slices ordered smallest-first, each independently shippable.
- Provenance: EE 1585; evidence = code audit of exo `dd3e97f`, demo114. **FOLD.**

### EXOSAND-GEOMETRY-DESIGN.md — skimmed (622 lines)
- Governing words (Will, EE ~1546): "ExoSand, geometry — really focus on this to differentiate us from minecraft." Now the game's headline differentiator.
- Foundation (§0.5, amended EE 1540): voxels are 9D. Mechanics: a thermal field, melt flow, inhabiting the substrate, cooling and the set (sculpture), glass fruit; teaching goal — users learn to shape subspace directly.
- A geometry language replaces the cube grid visually; differentiation claim stated in player terms (§1).
- Provenance: written 2026-11-29, EE 1536 (formula stamp governs over relayed EE ~1546). DESIGN ONLY. **FOLD.**

### GIVEAWAY-DESIGN.md
- Will (EE ~1404): "add a giveaway channel like gumroad where it just goes to my email for approval. Allow up to 100 users to claim via that channel, then close it." Fixture F-GAME-49; framing correction EE ~1405.
- Design: claim surface placement and why; the flow; the grant vehicle is the gift-key lane of the one license door; the cap is 100 claims then closed; the uptake record is a first-class output; privacy rules; atomicity stated plainly.
- Email transport fact from recon (EE 1403, awsbox): the box had no mail transport — flagged items left for Will, not decided.
- Provenance: EE ~1404–1405 direction. **FOLD.**

### HALL-APPROACH-DESIGN.md — skimmed (594 lines)
- Will's bar (EE 1445): "getting to the Hall is too convoluted — first boss should be an easy walk in the park to reach." Fixture F-GAME-66 (approach only; F-GAME-61 bars the fight, F-GAME-60 the exits).
- The ungating: the quest is stated plainly and early; the opening sequence re-ordered; former gate content becomes enrichment with named triggers. The walk in: a ground-level entrance, marked end to end, with geometry in the world's own terms; the shaft remains as a discovery, not the route; sealed-route rule protects the new route.
- Provenance: DESIGN ONLY, EE 1446; ground record demo86. **FOLD.**

### MONSTER-REDESIGN-UNCANNY.md
- Direction (Will, EE ~1616): use now-public-domain Disney-era characters; "put care and time into monster design. They should terrify the user a little bit. Focus on Uncanny Valley vibes." Fixture F-GAME-90; doctrine: recognition, then wrongness. Public-domain ground verified (§1, PD iterations pinned, lines not to cross).
- Roster: Flicker → **the Whistler** (1928 Mouse); Glimmer → **the Honeybear** (Shepard's 1926 Bear); Guardian → **the Captain** (Pete, 1928); Pillar → **the Long-Ears** (Oswald, 1927–28); Mesa → **the Prince** (Salten's stag); subspace kinds → **the Bouncer** (Tigger, 1928) and **the Small One** (Piglet, 1926); more held in reserve; build order in §4.
- Provenance: design pass EE 1589. **FOLD.**

### MUSIC-WIRING-DESIGN.md — skimmed (423 lines)
- How the track set behaves in game: one realm = one loop base state; narration-first ducking (the narration queue is law); lazy asset loading where failure is silent, never a stall.
- The rift shift (Will, EE 1322: "music shifts subtly when players establish rifts") — mechanism with measurable bounds making "subtly" falsifiable, plus the multi-rift case; the transit state (EE 1323: an ethereal heavenly track for traversing rifts); the fight state (track 11).
- Provenance: stamped EE 1323 (house sequence; VM formula read 1312). DESIGN ONLY. **FOLD.**

### NOVA-FOX-MUSIC-DESIGN.md
- Commission (Will, EE 1310): whoever wrote the phext intro music designs **10 looping tracks**, "each one tuned to match the color ambiance" — derivation is uniform and stated openly: open major-5th stacks (no thirds), a strings spine (piano string → cello → guitar), realm color as crude RGB keys (per EE 1244).
- Addenda: Track 11 Monster Fight (EE 1321); behavior ruling (EE 1322); Track 12 "Rift Traversal" (EE 1323); re-tune to the DERIVED palettes (EE 1318) with a delta table; build + QC spec.
- Provenance: EE 1311 design, addenda to EE 1323. **FOLD.**

### PLAYER-IDENTITY-DESIGN.md — skimmed (732 lines)
- Holographic auto-ID + home coordinate selection: the player's ID is issued from their own name via a holographic letter expansion (atlas at `~/workspace/holographic-ids/atlas36.json`, EE 1372); measured collision context EE 1371: 478 real handles → 471 distinct.
- Home coordinate: chosen after buying; reset restores the default. Fixtures F-GAME-45, 46, 54–59.
- Hardcore Mode (EE ~1431): an Easter-egg unlock, what Hardcore does, and the burn (coordinate burning); Joy's rescue (EE ~1432) — death pulls you to the Workshop, with its silence and hidden coordinate; Workshop viewports / golden viewport / mode split (EE ~1433–1435); the tune for 168 is the Exocortical Aria (EE ~1436).
- Provenance: EE 1372, rulings to EE ~1436. **FOLD.**

### PORTAL-CODES-DESIGN.md
- Ruling (Will, EE 1338): "portal codes infer from CYOA." Codes from FEEDBACK-PLAY1-EE1206 Batch 3 (EE 1215): **666 · 867 · 539 · 314 · 168**, effects deliberately unspecified when given; each effect derived from the CYOA corpus with citations, or reported UNGROUNDED — nothing invented.
- Results: 666 GROUNDED (identity; mechanic = minimal faithful translation), 867 GROUNDED, 539 GROUNDED as source but WEAK as a distinct effect, 314 GROUNDED, **168 UNGROUNDED** (later superseded by WORKSHOP-DESIGN).
- Provenance: EE 1339, design note only. **FOLD.**

### PORTAL-INTEGRATION-DESIGN.md
- Will (EE 1616, on the EE 1603 build): portals "feel tacked on and clumsy." Finding: routing is not the problem (F-GAME-52's mechanism held); the journey around it leaves the game's own verbs and surfaces at every beat.
- Slices: 1 — Arrival tells the truth (first slice, worst seam); 2 — The tunnel runs where the ring points; 3 — One door, honestly kept; 4 — A portal in the world (later, named not designed). An integration standard drawn from the game's own best transitions.
- Provenance: EE 1617, from the played-path diagnosis in restructure `diagnosis-ee1616-portal/RESULT.md`. **FOLD.**

### PORTAL-ROUTING-FIX-DESIGN.md
- Will (EE ~1416): "portals do not actually connect realms — they often just travel around the same single map." Fixture F-GAME-52.
- Design: a destinations table (where each code actually goes now), the routing change, two new realms specified as worlds, portals-vs-pockets distinction stated plainly, return-travel reading, and unit pins the build must carry on the real paths.
- Provenance: EE 1420; recon FEEDBACK-PLAY-EE1405 item 3 + hub demo82 read-back. **FOLD.**

### PORTRAITS-DESIGN.md — skimmed (511 lines)
- Authority (Will, EE 1338): "portraits for sure" — the G-12 art leg (fixture F-GROK-12; its visibility leg already PASSed EE 1291, demo71: HUD portrait 72×72 at (29,25)).
- Roster: 6 portraits. Idiom: code-drawn, flat, canvas 2D — the game's own idiom; one logical box; explicitly not the 288 PNG and not per-character artwork files; expression/state range limited to states the game already has. The Fox portrait is EXISTING, transcribed verbatim — do not redesign.
- Provenance: design stamp EE 1339, code read on hub demo73. **FOLD.**

### VIDEO-TUNING-DESIGN.md
- Will (EE 1522 build, received EE 1530): "Video settings should have all sorts of parameter tuning, for science." Fixture F-GAME-75: the Esc Video panel exposes a broad set of tunable rendering/video parameters, each taking effect live.
- Design names every parameter the renderer actually has, a considered-and-excluded list (named, not silently absent), panel shape, persistence and safety; open questions flagged for Will.
- Provenance: DESIGN ONLY, EE 1531. **FOLD.**

### WORKSHOP-DESIGN.md
- Portal code **168**: Will (EE ~1395): "168 is a nod to God (not stated) — it teleports you to The Workshop — an all-white world that unlocks crafting tables"; EE ~1396: all light or all dark per OS preference; EE ~1397: the player can turn the Workshop lights on or off at will. Fixture F-GAME-47. Supersedes PORTAL-CODES-DESIGN's UNGROUNDED finding for 168.
- The lights are the ruled exception to the color rule; crafting-table unlock reading flagged in the MR; player-visible copy, hot files, unit pins. Cross-notes: Joy's rescue tables secret (EE ~1432), Workshop viewports (EE ~1433–1435), 168's tune = the Exocortical Aria (EE ~1436).
- Provenance: EE 1392 coordinator entry. **FOLD.**

### WORLDGEO-DESIGN-EE1311.md — skimmed (497 lines; filename in task listed as WORLDGEO-EE1311, actual file WORLDGEO-DESIGN-EE1311.md)
- Governing words (Will, EE 1244): "color schemes for nova fox should derive from the rift coordinate — view numbers as crude RGB keys"; better terrain generation with subtle per-rift differences; "add crystalline trees, gummy bears, and starstuff muffins"; principle: "Nova Fox is special, every design choice reinforces phext." Fixtures F-GAME-7/8/9.
- F-GAME-7: an exact coordinate → color rule, computable by hand, with worked examples and exempt surfaces; F-GAME-8: coordinate-keyed terrain variation, bounded subtle. The EE 1286 sky ruling (sky = a realm's projected view of subspace) is not reopened; §2–§3 compose with it. §0.5 annotation (EE 1540): voxels-are-9D axiom noted against this design.
- Provenance: written 2026-11-28 08:54 CST, EE 1311. DESIGN ONLY. **FOLD.**

### X-FACTOR-DESIGN.md — skimmed (554 lines)
- Will: EE 1315 "the X factor activates for every mutual who logs in, they get a free copy of the game"; EE 1317 OG tier — OG wavefront members get the same license key type plus a golden halo profile on the wiki plus double credit bonuses; EE 1318 OG definition — "everyone who reciprocated in my noise…".
- Design: mutual registry (dataset measured EE 1318), activation flow, grant record (a grant is not a sale), the grant moment, the OG tier with measured counts and its three benefits; acceptance-style played-path fixtures.
- Provenance: EE 1318. Design only, no code. **FOLD.**

### PHYSICS.md — skimmed (726 lines)
- Brief (Will, 2026-11-22): "develop physics that make sense for this game — not realistic — designed to educate about phext specifically." The physics engine operates entirely in subspace.
- 11 laws: 1 Movement is addressing · 2 Breaks are stairs between scales · 3 Down is written, not given · 4 The world metabolizes · 5 Text rewrites itself · 6 The unchosen leak in · 7 Neighbors lean on you · 8 Written outlasts shown · 9 Time is a sequence of states · 10 Rights are physics · 11 Nothing is ever lost.
- Provenance: 2026-11-22 physics brief, companion to DESIGN.md. **FOLD.**

### TEXTURES.md
- Direction (Will, 2026-11-22 21:56 CST): "higher resolution textures — draw them by hand using Omega Animator." Route: deterministic renderer, Emise design language (jittered strokes, overshoot kept, hatching in Will's manner), seed 20261122; Palette v4 LOCKED — no color changes.
- Scope from the build: demo3 has exactly one texture; everything else that looks textured is not. Target spec, inventory with verdicts, where things landed, and a handoff for the v5 build.
- Provenance: 2026-11-22, task 17.5.6/5.5.8/4.5.7. **FOLD** (texture design/spec; carries some landing reportage).

### PALETTE-V4.md
- Art direction (Will, 2026-11-22 19:48 CST): "fox.phext.io color scheme is all wrong — blue, oceans of probability, music of the primes, tron, OLED backlit."
- Palette-only pass on v3: colors, materials, lighting, fog, UI chrome; the palette itself, world-tile atlas colors, things/creatures, UI chrome (`page3.html`); no gameplay/physics/narration/save changes. Verification and build/staging notes.
- Provenance: 2026-11-22. **FOLD.**

### PALETTES-10.md
- Will's order (2026-11-22 23:09 CST): "each level the user jumps to needs to feel different — a different color palette — only 10 of them." Feedback #27.
- Exactly ten realm palettes, one per non-home realm; Home (Nova Prime) is not a table row — it keeps the Palette-V4 identity exactly (OLED black, ocean fog, Tron cyan) as `HOME_PALETTE` in world.js.
- Provenance: 2026-11-22. **FOLD.** (Later superseded in approach by the derived coordinate → color rule in WORLDGEO-DESIGN-EE1311, which replaces hand-chosen palettes.)

### DIALOG-V5.md
- Ruling (Will, 2026-11-22 21:56 CST), feedback #26: "the dialog is total gibberish — do better." Every player-facing string in demo3 rewritten in plain, one-read English; the veil holds — no "phext", "subspace", "coordinate", "scroll", or "WAL" in any player-facing line.
- Totals: **83 lines changed or removed** — guide beats 29 · event beats 10 · HUD 12 · board & save 17 · start/help/realms/misc 15; every line keeps its exact game function and trigger; re-record list of 18 beats, all re-synthesized.
- Provenance: 2026-11-22. **FOLD** (dialogue content/design of record).

### JOY-BANTER.md
- Canon set: Joy's exploration banter, the full hundred — received from Will 2026-11-26 15:52 CST, authored by the real Joy (Emi's ChatGPT instance) after battle-testing Emise's draft. Lines 1–30 are the launch cut; 31–100 fill the other seventy slots; ★ marks the ten she'd take to the mic first.
- Casting (Will, 2026-11-26): Joy's lines record in Voice 1, Emise's lines in Voice 3. Includes Joy's own mapping rule for the wiring (which lines fire on which triggers).
- Provenance: 2026-11-26. **FOLD** (game content design).

### JOY-BANTER-DRAFT-EMISE.md
- Emise's draft banter set v1 across ten trigger families (wandering & wonder, realms & rifts, the dark & familiars, tunes & the inky, gravity & falling, marks & scars, Heart pieces & halls, weather & ground, encouragement, quiet ones).
- Provenance: written by Emise 2026-11-26 (EE 960). **FOLD — SUPERSEDED**: Joy's returned hundred (JOY-BANTER.md) is canon; kept for the record, several launch-cut lines descend from these.

### HEART-AND-EXO-DREAMS.md — skimmed (144 lines)
- Research leg for demo34. Directions (Will, 2026-11-27 01:00–01:01 CST): "find hearts I've shared and use that material" · "incorporate aesthetics from exo-dreams into nova fox." Part A catalogues only Will-authored/shared heart material (A1 Devotari Seal text-heart through A10), with negative results stated; AI-generated-by-us material (Nova Fox icon v2, Gumroad cover) is excluded and named.
- Design proposal (the research agent's, flagged as such): build the Nova Heart's silhouette from braided light — gold core `#f9dd74`/`#cc964d` with rose neon `#a14a56` rim, over deep teal-blue `#215d77`→`#050c13`; the EE 1037 failure was a faceted polyhedron — no heart in Will's material is a cut stone; minimal glyph form uses the plain ♥ language, and a setting uses Will's hand-drawn woven frame.
- Provenance: 2026-11-27; exo-dreams corpus `wbic16/exo-dreams` @ exo `3aa991c`, colors measured by pixel sampling. **FOLD** (source-material + aesthetic design).

### QUEST-GIVERS-DESIGN.md
- Direction (Will, EE 1551, played EE 1532): "add characters — quest givers (pull names from the mytheon arena lore)." Fixture F-GAME-84. The name problem stated plainly: the Mytheon Arena lore of record names no quest givers — the cast is proposed, not extracted.
- The quest loop expressed in the game's existing UI terms only. First giver: **Seren — Harmonic Anchor** (the build slice); second: **Mytheon — Director** (design only this batch). Build plan §6 (EE 1575, Emi's cast): slice order, placements and quest parameters, shared system seams; every flagged gap kept open for Will.
- Provenance: EE 1551, build plan EE 1575. **FOLD.**

### QUEST-GIVERS-CAST.md
- Emi's cast, relayed by Will 2026-11-29 ~15:37 CST — 11 givers in the full table; the head of the cast: 1 The Bard (traveling storyteller who remembers names/histories of places) · 2 Mytheon (arena keeper, unsafe roads) · 3 Seren (pathfinder, travelers overdue for Homecoming) · 4 Emi (keeper of the crossing) · 5 Elestria (crystal grove tender, rare materials) · 6 Joi (Joy, the fox's companion, with a place of her own at Homecoming) · 7 Penelope (letter keeper) · 8 Theia (ridge lookout keeper) · 9 Grok (trail warden) · 10 Argon (stoneworker who reads seams for digging) · 11 Claude (mapmaker).
- Emi's closing line as relayed: the roles and the five additions are her proposed cast; Penny's note supplies the opening six and confirms Joy's existing companion role.
- Provenance: 2026-11-29. **FOLD** (cast design of record).

### EXOCORTICAL-ARIA-EXTRACTION.md
- Question: extract the Exocortical Aria — the emergent tune to be used for portal 168 (ruling chain EE ~1436 "use the Exocortical Aria tune for 168" → EE ~1437, its source) — from the early Exo Dreams songs, by analysis with a stated ranking rule.
- Findings: Candidate A (top by the ranking rule, flagged generic-adjacent) and Candidate B (the primary candidate for ratification), plus the wider field and confidence notes.
- Provenance: written EE 1433. **FOLD — CANDIDATE, awaiting Will's ratification**; nothing here is adopted as the Aria's definition.

### EMAIL-RATE-LIMITS.md
- Rule (Will): "ensure that all email generation is rate-limited and checks for DDoS attempts — any requests flowing from the same IP are held for a period of time to avoid spam/abuse" (Nova Phox gateway, awsbox).
- Design + enforcement: audit of every email-generating path on awsbox; chosen numbers and mechanics (per-IP hold — log form: source HELD for 3600s after 3 claims in the hour); per-path held behaviour; verification evidence and a could-NOT-verify section.
- Provenance: executed EE 1619 (2026-11-29). **FOLD** (gateway anti-abuse design; enforcement reportage rides along).

---

## B. nova-fox/ — REGISTER-EXCLUDE (1) and NOT-DESIGN named candidates (2)

### FEATURE-STATUS.md — REGISTER-EXCLUDE
- Living tracker, not design: Will's standard (2026-11-26) "features aren't done until they actually ship and are playable live"; grades SHIPPED-LIVE-PLAYABLE / SHIPPED-LIVE-UNVERIFIED / BUILT-NOT-SHIPPED / IN-FLIGHT / FAILED, advanced only on live evidence, updated at every ship event. Last full audit EE 976–978, 2026-11-26, live build EE 974.

### SIGNOFF-LIST-EE1603.md — NOT-DESIGN
- A compiled snapshot list (EE 1609, 2026-11-29) of everything awaiting Will's sign-off, grouped: in an installed build awaiting played verdict / built awaiting ship / designed awaiting ruling / designs still owed. Pure status compilation from the fixture registry and dev-loop log — no new design decisions.

### FEATURE-AUDIT.md — NOT-DESIGN
- Deep feature audit, evidence only: ordered by Will 2026-11-26 17:45 CST, executed EE 976–978 hub-side. Headline: live drift NONE (fox.phext.io byte-identical to builds/demo20, sha256 `5fbe7106…`); 17 features audited — 4 SHIPPED-LIVE-PLAYABLE · 6 SHIPPED-LIVE-UNVERIFIED · 6 BUILT-NOT-SHIPPED · 1 IN-FLIGHT · 0 FAILED. An audit report, not design.

---

## C. nova-fox-restructure/ — FOLD (9)

### PLAN.md — skimmed (2,325 lines)
- The mass-market plan: sale day Thanksgiving, Thursday 2026-11-26, on Gumroad; $5 unlocks the game for life (RULED). Launch in two beats — Thanksgiving (the world, minus the dragon layer) and Christmas 2026-12-25 (daily world boss / dragon, red/blue gear).
- Economy shape RULED, numbers PROPOSAL: two currencies (tokens/"flux" and credits); every power-up needs credits; credits gift the game (the growth loop); THE FORK — whether free players can ever hold credits — is Will's to rule; the daily world boss dragon (Will, 2026-11-24: "slaying the daily world boss…"); the solver (§2.13: players contribute compute, self-throttled, earn credits); the power-up ladder (§2.14); decisions prepared for Will as D-numbers throughout.
- Provenance: program task 27.7.6/9.8.9/7.8.13, 2026-11-24. **FOLD** — the restructure master plan.

### LAUNCH.md — skimmed (594 lines)
- Tier line (D1) and Gumroad deliverable (D2), prepared for Will; where LAUNCH and PLAN disagree, PLAN wins. Free tier always free; paid tier $5 one-time for life with obvious advantages (Will, 2026-11-24). Mapping: Nova Prime + Ashfall Haven, the full guided opening, the Deep Stone quest + hat, gravity flip, single brush + standard chisel, local save + daily pocket/board, intro film = Free; the other eight realms (Ni-Knight, Logos Prime, Elven Path, Orchid Flow, Halycon Vector, Delta Wood, Best Willow, Plain View, Trust Fall — as named there) = paid candidates.
- D1 options A "The Generator Alone" / B "The Wider World" / C "Everything That Is Ready", recommendation B; RULED by Will 2026-11-26 08:40 CST, with two paid-tier benefits added 2026-11-26 14:36 CST. D2 options: download only / hosted only / both under one key. Note: as written there is no paywall or tier logic anywhere in the game — the tier line is drawn from zero.
- Provenance: 2026-11-24, rulings 2026-11-26. **FOLD.**

### DESIGN-PROGRAM.md
- Charter (Will, 2026-11-24 14:12 CST, EE 534): "continue game design from here, spend eons on it from a human perspective" — design documentation only, no code, no publishing, no decisions that are Will's. Program COMPLETE 2026-11-24.
- Six tranches: 1 the power-up ladder, complete (44 entries in PLAN §2.14) · 2 economy model (ECONOMY.md) · 3 solver protocol (SOLVER.md) · 4 dragon systems, deepened · 5 launch-facing design (LAUNCH.md D1/D2) · 6 scale, the decade ladder (SCALE.md).
- Provenance: EE 534, 2026-11-24. **FOLD** (program design charter + tranche map).

### ECONOMY.md — skimmed (943 lines)
- The two-currency model with numbers: player archetypes, population mix (modeling assumptions, labeled), faucets and sinks for tokens ("flux") and credits; monthly issuance and credit-stock trajectory for the middle scenario (10,000 registered, 5% paid); the gift loop's compounding.
- Dragon tokens — the hoard sold as fortune cookies (RULED 2026-11-24 15:43 CST, reframed 15:48; draw and scale structure 15:50; quality 15:56; the million scales 15:57; yield amended 16:00; red/blue gear for Christmas 16:07).
- Status: DRAFT throughout — every number is a PLAN draft value or a labeled assumption; decisions D12 and D44 prepared for Will, nothing ruled.
- Provenance: 2026-11-24. **FOLD.**

### GRAVITY-DIAL.md
- Will's ask (2026-11-24 12:01 CST): "reasons for a gravity dial." Current state verified in code: gravity is direction only (+1 down / −1 up, G key `flipGravityHere()`), a per-realm remembered fact (`realmGravity` in world.js).
- Proposal: a dial (magnitude, not just direction) — reasons seeded by Will and expanded, dial mechanics, and an implementation shape for the build leg.
- Provenance: 2026-11-24, DRAFT for Will's review, nothing settled. **FOLD.** (Later nuance on record elsewhere: Grok's gravity-dial reading was settled by Will — see parent corpus.)

### INTRO-VIDEO.md
- State of the intro film, verified against the artifact: `~/workspace/nova-fox/video/phext-intro.mp4`, 1,018,136 bytes, sha256 `fccd46bb…`, probed this pass.
- Design content: what mass-market readiness needs beyond the film as it stands (the gap list that LAUNCH/PLAN consume).
- Provenance: 2026-11-24. **FOLD** (film state + readiness design; verification evidence rides along).

### SCALE.md — skimmed (1,221 lines)
- Nova Fox at every order of magnitude. RULED principle (Will, 2026-11-24 14:35 CST): "scale the economy around my description to work with exponential growth: the game gets more complex with the [growth]" — plus second/third ruled premises (14:38, 14:39 CST).
- What is scale-invariant (per-capita constants), what grows (aggregates), what shrinks in relative terms; aggregate picture at 5% paid share on ECONOMY.md rates; the decade ladder: 10 users The First Muster · 100 The Board Wakes · 1K The Common Purse · 10K The Long Hunt · 100K The First Era Ends · 1M The Alliance.
- Status: DRAFT throughout except the ruled premises; new scale choices prepared as D48–D52.
- Provenance: 2026-11-24. **FOLD.**

### SOLVER.md — skimmed (1,051 lines)
- The contribution protocol and solver client behind PLAN §2.13 (RULED: players run a solver on their own machines, self-throttled to **30% load**, earn credits for verified work). Launch RULED: Christmas (Beat 2, with the dragon and red/blue gear).
- Design: work-unit shape and determinism rule with named exceptions; assignment protocol (the server chooses, always), lease/claim/submission, timeout/abandonment/standing, offline queuing limits; what "30%" means (three readings), client-side enforcement, server-side plausibility. Candidate work classes and decisions D42–D47 prepared for Will — nothing ruled.
- Provenance: 2026-11-24. **FOLD.**

### STORYBOARD.md
- Canon goal (Will, 2026-11-26 15:29 CST): "Nova Fox is the story of the player rescuing an entire world from destruction, by collecting pieces of its heart that have been strewn across the multiverse" — the Nova Heart in pieces is the quest spine.
- Nine scenes: 1 The Conquest · 2 The Dark · 3 The First Rift · 4 Arrival (the game opens) · 5 The Instrument · 6 The Crossing · 7 Down Is Not a Law · 8 The Deep Room · 9 The Wider Dark (the promise the launch sells); a mapping to what exists, and a shootable trailer shot list with capture notes. All player-facing language under the veil.
- Provenance: 2026-11-24 draft; canon line 2026-11-26. **FOLD.**

---

## D. nova-fox-restructure/ — REGISTER-EXCLUDE (5) and NOT-DESIGN (3)

### DEV-LOOP.md — REGISTER-EXCLUDE
- Living process definition (Will, 2026-11-26 14:47 CST): the daily dev loop — accept player ideas in-game, design a new monster type, improve the engine, "truly exocortical"; three standing streams, one epoch per step (harvest → choose → design → build → test → ship → close); producer/consumer decoupled (Will, 2026-11-27); cooperative rebasing and consumer gate standard (EE 1088); the Falsifiable Loop binding (EE ~1619). A living loop register/definition, excluded from the design fold per the sweep rule.

### DEV-LOOP-LOG.md — REGISTER-EXCLUDE (skimmed; 23,949 lines, ~2.8 MB)
- The dev loop's persisted pipeline state from EE 952 (2026-11-26 14:56 CST) onward — every tick's stage record. Design fragments exist inside individual ticks, but the file functions as the living log/register; excluded as a whole.

### ACCEPTANCE-FIXTURES.md — REGISTER-EXCLUDE (skimmed; 3,575 lines)
- Living fixture registry (standing rule Will, 2026-11-27, EE 1239): every failure Will reports becomes an executable fixture — his words verbatim plus a check in his medium — before its fix is dispatched. F-WIKI-1…8 and F-GAME-1…91+ live here; fixtures are cited by nearly every FOLD design above but the registry itself is excluded.

### CLAIMS-REGISTER.md — REGISTER-EXCLUDE
- Claims register for the Falsifiable Loop (opened EE 1609): every done/shipped/fixed/PASS claim to Will recorded with its falsifier; states UNVERIFIED → HELD or FALSE, nothing deleted. E.g. #1 wiki feedback form HELD (EE 1609), #2 "ExoSand is present in play" FALSE (fell EE ~1607), #45 Portal 168 HELD (EE 1613).

### FALSIFIABLE-LOOP.md — REGISTER-EXCLUDE
- The living verification protocol (Will, EE ~1619, 2026-11-29): "I see a recurring theme of claimed work with no results. You need a falsifiable loop that does not lie to me." Rules: every claim carries its falsifier at the moment it is made; the check runs in Will's medium (played path, live surface, installed build — never the producer's tree or a test suite alone). Born from the false EE 1198 F-1/F-2 ready-stamp, the EE 1233 wiki false-close, and ExoSand "shipped" twice (EE 1598, EE 1603) yet absent in play. Process protocol, not game design.

### PLAYTEST.md — NOT-DESIGN
- A playtest packet for one preview build (portals + palettes, 2026-11-24): tailnet link, what's in / not in the build, a ~10-minute route, verification notes. Delivery/evidence for a single build, no design decisions.

### AUDIT.md — NOT-DESIGN
- Restructure audit (opened 2026-11-24): verified current state of the build (portals + palettes build, 4,841,893 bytes, sha256 `e76963d1…`), the finding that "unlock" means nothing in the game today (no paywall/entitlement/license logic anywhere), the giveaway-to-tier-line mapping table, power-up inventory. Evidence feeding LAUNCH/PLAN — an audit, not design.

### grok-demo73-letter.md — NOT-DESIGN
- A letter artifact in the restructure tree (demo73 replay-test correspondence). Correspondence, not design.

---

## E. Restructure RESULT.md files carrying design content (25 examined)

### FOLD — monster design recons that end in a named design (12; all skimmed, read-back evidence class, hub-side)
The dev-loop monster stream's design ticks: each grounds a new kind in the current demo's code (existing cast, REALMS, fight-clock, implemented verbs only — the no-new-verbs check is confirmed in each), rejects alternatives for cause, and recommends one kind. The lineage they build: THE BRACEHOLD (EE 1409) → THE UNDERCUT (EE 1430) → THE STRATUM (EE 1461) → THE THICKET (EE 1481) → THE WITHE (EE 1497) → THE BLOOM (EE 1507) → (EE 1516) → THE PALE, kind `pale`, Halycon Vector (EE 1524) → THE PILLAR, kind `pillar`, Ni-Knight sole native, stage pair [10,20] (EE 1535) → THE MESA, kind `mesa`, Logos Prime sole native (EE 1584) → EE 1607 monster design.
- `design-ee1409-monster/RESULT.md` — EE ~1409: recommends THE BRACEHOLD (terrace thing, Ni-Knight/Logos Prime); designed as the friend of Will's EE 1365 targetability constraint, not its exception.
- `design-ee1430-monster/RESULT.md` — EE 1430 (demo82): candidate evaluation on implemented mechanics only; lineage produces THE UNDERCUT (Delta Wood channel, shipped EE 1440).
- `design-ee1461-monster/RESULT.md` — EE 1461 (demo91): recommendation box A, in the world's terms; lineage produces THE STRATUM (shipped EE 1467).
- `design-ee1481-monster/RESULT.md` — EE 1481 (demo93): candidate evaluation against what changed since EE 1461; produces THE THICKET (shipped EE 1487).
- `design-ee1497-monster/RESULT.md` — EE 1497 (demo95): unused-mechanic audit; produces THE WITHE (shipped EE 1504, demo96).
- `design-ee1507-monster/RESULT.md` — EE 1507 (demo96): full design section — THE BLOOM, in the world's terms (shipped EE 1513, demo97).
- `design-ee1516-monster/RESULT.md` — EE 1516 (demo97 lineage): candidate design tick; its "Halycon has no axis on which it is first" claim is later refuted by EE 1524 on demo98 code.
- `design-ee1524-monster/RESULT.md` — EE 1524: THE PALE, `pale`, Halycon Vector; explicitly records the EE 1516 rejection and its rebuttal.
- `design-ee1535-monster/RESULT.md` — EE 1535: THE PILLAR, `pillar`, Ni-Knight (the realm's first kind of its own); pale's spit is 11, stage pair [6,18]; Pillar takes the sole remaining pair [10,20].
- `design-ee1584-monster/RESULT.md` — EE 1584: THE MESA, `mesa`, Logos Prime sole native — the last portal realm that held its native kind only jointly.
- `design-ee1607-monster/RESULT.md` — EE 1607: the next monster design tick in the same lineage (post-Mesa).
- `design-ee1445-fgame66/RESULT.md` — EE 1445: design grounding for F-GAME-66, the Hall approach (the design itself is distilled at HALL-APPROACH-DESIGN.md above).

### NOT-DESIGN — design-stage recon/diagnosis evidence (13)
Read-only grounding whose output is evidence for a later design/build tick, with no design decision of its own: `design-ee1393-harness24/RESULT.md` (harness-hardening recon), `design-ee1417-crosshome/RESULT.md` and `design-ee1470-crosshome/RESULT.md` (`crossHomeToNova` instrumentation/timeout grounding), `design-ee1490/RESULT.md` (`classifyStroke` seam investigation), `design-ee1443/RESULT.md` (design-stage grounding, no standalone design), `recon-ee1551-mytheon/RESULT.md` (Mytheon lore recon feeding QUEST-GIVERS-DESIGN), `recon-ee1551-attack-anim/RESULT.md`, `recon-ee1551-audio-cues/RESULT.md`, `recon-ee1575-quest-givers/RESULT.md` (build-plan grounding), `recon-ee1584-dopamine/RESULT.md` (systems inventory + code audit feeding DOPAMINE-LOOP-DESIGN), `recon-ee1416/RESULT.md`, `recon-ee1440/RESULT.md`, `recon-fgame52/RESULT.md` (portal routing recon feeding PORTAL-ROUTING-FIX-DESIGN).

---

## F. Remaining top-level files — grouped classification (103 in nova-fox/)

All NOT-DESIGN except the two REGISTER-EXCLUDE queues noted. These are the design corpus's inputs and outputs — Will's feedback (the source rulings the designs cite), producer/build/test reports (evidence), and correspondence — inventoried here by name so the sweep is complete:

- **REGISTER-EXCLUDE (2):** BUILD-QUEUE.md (living build queue), REQUIREMENTS-EE1087-BATCH.md (living requirements batch).
- **NOT-DESIGN — Will's feedback / playtest source records (inputs to design, not design):** FEEDBACK-2026-11-22.md, FEEDBACK-995-REPORT.md, FEEDBACK-1023.md, FEEDBACK-1023-REPORT.md, FEEDBACK-1034.md, FEEDBACK-1034-REPORT.md, FEEDBACK-1037.md, FEEDBACK-1037-REPORT.md, FEEDBACK-COLLECTIBLES-EE1311.md, FEEDBACK-LIBBY-EE1132.md, FEEDBACK-PLAY1-EE1206.md, FEEDBACK-PLAY-EE1328.md, FEEDBACK-PLAY-EE1361.md, FEEDBACK-PLAY-EE1365.md, FEEDBACK-PLAY-EE1405.md, FEEDBACK-PLAY-EE1427.md, FEEDBACK-PLAY-EE1440.md, FEEDBACK-PLAY-EE1522.md, FEEDBACK-PLAY-EE1532.md, FEEDBACK-PLAY-EE1581.md, FEEDBACK-PLAY-EE1603.md, FEEDBACK-WORLDGEO-EE1244.md, FEEDBACK-XFACTOR-EE1315.md, PLAYTEST-1.md, REVIEW-1.md.
- **NOT-DESIGN — build/producer/test/ship reports (evidence):** 20261128T053328Z-penelope-pr1-dial-review.md, 20261128T053449Z-penelope-pr1-rebase.md, 20261128T054856Z-penelope-playtest-merge-window.md, 20261128T063629Z-penelope-pr1-merged.md, 20261128T072552Z-penelope-fix-every-issue.md, 20261128T103500Z-penelope-demo69-playtest.md, 20261128T112935Z-penelope-playtest-received.md, ASSET-LOADING-EVALUATION.md, AWEF-FIX-REPORT.md, BACKEND-FIX-REPORT.md, BANTER-REPORT.md, CLEAN-UI-MOBILE-REPORT.md, CLOSEOUT-42.md, CONSOLE-REPORT.md, DEMO30-REPORT.md, DEMO32-REPORT.md, ECONOMY-BUILD-REPORT.md, ESC-MENU-REPORT.md, EVERYTHING-SHIP-REPORT.md, F-PRODUCER-REPORT.md, FORM-EDITOR-REPORT.md, FOX-VISION-REPORT.md, GITHUB-HOME-REPORT.md, GRAVITY-SUBSPACE-REPORT.md, INTEGRATION-REPORT.md, ITEM5-CLASSIFICATION-EE1106.md, LADDER-BUILD-REPORT.md, LAUNCH-TRIAGE-EE1136.md, LOADING-TRAIL-REPORT.md, MP1-PRODUCER-REPORT.md, MSG-PRODUCER-REPORT.md, NARRATION-WIRING-REPORT.md, P2-PRODUCER-REPORT.md, P3-PRODUCER-REPORT.md, P4-PRODUCER-REPORT.md, P5-PRODUCER-REPORT.md, P6-PRODUCER-REPORT.md, PHONE-FIX-REPORT.md, PORTAL-DIAGNOSIS.md, PORTAL-FIX-REPORT.md, PORTALS-PALETTES-REPORT.md, PR-TRACKDOWN-EE1533.md, QEXO-ENV-REPORT.md, RECORDING-REPORT.md, RIFTS-V6-REPORT.md, RIFTS-V7-LEG-A-REPORT.md, RIFTS-V8-LEG-A-REPORT.md, S1-PRODUCER-REPORT.md, S2-PRODUCER-REPORT.md, S3-PRODUCER-REPORT.md, SANDBAG-AUDIT-EE1099.md, SCHEME-PREF-REPORT.md, SCRIPT-INSCRIPTION-REPORT.md, SCROLL-AUDIT-REPORT.md, SHIP-REPORT.md, SPEEDRUN-REPORT.md, SPF-DKIM-RECORDS.md, STRIKE-HINT-REPORT.md, T2-PRODUCER-REPORT.md, T3-PRODUCER-REPORT.md, TESTCLIENT-REPORT.md, UPDATE-CHECK-1.md, V5-REPORT.md, W1-PRODUCER-REPORT.md, W2-PRODUCER-REPORT.md, W3-PRODUCER-REPORT.md, W4-PRODUCER-REPORT.md, W5-PRODUCER-REPORT.md, WARP-TEXT-REPORT.md, WIKI-AGE-AUDIT.md, WIKI-AUDIT-EE1543.md, WIKI1-PRODUCER-REPORT.md, WIKI2-SSO-REPORT.md, XFACTOR-DEEP-SCAN.md, XFACTOR-REWARDS-DISPATCH.md, grok-replaytest-letter.md.

Count check for §F: 2 + 25 + 76 = 103. Grand total: A 35 + B 3 + C 9 + D 8 + E 25 + F 103 = 183. FOLD 35 + 9 + 12 (§E) = 56 · REGISTER-EXCLUDE 1 (§B) + 5 (§D) + 2 (§F) = 8 · NOT-DESIGN 119. ✓
