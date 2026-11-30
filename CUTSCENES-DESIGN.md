# Nova Fox — Cutscenes for the storyline

Direction: Will (EE 1603 playtest, verbatim): "need cut scenes for the storyline."
Fixture: F-GAME-91 (bar = Will's played verdict on a carrying build).
Design pass: EE 1609 (chat line, brief B leg 2). Recon on the shipped
EE 1603 tree (demo126) — every mechanism claim below is traced to that
tree's code, not to intention.

## 1. What a cutscene is in THIS game — the engine truth first

The shipped engine has no cutscene machinery: no cinematic state, no
letterbox, no scripted camera, no fade-to-black for scenes (grep:
zero hits for cutscene/cinematic/letterbox in game3.js/world.js).
What it has, and what this design rides:

- **The narration queue** (`narration.play(id)`, fired via
  `playBeat(id)`): recorded Voice-1 takes in a real queue, with the
  toast showing the very line the recording speaks — a beat that
  cannot play still reads true. The queue holds/releases with the
  tab and tracks skips (`skippedIds`). Guide steps N-01…N-09 map to
  beats via `GUIDE_BEATS`; event beats (BEAT-*) fire from world
  events. Beats play while the player keeps control — nothing today
  ever takes the fox's hands off the world.
- **The monster intro** (`startIntro`): the game's one staged
  presentation. On a kind's first encounter: a 2.1 s featured window
  (`state.introUntil`), the world dims around the monster (hemi
  ×0.45), an intro card shows its portrait and epithet, and the
  monster is "featured, not fighting." Player input is NOT locked.
  This is the proto-scene: presentation + a held world, in the
  game's own idiom.
- **Realm transit**: a walked tunnel, player-controlled throughout,
  dressed with a far disc carrying a LIVE portal view (the portal
  render target), braid motes, a light step, and music crossfades
  (2.5 s realm / 1.2 s transit). `flashPortal()` gives a transition
  flash at rift entry.
- **The camera is the fox.** `camera.position.copy(eye)` runs every
  frame in the animate loop; there is no detached camera, and there
  is **no fox body mesh anywhere in the game** (Joy has a mesh;
  monsters have meshes; the fox is seen only as portrait and
  viewmodel). Any scene framing that shows the fox from outside
  would need a body the game has never had — out of scope and out of
  idiom.
- **Death and rescue are instant state changes** (`respawnAtArrival`,
  `rescueArrive`): the words ride beats and toasts; nothing is
  staged.

**Definition (this design):** a Nova Fox cutscene is a short staged
sequence in which the game takes the fox's *gaze* — never shows him
from outside — and walks it through a story moment while Joy (and
the world, and its monsters) act in frame, with the moment's beats
spoken in order through the existing narration queue. The player
watches the world; he does not read past it.

## 2. The one new mechanism — the scene state

The smallest mechanism that makes scenes possible, generalizing the
monster intro's own idiom:

`state.scene = { id, t0, dur, path, beats, done }` in game3.js,
ticked from the animate loop where the camera is copied today.

- **Camera:** while a scene runs, the camera follows the scene's
  path instead of `copy(eye)`: a short list of vantage points
  computed from world anchors that already exist (Arrival, Joy's
  hover station, the Hall, the guardian, the Deep Stone), lerped
  smoothly between them, looking at the scene's subject. At scene
  end the camera returns to the eye over a short blend.
- **Control:** player input is locked for the scene's duration and
  monsters hold (the `introUntil` "featured, not fighting" rule,
  generalized: nothing aggros, nothing can hurt the fox mid-scene).
  The fox's body does not move; the world state is untouched by the
  scene itself — any state change (quest done, hat granted) is made
  by the same game code that makes it today, at the same moment;
  the scene only stages its presentation.
- **Voice:** the scene's beats are enqueued in order through
  `playBeat` — the recorded takes and their toasts are the scene's
  dialogue exactly as they are everywhere else. No new voice system,
  no new text surface. Scene-specific new lines, where a moment
  needs them, are new NARRATION.md beats recorded in Voice 1 like
  every other beat (a recording leg, named per slice below).
- **The world's part:** existing presentation levers only — the
  intro's dim (hemi scaling), `flashPortal`, music state/crossfade,
  Joy's mesh and flare, the portal render target's live view. A
  scene is choreography over shipped parts.

### Skippability — without losing the beat

- Every scene is skippable **from its first second**: the game's
  advance gesture (the same input that advances dialogue) ends the
  scene — camera blends back to the eye, control returns, the
  scene's remaining beats are marked skipped in the narration
  queue's own `skippedIds` accounting.
- **Skipping never loses the story beat it carries:** the moment's
  state change has already been made by the game code (the scene
  stages a moment, it does not gate it), and the moment's key line
  lands where skipped words already land in this game — the world
  log inscription for the event (the shipped `sub.log` path that
  already records transit, quest, and Heart events) plus the guide
  panel's step, which stays readable after the fact. A player who
  skips knows what happened; he chose not to watch it happen.
- A scene plays **once** — per save for story beats, per life where
  the moment is a life's (the rescue). Repeat visits, repeat
  crossings, repeat deaths after the first do not re-stage it; the
  ordinary beat + toast carries the moment thereafter, as today.

### Length discipline

- Hard ceiling **45 s** per scene; the opening's ceiling is 60 s
  (it carries the premise). Target range 20–35 s.
- A scene earns its length in beats, not in camera drift: no
  vantage hold longer than a beat's line; when the words end, the
  scene ends.
- Frequency discipline: scenes attach to moments that happen once
  (or once per life). Anything a player does ten times gets the
  shipped card/beat treatment, never a scene (see §3, exclusions).

## 3. The moments that earn a cutscene — in story order

Grounded in the shipped storyline of record (storyline-ee1531
evidence; shipped tree demo126). Each entry: the moment, what ships
today, the scene.

**S-1 — THE WAKE (the opening).** *Story:* the fox wakes in Nova
Prime; Joy introduces herself and the situation — the world broke,
rifts opened, pieces of its Heart are strewn across the multiverse
(N-01's premise; the guide chain's wake/rifts/move steps). *Today:*
the beats speak over free play from the first second; a new player
is reading toasts while learning to walk. *The scene:* the gaze
rises at Arrival; Joy comes to her station in frame and speaks the
premise while the camera walks the waking fox's attention across
the clearing — the rift shimmer, the realm around him, Joy herself —
and control hands over as the move teaching begins. Beats: N-01,
N-02 (existing recordings). Ceiling 60 s. **This is the proving
slice (§4).**

**S-2 — THE FIRST CROSSING.** *Story:* the first tune (1, 4, 9)
opens the rift to Ashfall Haven (N-05/N-06) — the first time the
fox leaves home. *Today:* the transit tunnel is walked cold, with
no marker that this crossing is the story's first door. *The
scene:* short — the first crossing only: the rift's opening staged
(the flash, the tunnel's far disc live with Ashfall's light), Joy's
bridge lines spoken as the walk begins, the camera briefly guided
to the disc before the player's hands take the tunnel back. The
crossing itself stays walked and player-controlled; the scene is
its threshold. Beats: N-05, N-06 (existing). Target ≤ 30 s,
skippable into the walk at any point.

**S-3 — THE SHADOW BARED (the guardian's intro).** *Story:* in the
Unexpected Hall, the guardian — Joy calls it the Shadow — keeps the
Deep Stone; its Heart is bared only in its third stage, and Fox
Vision alone reads it. *Today:* the guardian gets the same 2.1 s
intro card as every monster, and BEAT-barrow / BEAT-guardian-contact
carry the moment in text. *The scene:* the intro idiom grown to a
scene for this one monster — the Hall dims, the gaze walks from the
Hall's door to the guardian, the Heart at its chest shown shuttered,
Joy's barrow line spoken in frame. It stages *before* contact (the
fight's own beats are untouched). Beats: BEAT-barrow (existing);
one new beat may be needed for the baring promise — a recording
leg, named at build. Target ≤ 30 s. Plays once per save.

**S-4 — THE FIRST PIECE (the Deep Stone taken).** *Story:* the
first piece of the Nova Heart is the fox's — the hat granted, Joy's
"(gasp)" line, the world-log inscriptions (+750), the Heart sprite
dimming. This is the shipped storyline's first climax and its
payoff moment. *Today:* pure proximity — walk near the stone and
toasts fire; the biggest moment in the shipped game is its
quietest. *The scene:* on collection, the gaze settles on the stone
and the Heart sprite; Joy comes close (her anchor already brings
her near); her line plays in frame; the hat's granting is shown on
the portrait as the world log inscribes. Beats: the existing
quest-done line (N-09's family / the shipped collection line).
Target ≤ 35 s. **Slice 2** — it depends on the scene system S-1
proves, and on nothing else new.

**S-5 — JOY'S RESCUE (death, and the silent waking).** *Story:*
death is not the end — Joy carries the fox home; in Hardcore she
pulls him to the Workshop and does not tell him where he is
(F-GAME-56's silence). *Today:* an instant teleport; the rescue's
uncanny quiet exists only in the absence of realm-name surfaces.
*The scene:* per life, the first rescue only: a brief darkening
(the death), then the waking staged — gaze low at the Arrival (or,
Hardcore, between the Workshop's two tables with the planted rift
unremarked), Joy in frame, one line or deliberate silence. In
Hardcore the scene keeps the silence rule absolutely: no beat
names the place. Target ≤ 25 s. Slice 3.

**Designed-only — named, not scheduled:** the Heart made whole
(the finale) earns the game's largest scene, but its moment is not
in the shipped storyline — the piece count and the assembled
Heart's effect are unruled (the storyline record is explicit), so
no scene is designed for it here. When Will rules the Heart's
shape, its scene is designed against that ruling. The Bundle /
rebuild of Nova Prime (spoken in N-09, absent in code) likewise:
no scene for a mechanic that does not exist.

**Excluded, with reasons:** routine realm crossings (frequency —
the walked tunnel is already the presentation); ordinary monster
intros (the 2.1 s card idiom is the right weight for them);
quest-giver offers (conversations at the player's pace — locking
the camera for dialogue the player may reread would fight the
giver design); Homecoming meetings (frequent, player-paced);
the telling door and item pickups (beats suffice).

## 4. The proving slice — S-1, the Wake — and why it goes first

The brief's candidate was the opening; judged against the record,
it holds, for four reasons:

1. **Its words already exist.** N-01/N-02 are recorded beats in
   Will's final script (NARRATION.md); the slice needs no new
   writing and no new recording to prove the mechanism end-to-end.
2. **The world is already staged for it.** The intro screen at
   spawn is deliberately faced to the waking fox ("Face the spawn
   clearing, so the waking fox sees it"); Joy's wake lines are the
   premise; Arrival is the one place every player certainly stands.
3. **It exercises every mechanism leg at the safest moment:** the
   scene state, the camera path and its return blend, the input
   lock and monster hold, ordered beats through the queue, skip
   with the beat preserved (log + guide), the once-only rule. And
   it does so where no combat, no fight state, and no save-critical
   transition can be corrupted by a scene bug — the fox has not yet
   done anything.
4. **It is the moment the storyline most under-serves today:** the
   premise of the entire game is currently delivered as toasts
   under a walking tutorial. If scenes work anywhere, they work
   here; if the played verdict says they don't, the system stops
   at one slice, cheaply.

**Slice order after S-1:** S-4 (the First Piece — the payoff the
shipped story already contains) → S-3 (the Shadow Bared) → S-2
(the First Crossing) → S-5 (Joy's Rescue). Each slice: its fixture
check written before its build, its beats' recording leg named
(new lines recorded in Voice 1 through the established narration
path), producer discipline, and F-GAME-91's played-path bar applied
per scene — Will watches it land, or it isn't a cutscene yet.

## 5. Open questions — flagged, not filled

- **New lines for S-3/S-5:** whether the guardian scene and the
  rescue scene get new written lines (and their words) is Will's —
  the slices are designed to work with existing beats if he prefers
  none.
- **Scene rewatch:** whether a watched scene can be rewatched from
  the board (the intro screen already opens a board) is unruled;
  the design ships play-once only until ruled.
- **The fox's gaze vs. a letterbox:** the design deliberately adds
  no letterbox bars — the game's surfaces are its own (dim, card,
  toast). If Will wants a stronger scene signal, that is a ruling,
  not a default.
