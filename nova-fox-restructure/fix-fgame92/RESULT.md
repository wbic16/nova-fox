# F-GAME-92 — Fix: Joy's hum bounded, named, and hushable

**EE 1611–1612** (built 2026-11-29, hub-side on aletheia-core). Producer
leg only — no staging, no stamping, no merge to exo. Evidence class:
read-back + unit suite (producer's own gates). The played-path verdict
is Will's, on a carrying build; e2e is the consumer's Jenkins gate.

Will (EE 1603 playtest, verbatim): *"After defeating the first boss, a
note sequence played over and over - but I had no idea what to do
about it. Not being able to cancel it easily was annoying."*

Diagnosis (EE 1611, REPLAYED): the sequence is Joy's procedural hum
(F-GAME-87) — unbounded, unnamed, and unreachable by any dismiss
input. Full diagnosis: ../diagnosis-fgame92/RESULT.md. The hum is
Will's own ruled feature; this fix bounds it, names it, and makes it
yield. It is not removed or redesigned.

## Tree, branch, commit

- Worktree: ~/nf-hum-ee1611 (aletheia-core), branch **ee1611-hum-bound**
- Base: exo `e0d4a670` (demo126, stamp EE 1603) + the one earlier-queued
  MR with a recorded delta in DEV-LOOP-LOG order — EE 1608 THE MOSS,
  `ee1608-moss` @ `58215d2` (demo127). EE 1609 ExoSand-presence and
  EE 1610 hp-bars branches sat at the exo head with no MR entry at
  build time; nothing of theirs existed to stack.
- Fresh tree: **demo128** (cp -a of demo127). demo126/demo127 untouched
  (git status pre-commit: only builds/demo128/ untracked).
- Commit: `55480d04ba067d5fe6228c5c4108ce4c15ac4175` — 1564 files, all
  under builds/demo128/; pushed only as `ee1611-hum-bound`,
  ls-remote verified == commit. exo still `e0d4a67`. No force.
- index.html: 6,490,900 B, sha256
  `70f480cb945bfd085e392607d367da6ae8d0e8692061747f47b893127a275ee2`;
  NF_SHIP_EE:1603 inherited, exactly 1 valued occurrence, NOT stamped.

## Delta footprint (demo128 vs demo127)

world.js, game3.js, test3.mjs + built index.html / _built_module3.mjs.
Nothing else differs (diff -rq verified).

## The fix

1. **BOUND — world.js pure core** (DANCE_CUE_CAP precedent):
   `HUM_EPISODE_NOTE_CAP = 16`, `HUM_SESSION_NOTE_CAP = 48`, and pure
   `humBudgetAllowed({silenced, episodeNotes, sessionNotes})`, checked
   in `humTick` before any note sounds. Glue counters `humEpisodeNotes`
   (reset at episode start, beside the existing episode counters) and
   `humSessionNotes` — module state, session-scoped, never persisted.
   Why 16/48: the ladder is 10 steps; 16 notes is a full ladder and
   half again, ≈3–15 s of continuous accompaniment at the hum's own
   180–900 ms delta spacing — a normal accompanied stretch (the Hall
   exit, a surface roam) still hums end to end, and 48 allows three
   such phrases across a session. What ends is only the endless repeat.
2. **NAME — game3.js, existing toast idiom** (the `toast()` comms
   surface; no new UI system): at the session's first hum note,
   `toast("Joy is humming along with you, Fox — she does that when you
   move. Press Esc to hush her.", 6500)`, guarded by `humNamedShown` —
   exactly once per session, and the cancel is named on the same
   surface that names the hum.
3. **CANCEL — game3.js**: session latch `humSilenced`, set by
   `humHush()`. `humHush` latches only while a hum episode is live —
   an idle Esc keeps only its menu meaning and cannot pre-kill a hum
   that has not begun. Wiring, all on the game's existing dismiss
   inputs:
   - **Esc** (main keydown switch): `humHush();` runs first, then the
     pre-existing line `if (state.introOpen) closeIntroViewer(); else
     toggleMenu();` runs unchanged — Esc still opens/closes the menu
     exactly as before; it now also hushes Joy when she is sounding.
   - **Guide-line click**: a second `addEventListener` on #guide-lines
     calls `humHush()`; the F-1 narration-skip listener stands
     byte-verbatim (see Deviation).
   - **Enter** (the narration-skip keydown handler): `humHush();` added
     ahead of the panel check; `narration.skipLine()`'s own conditions
     and targets are untouched.
   `humTick` checks budget+latch at the hum gate, so after any of these
   inputs no further note sounds — mid-episode included — and none
   resumes that session.

## Pins and gates

- New F-GAME-92 section in test3.mjs, **17 checks**: (a) sustained run
  capped at HUM_EPISODE_NOTE_CAP and session total at
  HUM_SESSION_NOTE_CAP by pure simulation of `humBudgetAllowed`, plus
  glue wiring pins; (b) silenced latch refuses at any count, latch
  never persisted, `humHush` live-episode guard, Esc/click/Enter
  wiring pins; (c) naming-toast text exactly once in game3.js,
  once-guard and never-persisted pins; (d) DANCE_CUE_CAP still 2,
  ladder values unchanged (step 5 = octave 587 Hz, step 9 ≈ 987 Hz,
  step 10 wraps to root).
- `node --check` clean on world.js / game3.js / test3.mjs.
- Full build (`python3 build3.py`) exit 0; narration 38 beats embedded.
- **Unit (demo128): 2181 passed, 0 failed**, exit 0 — 2164 MOSS
  baseline + 17 new. The F-GAME-87 pins (gate, delta coupling, dance
  cue cap), quest fanfare / BEAT once-only legs, and every other
  neighbour pass unweakened in the same run.
- First unit run was 2179/2; both failures were in this build's own
  new/edited pins and were fixed without weakening any neighbour:
  (1) my ladder pin's arithmetic (step 5 is the octave, not step 9 —
  pin corrected to the diagnosis ladder); (2) the f12 F-1 pin holds
  the guide-click skip wiring byte-verbatim — the hush moved to its
  own second listener on the same element; the F-1 pin passes
  unedited.
- E2E: NOT run — Jenkins-only, the consumer's gate.

## Deviation (one, named plainly)

The guide-line click hush rides a **second** `addEventListener` on
#guide-lines rather than editing the narration-skip listener in
place, because the f12 F-1 pin holds that listener's exact text.
Behaviour is identical: both listeners fire on the same click, the
skip works exactly as before, and the hush lands on the same input
the fixture names. No other deviation from the brief.

## Records

- MR entry: DEV-LOOP-LOG.md, EE 1611–1612 (chat line).
- ACCEPTANCE-FIXTURES.md: F-GAME-92 annotated
  BUILT-AWAITING-PLAYED-PATH (EE 1612) with branch/commit/counts.
- Fixture closes only on Will's played verdict on a carrying build.
