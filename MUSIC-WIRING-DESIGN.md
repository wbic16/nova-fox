# Nova Fox — Music Wiring Design

How the track set behaves in the game: realm loops, the rift shift,
the transit state, the fight state, and the rules that bind them.

Ruling under design (Will, EE 1322, verbatim): "music shifts subtly
when players establish rifts." Set update (Will, EE 1323, verbatim):
"craft an ethereal heavenly track for traversing rifts."

DESIGN ONLY. No code, no game tree touched. Sources: the music
design doc (~/workspace/nova-fox/NOVA-FOX-MUSIC-DESIGN.md + its
EE 1321 track-11 addendum, also in DEV-LOOP-LOG), and the game
record at builds/demo71 @ exo 1742cbf (~/nf-ship71/builds/demo71 —
game3.js, world.js), read directly for every mechanic cited below.

EE note: stamped EE 1323 in the house sequence (the ruling is
EE 1322, the set update EE 1323). This VM's EE formula read 1312 at
write time — the discrepancy is recorded, not smoothed, as in the
collectibles and X-factor designs.

---

## 0. The game record the design stands on

- **Audio today is all synthesized sfx; there is no music.** The
  `sfx` object (game3.js:200) owns one AudioContext, a `master`
  gain (SETTINGS.master, default 0.9), an ambient wind loop at gain
  0.05, one-shot tones peaking 0.07–0.34, and the battle drone (two
  detuned sines, gain 0.03). First-gesture unlock (pointerdown /
  keydown, capture) calls `narration.unlock(); sfx.unlock();`
  together (game3.js:913, the F-GROK-11 path).
- **Narration is a queue, and the queue is law** (EE 178 discipline,
  game3.js:547+): beats are queued, never cut; the voice speaks
  only when unlocked and not held. Music is designed around that
  law in §1.3 — never against it.
- **A rift is a link, and only one link stands.** `openRift(target)`
  (game3.js:5681) first calls `closeRift()` — "Only one rift LINK
  can stand at a time (openRift folds any other)". Establishing =
  openRift landing: both ends planted, `state.riftLink = {id,
  target, a, b, crosses}`, the bore ensured permanently and shared
  (`ensureTunnelsForLink`), `sfx.portal()`, toast. Standing: the
  ring pulsates (scale 1 + 0.045·sin(now/240)), whirr within 12
  blocks, the disc shows the destination's live view (its tint
  fallback wears the destination accent). The leash is
  RIFT_RANGE = 30 blocks: wander beyond it and `closeRift()` folds
  the link (toast + banter `riftFold`). `closeRift()` (game3.js:
  5569) is the single exit: whirr off, transit ended if running,
  ring removed, link cleared in subspace.
- **Transit is a walked bore, player-paced.** `beginTransit()`
  (game3.js:5797) requires a standing rift; `state.transit` runs
  until arrival (realm changes) or `endTransit()` (game3.js:5960).
  Its duration is however long the fox takes to walk the tunnel —
  no timer exists to sync to, so every transit-music rule below is
  event-driven, never timed.
- **Combat is a polled state with clean edges.** The battle check
  (game3.js:~4645) sets `battleOn` when an engaged/aggro non-wisp
  monster in the current realm is within 12 blocks; transitions
  fire `sfx.battleIn()` / `sfx.battleDrone(true|false)` /
  `sfx.battleOut()`. The fight track hooks exactly those
  transitions (§3).
- **Track 11 "Monster Fight" — spec of record** (EE 1321 addendum):
  92 BPM (one beat = one 650 ms fight tick), root Eb, 20 bars =
  52.0 s true loop, −16 LUFS, and an enter/exit contract: *shared
  whole-bar root-resolving contract — swap at any bar line, enter
  on bar 1, one-bar crossfade*. §3 designs against that contract,
  not around it.
- **Track 12 (traversal) is in production** under its own brief
  (ethereal/heavenly, from subspace + the transit record). Its
  final tempo/length are not yet of record; §2.5 designs against
  stated assumptions and names the dependency.
- **Palettes moved after the tracks were derived.** The 10 realm
  tracks derive from demo71's chosen accents (music design doc
  table: Nova cyan 0x00d9ff → root G). demo72's wg7 (MERGE-READY,
  EE 1313, commit 88d9e9c) replaces chosen palettes with
  coordinate-derived ones — Nova's live accent becomes #111111
  (grey), Ashfall's #AAAA11, Elven Path's #AA1111, Best Willow's
  #FF1111. §2.2 and Decision D-1 carry the consequence openly.

---

## 1. Base state — one realm, one loop

### 1.1 The music engine

A `music` object, sibling to `sfx` in game3.js, sharing
`sfx.ctx` (created by the same first-gesture unlock — music must
never create an AudioContext before a gesture, and the keyboard
start must unlock music exactly as it unlocks sfx, per F-GROK-11).
Chain: per-state source gains → `musicBus` → `duckGain` →
`sfx.master`. Nominal bus gain **0.20** (≈ −14 dB re master):
above the wind (0.05) and the battle drone (0.03), below event-sfx
peaks (0.07–0.34) and below narration (SETTINGS.narration 1.0).
A `SETTINGS.music` multiplier (default 1.0) rides the bus —
Decision D-3. `sfx.muted` silences music through the master, as it
silences everything.

The engine exposes a probe surface in the game's existing test
idiom (cf. `combatState()`, game3.js:10799): `musicState()` →
`{ state, trackId, busGain, duckDb, motif: {destRealm, rootPc,
gainDb} | null }`. Every fixture in §4 reads this surface; a claim
about the music that the surface cannot state is not a claim the
build may make.

### 1.2 Realm entry and exit

- The base state is the current realm's loop, playing from the
  moment the realm is entered (spawn counts: Nova Prime's loop
  starts with the world, after unlock).
- A realm change crossfades old loop → new loop, **equal-power,
  2.5 s**, starting at the arrival moment (the same moment
  `applyRealmPalette` lands). Crossfades are time-based, not
  bar-quantized: the two loops run at different tempos (62–97 BPM)
  and share no bar grid; both resolve to their root at their loop
  points by construction, so a time-based blend never strands a
  dissonance longer than the fade itself.
- **Trust Fall has no track** (the deferred 11th realm). Its base
  state is *silence under the wind*: the outgoing loop fades out
  over the standard 2.5 s and no loop replaces it. The shift,
  transit, and fight states still work there (§2, §2.5, §3).
  Decision D-2.

### 1.3 Ducking — narration first, always

- While narration is speaking **or its queue is non-empty**,
  `duckGain` pulls the whole music bus down **−9 dB** (×0.354):
  attack 120 ms, release beginning when the queue is empty and
  the voice idle, 700 ms back to 0 dB. The duck is a gain stage
  over every music state at once — base, shift layer, transit,
  fight — so no state machine case can forget it.
- Music never gates, delays, or truncates a narration beat; the
  narration side is not touched at all. SFX are never ducked by
  music and never duck it: the whirr, the portal cue, battle cues,
  and strikes ride the master at their own levels, above the bus
  by the §1.1 margins.

### 1.4 Asset loading — lazy, and failure is silent, never a stall

The 12 loops ship as OGG files under `assets/<ee>/music/` with a
manifest (name, realm/state, sha256), NOT embedded in the single
file (the set would roughly double the 6 MB Full build — the
assets leg measures and reports the real total). Loading is lazy:
Nova Prime's loop, the fight track, and the traversal track
preload after the splash; each other realm's loop fetches on
first approach (realm entry). **Sustain rule:** if a realm's loop
has not landed when the fox arrives, the outgoing loop sustains
at −6 dB until the fetch completes, then the §1.2 crossfade runs.
A failed fetch leaves the realm silent under the wind and is
logged; music is an enhancement layer — it never blocks play,
never retries louder than once per realm entry.

---

## 2. The rift shift (the EE 1322 ruling)

### 2.1 The three readings, judged against the record

**(b) Crossfade toward the destination loop, proportional to
openness — rejected.** The game has no openness scalar: a link
stands or folds (the disc's opacity pulse is cosmetic). Worse,
the two loops run at unrelated tempos and roots (Nova 79 BPM/G
against Ashfall 97 BPM/C#): a sustained partial blend is a
rhythmic and harmonic collision, the opposite of subtle — and it
spends the arrival crossfade early, so arriving would feel like
nothing happened.

**(c) Register/brightness shift keyed to the destination's sun —
rejected as primary.** It is honest and measurable, but it carries
no identity: any bright realm brightens, any dark realm dulls,
and the player learns nothing about *where the rift goes*. The
game's own rift language is specific, not generic — the disc
shows the destination itself, and the bore's lining is both
realms' materials meeting in the carved walls (world.js:1971).
A generic brighten is the tint fallback, not the view.

**(a) The destination's motif enters the current track — CHOSEN.**
The counted-prime motif is each track's signature (derivation
rule 4 of the music design). While a link stands, the destination
realm's motif cell sounds inside the current realm's loop, at low
level, in the destination's own root. It is the portal disc's
principle in sound: the far realm is *present* in the near one
through the rift — not a blend of two musics, not a mood shift,
but the destination announcing itself, specifically, in the
music of where you stand. It also degrades gracefully: the motif
is the one element of a realm's track that can be synthesized
live from derived data (§2.2), so the shift works even toward
Trust Fall, which has no loop to blend toward.

### 2.2 Mechanism

- **Source:** synthesized live by the music engine from live
  derived data — the destination's root pitch class from
  `paletteFor(destRealm)` accent hue by the music design's rule 1
  (achromatic → C), voiced as a fifth stack (root, +7, +14) one
  octave above the base loop's spine register (Decision D-5);
  the attack pattern is the destination's counted-prime cell
  (2-3-5-7 per bar-group) thinned by the destination's
  REALM_GEN.density, under derivation rule 4. Reading live data
  is deliberate: wg7 made palettes derived, and the shift must
  follow the realm as the game now computes it (see D-1 for the
  tension this exposes, stated openly).
- **Grid:** motif attacks schedule on the *current* track's bar
  grid, at the current track's tempo. The guest motif keeps the
  host's time; only its pitches and pattern are foreign. That is
  most of what "subtle" means here: nothing about the playing
  music's pulse changes.

### 2.3 Measurable bounds ("subtly", made falsifiable)

- **Level:** motif layer steady-state **−15 dB re the music bus**,
  acceptable band **[−18, −12] dB**. Louder than −12 dB is
  overdone and fails F-GAME-27; never rising above −40 dB while a
  link stands is absent and also fails F-GAME-27.
- **Onset:** the ramp begins at `openRift` (establishment — not
  during the dial gesture, not at first sight of the ring) and
  rises linearly-in-dB over **4 s** to nominal.
- **While standing:** the layer persists for the link's whole
  life, under the §1.3 duck like everything else.
- **Return:** at `closeRift` — leash fold, replacement, or any
  other cause — the layer ramps out over **1.5 s** to ≤ −40 dB.
  It does not wait for transit and does not survive arrival: at
  `beginTransit` it is folded into the transit entry (§2.5), and
  on arrival the destination's music is the base track itself —
  its motif is no longer a guest.
- **Retarget:** `openRift` folds the old link first, so a new
  destination replaces the old in one motion: old motif out in
  **0.75 s**, a 0.25 s beat of plain base, new motif in on the
  standard 4 s ramp. At no moment do two motifs sound.

### 2.4 The multi-rift case

It cannot occur: the game's single-link rule (openRift folds any
other) means at most one destination exists at any time, so at
most one motif layer ever sounds — the bound is structural, not
a mix decision. If a future build ever lets two links stand, this
design's standing bound, recorded now so it is not improvised
then: the destination of the end the fox is at speaks; the other
is silent; the one-layer cap holds. Not built, not fixtured.

### 2.5 The transit state (the EE 1323 set update)

While `state.transit` runs, the traversal track (track 12)
replaces the base state:

- **Entry:** at `beginTransit()` — base loop + motif layer
  crossfade out, traversal track in, **equal-power 1.2 s**. The
  whirr (sfx) is untouched and rides above, per §1.3.
- **Duration:** the whole walk, however long the fox takes. The
  traversal track loops; entry and exit are events, never timers.
- **Exit, arrival:** the realm changes — the standard §1.2 realm
  crossfade (2.5 s) from the traversal track to the destination
  realm's loop. Arrival is a realm change and uses realm-change
  rules, so the two designs can never disagree.
- **Exit, abort:** `endTransit()` with `state.realm` unchanged
  (the fox stepped back out of the bore): 1.2 s crossfade back to
  the origin realm's loop. The exit target is always "the loop of
  the realm the fox is in when transit ends" — one rule covering
  both cases.
- **Stated assumptions about track 12** (in production; final
  parameters not yet of record): (i) it is a true seamless loop
  in the set's 32–96 s band, built by the set's 3-cycle method;
  (ii) it follows the set's fifth-stack, root-resolving arch and
  −16 LUFS normalization. On those assumptions the time-based
  crossfades above need nothing from its tempo. **Dependency:**
  if its delivered spec instead declares the whole-bar swap
  contract (as track 11 does), transit entry/exit convert to
  next-bar-line + one-bar crossfade and F-GAME-29's timing bounds
  restate in bars. The state machine does not change either way.

---

## 3. The fight state (track 11)

- **Trigger:** the existing combat edges — the same `battleOn`
  transitions that fire `sfx.battleIn/battleDrone/battleOut`.
  The wiring adds no second combat detector.
- **Entry, per track 11's contract:** on `battleOn` rising, the
  swap is requested; it executes at the **next bar line of the
  playing state**, the fight track enters **on its bar 1**, and
  the crossfade is **one bar** (of the fight track: 2.61 s at
  92 BPM). Worst-case latency from combat start to full fight
  track: one remaining bar of the outgoing state + one fight bar
  (≤ ~6.5 s at the slowest realm tempo) — stated openly; it is
  the track's own contract (EE 1321), and if Will wants snappier
  fights the contract is what changes, not the wiring
  (Decision D-4).
- **Exit:** on `battleOn` falling, at the fight track's next bar
  line, one-bar crossfade back to the then-current underlying
  state (base or transit — recomputed at exit, never remembered
  from entry). The EE 1034 battle cues and drone are sfx and are
  untouched; the drone (0.03) and the fight track (bus) coexist
  by the §1.1 margins.
- **Priority, total order:** FIGHT > TRANSIT > BASE. The rift
  shift is a layer on BASE only: it is suppressed in TRANSIT and
  in FIGHT (it does not ride the traversal or fight tracks). A
  rift established mid-fight (dial opened during combat) starts
  no motif; if the link still stands when the fight ends, the
  motif ramps in fresh under §2.3 from that moment. Stepping into
  the ring mid-fight does not start the traversal track until
  combat ends; if transit is still running then, §2.5 entry runs
  from that moment. The §1.3 narration duck stands above the
  whole order — it is a gain stage, not a state.

---

## 4. Fixtures (drafted for ACCEPTANCE-FIXTURES.md)

Next free numbers after F-GAME-25 (X-factor): F-GAME-26..32.
All checks are played-path (CDP, real input) reading the
`musicState()` surface plus, where stated, captured audio levels.

- **F-GAME-26 — realm loop correctness.** Enter each tracked
  realm in turn; `musicState().trackId` names that realm's track
  and state is BASE within the 2.5 s crossfade + 0.5 s. Trust
  Fall: state BASE, trackId null (silence under the wind).
  FAIL if any realm plays another realm's loop, or Trust Fall
  plays one.
- **F-GAME-27 — the rift shift, present and bounded.** In Nova
  Prime, establish a rift to a named realm; hold inside the leash
  ≥ 6 s. `musicState().motif.gainDb` ∈ [−18, −12] and
  `motif.rootPc` equals the destination's live derived root.
  FAIL if the layer never exceeds −40 dB (absent) or exceeds
  −12 dB (overdone) at any sample in the hold.
- **F-GAME-28 — shift settle and retarget.** From F-GAME-27's
  standing rift, walk beyond the leash: motif ≤ −40 dB within
  2 s of the fold. Re-establish to a second realm while a first
  link stands: after the ramps, only the second destination's
  motif is present, within the §2.3 band; at no sample do two
  motif roots read non-null.
- **F-GAME-29 — the transit state.** Walk the bore end to end:
  during `state.transit`, `musicState()` reports the traversal
  track; within 3.0 s of arrival, BASE with the destination
  realm's track. Step back out mid-bore on a second run: BASE
  with the origin realm's track within 1.7 s of `endTransit`.
- **F-GAME-30 — fight entry and exit.** Strike a glimmer:
  `battleOn` rises; the fight track is at full level within
  (1 bar of the outgoing state + 1 bar of track 11) + 0.3 s.
  End the fight: the underlying state is restored at full level
  within the same bound. `sfx.stats.battleIns/battleOuts` each
  incremented exactly once (the EE 1034 cues intact).
- **F-GAME-31 — narration duck.** With a realm loop playing,
  trigger a queued narration beat: bus gain falls ≥ 6 dB
  (target −9 dB) within 200 ms of the beat's start and restores
  to within 0.5 dB of nominal ≤ 1 s after the queue drains.
  The beat plays whole and in order (queue discipline intact —
  no beat cut, skipped, or re-timed).
- **F-GAME-32 — priority.** With a rift standing, start a fight:
  motif reads null (≤ −40 dB) for the fight's whole span; end
  the fight with the link still standing: the motif ramps in
  under §2.3 and lands in the [−18, −12] band.

---

## 5. Build decomposition and sequencing

Producer legs (merge-ready deltas, consumer composes — the
standing discipline):

- **MW-1 ASSETS:** the 12 OGGs + manifest into
  `assets/<ee>/music/` through build3.py; per-file and total
  bytes measured and reported; the realm→file map; the §1.4
  lazy-load and sustain rules' data side. Hot files: build3.py,
  page3.html (asset manifest surface).
- **MW-2 ENGINE:** the `music` object — bus, duck gain,
  SETTINGS.music, unlock coupling, the state machine
  (BASE/TRANSIT/FIGHT), realm crossfades, `musicState()`.
  Hot files: game3.js (audio section, arrival/palette hook),
  test3.mjs pins.
- **MW-3 SHIFT:** the motif synthesizer (live paletteFor +
  REALM_GEN reads), the bar-grid scheduler, ramps and retarget.
  Hot files: game3.js (music section, openRift/closeRift hooks).
- **MW-4 STATES:** fight edges (battleOn hookup, bar-line swap
  executor) and transit edges (beginTransit/endTransit hooks,
  abort rule). Hot files: game3.js. Stacks on MW-2/MW-3.
- **MW-5 VERIFY:** CDP probes for F-GAME-26..32, independent
  played-path verification, and Grok's playtest under the
  standing EE 1321 rule (his letter asks the fun verdict — the
  music's feel is a fun input and his ear is evidence).

**Sequencing: wiring authors on the tree AFTER demo72, never on
demo71 or on demo72 mid-flight.** demo72 is in composition now
(wg7 MERGE-READY EE 1313; wg8/wg9 stacking on its tree in strict
sequence, all three touching world.js and test3.mjs). Wiring
touches game3.js, page3.html, build3.py, and test3.mjs — the
shared test file alone forbids stacking on a moving base, and
the consumer discipline is one composition at a time. The wiring
build takes demo72's shipped head as its base (expected demo73),
with MW-1 and MW-2 as its first stacked producers. One
consequence is already priced in: wiring reads palettes from
demo72's derived `paletteFor`, not from demo71's chosen table
(§2.2, D-1).

---

## 6. DECISIONS-FOR-WILL

- **D-1 — the palette the music answers to.** The realm tracks
  were derived from demo71's chosen accents (Nova cyan → root G);
  wg7's derived accents differ (Nova grey → root C by the same
  rule). This design reads LIVE data for the motif, so a rift
  into Nova sounds a C-root motif while Nova's own loop is
  G-rooted. Re-deriving and re-rendering the set against the
  derived palettes would close the gap; so would exempting the
  music from F-GAME-7's derivation. Wiring proceeds correctly
  under either ruling — but the two musics (fixed tracks, live
  motif) answer to two palettes until you rule.
- **D-2 — Trust Fall's base state is silence** (under the wind),
  because it has no track. The alternative — sustaining the
  previous realm's loop — is one line of design to change.
- **D-3 — a SETTINGS.music volume row** (default 1.0) is
  proposed. Without it, music rides the master volume only.
- **D-4 — fight-entry latency is track 11's bar-line contract:**
  worst case ~6.5 s from combat start to full fight track at the
  slowest realm tempo. The wiring honors the contract; a
  snappier entry means amending the track's spec, not the wiring.
- **D-5 — motif voicing:** fifth stack one octave above the base
  spine register, triangle voice in the sfx kit's idiom. A
  designer's choice, flagged as such.
- **D-6 — the sustain rule** (§1.4): an unloaded realm sustains
  the outgoing loop at −6 dB rather than going silent while its
  fetch lands. Chosen so a slow network never reads as a bug;
  strikable.

— Penelope, EE 1323 (design). No code written; no tree touched.
