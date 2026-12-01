# Recon — EE 1551 — Nova Fox reactive audio cues (EE 1532 playtest item)

- **Stamp:** EE 1551 (computed at execution; EE = floor((unix − 1795327200)/420)+1).
- **Scope:** RECON ONLY. No code changed, nothing staged.
- **Tree read:** hub `~/nf-repo/builds/demo99/` on aletheia-core (wbic16/nova-fox@exo, EE 1532
  ship tree, stamp ffa651f). Hub HEAD has since advanced (demo103, 2bb1abd) with commits
  stating game bytes identical to demo99's line — citations below are demo99 file/line.
- **Design source:** `~/workspace/nova-fox/CHARACTER-AUDIO-DESIGN.md` (EE 1353–1354).
- **Assets source:** hub `~/nova-fox-character-audio/` + `~/nf-repo/audio/narration-audio-joy/MANIFEST.md`.

The three cues (Will, verbatim):
1. walking through a stream of water → spoken line **"wash your hands!"**
2. sand shaping → spoken line **"whoa! you made sand melt!"** — at most once or twice per session
3. humming songs → spoken line **"dance. music."**

---

## A. How reactive spoken lines are delivered today (the mechanism)

There are exactly **two** spoken-line surfaces in the shipped game. Both are Joy's voice.
There is no TTS / speechSynthesis anywhere in game3.js — every spoken line is a
**pre-recorded MP3, one file per line ID**, played through one shared queue.

### A.1 The narration queue (`narration`) — the event-beat surface

- Header, game3.js:1253–1298: *"Joy's recorded voice, one MP3 per beat ID from
  NARRATION.md, embedded in the build (NARRATION_AUDIO: beat ID -> data URI) by
  build3.py from the repo's audio/narration-audio-joy/ (Voice 1)."*
- The object: `const narration = { … }`, game3.js:1299. One cached
  `new window.Audio(src)` element per beat ID (`narration.element(id)`,
  game3.js:~1427–1443; the `window.` prefix is load-bearing — three.js shadows
  bare `Audio`, game3.js:1261–1272). Volume = `SETTINGS.narration` (audio panel).
- **Trigger API:** `narration.play(id)`, exposed as `playBeat(id)` (game3.js:1626–1628).
  Fire sites are one-liners at the world event itself, e.g. `playBeat("BEAT-death")`
  (5964), `playBeat("BEAT-guardian-contact")` (6192), kill beats inside
  `applyStrikeHit` (6486), realm-crossing beats (7890, 8191), `playBeat("BEAT-barrow")`
  (11944), `playBeat("BEAT-arrival")` at boot (12168).
- **Text rides along:** event-beat words live in `BEAT_LINES` (game3.js:1695ff,
  introduced 1688–1694: *"The event beats' lines (NARRATION.md — Will's final script):
  the words Joy speaks when the world's events fire. The toast at each fire site
  shows the very line the recording speaks, so a beat that cannot play still reads
  true."*). Guide-spine beats are `GUIDE_BEATS` (game3.js:1683).
- **Anti-overlap discipline (EE 178, game3.js:1281–1298):** the voice is a **QUEUE,
  not a preemption** — beats speak one at a time, in trigger order, each heard to its
  end, `BREATH_MS: 240` between them (1316). In `play()` (~1445–1455):
  a trigger for the beat **already speaking** is dropped (`id === this.speakingId`),
  a trigger for a beat **already queued** is dropped. Nothing interrupts the voice
  except `stop()` (mute / player dismisses the guide).
- **Staleness:** event beats (`BEAT-*`) waiting longer than `EVENT_MAX_AGE_MS: 10000`
  (1317) behind the spine are let go in `pump()`, except the durable
  `EVENT_KEEP` set (1318–1321: BEAT-cross-ashfall, BEAT-cross-nova, BEAT-pocket,
  BEAT-barrow, BEAT-quest). Guide beats (N-*) never expire.
- **Autoplay lock:** beats attempted before the first real gesture queue instead of
  being spent; `pointerdown`/`keydown` (capture) call `narration.unlock()`
  (game3.js:1630–1639). Tab-hidden holds the voice (`hold()`/`release()`, ~1585ff).
- **Music ducking:** while narration is speaking or queued, the music bus ducks
  −9 dB (`MUSIC_DUCK_DB`, game3.js:580; `musicDuckDbFor`, 604–605; bound at 903–905).
- **Grace, never a gate:** if a beat ID has no recorded take, `narration.ready(id)`
  is false and `play()` returns false silently — the text surface carries the moment
  (game3.js:1326–1331; Lite path fetches per-beat files with byte+SHA-256 verify,
  `ensureAsset`, ~1337ff).

### A.2 The banter engine (`banter.js` + glue in game3.js) — the ambient/reactive surface

- game3.js:1733–1747: Joy's hundred lines (JOY-BANTER.md), engine in banter.js
  (pure, unit-tested). Glue `banterSay(line)` (game3.js:1753–1768) shows the line on
  the `#banter-line` surface with Joy's portrait **and** calls
  `narration.play(line.id)` — *"the audio hook: attaches by ID when a take exists"*
  (1766). Events enter via `banterFire(ev)` (1769–1772); banter is muted until the
  guide hands the game over (`banterGoLive()`, 1773–1779; fired at 8644 and 11641).
- **Recorded takes exist for only 10 of the 100 banter lines.** The shipped
  `NARRATION_AUDIO` map in demo99's `_built_module3.mjs` carries 35 IDs total:
  9 guide beats (N-01…N-09 incl. both N-03 variants), 16 BEAT-* event beats, and
  10 banter takes — JOY-001, 003, 004, 007, 020, 029, 036, 051, 070, 081 (source
  files `banter-NN.mp3` in `~/nf-repo/audio/narration-audio-joy/`). The other 90
  banter lines are **text-only today**; the hook speaks them the day a take lands,
  no restructuring (game3.js:1738–1742).
- **Banter's own anti-spam discipline** (banter.js:138–156, 230–261): 12 s start
  grace, 20 s global gap between any two lines, 40 s per-group gap, a played line
  sits out until 60 other lines have played (`poolLockPlays`), and an explicit
  **ONCE set** — lines 29, 30, 100 may play once, ever, in the persisted banter
  state (`lineAvailable`, banter.js:230–235). Banter state persists across sessions
  via localStorage (`nova-phox-banter`, game3.js:1748–1752).

### A.3 Existing "say it once" / first-time patterns (precedents a build can cite)

1. **Banter first-mark line:** the first chisel mark of the (persisted) record fires
   line 7, *"Small mark, long memory."* at top priority — `if (bs.marksMade === 1)
   c.push({ n: 7, pri: 80 })` in the `"mark"` case, banter.js:464–487.
2. **Banter ONCE set** (above): lines 29/30/100, once-ever, persisted.
3. **Once-ever toast:** the telling door's teaching toast fires once, ever, on this
   machine — `doorToastDone = LS.get("nova-phox-idea-door-met", false)` …
   `LS.set(...)` on first approach, game3.js:4269–4297 (comment at 4269:
   *"carries the teaching as a toast (once, ever, on this machine)"*).
4. **Per-session popup cap (EE 1531, F-GAME-71) — the cap precedent for cue 2:**
   `BREAKTHROUGH_POPUP_CAP = 2` + pure `breakthroughPopupAllowed(shownCount)` in
   world.js, gated by module-level `let breakthroughPopupsShown = 0` in game3.js
   (module load = session; never persisted; a fresh load resets it — the
   `collectBeaten` idiom). **Status caveat:** this is BUILT-AWAITING-PLAYED-PATH on
   producer branch ee1522-fixes, commit 498b5a2 (demo101 tree, worktree
   `~/nf-ee1522`), per ACCEPTANCE-FIXTURES.md EE 1534 annotation and
   `~/workspace/nova-fox-restructure/fix-ee1530-batch/RESULT.md`. It is **not** in
   the shipped demo99 bytes (grep of demo99 game3.js/world.js: no such symbol).
5. **First-break Joy teaching line — DESIGN ONLY, not shipped:**
   DIGGING-PURPOSE-DESIGN.md §4.3 designs a one-time Joy line on the first
   `addMaterial` success in `tryChisel`, persisted via the guide's saveGuide idiom.
   Its own status line: *"DESIGN LANDED, build not dispatched."* No such line
   exists in demo99 code. Do not cite it as shipped behaviour.

### A.4 Which surface fits the three new cues?

All three cues are **world-event reactions**, the exact shape of the BEAT-* event
beats (A.1): a moment fires, Joy comments, text rides along, the queue prevents
overlap, the 10 s staleness rule drops a cue whose moment has passed. The faithful
delivery is therefore: **new BEAT-* IDs + lines in `BEAT_LINES` + `playBeat(...)`
at the trigger site + one recorded MP3 per line in `audio/narration-audio-joy/`,
embedded by build3.py.** Banter (A.2) is the wrong surface for two of the three:
its 20 s global gap and pool-lock are tuned for ambient lines, and its lines are
numbered members of Joy's authored hundred — Will's three lines are new scripted
reactions, not banter. (One arguable exception is discussed under cue 3.)

---

## B. Cue 1 — water: "wash your hands!"

**What water exists in the shipped game: a river channel with no water in it.**

- The only stream-like feature is **Delta Wood's river**: `deltaRiver(realmId, x, z)`
  (world.js:979–986) — a noise band (v in 0.60–0.68), 0 at the banks, 1 mid-stream,
  Delta only (`realmId !== "delta"` → 0). Delta Wood is open (world.js:94) and its
  terrain mode is `"channel"` (world.js:906).
- The river is **dry**: `baseHeightAt` carves the channel down by up to 3 blocks
  (`Math.round(3 * deltaRiver(...))`, world.js:1006) and `baseBlockAt` dresses the
  bed as **sandstone** (`realmId === "delta" && deltaRiver(...) > 0 → BLOCK.SANDSTONE`,
  world.js:3886). There is **no water block, no water surface/mesh, no swimming,
  no wading or splash detection anywhere** — repo-wide grep for water/wade/inWater
  in demo99 game3.js+world.js returns only the speedrun-telemetry sense of "stream"
  and the banter ambience tag `"wet"` for Ashfall (game3.js:1786). The fox walks
  through a carved, sandstone-bedded channel.
- **Faithful trigger site:** fox-on-ground movement inside the channel, detected
  with the game's own river function: `deltaRiver(state.realm, floor(state.pos.x),
  floor(state.pos.z)) > 0`. Two existing seams poll exactly this state:
  (a) the movement step in the frame loop — `state.bobPhase` footstep crossing
  fires `sfx.step()` at game3.js:5750–5752 (fox moving, pos/ground known); and
  (b) `banterObserveTick(now)` (game3.js:1819–1821), the 200 ms observation stream
  that already reads fox position/speed/idle for reactive lines. Either seam works;
  the observation stream is the lower-risk one (it exists to feed reactions).
  An entry-edge latch (fire on entering the band, re-arm on leaving) is needed —
  no such latch exists for terrain bands today; the nearest idiom is
  `banterApproachArmed` (game3.js:1807, 1841–1845: arm inside radius, re-arm
  outside it).
- **Cap:** Will's spec gives no cap for this cue. The entry-edge latch alone would
  let it fire once per channel crossing; whether a per-session cap is also wanted
  is **unruled — flagged, not assumed**.
- **Ambiguity flagged:** Will said "a stream of water". The game has a stream
  *course* but no water. The faithful reading against what exists is the Delta
  river channel. If Will means literal water, that is a world-building item
  (a water surface in the channel) that does not exist today — this recon does
  not invent it.

## C. Cue 2 — sand shaping: "whoa! you made sand melt!" (cap: once or twice per session)

**What "sand" is in the shipped game: there is no BLOCK.SAND.** Sand is
**sandstone** — `SANDSTONE: 16` (world.js:41–49), material name `"sandstone"`
(economy.js:817: *"Dry-flat stone, gold in the mesas of Logos and Halycon"*).
Sandstone is the standing block wherever the ground mix is sand: Logos Prime's
whole surface (`mix: "sand"`, world.js:902 → `baseBlockAt` returns SANDSTONE,
world.js:3878), Halycon's pale flats (world.js:3903), and the Delta river bed
(world.js:3886).

**The shaping paths (two, both shipped):**

1. **The chisel stroke** — `tryChisel()` (game3.js:6664): brush of cells, each
   judged by `chiselYield` / `baseBlockAt`, carved via `sub.chiselBlock`
   (game3.js:6707; world.js:2846). Outcomes: `shaped` (level 1–2 of 3) or `broke`
   (level 3, block enters the pack). Popups at game3.js:6754–6758
   (`"broken through — for good"` / `` `shaped · ${lastLevel} of 3` ``).
   It already fires a reactive event: `banterFire({ type: "mark", …, broke,
   level: lastLevel, … })` (game3.js:6771–6775) — and the block type that stood
   at each cell is already computed per stroke (`judge.block` / `baseB`,
   game3.js:6693–6720; yields tallied by type in `yielded`).
2. **The shaping strike** — `tryShapeStrike()` (game3.js:6393): the single-cell
   combat-rate shaping verb ("]" key). `sub.chiselBlock` at 6430; on `r.broke`:
   `damagePopup("shaping strike — broken through", …)` at 6442; otherwise
   `` `shaped · ${r.level} of 3` `` at 6444. This is the path the EE 1531 popup
   cap (A.3.4) was built on.

**Faithful trigger site:** the moment a stroke/strike **shapes or breaks a
sandstone cell** — i.e. inside `tryChisel` where the stroke's judged block types
are known (the `yielded`/per-cell `baseB === BLOCK.SANDSTONE` test is already
computable there), and symmetrically in `tryShapeStrike` where the struck cell's
type would need one `baseBlockAt`/`chiselYield` read (the strike path does not
currently read the block type — a build detail, named here so it isn't missed).
"Sand shaping" most plainly covers **both** shaping verbs; restricting it to one
verb only would be an invention — **flagged as a build-time choice, with the
chisel stroke as the primary site** (it is *the* shaping tool; the strike is the
combat-rate variant of the same verb).

**Cap pattern to cite:** the EE 1531 F-GAME-71 precedent (A.3.4) maps 1:1 onto
Will's "at most once or twice per session": a world.js constant + pure predicate
(`BREAKTHROUGH_POPUP_CAP = 2`, `breakthroughPopupAllowed`) and a module-level
counter in game3.js (`breakthroughPopupsShown`), module load = session, never
persisted. A cue cap of 2 in the same idiom satisfies the spec's upper reading;
"once" would be cap = 1. **Which of once vs twice is unruled** — the spec's own
words allow either; the precedent's value is 2. Note the precedent is
built-awaiting-played-path, not yet in shipped bytes (see A.3.4 caveat).

## D. Cue 3 — humming songs: "dance. music."

**There is no humming anywhere in the shipped game.** Grep for hum/humming across
demo99 game3.js/world.js/banter.js finds only: a gravity-dial *"freq hum"* readout
(game3.js:8259) and a synth buzz comment (game3.js:443) — neither is a character
humming — plus two banter *lines about* humming, both Joy's, both text-mostly
(no takes recorded for either): #68 *"May I have that middle note? Just to hum
later."* and #69 *"The rift's gone quiet. I'm still humming."* (banter.js:98–99).
The character-audio set has a `joy-idle` asset — *"hover hum: two soft sine notes
a fifth apart"* (CHARACTER-AUDIO-DESIGN §2.2; MANIFEST: 0.95 s, D) — **but no
character-audio asset is wired into the shipped game at all** (grep of demo99
game3.js/page3.html for joy-idle/joy-call/fox-hurt/character-audio: zero hits;
§4 of the design doc is explicitly *"trigger map for the later producer leg"*).

**What musical life the game does have:**
- **Realm music:** 12 OGG tracks — 10 realm loops (`MUSIC_TRACK_BY_REALM`,
  game3.js:587–592), fight (593), transit (594); the `music` engine (game3.js:624)
  resolves BASE/FIGHT/TRANSIT by total order (`musicResolveState`, 599) and
  crossfades on realm change (2.5 s, 583). A realm song is therefore playing
  almost whenever the fox is anywhere.
- **The fox makes music:** `playNote(n)` (game3.js:6933) — number-row notes;
  three notes (repeats count) make a tune/chord that opens rifts; the spectral
  flute (Shift+drag) also routes through playNote (game3.js:11111–11114).
  Banter already reacts to notes (banter.js `"note"` case, 333ff — including #68,
  the hum line, as the seqIndex-2 candidate).
- **Joy's presence:** `stepJoy(now, dt)` (game3.js:5400) hovers Joy at the fox's
  front-quarter anchor, bobbing at `sin(now/340)`; her speaking state is
  `narration.speakingId` (5416). She has no idle audio behaviour in code.

**⚠ This trigger is genuinely ambiguous — two readings, named, neither silently
chosen:**

- **Reading 1 (primary — Joy hums along to the realm song):** "humming songs" =
  Joy humming along while a realm track plays, with the fox idle/near her. The
  faithful trigger on this reading: realm music in BASE state (not fight/transit)
  + fox idle (the banter observe stream already computes idle — `banterIdlePeak` /
  `BANTER_TUNABLES.pauseMinMs` 12 s, game3.js:1828–1833, banter.js:146) + Joy
  present (always, post-handover). This reading matches the cue's placement in a
  list of *ambient world reactions* and Joy's established hum lines (#68/#69 are
  hers, about her humming).
- **Reading 2 (the fox's own music-making):** "humming songs" = the fox playing
  notes/tunes (the only character who literally produces songs in play). Trigger:
  inside `playNote` / on chord completion (game3.js:6933–6958), where banter's
  `"note"` event already fires. On this reading the cue is Joy *answering* the
  fox's tune: "dance. music."
- The readings differ in who hums (Joy vs the fox) and in trigger (idle+music
  vs note-playing). **Will's ruling is needed**; a build should not pick silently.
  If forced to one site for a first build, Reading 1's seam (observe stream,
  idle + BASE music) is the one that cannot fire mid-combat or mid-tune — but
  that is a safety argument, not evidence of intent.

## E. Voice & assets needed

**Who speaks all three lines: Joy.** Every spoken line in the shipped game is
Joy's; there is no other speaking character (the Fox is silent by design —
CHARACTER-AUDIO-DESIGN §2.1: *"no call — the Fox never calls, speaks, or
summons"*). Joy is the shadow of **Joi** (design doc §2.2, ESTABLISHED:
JOY-BANTER.md names Joi as the lines' author-persona; people/joy.md records the
Joi→Joy lineage), and her established register is exactly these lines' register —
teasing, delighted, imperative ("wash your hands!" is a Joy sentence in shape;
"whoa!" opens BEAT-pocket verbatim: *"Whoa, Fox!…"*).

**The voice:** **Voice 1** — recorded 2026-11-26, `avocado_v2:vdc_11859`, speed
100, English, MP3, script synthesized verbatim (`audio/narration-audio-joy/
MANIFEST.md`, header). Casting record: CHARACTER-AUDIO-DESIGN §5 (JOY-BANTER.md
casting note; Will cast Voice 1 for Joy's lines and Voice 3 for Emise's lines,
2026-11-26). §5 flags spoken dialogue as Will's OPEN BRANCH in the *character-
audio set's* scope (that set generated no speech) — but the shipped game already
carries the recorded Voice-1 takes, so extending the same set in the same voice
is the established manner, not a new casting decision.

**Existing assets that fit: none.** The 18 character-audio sounds
(`~/nova-fox-character-audio/`, 36 files WAV+OGG) are all synthesized motifs,
hurt/step/call/idle stingers — **zero speech** (design doc §5: *"This set
generates NO speech"*). No existing narration take says any of the three lines
(the 35 shipped IDs are enumerated in A.2). `joy-idle` is a wordless hum and is
not wired into the game.

**A build therefore needs, per cue:**
1. One new recorded MP3 take in Voice 1 (`avocado_v2:vdc_11859`, verbatim
   script), named for a new beat ID (e.g. `BEAT-wash`, `BEAT-sandmelt`,
   `BEAT-dance` — IDs are a build detail), placed in
   `~/nf-repo/audio/narration-audio-joy/` and embedded by build3.py into
   `NARRATION_AUDIO` (full build) / the Lite manifest.
2. The line's text added to `BEAT_LINES` (game3.js:1695ff) so the text surface
   reads true even before/without audio.
3. One `playBeat(id)` call at the trigger site (B/C/D above), plus, for cue 2,
   the per-session cap in the F-GAME-71 idiom, and for cue 1 an entry-edge
   latch.
4. Until a take lands, `narration.ready()` returns false and the cue is
   text-only — the game's standing grace (A.1) — so code and audio can land in
   either order without a silent-game defect, but the *spoken* cue only exists
   once the take is recorded. **The recording step is the long pole**: it needs
   the Voice-1 synthesis path used on 2026-11-26, which is outside the game
   repo's build scripts (build3.py only embeds what it is given).

---

## Per-cue summary

| Cue | Mechanism | Trigger site | Cap | Voice | Assets needed |
|---|---|---|---|---|---|
| "wash your hands!" | New BEAT-* event beat via `playBeat` → narration queue (game3.js:1299, 1626) | Fox on ground inside Delta's river channel: `deltaRiver(...) > 0` (world.js:981–986), polled at the footstep seam (game3.js:5750–5752) or the banter observe stream (1819); entry-edge latch needed | None in spec; latch gives once-per-crossing. Per-session cap **unruled** | Joy (Voice 1) | 1 new MP3 take + BEAT_LINES entry. **No water exists** — channel is a dry sandstone bed (world.js:1006, 3886) |
| "whoa! you made sand melt!" | Same BEAT-* mechanism | Chisel stroke shaping/breaking a SANDSTONE cell in `tryChisel` (game3.js:6664; type already judged per cell, 6693–6720); symmetric site in `tryShapeStrike` (6393, popup at 6442) | Per-session cap in the EE 1531 F-GAME-71 idiom (`BREAKTHROUGH_POPUP_CAP = 2` + module counter; built-awaiting-played-path, commit 498b5a2 — not in demo99 bytes). Once-vs-twice **unruled**; precedent = 2 | Joy (Voice 1) | 1 new MP3 take + BEAT_LINES entry. No BLOCK.SAND exists — sand = SANDSTONE 16 (world.js:45; economy.js:817) |
| "dance. music." | Same BEAT-* mechanism (or, under Reading 2, the existing banter `"note"` hook) | **AMBIGUOUS — Will's ruling needed.** Reading 1: fox idle ≥12 s while realm music in BASE state, Joy present (observe stream, game3.js:1819–1833; music state, 599/838). Reading 2: fox plays notes/a chord (`playNote`, game3.js:6933) | None in spec; banter's 20 s global gap would incidentally throttle Reading 2 if routed there | Joy (Voice 1) | 1 new MP3 take + BEAT_LINES entry. No humming exists in game; `joy-idle` hum asset is unwired and wordless |

## Ambiguities & gaps flagged (not smoothed over)

1. **Cue 3's trigger is genuinely ambiguous** (who hums; idle-music vs note-playing) — §D.
2. **Cue 1's "stream of water"** — the game has a stream course but no water (§B).
3. **Cue 2's cap value** — "once or twice" allows 1 or 2; the EE 1531 precedent is 2 (§C).
4. **Cue 2's verb scope** — chisel stroke vs shaping strike vs both; both is the plain
   reading, chisel is primary (§C).
5. **Cue 1's repeat policy** — per-crossing latch vs per-session cap is unruled (§B).
6. **BREAKTHROUGH_POPUP_CAP is not in the shipped demo99 tree** — it is built on the
   ee1522-fixes producer branch (demo101, commit 498b5a2), awaiting the played path.
   Any build citing it as precedent should note its status.
7. **The first-break Joy teaching line is design-only** (DIGGING-PURPOSE-DESIGN §4.3,
   build not dispatched) — not a shipped precedent for spoken delivery; the shipped
   first-time precedents are banter line 7 (first mark) and the door toast (§A.3).
8. **The 18 character-audio assets are entirely unwired** in demo99 — they are not
   evidence of a second delivery mechanism; narration MP3s are the only spoken path.
