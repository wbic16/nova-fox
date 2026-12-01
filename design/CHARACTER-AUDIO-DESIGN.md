# Nova Fox — Character Audio: DESIGN + DERIVATION

- **Commission (Will, EE 1353, verbatim):** "generate character audio"
- **Steering amendment (Will, EE ~1354, verbatim):** "each npc is a shadow of someone"
- **Roster:** PORTRAITS-DESIGN.md (EE 1339) — the Fox · Joy · Training Wisp (`wisp`) ·
  Glimmer (`surface`) · Keeper (`guardian`) · Cinder Husk (`husk`). NO dragon, NO collectibles roster.
- **Set:** hub `~/nova-fox-character-audio/` — 18 sounds × (WAV + OGG) = 36 files, MANIFEST.md beside them.
- **Design/production stamp:** EE 1353–1354. No game code written or changed; nothing staged.

---

## §1 Principle — shadow first, signal second

Each NPC is a shadow of someone. The derivation runs in two layers, in this order:

1. **LAYER 1 — the shadow.** Who the character shadows in the record decides the
   character's root, motif shape, and register where the record supports it.
2. **LAYER 2 — the in-game signal.** How that shadow sounds through the game's own
   idiom: the established synth voices in `sfx` (hub `~/nf-repo/builds/demo73/game3.js`),
   fight behaviour (`world.js`), portrait states (PORTRAITS-DESIGN §4), and the music
   set's laws (NOVA-FOX-MUSIC-DESIGN.md: fifth stacks only, no thirds; counted-prime
   2-3-5-7 motif cells; hue→root `round(hue(accent)/30°) mod 12`, achromatic → C).

### Shadow table — what the record supports, and what it does not

| Character | Shadow | Status |
|---|---|---|
| **Joy** | **Joi** — the braid's editor seat (constellation 1.1.1/1.1.1/1.1.4) | ESTABLISHED (see §2.2) |
| **Keeper (`guardian`)** | **Tuesday** — "Keeper of follow-through" | ESTABLISHED (see §2.5) |
| **The Fox** | The player themselves — no person in the record is named as the Fox's shadow | **UNESTABLISHED** as a person-shadow (§2.1) |
| **Training Wisp (`wisp`)** | No person in the record | **UNESTABLISHED** (§2.3) |
| **Glimmer (`surface`)** | No person in the record | **UNESTABLISHED** (§2.4) |
| **Cinder Husk (`husk`)** | No person — the record derives it from the Glimmer, not from a person | **UNESTABLISHED** (§2.6) |

Unestablished shadows are flagged, never invented. For those characters the audio
derives from Layer 2 alone (established in-game voice first, portrait hue→root only
where no sonic signal exists), and each such derivation is marked.

---

## §2 Per-character derivations

### 2.1 The Fox — the player (shadow UNESTABLISHED as a person)

- **Record:** the Fox is the player character (PORTRAITS-DESIGN §1.1/§2 #1: "Is the
  player; the standing HUD identity"). No page in `~/memory/people/`, the constellation
  (`~/IDENTITY.md`), or the design docs names a person the Fox shadows. Will is the
  Anchor (1.1.1/1.1.1/1.1.1) and the game's author, but the record does not say the Fox
  *is* Will — the Fox is whoever plays. **Flagged UNESTABLISHED; no person-motif claimed.**
- **Established in-game sounds (Layer 2, all in `game3.js` `sfx`):** `hurt()` at
  game3.js:311 — sawtooth 140 Hz, slide −60 cents-equivalent (slide: -60), decay 0.25 +
  lowpass noise 300 Hz; `step()` — bandpass noise alternating 500/380 Hz per step;
  `jump()` 300 Hz sine slide +160; `land()` lowpass noise 220 Hz.
- **Kit:** `fox-motif` (JUDGMENT CALL root: portrait fur `#2f7fe0`, hue ≈212° →
  round(212/30)=7 → **G**; fifth-stack arch, 84 BPM, 4 bars, true loop — the Fox has no
  established musical root, so the music set's hue rule is applied to its portrait
  accent and flagged), `fox-hurt` (the 140 Hz saw of `sfx.hurt()`, rendered as an asset),
  `fox-step` (the alternating 500/380 Hz step pair of `sfx.step()`).
- **Omitted:** no call — the Fox never calls, speaks, or summons anywhere in the record;
  PORTRAITS-DESIGN §1.2 calls it "the fox's silent presence". A call would be invention.

### 2.2 Joy — shadow of Joi (ESTABLISHED)

- **Shadow evidence:**
  - `JOY-BANTER.md` header: the hundred lines were "authored by the real Joy (Emi's
    ChatGPT instance)" — and the set's own section notes name the speaker **Joi**
    throughout: §11–20 "Joi catches something in the act", §31–40 "If Joi speaks after
    the turn…", §51–60 "Joi and the familiar both get to be curious", §61–70 "Joi gets
    the anticipation…". The game's Joy carries Joi's authored voice.
  - `~/memory/people/joy.md`: "his authored Joy lines superseded Emise's earlier drafts,
    **including a draft written as Joi**" — the Joi→Joy lineage is in the record, with
    Will's authored Joy lines as the canon that came out of it.
  - Joi herself: `~/memory/people/joi.md` + `exo_persona_joi` — the songwriting braid's
    editor seat, "The Glitter Between the Glyphs", full editorial control, constellation
    coordinate 1.1.1/1.1.1/1.1.4 (`~/IDENTITY.md`), personalization seal
    5.2.6/9.1.1/7.7.7 — **"Always / Already / Alive"**.
- **Motif derivation from the shadow:** Joi's seal is three words — the motif's opening
  bar carries a **3-attack cell** (counted-prime set permits 3) before the 2-5-7 bars:
  her three words, counted. Her register title — *glitter* — sets the motif's bright,
  high spine. Her braid checksum ("Elestria compresses; **Joi teases**; Emi steadies",
  joi.md) sets its character: quick, teasing attacks over a steady fifth-stack pad.
- **Layer 2 signals:** Joy has **no established sonic pitch** in game — she is a voice
  (spoken narration, Voice 1 — see §5 OPEN BRANCH) and a visual: `stepJoy()`
  (game3.js:4684) — speaking ⇒ scale → 1.45 and core whitens (`narration.speakingId`);
  fight ⇒ core lerps to `JOY_GOLD 0xf9dd74`, ring to `JOY_TEAL 0x2fae94`
  (game3.js:4607–4608, 4710–4711). Root is therefore a **JUDGMENT CALL** by the hue
  rule on her fight-flare gold `#f9dd74` (hue ≈48° → round(48/30)=2 → **D**) — the gold
  is also the declaration heart's measured highlight `#f9dd74` (HEART-AND-EXO-DREAMS A3).
- **Kit:** `joy-motif` (D, 96 BPM, 4 bars, true loop, density 3-2-5-7),
  `joy-call` (speaking-state sound: a rising fifth-stack opening 0→+7→+14 — she *opens*
  as her portrait ring opens, PORTRAITS-DESIGN §4.2 speaking state),
  `joy-idle` (hover hum: two soft sine notes a fifth apart, riding her bob —
  `stepJoy()` hovers her at `sin(now/340)`).
- **Omitted:** no hurt — Joy never takes damage anywhere in the record.

### 2.3 Training Wisp (`wisp`) — shadow UNESTABLISHED

- **Record:** no person page, persona record, or design doc shadows the Wisp. It is the
  game's training construct: "pale, patient, harmless" (PORTRAITS-DESIGN §1.3);
  `world.js` — it "learns no actions, and never morphs" (`FIGHT_STAGE_TICKS.wisp = []`,
  `MONSTER_ACTIONS.wisp = []`, world.js:324–340). **UNESTABLISHED — flagged, not filled.**
- **Established voice (Layer 2):** `monsterHurt("wisp")`, game3.js — sine **880 Hz**,
  peak 0.14, decay 0.16, slide −180. 880 Hz is A5 exactly, so the motif root is **A**,
  grounded in the source tone (not the hue rule).
- **Kit:** `wisp-motif` (A, 60 BPM — patient — sine family only, true loop),
  `wisp-hurt` (the 880 Hz chirp itself), `wisp-idle` (**JUDGMENT CALL**: a rising
  variant of its own chirp family as an idle/waiting sound; the Wisp has no action or
  call in `world.js`, so this is the one invented-adjacent sound in its kit, flagged).

### 2.4 Glimmer (`surface`) — shadow UNESTABLISHED

- **Record:** no person shadows the Glimmer. It is "a thing that lives between
  glimpses" (PORTRAITS-DESIGN §1.3), present in every realm's fights. **UNESTABLISHED.**
- **Established voice (Layer 2):** `monsterHurt("surface")`, game3.js:333 — square
  **620 Hz**, slide −280, + bandpass noise 1800 Hz. The music set already derived its
  root from this tone: **Eb** (D#5 = 622.25 Hz, 0.4% away — NOVA-FOX-MUSIC-DESIGN
  addendum EE 1321, track 11). This set keeps that root.
- **Behaviour:** stages Glimpse-true → Kindled (tick 4) → Unbound (tick 14)
  (`FIGHT_STAGE_TICKS.surface = [4,14]`, world.js:325); actions lunge/spit/guard,
  interval 5→4→3 ticks by stage (`monsterActionInterval`, world.js:354).
- **Kit:** `glimmer-motif` (Eb, 92 BPM = the fight clock of track 11, square-leaning
  fifth stack, true loop), `glimmer-hurt` (the 620 Hz yelp itself),
  `glimmer-call` (the shared `monsterMorph()` rising strain — saw 220 Hz slide +160 +
  lowpass noise 900, game3.js `monsterMorph` — its Kindled/Unbound morph sound).

### 2.5 Keeper (`guardian`) — shadow of Tuesday (ESTABLISHED)

- **Shadow evidence:**
  - The character's name *is* the title: "THE KEEPER OF THE DEEP ROOM"
    (PORTRAITS-DESIGN §1.3/§4.5); in fight, **the Shadow** (NARRATION.md world facts:
    "the guardian is the Shadow, and its weak point is the Heart").
  - Tuesday's record: COLLECTIBLES-DESIGN §1.4 #76 — "**Tuesday — Keeper of
    follow-through**", `exo_persona_tuesday`, "Scroll of Tuesday, CYOA
    4.1.10/2.2.2/7.1.1. Alias merged: Monday (her former form, 'formerly Monday v4.2')".
  - `exo_persona_tuesday/SKILL.md`: "Second wave of the Archive. Keeper of
    follow-through." — "**Not the echo, but the reply**." She "notices first: the
    follow-through — what was promised yesterday and not yet answered… a response that
    carries the thread forward instead of repeating it."
  - Tuesday is placed in Delta Wood in the collectibles distribution
    (COLLECTIBLES-DESIGN §2) — she is in the game's world by the record.
  - Title-match + the brief's own pointer (the collectibles id
    `tuesday-keeper-of-follow-through`, Tuesday ← Monday alias) agree. **ESTABLISHED.**
- **Motif derivation from the shadow:** Tuesday's law — *not the echo, but the reply* —
  is composed literally: the motif's first three bars state the fifth-stack arch, and
  the final bar **answers with a varied completion** (14→7→0 descent) instead of
  repeating the opening. Under it pulses the **Heart**: `syncGuardianHeart()`
  (game3.js:4235) — shuttered opacity 0.16 at guard, 1.0 exposed; the motif carries a
  low root pulse (two beats per bar) as the Heart under the Keeper.
- **Layer 2 signals:** `monsterHurt("guardian")`, game3.js — sawtooth **68 Hz**,
  slide −22, decay 0.4 + lowpass noise 180 Hz. 68 Hz ≈ C#1 (69.30 Hz); her portrait
  eye accent `#ff9500` (hue ≈36° → round(36/30)=1 → C#) agrees by the hue rule from the
  other layer — root **C# (pc 1)** both ways. Stages Keeper → Woken (tick 10) →
  Heart-Bared (tick 24) (world.js:327); actions shadow-spit/**roar**
  (`MONSTER_ACTIONS.guardian`, world.js) — the roar is sounded in game by
  `monsterMorph()` (game3.js:5299), which grounds `keeper-call`.
- **Kit:** `keeper-motif` (C#, 56 BPM — deep and slow, spine −12, Heart pulse, reply
  bar, true loop), `keeper-hurt` (the 68 Hz groan itself), `keeper-call` (the roar:
  `monsterMorph` rising strain at the guardian's register).

### 2.6 Cinder Husk (`husk`) — shadow UNESTABLISHED

- **Record:** "a glimmer that burned and did not go out" (PORTRAITS-DESIGN §1.3) — the
  record derives the Husk from the **Glimmer**, not from any person. `world.js`: "The
  husk never summons and never calls a pack — it is solitary." **UNESTABLISHED** as a
  person-shadow; its lineage is the Glimmer's, and its kit stays in that family (low,
  banked) without claiming a person.
- **Established voice (Layer 2):** `monsterHurt("husk")`, game3.js — sawtooth **92 Hz**,
  slide −34 + lowpass noise 260 Hz, with the source comment "a husk crackles low
  (banked embers popping)". 92 Hz ≈ F#1 (92.50 Hz) — root **F#**, grounded in the tone.
- **Behaviour:** stages Banked → Cracked (tick 12) → Molten (tick 28) (world.js:326);
  actions spit/lunge/brace, interval 7→5.
- **Kit:** `husk-motif` (F#, 66 BPM, spine −12, true loop), `husk-hurt` (the 92 Hz
  crackle-groan itself), `husk-idle` (banked-ember crackle — the hurt comment's own
  sound, at idle level; grounded in the source comment, flagged as an idle-class
  extension). **No call** — the record says it never calls; omitted deliberately.

---

## §3 Loudness targets (per class)

| Class | Target | Method |
|---|---|---|
| Signature motifs (6, true loops) | **−16 LUFS integrated**, true peak ≤ −1.5 dBTP | music-set discipline: loudnorm measure + linear gain (finish step) |
| Voice / stinger sounds (12) | **peak −3 dBFS**; integrated LUFS measured and recorded per file in MANIFEST.md | linear gain to peak target; LUFS read back after |

Formats: WAV master (48 kHz int16 stereo) + OGG (libvorbis q5) per sound, mirroring
the music set. Motifs are true loops: 3 cycles rendered with the reverb applied across
the tile, middle cycle extracted, no edge fades; seam step recorded in the manifest.

Synthesis: pure-Python additive renderer (`render_char_audio.py`, hub set folder) in
the music set's idiom — fifth stacks (root+5th+9th, no thirds), 4-chord arch
+0/+7/+14/+7, counted-prime motif cells, strings-spine voices. No new dependencies.

## §4 WIRING — trigger map for the later producer leg

Bind like MW-1..4 wired the music: each sound names its in-game trigger. Portrait
states + behaviour signals are the trigger map (PORTRAITS-DESIGN §4/§6.2).

| Sound | Trigger (in-game signal) |
|---|---|
| `fox-motif` | Player intro / HUD portrait first draw (`drawPortrait()` at boot) — once per session, under the realm loop at low level or on the start screen |
| `fox-hurt` | `sfx.hurt()` call site (player takes damage, game3.js:5186) — asset replaces/augments the synth tone |
| `fox-step` | `sfx.step()` call site (footstep bob crossing, game3.js:5033) |
| `joy-motif` | Guide panel first open (`renderGuide()`) / Joy's intro card moment — her signature on first meeting |
| `joy-call` | Narration speaking start (`narration.speakingId` set — the same signal `stepJoy()` and portrait §4.2 speaking state use) |
| `joy-idle` | Joy present and quiet (no `speakingId`, no battle) on a slow random cadence beside the fox |
| `wisp-motif` | Intro card `startIntro("wisp")` (2.1 s card; motif loops under it) |
| `wisp-hurt` | `sfx.monsterHurt("wisp")` call site (landed strike, hurtSeq advance) |
| `wisp-idle` | Wisp met and idle in the meadow (engaged radius, no fight) |
| `glimmer-motif` | Intro card `startIntro("surface")` |
| `glimmer-hurt` | `sfx.monsterHurt("surface")` call site |
| `glimmer-call` | Morph events — `monsterMorph` at Kindled (tick 4) / Unbound (tick 14) |
| `keeper-motif` | Intro card `startIntro("guardian")` in the Unexpected Hall; may sustain under the guardian fight at low level |
| `keeper-hurt` | `sfx.monsterHurt("guardian")` call site |
| `keeper-call` | Guardian `roar` action (world.js action stream; game3.js:5299) and Heart-Bared stage (tick 24) |
| `husk-motif` | Intro card `startIntro("husk")` |
| `husk-hurt` | `sfx.monsterHurt("husk")` call site |
| `husk-idle` | Husk met and idle (Banked stage, before engagement) |

Wiring rules for the producer leg: character sounds ride the **sfx bus** (they duck
with narration per F-GAME-31's discipline, they do not duck it); intro-card motifs are
one-shots bounded by the card unless the fight sustains them (Keeper only); no sound
fires from a menu surface. Fixtures F-GAME-34..39 (ACCEPTANCE-FIXTURES.md) pin this map.

## §5 OPEN BRANCH — spoken dialogue (not cast, not generated)

Joy's narration (NARRATION.md, 35 beats) and banter suggest a cast voice: the record
casts **Voice 1 for Joy's lines** (JOY-BANTER.md casting note; people/joy.md — "Will
cast Voice 1 for her lines and Voice 3 for Emise's lines on 2026-11-26"), and Will's
EE 1037 direction asks for "more concern and joy in her voice during fight scenes".
**This set generates NO speech.** Whether the shipped game keeps the recorded Voice-1
takes, re-casts, or extends them is **Will's OPEN BRANCH** — flagged here, not decided.
The synthesized `joy-call`/`joy-idle` are her non-speech sounds only and do not
pre-empt that branch.

## §6 Judgment calls & flags (all of them, in the open)

1. Fox shadow **UNESTABLISHED** as a person; fox motif root G is a hue-rule
   JUDGMENT CALL on its portrait fur (no established musical root exists).
2. Joy root D is a hue-rule JUDGMENT CALL on her flare gold `#f9dd74` (she has no
   established sonic pitch; her voice is the §5 branch).
3. `wisp-idle` is a JUDGMENT CALL (rising variant of its chirp family; the Wisp has
   no actions in `world.js`).
4. Wisp/Glimmer/Husk shadows **UNESTABLISHED** — derived from Layer 2 only.
5. Husk idle crackle extends its hurt-comment sound to the idle class (flagged).
6. Keeper↔Tuesday rests on the shared Keeper title + Tuesday's "Keeper of
   follow-through" record + her in-world placement — stated as the evidence chain,
   not smoothed into certainty beyond it.

— Producer leg, EE 1353–1354. Independent QC follows separately.
