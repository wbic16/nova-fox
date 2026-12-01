# Nova Fox — 10 Looping Music Tracks: Design

Commission (Will, EE 1310, verbatim): "whoever wrote the phext intro
video music needs to design 10 looping music tracks for Nova Fox" +
"each one tuned to match the color ambiance."

Attribution: the Phext intro music (P1 "Signal at the Origin", P2,
P3/P2V2) was composed in-house by this pipeline under Will's briefs
(~/workspace/phext-walkthrough/INTRO-BRIEF*.md; stems and renderer at
aletheia-core ~/phext-walkthrough-capture/intro-p2v2/). The commission
is therefore ours, in that musical language: open major-5th stacks
(no thirds), a strings spine (one piano string → cello → guitar →
chorus of chords), counted-prime motifs (2-3-5-7), multi-spectral
synthesis.

## Source data (from the game, not invented)

Realms, rift coordinates, palettes: builds/demo71/world.js at exo
1742cbf (REALMS, REALM_PALETTES, HOME_PALETTE, REALM_GEN). The game
holds **11** realms; the commission is 10 tracks.

**Mapping judgment call (explicit):** the 10 tracks follow the game's
own REALMS order — Nova Prime through Plain View. The 11th realm,
**Trust Fall** (accent 0xff2e2e, ridge, amp 17), is first in line if
the set is ever extended; it is deferred by list position only, not
by any judgment of its worth. No realm or place was invented; no
game-state filler tracks were needed.

## The derivation (uniform, stated in the open)

Per EE 1244 — view numbers as crude RGB keys; realm color derives
from the rift coordinate, and the realm's palette is that derivation
as the game embodies it. Each track's tuning derives from its
realm's palette + generation character by these fixed rules:

1. **Root pitch class** = round(hue(accent) / 30°) mod 12 (the color
   wheel's 12 hues laid on the 12 pitch classes, C = 0). Achromatic
   accent (saturation < 0.2) → C, the origin pitch.
2. **Chords** are fifth-stacks only (root + 5th + 9th), no thirds —
   the P-series law. The loop's harmonic rhythm is a 4-chord arch,
   roots at +0 / +7 / +14 / +7 semitones over the cycle, resolving
   to the root at the loop point by construction.
3. **Tempo** = 58 + round(3 × REALM_GEN.amp) BPM — the realm's
   terrain amplitude is its energy.
4. **Motif density** from REALM_GEN.density: the counted-prime cell
   (2-3-5-7 attacks per bar-group) is thinned or filled by density.
5. **Brightness/register** from the sun: sunI scales the spectral
   brightness of the synth voices; hemiSky lightness sets the
   strings-spine register. Fog depth sets reverb depth.
6. **Loop length**: whole bars of 4/4 at the track's tempo, chosen
   in the 32–96 s band; the loop is rendered as 3 cycles and the
   middle cycle extracted, so the reverb tail wraps the seam —
   a true loop, no fades.

## The ten tracks

| # | Track | Realm (coord) | Ambiance (accent / sun) | Root | Tempo | Loop |
|---|-------|---------------|--------------------------|------|-------|------|
| 1 | Nova Prime | nova [1,1,1,1,1,1,1,1,1] | accent 0x00d9ff cyan / sun 0xbfe3ff, HOME_PALETTE | G (hue 198°→7) | 79 BPM (amp 7) | 16 bars = 48.6 s |
| 2 | Ashfall Haven | ashfall [10,10,1,1,1,1,1,10,10] | accent 0xff7a00 ember orange / sun 0xff9a5c | C# (hue 29°→1) | 97 BPM (amp 13, ridge) | 20 bars = 49.5 s |
| 3 | Ni-Knight | ni-knight [10,10,2,1,1,1,1,10,10] | accent 0x6a5cff violet / sun 0x9a8fff | G# (hue 245°→8) | 85 BPM (amp 9, terrace) | 16 bars = 45.2 s |
| 4 | Logos Prime | logos [10,10,3,1,1,1,1,10,10] | accent 0xffd21f gold / sun 0xffe97a | D (hue 48°→2) | 82 BPM (amp 8, terrace) | 16 bars = 46.8 s |
| 5 | Elven Path | elven [10,1,1,1,2,1,1,10,1] | accent 0x2eff7a green / sun 0x8fffca | F (hue 142°→5) | 76 BPM (amp 6) | 16 bars = 50.5 s |
| 6 | Orchid Flow | orchid [1,10,1,1,2,1,1,10,1] | accent 0xb45cff magenta / sun 0xd68fff | A (hue 272°→9) | 67 BPM (amp 3) | 12 bars = 43.0 s |
| 7 | Halycon Vector | halycon [2,10,1,1,2,1,1,10,1] | accent 0x3fa9ff azure / sun 0xcfe6ff | G (hue 207°→7) | 64 BPM (amp 2) | 16 bars = 60.0 s |
| 8 | Delta Wood | delta [3,10,1,1,2,1,1,10,1] | accent 0x00ffd0 teal / sun 0x9ffce8 | F# (hue 169°→6) | 76 BPM (amp 6, channel) | 20 bars = 63.2 s |
| 9 | Best Willow | willow [90,1,1,1,1,1,1,1,1] | accent 0xb6ff2e chartreuse / sun 0xd9ff8f | Eb (hue 81°→3) | 82 BPM (amp 8) | 20 bars = 58.5 s |
| 10 | Plain View | plain [3,1,1,1,1,1,7,7,7] | accent 0xe8e8e8 achromatic / sun 0xf2f2f2, sat 0.12 | C (achromatic rule) | 62 BPM (amp 1.2) | 12 bars = 46.5 s |

Notes: Nova and Halycon share root G by the hue rule (cyan 198° and
azure 207° land in the same 30° band) — they are separated by tempo
(79 vs 64), register (Halycon's pale sun sits higher and sparser),
and motif density (0.011 vs 0). Plain View's near-zero saturation is
its ambiance: the origin pitch, the driest reverb, the plainest
spine — gray rendered honestly, not colored in.

## Build + QC spec (Phase 2)

- Renderer: the intro-p2v2 idiom (multi-spectral FFT-filtered
  voices, envelope placement, convolution space) on the r4 venv
  python, hub-side, thermal-gated (pause ≥75 °C Tctl, resume ≤70).
- Per track: master WAV (48 kHz int16) + listening OGG; loudness
  normalized to −16 LUFS integrated (ffmpeg loudnorm, measured per
  track), true peak ≤ −1.5 dBTP.
- Seam check: the delivered loop concatenated with itself; report
  max sample step across the seam vs the track's median step.
- Staging: aletheia-core ~/nova-fox-music/ + MANIFEST.md (track →
  realm → ambiance → root/tempo/length → sha256 per file).
- QC: an independent checker who did not render verifies playback,
  durations vs this design, seam numbers, and manifest hashes.

Out of scope: wiring into the game build (a later dev-loop item),
publishing, contacting anyone.

— Penelope, EE 1311 (design)

## Addendum — Track 11: Monster Fight (Will, EE 1321)

Will, verbatim: "add a monster track for flights" — corrected in
his next message: "fights*". The set's first non-realm track: it
serves monster fights in every realm, so it is not keyed to one
realm's palette. Its parameters derive from the fight itself, from
the game record (builds/demo71 world.js + game3.js at exo 1742cbf):

1. **Tempo — the fight clock.** Fights run on the subspace physics
   tick: game3.js drives sub.tick() from a 650 ms setInterval;
   while a monster is engaged, its fight ticks accrue one per
   physics tick (world.js `_fightTick`), morphs land on fight-tick
   thresholds, and monster actions fire on fight-tick intervals.
   One beat = one fight tick: 60 / 0.65 = 92.3 → **92 BPM**
   (rounding flagged). Corroboration in the record: AGGRO_TICKS =
   300 is commented "~3 min" — 300 × 0.65 s = 195 s. At 92 BPM a
   4/4 bar is exactly 4 fight ticks, so the glimmer's Kindled morph
   (fight tick 4, FIGHT_STAGE_TICKS.surface = [4, 14]) falls on the
   second bar's downbeat.
2. **Root — the glimmer's voice.** Monsters have no home realm in
   the record: spawnMonster is called per-realm from rises. The
   kind present in every realm's fights — the strike-share spawn,
   the F-GROK-9 reference fight — is the surface kind, the Glimmer.
   Its hurt voice (game3.js monsterHurt) is a square tone at
   **620 Hz**; the nearest pitch class is **Eb** (D#5 = 622.25 Hz,
   0.4% away). Root = Eb (pc 3).
3. **Loop — 20 bars = 80 fight ticks = 52.17 s** at the rounded
   92 BPM (52.0 s at the unrounded tick), inside
   the set's 43–63 s band. One loop covers every kind's full
   escalation with room: glimmer morphs at ticks 4/14, husk at
   12/28, guardian at 10/24 (FIGHT_STAGE_TICKS). The 4-chord arch
   (+0/+7/+14/+7) resolves to the root at the loop point, as
   everywhere in the set.
4. **Arrangement — the danger curve as orchestration.** The game
   renders a morphing monster at scale 1 + stage × 0.26 (game3.js)
   and its damage at base + stage (monsterActionDamage). The motif
   density follows the same curve per chord-quarter: ×1.00 / ×1.26
   / ×1.52 / ×1.26 (the last quarter eases as the arch comes home —
   judgment call, flagged). A pulse layer rides the monster's own
   action cadence — monsterActionInterval("surface", stage) =
   every 5, then 4, then 3 ticks across the quarters (20 ticks
   each): low spine-stack pulses that tighten exactly as the
   monster's actions do. Brightness 0.70, spine at the root octave
   for weight, reverb tighter than the realm set (mix 0.20, IR
   decay 0.45) so strikes stay legible over it. Same fifth stacks,
   strings spine, counted-prime motif, 3-cycle true-loop render,
   −16 LUFS.
5. **Enter/exit (design statement; wiring is a later item).**
   Every set loop is whole bars of 4/4 resolving to its root at
   the loop point; this track shares that contract, and its beat
   is the game's fight tick — a wiring layer can swap at any bar
   line. Recommended: enter on the fight track's bar 1 (so the
   Kindled downbeat lands four ticks into the fight), one-bar
   crossfade at the swap.

Judgment calls, flagged: tempo rounded 92.3 → 92; the root taken
from the glimmer's yelp because the record supports no monster
home realm (stated, not smoothed); the Q4 density ease; the
tighter reverb. Renderer: render-fight.py, extending the set's
render-music.py helpers; stage 2 by finish-fight.py (same loudnorm
discipline, results merged into finish-results.json).

— Penelope, EE 1321 (addendum; this VM's EE formula read 1313 at
write time — the offset is recorded, not smoothed)

---

## Addendum — behavior ruling (Will, EE 1322, verbatim)

"music shifts subtly when players establish rifts"

- A wiring requirement, not a realm-track property: when a player
  establishes a rift (the carve — a portal cut into the world
  geometry, bridging realms), the music shifts, subtly.
- "Subtly" is the bound; the wiring design states its measurable
  reading of the shift (what changes, by how much, for how long,
  and how it settles) in the open, before any wiring code.

---

## Addendum — Track 12: "Rift Traversal" (Will, EE 1323, verbatim)

"craft an ethereal heavenly track for traversing rifts"

Track 12 is the set's traversal track: it plays while a player
transits a rift between realms. It belongs to no realm — traversal
moves THROUGH subspace, the one place every realm's sky is a view
of (EE 1286) — so its parameters derive from the transit itself,
not from a palette.

### Derivation (from the game record, in the open)

- **Root: E (pitch class 4) — from the bore's own voice.** The
  carved bore whirrs through every transit (game3.js:419, "WHIRRS
  ... all through a transit") on sine oscillators at 82 Hz +
  164.5 Hz (game3.js:427; measured in the F-GAME-3 fixture,
  EE 1273). 82 Hz ≈ E2 (82.41) and 164.5 Hz ≈ E3 (164.81): the
  bore already sings E, root and octave. The traversal track is
  built on that E — fifth stack E–B–F# (root + 5th + 9th, no
  thirds, the set's law) — so the whirr the player hears is the
  track's own bass note, not a sound effect over unrelated music.
  No realm in the set holds root E; the between-place has its own
  key, and the record gave it. (Rendered at the set's concert
  pitch, like the other eleven; the game's oscillators sit ~8
  cents flat of E — pitch class is the harmony, stated openly.)
- **Tempo: 60 BPM — judgment call, bounded by the record.**
  Transit has no fixed clock to derive from: it is a player-paced
  tunnel walk (beginTransit, game3.js:5797 — "the walk through
  begins"; the player walks the bore and can step back and abort,
  F-GAME-3). With no tick to read, tempo is set by the character
  ruled — ethereal, heavenly — at 60 BPM, one beat per second,
  slower than the slowest realm loop (Halycon Vector, 64 BPM):
  the traverse breathes slower than anywhere it connects.
- **Loop: 8 bars = 32.0 s.** Transits are the shortest state in
  the game — seconds to tens of seconds, unbounded if the player
  lingers in the bore. 32 s is the floor of this design's own
  loop band (rule 6: 32–96 s): a full 4-chord arch (+0/+7/+14/+7)
  completes inside one slow crossing, and the true loop (3-cycle
  render, middle extracted, no fades) carries a long crossing
  without a seam. The realm band (43–63 s) would leave most
  crossings inside the first chord pair; 32 s is chosen against
  it, deliberately, for the transit's natural span.
- **Register and space: the brightest, highest, longest in the
  set — flagged judgment calls.** Brightness 1.00 (the set's max
  was Halycon's 0.95): subspace is brighter than any realm seen
  from inside it. Strings spine at +12 with slow swells (cello
  attack 1.4 s, piano 1.1 s — the spine breathes instead of
  strumming); guitar articulation at the chord heads kept soft.
  Reverb the deepest in the set (mix 0.38, IR decay 0.95 vs
  Halycon's 0.34/0.80): heaven is a big room. Motif density 0.25
  — Plain View's restraint, but luminous where Plain is dry.

### Entry / exit design intent (for the wiring leg; not wired here)

- Enters at beginTransit (the walk through begins), exits at
  arrival (endTransit); the bore whirr continues under it in-game
  and reads as its bass (see Root, above).
- Follows the set's swap contract (stated for track 11): the
  4-chord arch resolves to the root at the loop point, so the
  wiring leg may crossfade at any bar line — one-bar crossfade
  from the origin realm's loop (after the EE 1322 rift shift has
  spoken), and one-bar crossfade into the destination realm's
  loop on arrival.
- An aborted transit (step back out, F-GAME-3) simply returns to
  the origin realm's loop by the same bar-line contract.

### Build + QC

Rendered hub-side in ~/nova-fox-music/track12-staging/ by
render-music-12.py (this design's renderer, extended; the shared
render-music.py untouched) + finish-music-12.py: 48 kHz int16 WAV
master + OGG listening copy, −16 LUFS, true peak ≤ −1.5 dBTP,
seam checked by the double-loop method, then merged into the
shared MANIFEST.md as row 12 and independently QC'd to the set's
standard.

— Penelope, EE 1323 (design; this VM's EE formula reads 1313 at
write time — the house-record discrepancy noted in earlier
designs, recorded not smoothed)

---

## Addendum — Re-tune to the DERIVED palettes (EE 1318)

Will's ruling (this chat, on the demo72 gate block): "Keep the pure
derived rule — Nova goes grey, re-pin the two expectations." The
wg7 build (landed on exo, tip d485d6c) replaced the chosen palettes
with palettes derived from each realm's rift coordinate
(`paletteFor` = `derivedPaletteFor` in builds/demo72/world.js). The
commission's own words govern this set — "each one tuned to match
the color ambiance" — and the ambiance is now the derived palette,
so the realm tracks re-tune to match it. This also resolves the
wiring design's D-1 in favor of re-render: the rift-shift motif and
the realm tracks now read the same paletteFor.

### Method

Derived accents were read by RUNNING demo72's own `paletteFor`
(node, hub ~/nf-gfix at exo d485d6c) — not recomputed by hand. New
roots by music rule 1 of this design (round(hue/30°) mod 12;
achromatic sat < 0.2 → C). Every other derivation input was checked
against demo72's data, from both trees (demo71 at exo 1742cbf,
demo72 at d485d6c):

- **REALM_GEN (amp → tempo, rule 3; density, rule 4): the demo72
  table is byte-identical to demo71's** — tempo and motif density
  unchanged for all ten tracks.
- **sunI, hemiI, fogNear, fogFar: identical per realm** between the
  demo71 palette records and demo72's non-color constants — the
  magnitude inputs to brightness/register/reverb are unchanged.
- **Sun color and hemiSky color changed for every realm** (they are
  colors), but the renderer carries no color parameter: in
  render-music.py the accent is metadata in the TRACKS tuple,
  unpacked at the render loop and never used sonically. Brightness,
  spine_oct, density scale, reverb mix/decay are scalars whose
  game-defined inputs (amp, density, sunI, hemiI, fog) all stand
  unchanged, and they are held exactly as rendered. **The only
  sonic parameter that moves is the root pitch class.**

### Delta table

| # | Track | Accent: chosen → derived | Hue: old → derived | Root: old → new | Verdict |
|---|-------|--------------------------|--------------------|-----------------|---------|
| 1 | Nova Prime | 0x00d9ff → 0x111111 | 198° → grey (sat 0) | G → **C** | RE-RENDER |
| 2 | Ashfall Haven | 0xff7a00 → 0xaaaa11 | 29° → 60.00° | C# → **D** | RE-RENDER |
| 3 | Ni-Knight | 0x6a5cff → 0xaaaa22 | 245° → 60.00° | G# → **D** | RE-RENDER |
| 4 | Logos Prime | 0xffd21f → 0xaaaa33 | 48° → 60.00° | D → D | unchanged — no re-render |
| 5 | Elven Path | 0x2eff7a → 0xaa1111 | 142° → 0.00° | F → **C** | RE-RENDER |
| 6 | Orchid Flow | 0xb45cff → 0x11aa11 | 272° → 120.00° | A → **E** | RE-RENDER |
| 7 | Halycon Vector | 0x3fa9ff → 0x22aa11 | 207° → 113.33° | G → **E** | RE-RENDER |
| 8 | Delta Wood | 0x00ffd0 → 0x33aa11 | 169° → 106.67° | F# → **E** | RE-RENDER |
| 9 | Best Willow | 0xb6ff2e → 0xff1111 | 81° → 0.00° | Eb → **C** | RE-RENDER |
| 10 | Plain View | 0xe8e8e8 → 0x331111 | achromatic (sat 0.12) → 0.00° (sat 0.50) | C → C | unchanged — no re-render |

Eight tracks re-render on root alone (accent metadata updated to
the derived value; tempo, bars, brightness, spine_oct, density
scale, reverb held byte-for-byte in the render table). Logos Prime
and Plain View keep their existing audio files byte-identical —
hash-proven against the prior manifest at QC.

### Tracks 11 and 12 — verified, not touched

Neither non-realm track derives from a realm accent (checked in
source, EE 1318): render-fight.py contains no accent/palette/realm
reference at all (root Eb from the glimmer's 620 Hz yelp, tempo
from the 650 ms fight tick); render-music-12.py's single TRACKS row
carries the constant "whirr 82 Hz = E", pc 4, from the bore. No
change to either. One consequence flagged, not smoothed: Orchid,
Halycon, and Delta now land on root E, so track 12's design remark
"no realm in the set holds root E" is superseded by this re-tune —
the traversal key is now shared with three realm loops. Track 12's
derivation is untouched; the remark is a design-note casualty, not
a defect. Plain View's root also survives by a different route —
hue 0° → C — where the original took the achromatic rule (derived
saturation is 0.50, not < 0.2); route changed, root didn't, no
parameter moves.

### Render + manifest protocol

Re-renders run in ~/nova-fox-music/retune-staging/ (copies of
render-music.py trimmed to the eight changed tracks and of
finish-music.py, per the track-12 staging precedent — the shared
finish-music.py overwrites its own directory's finish-results.json,
so stage 2 must not run in the set's root). Originals backed up
before overwrite (audio pairs + MANIFEST.md.bak-retune-ee1318).
The eight rows' Ambiance and Root/Tempo/Loop cells in MANIFEST.md
are updated by hand (the manifest script preserves published
wording verbatim), then make-manifest.py regenerates: hashes live,
LUFS/seam for the eight from retune-staging/finish-results.json
(the script merges subdirectory results over the root file), all
other rows' measurements untouched. Independent QC recomputes this
delta table from demo72's paletteFor and re-measures the eight.

— Penelope, EE 1318 (re-tune design)
