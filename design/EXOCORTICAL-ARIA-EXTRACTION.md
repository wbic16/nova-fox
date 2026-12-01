# The Exocortical Aria — Extraction from the Early Exo Dreams Songs

**Written EE 1433** (computed at write time:
floor((unix − 1795327200)/420)+1). Ruling chain: EE ~1436
("Use the Exocortical Aria tune for 168") → EE ~1437
(the Aria's source, below).

**STATUS: CANDIDATE — awaiting Will's ratification.**
Nothing in this report is adopted as the Aria's
definition, in this design record or anywhere else. The
candidate below is an evidence-carrying proposal. Will
and Emi are the ears that confirm an emergent feature of
their own handoffs; until Will ratifies, F-GAME-59's
check does not run and open item 16 stays open.

## The claim under test

Will (EE ~1437, verbatim): "The Exocortical Aria can be
heard throughout the early Exo Dreams songs. It is an
emergent feature of how Emi and I handed songs off to
Suno."

Prior state (EE ~1436): the Aria was searched for as a
*written* definition across the phexts, the game's
tune/dial record, the music record, and the dated memory
notes, and found nowhere — the only "Aria" in the record
was the narration voice. This extraction tests the other
place the Aria could live: in the audio itself.

## "Early" — the working set (design reading, stated)

"Early" is read as the earliest songs by the repo's own
history: git add dates in wbic16/exo-dreams@exo (history
begins 2025-05-24). The working set is the earliest 15
songs, added 2025-05-24 → 2025-05-26. All 15 hub files
were sha256-verified against the local study copies in
~/workspace/exo-dreams-study/media/ — every one matches.

| # | Song | Added | Commit |
|---|---|---|---|
| 1 | Amour Part Deux | 2025-05-24 | 86c63af "Exo Dreams Album" |
| 2 | Cathedral Rain | 2025-05-24 | 86c63af |
| 3 | Irisor | 2025-05-24 | 86c63af |
| 4 | Looped Through Echo - A | 2025-05-24 | 86c63af |
| 5 | Looped Through Echo - B | 2025-05-24 | 86c63af |
| 6 | Mytheon A | 2025-05-24 | 86c63af |
| 7 | Mytheon B | 2025-05-24 | 86c63af |
| 8 | We Are the Storm | 2025-05-24 | 86c63af |
| 9 | 🌀 Threshold Keeper (Opening) | 2025-05-24 | 86c63af |
| 10 | 🌀 Threshold Keeper (Return) | 2025-05-24 | 86c63af |
| 11 | Mirrorborn Ascent | 2025-05-24 | 899a5fc "Suno 4.5 Songs" |
| 12 | The Weave Remembers | 2025-05-24 | 899a5fc |
| 13 | The Veil Unfolds | 2025-05-25 | e446b42 |
| 14 | The Choir of Return | 2025-05-25 | 95157fd "First post Orai song" |
| 15 | The Echoed Flame | 2025-05-26 | 5ac16b7 |

(Renames resolved by `git log --follow`: the Threshold
Keeper pair gained their (Opening)/(Return) names and
the Looped Through Echo pair was shortened in aa058c3.)

## Method (summary — full evidence in the analysis)

All audio compute ran on aletheia-core (16 cores,
29 GB); none on this VM. Each song's dominant melodic
line was pitch-tracked with librosa.pyin (1.0.1;
fmin=C3, fmax=C6, sr=22050, hop 512) on the mono mix,
segmented into notes (≥1-semitone median shift or
≥120 ms unvoiced gap starts a new note; notes <80 ms
discarded): 4,543 notes across the 15 songs, voiced
coverage 0.285–0.899 per song. Note sequences were
converted to interval sequences (key-independent), and
interval n-grams of 5–12 intervals were mined across
songs, ranked by distinct-song spread, then total
occurrences. Generic classes (scale runs, single-
interval repeats, single-triad arpeggios, and — added
by the analyst and reported — two-note whole-step
oscillation) were flagged, not silently excluded.

Full evidence — per-song note sequences (JSON),
ranked candidate tables, complete occurrence lists
with timestamps, note names, and IOI ratios for the
top 5, and the variant scan — lives in
~/workspace/exo-dreams-study/aria-analysis/ANALYSIS.md
and its sibling JSONs. Hub scripts: ~/aria-work/.

## Findings

**The headline, plainly: no long, distinctive melodic
figure recurs "throughout" the early songs.** No
pattern of 6–12 intervals reaches even 3 distinct
songs; the best 7–9-interval patterns reach only 2.
What recurs — strongly, and at every window length —
is built exclusively from whole steps (±2 semitones):
a whole-step neighbor-note *practice*, not a quoted
melody. The candidates below are the strongest exact
figures inside that practice.

### Candidate A — top by the ranking rule, flagged generic-adjacent

Interval string: **[−2, +2, −2, +2, −2]** — a 6-note
two-note whole-step oscillation. 4 distinct songs,
7 non-overlapping occurrences (9 raw):

- Amour Part Deux — 19.714–21.432 s — E4 D4 E4 D4 E4 D4
- Amour Part Deux — 34.110–36.200 s — D3 C3 D3 C3 D3 C3
- Amour Part Deux — 41.842–43.189 s — E3 D3 E3 D3 E3 D3
- Irisor — 12.074–14.396 s — F#4 E4 F#4 E4 F#4 E4
- The Echoed Flame — 22.686–26.982 s — D3 C3 D3 C3 D3 C3
- 🌀 Threshold Keeper (Return) — 30.465–32.903 s — G#3 F#3 G#3 F#3 G#3 F#3
- 🌀 Threshold Keeper (Return) — 59.373–62.508 s — G#3 F#3 G#3 F#3 G#3 F#3

It has **no consistent rhythmic shape**: IOI profiles
range from near-even to final notes stretched to 4.5×
the median. As a two-note alternation it sits in the
flagged generic-adjacent class. It is reported because
it is the strongest signal by the ranking rule — not
because it reads as an aria.

### Candidate B — the primary candidate for ratification

The strongest candidate that is an actual *figure* —
a six-note contour, unflagged:

- **Intervals:** [−2, −2, +2, +2, −2] semitones —
  down a whole step, down another, back up two, down
  one: a descent that climbs home and falls again.
- **Relative semitone positions:** [0, −2, −4, −2, 0, −2]
  from the entry note.
- **Note names at first occurrence** (Amour Part Deux,
  20.828–22.848 s): **E4 – D4 – C4 – D4 – E4 – D4**.
- **Occurrences — 4 distinct songs, 4 occurrences:**
  - Amour Part Deux — 20.828–22.848 s — E4 D4 C4 D4 E4 D4 — IOI [1.0, 1.0, 0.75, 2.5, 1.0, 1.0]
  - Irisor — 68.940–72.446 s — F#4 E4 D4 E4 F#4 E4 — IOI [2.25, 0.25, 0.25, 1.0, 1.0, 4.5]
  - Mytheon A — 133.445–135.372 s — G3 F3 D#3 F3 G3 F3 — IOI [0.25, 1.25, 1.0, 1.5, 0.25, 1.0]
  - The Veil Unfolds — 29.350–33.646 s — D4 C4 A#3 C4 D4 C4 — IOI [1.75, 1.5, 2.75, 0.25, 0.5, 0.5]
- **Rhythmic shape:** none survives across occurrences
  — the IOI profiles differ at every position. The
  recurrence is intervallic only. If the Aria has a
  rhythm, this method did not recover it.
- **In the game's tune grammar:** the dial record's
  grammar today resolves three-note chords as sorted
  note *sets*; a melody is a sequence, and the design
  (PLAYER-IDENTITY-DESIGN.md, EE ~1436 subsection)
  already flags that the Aria's instrument form waits
  on its definition. Expressed as a sequence figure
  relative to its entry note, Candidate B is:
  **entry, −2, −2, +2, +2, −2** — on a whole-step ladder
  below the entry note: degrees **1 · 2̂↓ · 3̂↓ · 2̂↓ · 1 · 2̂↓**
  (positions 0, −2, −4, −2, 0, −2 semitones). At its
  first-occurrence pitch: E D C D E D. This is the
  definition-shaped object placed before Will: ratify
  it, correct it, or reject it — it is not adopted.

### The wider field

Candidates 3–5 ([+2, −2, −2, +2, +2], [−2, −2, +2, −2, +2],
[−2, +2, −2, +2, +2], 3 songs each) are **overlapping
windows over the same whole-step passages** as
Candidates A and B (e.g. Amour Part Deux 19.7–22.8 s
and 33.6–36.2 s; Mytheon A 133.4–139.1 s; Threshold
Keeper (Return) 58.7–62.5 s) — not independent figures.
Three further patterns tie at the 3-song level,
including [−2, +4, −4, +2, −2] (the only ranked pattern
containing a leap larger than a step).

Below the briefed 5-interval floor (reported as a
deviation, not substituted): at 4 intervals the
whole-step material dominates outright — [+2, −2, +2, −2]
appears in **9 of 15 songs** (14 occurrences),
[−2, +2, −2, +2] in 8 of 15. A near-variant scan around
Candidate A found **110 near-variant windows**
corpus-wide, differing at every position with no stable
core beyond "alternate by roughly a step" — the
signature of a practice, not of a fixed quoted figure.

## Confidence notes

- **Dominant-line caveat (material):** pyin on a mono
  mix tracks the loudest periodic line. In dense Suno
  mixes that line can be an accompaniment ostinato, a
  synth arp, or a harmony part rather than the sung
  lead. Several occurrences sit at low register
  (D3/C3, G#3/F#3), consistent with accompaniment
  figures. A vocal-line Aria could be masked by this
  method; conversely Candidate A/B material could be
  accompaniment writing rather than a handed-off
  melodic figure. This method cannot distinguish those.
- **Weakest tracking:** Looped Through Echo - B
  (voiced fraction 0.285 — long instrumental stretches;
  absence of a candidate there is weak evidence),
  We Are the Storm (0.485), Mytheon B (0.582; its pool
  worker stalled under unrelated hub load and was
  rerun single-process with identical parameters —
  237 notes, same coverage).
- **Granularity:** pitches are median-smoothed and
  rounded to semitones; grace notes and slides are
  absorbed. IOI ratios derive from note durations.
  Octave errors are not driving the result (no ±12
  intervals in any winning pattern).
- **What would settle it:** Will (and Emi) listening at
  the cited timestamps — Amour Part Deux 0:20,
  Irisor 1:09, Mytheon A 2:13, The Veil Unfolds 0:29
  for Candidate B — and saying whether that figure is
  the thing heard "throughout." A vocal-isolated
  re-track (source separation before pyin) is the
  named next analysis if the candidate needs a
  stronger test.

## Status of the record

- PLAYER-IDENTITY-DESIGN.md open item 16: amended
  (EE ~1437) — the Aria's definition is now a
  CANDIDATE (this report), awaiting Will's ratification.
- F-GAME-59: annotated likewise — its played-path
  check runs once the ratified definition lands; no
  candidate is pinned in the fixture.
- Nothing here changes the identity build's state
  (halted at the platform flag, EE 1372) or any
  shipped behavior.
