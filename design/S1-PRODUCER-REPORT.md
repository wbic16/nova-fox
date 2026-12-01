# S-1 Producer Report — Joy Narration Wiring (verify-or-wire)

Item S-1, build 42 sell-ready set (Will, EE 1099). Producer under the
producer/consumer model: deliverable is a merge request. Seed: exo
head 11d19cd (demo46, P-2) in nf-env area `s1-narr` (CDP port 9422).
Stack position: after P-5. Baseline unit in area before any change:
**606 passed, 0 failed**.

## The question

FEATURE-STATUS.md (frozen EE 978) records narration IN-FLIGHT —
"the live game still speaks the old dialog". demo22 (EE 980, commit
4d6e1ce) wired Joy's canonical script (integration/NARRATION.md,
sha256 4892580f…) + Voice 1 audio into the EE 974 lineage. This pass
verifies whether that wiring — every beat firing its canonical text
+ Voice 1 audio at the right moment — is behaviorally true in the
current baseline (demo41/demo42 lineage → demo46 head), and wires
whatever is missing.

## Code audit (demo46 tree, read hub-side)

The demo22 wiring SURVIVED into the current lineage:

- `GUIDE_BEATS` maps the 9 scripted guide steps to N-01…N-09
  (fight/gesture/handover/mark are null — the four unscripted
  tutorial steps, text-only by design since demo22).
- `BEAT_LINES` carries all 15 event-beat texts **verbatim** against
  NARRATION.md (checked line by line: arrival, cross-ashfall,
  cross-nova, pocket, stay, flip-up, flip-down, border-up, barrow,
  quest, guardian-contact, strike-kill, guardian-kill, death, fall).
- GUIDE step lines = N-01, N-02, N-04…N-09 verbatim; `MOVE_LINES`
  carries both N-03 variants verbatim; renderGuide resolves text
  AND beat (N-03-WASD / N-03-AWEF) from `state.scheme`.
- Every beat has a live `playBeat` fire site: border (3236), fall
  (3354), death (3453), guardian-contact (3619), strike-kill /
  guardian-kill (3768, 3881), stay (4837), cross (4876), pocket
  (4893), flip (5038), guide spine (5254), barrow (7810), quest
  (7824), arrival at boot (7949). Toasts showing the BEAT_LINES
  text stand at every event fire site **except guardian-contact**
  (see Finding 2).
- Ruled silences hold: BEAT-border-down's playBeat call no-ops
  (no take exists → narration.ready() false) and its toast was
  removed — SILENT. BEAT-strike-hold likewise no-ops — NO
  DIALOGUE. BEAT-contact has no fire site at all — retired,
  sound-only (sfx.contactNoise).
- Full build embeds exactly the 25 script takes by beat ID
  (verified by decoding _built_module3.mjs) + the 10 banter takes
  under JOY-### IDs. Lite: NF_LITE manifest carries all beats as
  assets with sha256; narration text baked into lite.html.
  test3.mjs retains the demo22 narration pins (lines 1724+).

## Finding 1 — THE FIGHT-BEAT TAKES REGRESSED (wired wrong audio)

demo35 (EE 1037 item 5) re-recorded four fight beats on Voice 1
with directed delivery and replaced the files **in its area and
the workspace copy only**. Its ship commit was path-scoped to
builds/demo40, so the repo audio set on exo was never updated;
demo41/demo42 were then rebuilt from that repo set and the
regression rode forward into demo46. Measured (ffprobe/sha256):

| beat | demo35 selected (report) | repo set on exo (current) |
|---|---|---|
| BEAT-guardian-contact | 5.42 s · 1dabd88935fcdc6c | 5.81 s · fa263edbeb7c8ffe (original) |
| BEAT-strike-kill | 1.20 s · 8f6c8ce5962da32c | 1.99 s · cc0bbb3da2d2438e (original) |
| BEAT-guardian-kill | 9.00 s · 958f42d2093099c9 | 11.28 s · fbaed0c8a2f5f8be (original) |
| BEAT-death | 5.66 s · c19e17739f72b6ba | 5.11 s · c106610dc09270a4 (original) |

Cross-checks: builds/demo40's embedded audio decodes to the
demo35 takes (the shipped demo35 was correct); builds/demo42's
embedded guardian-kill decodes to the ORIGINAL 11.28 s take (the
regression entered at the demo41/42 rebuild). MANIFEST.md on exo
still shows the original durations; the demo35 area's MANIFEST.md
carries the updated rows + the EE 1047 re-record note.

**Fix (this pass):** restore the four selected takes + the
updated MANIFEST.md from the demo35 area set (hashes verified
against the hatch canonical copy, identical) into the repo audio
set, rebuild, and pin the four takes' sha256 in test3.mjs so this
exact regression becomes a named unit failure if it ever recurs.
DONE in the S-1 tree: Full embeds the demo35 takes (sha256
verified in the built artifact), Lite's NF_LITE manifest + the
assets/1081 files carry them, unit 609/0 (606 baseline + 3 new
S-1 pins: fight-take hashes, the Winds swell at both kill sites,
the guardian-contact toast). The merge request carries the
audio/ files themselves, so the repo set on exo is cured for
every later build — the consumer's build-42 rebuild will embed
the right takes by construction.

## Finding 2 — BEAT-guardian-contact shows no text

Every other event beat shows its BEAT_LINES text as a toast at
its fire site; guardian-contact's site (game3.js ~3619) calls
playBeat only. The ruled text-exempt beats are border-down
(silent), strike-hold (no dialogue) and contact (sound-only) —
guardian-contact is not among them, and its line exists in
BEAT_LINES precisely to be shown. **Fix:** add the toast at the
fire site, same pattern as the strike-kill site. Flagged here as
a correction; one line, trivially revertible if Will prefers the
audio-only moment. DONE in the S-1 tree (unit-pinned; probe
evidence below).

## Winds of Change — RULED (Will, EE 1100) and treated

Will ruled: "winds of change should feel atmospheric and divine."
The parenthetical is an ATMOSPHERE CUE, never spoken text. The
question is closed by this pass:

- **Does the take vocalize the words? No.** Verified by
  measurement: a fresh Voice 1 render of the scripted line
  WITHOUT the parenthetical at the demo35 take's own settings
  (speed 105) runs exactly 9.000 s — the selected take's exact
  duration. Two extra spoken words would add ~1 s. (Both the
  original session and demo35 documented never feeding it; the
  render comparison confirms it independently.)
- **Did the moment carry the atmosphere? No — that was the
  actual gap.** At both guardian-kill fire sites the game played
  only sfx.strikeKill() + the voice take: no wind, no swell.
- **Fix (sound design, no speech, no new assets):**
  `sfx.windsOfChange()` — a brown-noise gust breathing through a
  sweeping bandpass (the ambient wind's own integrator, given an
  arc) plus a divine swell: the instrument's root chord
  (196 Hz root, third, fifth, octave, ninth) blooming as sines
  under Joy's line. Fired at BOTH guardian-kill sites alongside
  playBeat("BEAT-guardian-kill"), guardian-only. A `winds`
  counter in sfx.stats (exposed via battleState()) gives the
  probe its evidence handle. The canonical text and BEAT_LINES
  are untouched — the parenthetical stays in the written line,
  as scripted; it is simply never spoken, and now the moment
  SOUNDS like it.

## Banter (adjacent, for the record)

Banter is wired in this lineage beyond the frozen FEATURE-STATUS
row: banter.js engine + glue live in game3.js, the 10 recorded
takes are embedded under JOY-### line IDs and carried in Lite's
asset manifest; unrecorded lines show as text on #banter-line
with narration.play no-oping until a take exists. Not part of
this item's beat table; stated so the record is complete.

## Beat-by-beat wiring table

Text source for every row: integration/NARRATION.md via
GUIDE/BEAT_LINES in game3.js; audio: audio/narration-audio-joy/
Voice 1 takes. Probe evidence: Jenkins job
**nova-fox-e2e-s1narr-probe #1** against the S-1 tree (73 passed,
0 failed) and **nova-fox-e2e-s1narr-probe-seed #8** against the
unmodified seed (70 passed, 3 failed — the three failures are
exactly Findings 1, 2 and the Winds gap, named above). "Voice"
means the beat entered the narration queue (pending ∪ speaking
∪ ended, recorded in-page); "line" means the canonical text was
captured on #comms by a MutationObserver recorder (records are
walked, so same-tick overwrites still count as shown).

| beat | fires when | text | audio | probe evidence |
|---|---|---|---|---|
| N-01 wake | guide step 1 (boot) | GUIDE lines | n-01.mp3 | probe ✓ line + voice |
| N-02 rifts | guide step 2 | GUIDE lines | n-02.mp3 | probe ✓ line + voice |
| N-03-WASD/AWEF | guide move step, by scheme | MOVE_LINES | n-03-wasd/awef.mp3 | probe ✓ both schemes (contexts A + B), line + voice each |
| N-04 numbers | guide numbers step | GUIDE lines | n-04.mp3 | probe ✓ line + voice |
| N-05 bridge | guide bridge step | GUIDE lines | n-05.mp3 | probe ✓ line + voice |
| N-06 ashfall | guide ashfall step (in Ashfall) | GUIDE lines | n-06.mp3 | probe ✓ line + voice |
| N-07 gravity | guide gravity step (JIT) | GUIDE lines | n-07.mp3 | probe ✓ line + voice |
| N-08 quest | guide quest step (JIT) | GUIDE lines | n-08.mp3 | probe ✓ line + voice |
| N-09 done | guide final step | GUIDE lines | n-09.mp3 | probe ✓ line + voice |
| BEAT-arrival | spawn/boot | toast 7950 | beat-arrival.mp3 | probe ✓ line + voice |
| BEAT-cross-ashfall | first tune crossing to Ashfall | toast 4877 | beat-cross-ashfall.mp3 | probe ✓ line + voice (real rift walk) |
| BEAT-cross-nova | crossing home | toast 4877 | beat-cross-nova.mp3 | probe ✓ line + voice (real rift walk) |
| BEAT-pocket | tune lands in a far-off place | toast 4894 | beat-pocket.mp3 | probe ✓ line + voice |
| BEAT-stay | tune belongs to current place | toast 4838 | beat-stay.mp3 | probe ✓ line + voice |
| BEAT-flip-up | gravity inverted | toast 5039 | beat-flip-up.mp3 | probe ✓ line + voice (own G shift) |
| BEAT-flip-down | gravity restored | toast 5039 | beat-flip-down.mp3 | probe ✓ line + voice (own G shift) |
| BEAT-border-up | entering inverted-gravity region | toast 3241 | beat-border-up.mp3 | probe ✓ line + voice (readback-staged region) |
| BEAT-border-down | entering normal-gravity region | — SILENT (ruled) | none (no take) | probe ✓ silence verified: ready()=false, no voice, no line on restore |
| BEAT-barrow | first entering the Unexpected Hall | toast 7811 | beat-barrow.mp3 | probe ✓ line + voice |
| BEAT-quest | Nova Heart piece reached | toast 7830 | beat-quest.mp3 | probe ✓ line + voice |
| BEAT-guardian-contact | the Shadow's hit lands | toast (Finding 2 fix) | beat-guardian-contact.mp3 (demo35 take) | probe ✓ line + voice (seed: voice ✓, line ✗ — Finding 2) |
| BEAT-strike-hold | a strike lands, thing holds | — NO DIALOGUE (ruled) | none (no take) | probe ✓ dialogueless verified at the wisp's first landed strike (hp 3→2, no voice, no line) |
| BEAT-strike-kill | a dark thing is struck down | toast 3782/3895 | beat-strike-kill.mp3 (demo35 take) | probe ✓ voice at the wisp kill; line at a dark-thing ("surface") kill in Ashfall. By design the wisp kill itself toasts the fighting lesson ("That's fighting, start to finish…") instead of the beat line — applyStrikeHit's wisp branch |
| BEAT-guardian-kill | the Shadow falls | toast 3782/3895 | beat-guardian-kill.mp3 (demo35 take; "(Winds of Change)" unspoken — ruled EE 1100; sfx.windsOfChange() wind + divine swell fired at both kill sites) | probe ✓ line + voice + winds counter ≥ 1 (seed: line + voice ✓, winds ✗ — the gap) |
| BEAT-death | fox falls / is struck down | toast in hurtPlayer death branch | beat-death.mp3 (demo35 take) | probe ✓ line + voice (out-of-world catch at 1 hp, Hall column) |
| BEAT-fall | the fox falls out of the world (y < −12 or above the top) — the catch, not ordinary falls | the line rides hurtPlayer's why-toast | beat-fall.mp3 | probe ✓ line + voice. Note: the line is written to #comms and superseded by the respawn's arrival line in the same tick — it shows, and shares its tick; captured via observer records |
| BEAT-contact | ordinary contact | — RETIRED (sound-only, ruled) | never triggered | probe ✓ ready()=false; its line never appeared in any run's toast record |

Probe method notes (so the evidence reads honestly): the fight
legs stage positions through the test API but every verb is the
real input path (keys, guide buttons, rift walks); the Shadow's
kill is staged at 1 hp with tap strikes in its glimpses
(probe-1037 owns the honest full fight); BEAT-fall/death stage
the game's own out-of-world catch. Two recorder lessons are
baked into probe-s1.mjs: polling recorders starve during chunk
regeneration (the flip-up line was missed by a 120 ms poller in
seed build #1 and caught by the observer in every later run),
and toast() values must be read from mutation records, not
snapshots, or same-tick overwrites vanish.

## Gates

- Unit: **609 passed, 0 failed** in the S-1 tree (606 seed
  baseline + 3 S-1 pins: the four fight takes' sha256, the Winds
  swell at both kill sites, the guardian-contact toast).
- Probe: seed (builds/demo46 content) **70 passed / 3 failed** —
  the 3 failures are exactly Finding 1, Finding 2, and the Winds
  gap (nova-fox-e2e-s1narr-probe-seed #8). Fixed tree **73 passed
  / 0 failed** (nova-fox-e2e-s1narr-probe #1, SUCCESS).
- Full e2e (nova-fox-e2e-s1narr #1): **176 passed / 24 failed —
  no NEW failure names vs the lineage baseline within the legs
  the baseline reaches.** Same-harness seed runs die in the
  portal family: #2 = 79/8, exactly the established baseline
  named set (7 portal/crossing legs + harness page-exception
  abort); #1 = 81/10, same family. The S-1 tree's run survived
  to ~200 legs before its own harness death (CDP timeout); all 7
  baseline portal names are in its set, and its 17 additional
  names sit only in families the baseline harness never reaches
  (economy ×2, touch ×8, fox vision ×1, console probes ×5,
  harness death ×1) — none intersects this item's delta (audio
  takes, one toast call, one synthesized sfx + counter, unit
  pins, the probe file). A second tree run wedged under hub
  contention at the narration-queue leg after passing the
  portal/HUD legs: that leg ("narration queues the wake beat
  while playback is locked") failed on a queue-timing check in
  the loaded run, passed in run #1, and the probe proves the
  wake beat fires at boot on this tree in both schemes —
  recorded here as load variance, named for the consumer.
- Lite size: **1,735,478 B ≤ 1.9 MB** raw (both measures: the
  lite.html + its assets/1081 set as built by build3.py --lite).

## Merge request (landed)

- Tree: **builds/demo53**, commit
  **29f0c06bc890d4cc0242684844347ccc0db2048c**, pushed to
  wbic16/nova-fox@exo (fetch-first, never force; ls-remote
  verified). Base: 97f6f67 (demo52) — the producer tree was
  seeded from 11d19cd (demo46) and is self-contained, so the
  advanced base carries no rebase debt. Path scope:
  builds/demo53 (new) + audio/narration-audio-joy (the four
  takes + MANIFEST.md) only. Stack position: after P-5.
  MR appended to
  ~/workspace/nova-fox-restructure/DEV-LOOP-LOG.md.
- Verified on the landed commit: game3.js carries exactly 2
  sfx.windsOfChange() call sites and the guardian-contact
  toast; the tree carries assets/1073 (inherited) +
  assets/1081 (this build's Lite set); NF_SHIP_EE unstamped,
  as a producer tree should be — stamping, staging and the
  consumer build remain the consumer's.
