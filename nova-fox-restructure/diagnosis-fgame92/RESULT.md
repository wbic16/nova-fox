# F-GAME-92 — Diagnosis: the looping "note sequence" after the first boss

**EE 1611** (diagnosed 2026-11-29 ~19:52 CST). Diagnosis ONLY — no code was
changed in this leg. Tree of record: the shipped EE 1603 build,
`builds/demo126` on aletheia-core (`~/nf-repo`, stamp commit `e0d4a670`,
land commit `3e0ccd0`), read-only throughout.

Will (EE 1603 playtest, verbatim): *"After defeating the first boss, a
note sequence played over and over - but I had no idea what to do about
it. Not being able to cancel it easily was annoying."*

## The mechanism (one named thing)

**Joy's procedural humming — F-GAME-87's hum (`humTick` / `sfx.humTone`).**

While Joy's banter is live and the fox keeps acting — walking (footstep
cycle), jumping, striking, chiselling, playing notes — `humTick`, called
every animation frame, sounds a continuous ladder of soft notes:
`humNoteHz(step)` cycling Joy's D-major pentatonic scale
(world.js:5245–5252: root D4 293.66 Hz, semitones [0,2,4,7,9] over two
octaves, steps 294 → 330 → 370 → 440 → 494 → 587 → 659 → 740 → 880 →
988 Hz, then wrapping), one note per median inter-action interval
(clamped 180–900 ms), each note a sine at the step frequency plus a
triangle harmonic at 2× (`sfx.humTone`, game3.js:310–326), for exactly
as long as the fox keeps acting. It is, literally, a note sequence that
plays over and over.

- **Trigger:** not the boss. The hum's gate (world.js:5266–5268,
  `humGateAllowed`; glue game3.js:1810–1824, `humTick`) is: banter live
  (guide handover or guide-dismiss), not splashed, not dead, narration
  not speaking, and the fox's last action within the settle window
  (2× the note spacing). Its action feed is `humNoteFoxAction`
  (game3.js:1804–1808), called from the footstep cycle (game3.js:6301),
  strike (6999/7035/7218), chisel/shape (7297), note keys (7571) and
  jump (11994). The boss-death → Deep Stone → Hall-exit leg is simply
  the longest uninterrupted run of accompanied action in a newly quiet
  room — the guardian-kill line itself says *"The hall is quiet"* — so
  the hum is what a player hears, continuously, from the moment the
  fight noise stops until he leaves the Hall and beyond. It does not
  stop at the Hall door: the replay shows it continuing on the Nova
  surface at the same rate.
- **Why it repeats:** there is no latch, no per-episode or per-session
  cap on the hum itself, and no completion condition. `humTick` runs
  per frame from `animate()` (game3.js:12554); while the gate holds it
  schedules the next note at `humNextNoteAt` and steps the ladder
  (`humNoteStep++`, game3.js:1820–1823). An "episode" ends only when
  the fox stops acting for longer than the settle window — and
  starting to act again starts a new episode. The one capped element
  is the spoken side-cue: after 8 accompanied actions in an episode,
  `humTick` fires the recorded beat **BEAT-dance — Joy's line
  "dance. music."** — (game3.js:1815–1818), re-arming each new episode
  up to the session cap of 2 (world.js:5269–5271, `danceCueAllowed`,
  `DANCE_CUE_CAP = 2`). That cue is the only words the mechanism ever
  offers about itself, and it does not explain the notes.
- **Why he had no idea what to do about it:** the hum notes themselves
  carry no surface at all — no toast, no label, no HUD state, nothing
  in the game's terms says Joy is humming, why, or what (if anything)
  answers it. The only associated text is the "dance. music." beat,
  which names neither the hum nor any action. There is nothing to do:
  the hum is accompaniment by design (F-GAME-87), but nothing in the
  moment says so.
- **Why cancel failed:** no dismiss path reaches the hum.
  - **Esc** opens/closes the menu only (game3.js:12113–12115 →
    `toggleMenu`, 11045) — it stops no audio, and the frame loop (and
    `humTick`) keep running with the menu open: in replay phase D the
    hum sounded 9 more notes in 10 s with the Esc menu displayed.
  - **Click / the narration skip idiom** (`narration.skipLine`,
    game3.js:1585ff) cuts only a speaking guide (N-*) line; the hum is
    synthesized sfx, not narration, and clicks do not touch it.
  - The hum's own gate offers one implicit stop — stop acting for
    ~1–2 s (the settle window) — which is undiscoverable, is nowhere
    stated, and directly conflicts with the thing the player is trying
    to do at that moment (walk out of the Hall).
  - The only hard stop is the global sound toggle (`#btn-sound`,
    game3.js:12213–12218; also Esc → Audio → mute), which sets
    `sfx.muted` and silences *everything* (and calls
    `narration.stop()`). It is a top-bar/Audio-panel master switch,
    not presented as a cancel for this sequence, and finding it means
    hunting through menus while the notes continue. Replay phase E:
    clicking it mid-movement produced total silence (0 oscillators) —
    it works, but it is the opposite of an easy, specific cancel.

## Evidence — evidence class: REPLAYED (played path, headless Chromium)

Replay scripts (this directory): `diag92.mjs` (v1) and `diag92b.mjs`
(v2), run hub-side against the staged demo126 `index.html` in headless
Chromium (Playwright chromium-1255) over CDP, in the tree's own
`cdp_test3.mjs` idiom. WebAudio oscillator starts were instrumented
(frequency read deferred 60 ms — `AudioParam.value` reads the 440 Hz
default until the `setValueAtTime` event applies; v1's frequency
capture was invalid for that reason and was discarded, its
counts/timing stand). The guardian was killed through the game's own
`tryStrike` path (hp/exposure scaffolded: hp 3, boss state exposed —
the kill fired the real `applyStrikeHit` consequence: BEAT-guardian-kill
spoke, `sfx.stats.winds` = 1), and the Deep Stone was collected by
proximity through the real `animate()` → `Subspace.checkQuest` path.

Measured, boss-death → Hall-exit and beyond:

| Phase | Hum notes (sine+2× triangle pairs, pentatonic ladder) | Other |
|---|---|---|
| Quest fanfare window (2.5 s after stone proximity) | 0 | fanfare `sfx.melody([1,4,9,11,9])` square notes exactly once; BEAT-quest queued once |
| A — standing still in the Hall, 10–12 s | **0** | narration ended exactly [BEAT-barrow, BEAT-guardian-kill]; BEAT-quest spoke once; `winds` stayed 1 |
| B — moving/acting in the Hall, 24–36 s | **15** (v2, 24 s) / 45 sine notes (v1, 36 s) | frequencies cycle 330→370→440→494→587→659→740→880→988→294… — the `humNoteHz` ladder verbatim; **BEAT-dance ended twice** (both session-cap firings consumed in this leg in v2; v1: once in B, once in C) |
| C — moving on the Nova surface after Hall exit (unstick to Arrival), 20–30 s | **25** (v2, 20 s) / 36 (v1, 30 s) | ladder wraps and repeats (294…988 ×2.5 cycles in v2) — the sequence does not end at the Hall door |
| D — Esc menu open, still moving, 10 s (v1) | **9** | menu display `block`; hum unaffected by Esc |
| E — global sound toggle clicked mid-movement (v2) | **0 oscillators at all** | `#btn-sound` label became "sound: off" — the only stop, and it is total |

## Candidates ranked against Will's exact words

1. **Joy's hum (F-GAME-87) — THE mechanism.** "A note sequence":
   a literal cycling note ladder. "Played over and over": unbounded
   while the fox acts; replayed 15–45 notes per movement phase, zero
   while still. "No idea what to do": no surface, no purpose stated;
   its only caption is "dance. music.". "Not able to cancel easily":
   Esc/click/skip all fail (above); only stopping play or muting the
   whole game works.
2. **The Whistler's whistle (F-GAME-90) — ruled out on this path.**
   A real repeating note sequence in the same build (5 notes,
   world.js:3758–3768; fired from the glimpse edge,
   game3.js:5600–5603, >9 s apart per thing, constant gain at any
   distance, likewise un-cancellable) — but it is flicker-only, no
   flicker stood in the Hall/Nova monster set in either replay run,
   and zero whistle bursts (784 Hz root, 240 ms spacing) were captured
   across the whole boss→exit→surface run. (The 880/988 Hz sines in
   the capture are hum-ladder steps, paired with their 2× harmonics,
   not whistle notes.) It remains a mechanism of the same *shape*
   elsewhere in the game; it is not what fires on this path.
3. **Quest fanfare / BEAT-quest / guardian-kill beat / Winds of
   Change — ruled out.** Each fired exactly once in replay
   (fanfare melody once; each beat ended exactly once; `winds` = 1),
   and each is latched in code: `checkQuest` returns false forever
   after `questDone` (world.js:3153–3167), the kill consequence runs
   on the alive→dead edge only (game3.js:7115–7117, 7251–7253).
4. **BEAT-barrow re-fire — ruled out.** The Hall-entry beat is inside
   the `if (!sub.questDone)` block and edge-triggered on
   `inDungeon && !inDungeonBefore` (game3.js:12613–12620); it ended
   exactly once in replay.
5. **Narration re-queue generally — ruled out as the loop.**
   `narration.play` dedups only speaking/queued ids (game3.js:1476ff),
   so a re-firing *caller* could re-speak a beat — but no caller on
   the post-guardian path re-fires: ended lists in every phase contain
   no duplicates except BEAT-dance, whose re-fire is itself a hum
   mechanism (candidate 1). The collect/giver proximity beats are
   likewise edge-latched (`collectNearId`, game3.js:3076ff;
   `qgEdgeStep`, 3230ff).

## Smallest fix surface (recommended; NOT built in this leg)

All in `game3.js` + `world.js` of the next producer tree, at the hum
seam only:

1. **Purpose in the moment (world.js hum glue / game3.js:1810–1824):**
   the first hum note of a session (or of an episode) carries a small
   toast in the game's existing idiom naming what is happening —
   Joy is humming along with the fox — so the sequence is explained
   when it starts, not by the unexplained "dance. music." cue alone.
2. **A session/episode budget (world.js:5245ff pure core +
   game3.js `humTick`):** cap the hum the way its own dance cue is
   already capped — e.g. a phrase has a bounded length and episodes
   per session are capped (`DANCE_CUE_CAP` is the existing precedent)
   — so accompaniment cannot run unbounded across a whole Hall exit
   and surface roam. Pins: hum notes stop after the cap even while
   the fox keeps acting.
3. **An obvious cancel that reaches it (game3.js):** Esc (or the
   guide-line click/Enter skip idiom) while the hum is sounding
   silences the current episode and latches it off for the session —
   i.e. give `humTick` a `humSilenced` latch set by the same dismiss
   inputs the fixture names (Esc/click), checked in `humGateAllowed`'s
   glue. Pins: with the hum sounding, Esc stops further hum notes
   immediately (menu behaviour unchanged otherwise); no hum note
   fires again that session.
4. **Fixture pins for the fix build:** (a) boss-death → Hall-exit
   played path: hum fires at most the capped count, and zero times
   after the cancel input; (b) BEAT-dance never fires without the
   hum's purpose having been stated; (c) the once-only legs stay
   once-only (fanfare, BEAT-quest, BEAT-guardian-kill, winds = 1).

## Unproven / limits

- The replay's guide state: banter was made live via the guide-dismiss
  click (the shipped "explore on your own" path, game3.js:12308ff,
  which calls `banterGoLive()`); the handover path sets the same flag
  (game3.js:9280). If a player had *neither* dismissed nor completed
  the guide, the hum gate stays shut — but that player also could not
  have been taught the quest step, and Will's report is of the hum
  sounding, so his session had banter live.
- Guardian kill scaffolding: hp/exposure were set through the debug
  handle so the kill landed in harness time; every consequence
  downstream of the killing strike ran through the game's own code.
- Headless audio is synthesized exactly as in a real client (the sfx
  kit is pure WebAudio); oscillator starts are the notes themselves,
  counted at the `OscillatorNode.start` seam.
