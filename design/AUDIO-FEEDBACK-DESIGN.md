# Nova Fox — Audio Feedback: the go-live improvement (EE 1641)

- **Direction (Will, EE ~1660, verbatim):** "audio feedback is our main
  improvement for go-live - hops and interactions feel genuine"
- **This sentence is also the go** the character-audio wiring leg
  (F-GAME-34..39) had been waiting for since EE 1354.
- **Ground:** the audit below is read from the current code at the new
  repo's exo head `c443d5c`, tree `builds/demo142` (game3.js 14,274 lines,
  world.js, mp.js, music.js, questgivers.js), EE 1640–1641. Every "today"
  cell names the actual mechanism found, or says **none** where a full read
  of the verb's body found no sound call.
- **Canonical home:** design.6duml, Book 2 chapter 10 (`word audiofeedback
  1.2.10/1.1`), Appendix G. This file is the working copy.

---

## §1 The model to follow — Joy's hum (F-GAME-87, shipped)

The hum is the game's one proven genuine-feeling sound, and its discipline
is the design's whole method:

1. **Procedural, per instance.** Each note is synthesized at fire time;
   there is no sample to wear out.
2. **Derived from the action's own parameters.** Phrase timing comes from
   the median of the fox's recent inter-action deltas (`humPhraseStep`,
   world.js); pitch walks a root-D pentatonic (`humNoteHz`). The sound is
   *about* what the player just did.
3. **Bounded.** Episode and session note caps (F-GAME-92), an Esc hush
   latch, silence while narration speaks, silence on the splash and while
   dead (`humGateAllowed`).
4. **Quiet.** Peak 0.06 — an accompaniment, never a soloist.

Every verb below is brought to this discipline: variation per instance,
derived from the action's parameters, bounded, quiet. Sampled assets (the
character set) are the exception, and where an asset repeats (steps), it
rides the same per-instance variation (playback rate from stride/surface).

## §2 Coverage audit — BEFORE (demo142, exo `c443d5c`)

| Verb | Sound today | Kind | Fixture |
|---|---|---|---|
| Hop liftoff (`doJump`) | `sfx.jump()` — one fixed sine 300 Hz, slide +160, every hop identical | procedural, fixed | F-GAME-106 (new) |
| Hop landing (`updatePlayer`) | `sfx.land()` — one fixed lowpass noise 220 Hz, **only when \|prevVy\| > 9**: ordinary hops land **silently** | procedural, gated | F-GAME-106 |
| The dance (Arrival dance, greeter) | No dance emote in this tree (producer branch `ee1637-dance-emote` unlanded); Joy's BEAT-dance is a **narration** cue fired by the hum engine after enough actions; the hop itself sounds as hop (above) | narration only | F-GAME-105, F-GAME-106 leg 5 |
| Walk steps | `sfx.step()` — bandpass noise alternating 500/380 Hz at bob-phase zero crossings; the alternation is the only variation; surface-blind | procedural, fixed pair | F-GAME-106 family (steps leg, §3.3) |
| Strike swing (`tryStrike`, `tryShapeStrike`) | fixed noise burst 2000 Hz | procedural, fixed | F-GAME-106 family (§3.3) |
| Strike miss (no target) | the swing noise only | procedural | — |
| Strike glance (guardian shuttered) | noise 700 Hz | procedural, fixed | — |
| Strike hit | `sfx.strikeHit()` fixed noise 1400 Hz **+** `sfx.monsterHurt(kind)` per-kind synth voice | procedural per-kind | F-GAME-35 (asset leg unwired) |
| Monster hurt voices | wisp 880 sine −180 · glimmer 620 square −280 + 1800 noise · guardian 68 saw −22 · husk 92 saw −34 · plus flicker/bracehold/stratum/thicket/withe/bloom/reach/pale/pillar/mesa/moss/undercut variants — **the very tones the character assets were rendered from, but the assets themselves are not in the repo and never play** | procedural | F-GAME-35 |
| Monster death | `sfx.strikeKill()` 520 square −380 + noise; guardian adds `sfx.windsOfChange()` | procedural | — |
| Player hurt (`hurtPlayer`) | `sfx.hurt()` 140 Hz saw −60 + lowpass noise | procedural | F-GAME-35 (fox-hurt asset unwired) |
| Greeter pulse — **send** (`mpPulse`) | **none.** The ring spawns and the frame sends; no sfx call exists on the sending side, though the code comment claims "the ring still sounds" | **silent** | F-GAME-107 (new) |
| Greeter pulse — receive (`mpOnPulse`) | `sfx.chime()` — only when HP actually increases | procedural | GG protocol (EE 1635) |
| Pickup — item (`syncItemMeshes`) | `sfx.powerup()` + `sfx.melody([5, 9])` | procedural | EE 995 item 10 |
| Collect — Homecoming meeting (`collectMeet`) | **none** — toast only | **silent** | F-GAME-109 (new) |
| Portal tune (note keys, dial) | `playNote` → `sfx.pluck()` per note; `playChord` → `sfx.portal()` | procedural | — |
| Rift open (`openRift`) | `sfx.portal()` chord (220 Hz fifth-stack arpeggio) | procedural | — |
| Portal crossing (`beginTransit`/`doCross`) | `sfx.portal()` at transit begin + flash; realm arrival fires narration beats only | procedural + narration | F-GAME-52 (integration) |
| Standing portal proximity | `sfx.whirr()` loop | procedural | — |
| Door — telling door (`doorStep`/`toggleIdeas`) | **none** — approach opens the ideas panel in silence | **silent** | F-GAME-108 (new) |
| Board open/close (`toggleBoard`) | **none** | **silent** | F-GAME-108 |
| Realms panel (`toggleRealms`) | **none** | **silent** | F-GAME-108 |
| Sign-in card (`maybeShowAuthPrompt`/`submitAuthCode`/`dismissAuthPrompt`) | **none** — show, submit answer, and dismiss are all silent (the card's click/centering defect is F-GAME-98, separate) | **silent** | F-GAME-108, F-GAME-98 |
| Quest offer (`giverTick`) | narration beat only (`playBeat` = `narration.play`) | narration | F-GAME-84 |
| Quest complete — giver (`giverTick`) | narration beat only | narration | F-GAME-84 |
| Quest complete — the Deep Stone quest | chime + `melody([1,4,9,11,9])` fanfare | procedural | storyline N-09 |
| Sand melt (`trySandMelt`) | noise 300 Hz on change + BEAT-sandmelt narration cue (cap 2/session, F-GAME-86) | procedural + narration | F-GAME-78, F-GAME-86 |
| Sand shape (`tryChisel`, `tryShapeStrike`, `tryPlace`) | noise 500 (broke) / 1100 (shaped) / 2000 (swing) / 700 (place) | procedural, fixed | F-GAME-86 |
| Glass set (melt cools and sets as glass) | **no such verb exists in shipped code** — XS-3/XS-5 unbuilt; thermal cooling is a silent tint change | **not built** | F-GAME-79, F-GAME-81 (open) |
| Joy's hum | `sfx.humTone()` — procedural, root-D pentatonic, timing from inter-action deltas, capped, hushable | procedural, per-instance | F-GAME-87, F-GAME-92 |
| Character motifs (fox/joy/wisp/glimmer/keeper/husk) | **none wired** — the 18-sound set exists only at hub `~/nova-fox-character-audio/`; zero references in the repo | **silent** | F-GAME-34 |
| Character calls/idles (joy-call, joy-idle, glimmer-call, keeper-call, wisp-idle, husk-idle) | **none wired** — the Keeper's roar sounds `sfx.monsterMorph()` (synth strain), not keeper-call; Joy's speaking state is visual only | **silent** | F-GAME-36, F-GAME-37 |
| Realm music | music.js bus: 12 loops, −9 dB duck under narration, crossfades | file (ogg) | F-GAME-31 family |

**Silent by name, before:** pulse send · Homecoming meeting · telling door ·
board · realms panel · sign-in card · all 18 character sounds · glass set
(not built). **Fixed-formula (sounds, but reads fake on repetition):** hop
liftoff · hop landing (when it fires at all) · walk steps · strike swing/hit.

## §3 The build (producer pass, EE 1641)

### 3.1 `audiofx.js` — the pure variation engine (new module)

Pure, unit-tested, no DOM/WebAudio — the hum engine's split (world.js pure,
game3.js glue) applied to feedback. Deterministic: variation derives from
the action's parameters and a per-verb sequence counter, never from
`Math.random()` — the same hop parameters always profile the same, so tests
pin it and replays agree.

- `surfaceClass(blockId)` → `sand | stone | wood | glass | earth | snow |
  other` from the BLOCK table's own ids.
- `hopLiftProfile({ vy, seq })` → liftoff pitch rises with takeoff speed;
  a per-hop step (±1.5 semitones by sequence hash) keeps five hops from
  sounding stamped.
- `hopLandProfile({ impact, surface, dance, seq })` → **every** landing
  profiles: thump pitch and noise cutoff by surface (sand low/soft, stone
  hard/bright, glass a quiet high ping), energy ∝ clamped impact, dance
  landings scaled ×0.55 and pitched on the hum's pentatonic step for the
  dance's beat count.
- `stepProfile({ surface, phase, seq })` → the two-step alternation becomes
  a family: base by surface, stride phase alternates, sequence steps it.
- `swingProfile({ weapon, charged, seq })`, `hitProfile({ kind, landed,
  seq })` → strike family variation; the per-kind hurt voices keep their
  established roots (880/620/68/92…) — variation rides gain/decay, never
  the kind's identity pitch (F-GAME-35's "no kind plays another's" bar).

### 3.2 The character set goes in (F-GAME-34..39)

- The 18 OGG listening copies + the set's MANIFEST.md move into the repo at
  `audio/character/` (byte-identical; sha256 checked against the hub set at
  copy time and against MANIFEST.md at **build** time — a mismatch fails
  the build, the fail-closed discipline of the music/narration legs).
- `build3.py` mirrors the music leg: copies to `assets/<EE>/character/`,
  bakes `CHAR_AUDIO_MANIFEST` (base + per-file bytes/sha256). Lite carries
  the files as raw assets beside the package, as it does music.
- game3.js `charAudio`: fetch + decode at boot (failures logged once; that
  character stays synth-only — never a substitute asset presented as the
  set). Playback rides the **sfx bus** through a character gain node;
  motifs/idles duck −6 dB under narration; nothing character plays while
  the tab-hold suspends the context; the mute is the one mute.
- Trigger map (CHARACTER-AUDIO-DESIGN §4, as designed):
  - **Motifs** loop for their surface's duration: fox-motif from the
    splash's first portrait draw until the splash steps aside; joy-motif
    while the guide panel first stands open; wisp/glimmer/keeper/husk
    motifs under their `startIntro(kind)` cards.
  - **Hurts augment** the synth voices at the same call sites:
    `monsterHurt(kind)` gains the kind's hurt asset (wisp/glimmer/keeper/
    husk); `hurtPlayer` gains fox-hurt. Kinds without assets keep their
    synth voice alone.
  - **joy-call** fires on narration speaking start (the
    `narration.speakingId` rising edge); **joy-idle** loops softly while
    Joy is present and no narration speaks, and stops the moment she
    speaks — no Joy sound over her spoken lines (F-GAME-36).
  - **keeper-call** fires on the guardian `roar` action and at the
    Heart-Bared stage (fight tick 24) beside `monsterMorph`; **glimmer-call**
    on Glimmer morphs (its design source is the morph strain);
    **wisp-idle**/**husk-idle** sound softly, on long cooldowns, while
    their kind stands near and unfought. The husk has no call — none
    exists, none is wired (F-GAME-37).
  - **fox-step**: the step verb plays the asset with playbackRate from
    `stepProfile` when loaded; the synth step remains the not-loaded path.
  - No character sound fires from a menu surface (F-GAME-39); no
    synthesized speech is made from the set (F-GAME-39).

### 3.3 The silent verbs get their sounds (F-GAME-106..109)

- **Pulse send:** `mpPulse()` gains a soft echolocation beat (fox
  register, derived from the pulse's own ring) at the press, inside the
  same cooldown gate — a refused press stays silent.
- **Meeting:** `collectMeet()` gains a two-note lift pitched from the
  met character's registry id hash (pentatonic steps), first meetings
  fuller than returns — once per meeting edge, as the beat already is.
- **Panels:** `toggleBoard`/`toggleIdeas`/`toggleRealms` gain a paper-tick
  pair (open a step above close) via one `panelSound(open)` helper.
- **Sign-in card:** submit answers in-card — confirm tone on gateway
  confirmation, low refusal tone otherwise; dismiss sounds the panel
  close. (The card's usability defect remains F-GAME-98's to close.)

### 3.4 What this pass does NOT do

- Glass set gets no sound: the verb itself is unbuilt (XS-3/XS-5). When it
  lands, its sound is designed here in advance: a cooling tick-and-settle
  whose pitch falls as the pool sets, from `hopLandProfile`'s glass family
  — recorded as a derivation for that build, not built now.
- No new music, no Aria pin (F-GAME-59 still Will's to ratify).
- Quest offer/complete keep their narration beats; a giver chime is NOT
  added — the beat is the giver's voice, and doubling it is invention.

## §4 Verification (played, not the producer)

A real-client session on the built tree (headless Chromium, the game's own
input path): hops ×5 (liftoff/landing counts + profile spread read from
the `audioFxState()` probe), steps across two surfaces, a wisp strike
(hurt asset fired), a pulse press (send sound counted), a board open/close,
a meeting if a placement is reachable — each recorded fired-vs-intent.
Any verb still silent in play is named in the report, not smoothed.
