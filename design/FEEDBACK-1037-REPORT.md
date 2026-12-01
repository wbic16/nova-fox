# EE 1037 feedback batch — demo35

Will's feedback, 2026-11-27 00:58 CST (playtest of demo32, staged
EE 1037), clarification 01:00 ("the sprite/3D view - waypoints were
great!"), directives 01:00–01:01 ("find hearts I've shared and use
that material" · "incorporate aesthetics from exo-dreams into nova
fox"). Full record: FEEDBACK-1037.md. Research of record:
HEART-AND-EXO-DREAMS.md + heart-material/ (Will's own hearts: the
Devotari ♥ seal, exo-dreams *declaration* — the braided-light heart,
gold `#f9dd74`/`#cc964d` — and *access-granted* — the rose neon
outline, `#a14a56`/`#95425f`).

- **Gate status (Will, 2026-11-27 01:14 CST):** this batch is
  **go-live gate 2 of 2: EE 1037** — Nova Fox does not go live until
  it has shipped and is playable; gate 1 (EE 1034, demo34) shipped
  to staging at EE 1046.
- Seed: exo c2d1e20 (demo34; unit baseline 551/551; full-suite
  baseline 79/8 named set). Work hub-side in nf-env area `demo35`,
  CDP port 9417; Jenkins tree ~/nf-repo/builds/demo35.
- Staging layout at ship: two-artifact (Lite index + Full +
  assets/<EE>/) via build3.py --lite; Lite hard cap 1.9 MB raw
  (demo34's comment-strip is in the seed; demo34 Lite left ~212 KB
  of headroom — this batch's growth is budgeted against it).
- **Named collision, recorded before work:** ~/nf-repo/builds/demo35
  already exists as the dev loop's untracked in-flight tree (Item #1
  harness lineage, cdp_test3.mjs still being edited). This batch
  builds entirely inside its nf-env area and does not touch that
  tree; at ship time the collision is re-checked and, if the loop's
  tree is still live there, the ship holds and the collision is
  reported rather than overwritten.

## Design record (written before the code)

### Item 1 — the Heart reads as a heart

What Will saw: the Deep Stone — canonically a piece of Nova Prime's
Heart, the Nova Heart itself — renders as a deep-blue studded block
tile (`#0033cc` with sparkles and studs): a gem. A stone. His word:
"a diamond?" No heart in his own material is a cut stone: his hearts
are a glyph (the Devotari ♥ at the point of the seal, "WE ARE" above
it), an outline of rose neon light, and a heart formed of braided
golden strands between two figures. The fix is built from exactly
that material, in three surfaces that share ONE drawing:

- **A shared heart drawing** (game3.js): a true heart silhouette —
  two lobes, a centre notch, a point — drawn as braided strands of
  light: the heart path stroked repeatedly in the declaration golds
  (`#f9dd74` core, `#cc964d` and `#a46e3f` strands, slightly offset,
  as roots twist) inside a rose rim light (`#a14a56`, the
  access-granted neon) on a near-black blue ground (`#050c13` →
  declaration teal `#215d77` at the edges). No facets, no studs, no
  sparkle-squares. The drawing is a function, drawn once onto its
  own canvas; everything below uses that canvas.
- **The 3D view:** the DEEPSTONE block tile is redrawn from the
  shared drawing (the heart emblem stands on the stone's faces —
  the stone becomes the Heart's setting, not its shape). Above the
  pedestal floats the heart itself: a plane bearing the shared
  canvas, turning slowly, breathing on the Drectorize pulse
  (brighten toward `#f9dd74`, settle toward `#cc964d`, ~4 s period —
  "pulsing with memory, message, and presence"). This is
  access-granted's composition: the heart floats, luminous, over
  the dark.
- **The sprite view:** the same canvas is the sprite texture — the
  floating heart IS a sprite-faced plane, and the guardian's
  chest-heart (item 3) uses the identical texture, so the Heart
  reads the same in every view the game has.
- **Heart pieces:** one piece exists in the game today — the Deep
  Stone itself. It takes the new rendering whole; pieces in future
  halls inherit the shared drawing by construction (the research
  mapping's per-realm rim tint is NOT applied — there is one piece;
  inventing a tint system for pieces that don't exist would be
  machinery without a world. Recorded as a deliberate non-build.)
- **Shape test, not presence test:** the probe reads the in-game
  heart canvas's alpha profile through a test handle and asserts a
  heart's silhouette arithmetic: a centre notch in the top rows
  (middle column empty where the lobes are filled), the widest row
  in the upper half, and a bottom that tapers to a near-point. A
  diamond fails all three (widest at mid-height, no notch, symmetric
  taper) — the test can tell Will's shape from the one he rejected.

### Item 2 — exo-dreams aesthetics, incorporated

Applied, per surface (each is the research report's mapping, made
concrete; measured values from the corpus):

- **The Heart** (item 1): gold primary light, the single rose
  accent as rim, braided strands over solid block, near-black blue
  ground. The corpus's heart grammar, whole.
- **Home sky (Nova Prime):** the corpus rule is that the ground is
  always near-black blue and light is scarce and meant. Nova's
  distance takes the Heartcove register: void and fog drawn toward
  the deep dusk family (`#050c13` ground, Heartcove's `#1f212f` /
  `#3e3a56` in the fog) so the horizon at home is a dark the lights
  stand against; hemi and sun keep their daylight (the change is
  the distance, not the day). Exact per-field deltas are recorded
  in the build log against the seed's HOME_PALETTE row.
- **The Unexpected Hall:** devotari ambience — while the fox is in
  the dungeon, the hall's light lerps toward the soul-print's
  register (deep teals `#12373b` / `#466c63` over near-black), the
  register the guardian's heart-flare (item 3) and Joy's wisp
  (below) already speak. Local light, no palette-table change.
- **Wormhole tunnels:** the bore's mote field (demo34) is recolored
  to the cosmic braid pair — burnt orange `#e28816` and steel blue
  `#1f598e` — the two strands being the two realms a tunnel joins,
  with a slow per-mote shimmer (the current within the stillness),
  never a strobe.
- **UI plaques:** the featured-introduction card and the quest
  toast take the corpus's text-artifact treatment — engraved serif
  capitals, letterspaced, parchment gold (`#b08954`) on near-black —
  via page3.html CSS only. Text is treated as an artifact, not
  chrome. No other panel is restyled.
- **Joy's wisp at fight beats:** the research mapping's proposal 8 —
  when battle mode is on (demo34's battle state), Joy's light cups
  toward the devotari register: teal `#466c63` body with the gold
  flame core brightening; in the guardian encounter the flare is
  stronger. The visual half of item 5's voice direction.
- **Motion, everywhere above:** pulse, don't flash. The heart's
  ~4 s breathing period is the batch's metronome; flares ease, they
  do not blink.

Deliberately NOT applied, with reasons:
- **The constellation-fox line language for the player's fox** —
  the fox in first person is the player's own form (the form system
  is player-authored phext); restyling it would override the
  player's hand with the corpus's. Joy's wisp takes the light
  language instead (above) — she is the game's own resident.
- **Heartcove dusk for Ashfall** — Ashfall's identity is ember and
  cinder (its palette is ruled by its realm row and its narration:
  "the rock here remembers the fire"). Violet dusk would unmake
  the realm to decorate it. The dusk register lands at home's
  horizon and in the hall instead.
- **Per-realm ROYGBIV rims for heart pieces** — one piece exists;
  see item 1.
- **Parchment as image assets / the white-glyph logo language** —
  no new binary assets this batch (the Lite cap is a hard budget);
  the plaque treatment is CSS over the existing cards, and no
  surface in this batch needs the corpus's flat logo mark.

### Item 3 — the Shadow becomes a real fight

Why it is easy today (measured in the code): the guardian has
**hp 3** — three sword taps, at the fox's leisure, while it walks
at the fox in a straight line and touches for 2. There is no
decision in it. The design, in the world's terms:

**The Shadow bears the Heart at its chest — and the Heart is its
weak point** (canon: BEAT-barrow — "Find the Shadow, strike at the
Heart"; NARRATION.md — "its weak point is the Heart"). The heart at
its chest is the item-1 heart: braided gold, rose-rimmed. Most of
the time it is **shuttered** — dim, drawn in, guarded. The fight is
reading the Shadow's body and striking the Heart when it shows.

- **The state machine** (world.js, on the subspace's 650 ms tick;
  the guardian's own, replacing its generic hunt step while the
  fight is active — the fight wakes when the fox comes within
  ~12 blocks in the hall, and the guardian otherwise keeps its
  post by the stone):
  - **stalk** — it comes at the fox as today (intercept included).
  - **telegraph** — in slam range it rears: 2 ticks (1.3 s) held
    still, eyes flaring, a rising tone, its silhouette reared back
    in the view. The tell is long on purpose: the lesson is *move*.
  - **slam** — it falls on the place it aimed at: a fox standing
    within 2.6 blocks of the guardian on the ground takes **4**.
    A fox who moved, jumped, or dashed (hurtPlayer already honors
    the invulnerability window the dash grants) takes nothing.
    world.js marks the slam; game3 applies the hurt, as game3 owns
    all player hurt today.
  - **exposed** — the slam spends it: for 3 ticks (1.95 s) the
    chest-heart flares full and **strikes land true**.
  - then it gathers itself (stalk) and the wheel turns.
- **The damage gate** (world.js, pure and pinned):
  `guardianStrikeDamage(m, { damage, charged })` —
  exposed: the weapon's damage, +1 if charged (item 4);
  shuttered: a charged blow cracks the shutter for **1**; anything
  else **glances** — 0, a dull clang, a grey popup ("its heart is
  shuttered"), no scar, no aggro change (it is already here).
  `strikeMonster` generalizes to take the gated damage (default 1,
  so every existing caller and pin is untouched in behavior).
- **Hit points: 3 → 6** — six true strikes, or three charged ones
  in the light, or a mixed fight. The number is not the difficulty;
  the gate is. HP only sets how many times the fox must earn the
  opening.
- **Phases** (derived from hp, pure): phase 2 at hp ≤ 4 — after
  each exposure it **rushes**: one tick of wind (it lowers, eyes
  level, direction locked to where the fox stands), then up to
  4 cells in that line at once; a fox in its path takes the
  ordinary contact hurt (2) through the ordinary contact path.
  Phase 3 at hp ≤ 2 — the telegraph shortens to 1 tick (0.65 s),
  the exposure to 2 ticks (1.3 s), and its stalk steps twice a
  tick. The fight tightens as it is lost — by the Shadow.
- **Fox Vision** (canon: "Your vision alone can fix it"): under
  Fox Vision in the hall the chest-heart is always visible —
  shuttered shows as a dim outline of strands; without it, the
  shuttered heart is barely a glimmer and only the flare reads
  plain. Vision doesn't change the gate; it changes what the fox
  can *see* of it.
- **What does not change:** the contact path (a touch still costs
  2 after the dwell telegraph demo34 built), the guardian-contact
  and guardian-kill beats, the scar it leaves, its confinement to
  the hall, and the quest it guards. The wisp and surface fights
  are untouched — this is the Shadow's item.
- **The probe's two players:** a *competent* scripted fox — closes,
  strikes once at the shutter to prove the glance, waits out each
  telegraph by moving, strikes in the exposures (charged where the
  script holds), and wins with health left; a *standing* fox —
  placed in the hall, given no input at all — is slammed and
  touched to death inside a bounded time. Both legs are the item's
  definition of done.

### Item 4 — actual fight skills for the player

Built only from what exists (sword/lance strikes, the dash-shaped
hole in the movement model — `state.vel` and `moveAxis` — the
charms, the bindings system). The dormant Lance (the unruled shop
Lance) stays dormant: nothing here reads it, prices it, or wakes
it. Three skills:

- **Dash** — a new remappable binding (`dash`, default **KeyJ**;
  J is no note key, no scheme key, no standing verb — checked
  against RESERVED_BIND_CODES and the dispatch). A burst: for
  0.22 s the fox's horizontal velocity is the dash (15 blocks/s)
  along his wish direction — or his facing, standing still — under
  the ordinary collision path, gravity untouched. While the dash
  lasts and a breath after (0.3 s total) he cannot be hurt: the
  dash is the dodge the boss's telegraph asks for. Cooldown 1.6 s.
  Ends on transit and death, as flight does.
- **Charged strike** — the strike verb, held. A tap strikes on
  the press, exactly as today (no existing behavior moves). Hold
  the strike (key or mouse) past 0.55 s and the weapon stays
  raised, gathering (the swoosh brightens; the sword lifts); on
  release the charged blow lands: **+1 damage** over the weapon's
  own, and against the Shadow it is the blow that cracks a
  shuttered heart (item 3's gate). A hold released early is just
  the tap it already was.
- **The Ward turns outward** (the charm synergy) — the Ward Charm
  already turns one blow aside (its charge). Synergy: **while the
  charge is ready, a dash that passes through a dark thing spends
  the charge to strike it as he passes** — the ward, turned
  outward. The pass-through strike is an ordinary strike through
  every gate (against a shuttered Shadow it glances, and a glance
  does not spend the charge; a landed blow does). Without the
  charm — or with its charge spent — a dash is only a dash.
  Justification from what exists: the ward is the game's one
  defensive charge, the dash its new movement verb; the synergy is
  the two systems meeting, not a third system.
- **Shown, not hidden:** the HUD gains a skills line under the
  purse — dash state (ready, or its cooldown in tenths), charge
  state while a charge gathers, and the ward's readiness when the
  synergy is armed — composed from the player's live bindings like
  the item uses are. The board's field guide gains the three
  skills with their uses, in the world's terms. The strike hint
  during the Shadow encounter is untouched.

### Item 5 — Joy's voice in the fight

Re-recorded, with directed delivery, the four fight beats that
carry recordings and fire in play — scripts verbatim from
NARRATION.md (canonical text; delivery changes, words do not):

- **BEAT-guardian-contact** — "This guardian is confused, Fox. You
  must strike back. Strike, now!" — direction: *concern sharpened
  to urgency; she is afraid FOR him, not at him.*
- **BEAT-strike-kill** — "It is done." — direction: *quiet triumph,
  breath let out; joy under the relief.*
- **BEAT-guardian-kill** — "The ... shadow is ... gone, Fox! You've
  done it! The hall is quiet, Nova Prime calls to you. Another
  piece of Nova Heart is near." — direction: *awe breaking into
  joy; the ellipses are her breath, kept where Will put them.*
  Stage-direction treatment unchanged from the original recording:
  "(Winds of Change)" is **not** fed to the voice (the original
  set's treatment; whether it should be spoken stays Will's open
  question, not this batch's to settle).
- **BEAT-death** — "Oh no!! Fox, hold on. I'm getting you out of
  here. Stay with me...please." — direction: *real concern,
  close and urgent, softening on "please".*

Method: Voice 1 (`avocado_v2:vdc_11859`) via /opt/hatch/bin/tts,
the original set's voice and speed discipline as the baseline;
three takes per line at directed pacing variants (speed and pause
weight are the levers the tool exposes). Takes are compared on
measured pacing and energy (duration against the original's,
pause placement at Will's ellipses, loudness contour) and the
take that carries the direction is the one wired in; take notes
are recorded in this report. Selection is by measurement, stated
plainly — no ear is claimed that the work didn't have.
BEAT-contact is NOT re-recorded: it is retired (Will, 2026-11-22)
and never fires; its recording stays in the set untouched, as the
script directs. The new files replace the four beats in
`audio/narration-audio-joy/` (the repo set the build reads) and in
the workspace's canonical copy, with MANIFEST.md durations updated
to the new takes; the old takes remain in git history — nothing is
deleted silently. Build consequences are mechanical: Full embeds
the new base64, Lite's assets/<EE>/ carries the new files with the
build's own sha256 manifest.

### Budget note (Lite cap)

demo34's Lite measured 1,687,567 by build count with the
comment-strip live. This batch adds: the heart drawing + boss +
skills code (all in the stripped-Lite class), CSS, and no new
binary assets in the Lite core (the re-recorded MP3s ride as
assets/<EE>/ files, outside the 1.9 MB core measure, as all
narration does). build3.py asserts Lite ≤ 1,900,000 B at ship; if
the sum runs over, the fix is trimming code, never shipping past
the cap.

## Build log

- **Item 5 recordings DONE (EE 1047)** — before the code, since
  they are independent of it. Method finding, stated plainly: the
  TTS is deterministic at the original settings — fresh speed-100
  takes of all four lines decode **identical** to the 2026-11-26
  originals, so the original performance is exactly reproducible
  and direction had to be carried by pacing (the tool's only
  delivery lever). Three takes per line at pacing variants (plus
  two extra strike-kill variants), selected on measured duration,
  per-third RMS contour, and pause counts against the written
  direction:
  - BEAT-guardian-contact → **speed 104, 5.42 s** (orig 5.81 s,
    RMS ≈ −30.7 dB): contour −29.0/−30.0/−26.8 dB — ~2.4 dB more
    present than the original with the same rising shape onto
    "Strike, now!". Rejected: 108 (4.78 s but flatter, −35 dB mid)
    and 96 (7.51 s — too slow for a contact beat).
  - BEAT-strike-kill → **speed 90, 1.20 s** (orig 1.99 s): firm
    onset (−29.4 dB) decaying to −42.5 — breath let out. The
    original's shape was mostly lead-in silence (first-third
    −64.9 dB). Rejected: 85 (too quiet throughout), 95/106
    (clipped to ~1 s, no settle).
  - BEAT-guardian-kill → **speed 105, 9.00 s** (orig 11.28 s):
    pace lifted ~20% into the joy, 4 measured pauses — the
    ellipses still breathe. Rejected: 94 (6.26 s, only 2 pauses —
    the awe was squeezed out of it).
  - BEAT-death → **speed 93, 5.66 s** (orig 5.11 s): slower, 3
    pauses kept, contour −23.6/−28.3/−32.1 — still falling away
    on "please". Rejected: 104 (uniformly ~4 dB more distant).
  Selection is by measurement against the direction, as the design
  record states — no ear is claimed. "(Winds of Change)" was again
  NOT fed to the voice (the original treatment). Files replaced in
  the repo set (area `audio/narration-audio-joy/`) and the
  workspace canonical copy; MANIFEST.md durations updated
  (5.42 / 1.20 / 9.00 / 5.66) with a re-record note appended; the
  build's manifest regex still parses all 25 rows. Old takes
  remain in git history.
- **Code complete (EE ~1049)** — world.js: guardian hp 3→6;
  `spawnMonster` gains the `boss` state record; `_guardianTick`
  runs the designed state machine on the 650 ms tick (guard /
  stalk with intercept / telegraph 2 ticks (1 in phase 3) / slam
  (marks `slamTick` + `slamCell`) / exposed 3 ticks (2 in phase 3)
  / phase ≥2 wind→rush (≤4 cells) alternating with slam-exposures);
  exports `guardianPhase` and `guardianStrikeDamage` (the Heart's
  gate: shuttered 0, charged cracks for 1, exposed pays damage
  +1 charged). game3.js: one shared `heartCanvas()` (braided
  strands #a46e3f/#cc964d/#f9dd74, rose rim #a14a56, teal-glass
  fill) drawn by the DEEPSTONE tile (old blue-gem tile retired),
  a breathing sprite at the Deep Stone (dims to ember when the
  quest is done), and the Shadow's chest-heart plane (opacity =
  the fight's tell: 0.16 shuttered, 0.55 under Fox Vision, 0.9
  telegraph with a rear-up pose + eye flare, 1.0 pulsing exposed);
  `stepGuardianSlam` lands the fall (gold ring, `sfx.slam`, 4 dmg
  in the marked cell's reach at hall-floor height — height and
  the dash are the dodges; hurtPlayer's invuln/ward rules apply);
  skills: `BIND.dash` (KeyJ, remappable), the dash burst in
  updatePlayer (220 ms at 15 blocks/s through the ordinary
  collision, 300 ms untouchable, 1.6 s cooldown), the charged
  strike (tap unchanged; hold ≥550 ms → chime + CHARGED on the
  skills line; release fires +1 / shutter-crack), the ward turned
  outward in `stepDashCombat` (glance does not spend the charge);
  `#skills` HUD line under the purse, composed from live bindings;
  field-guide rows for the three skills; probe handles heartArt /
  bossState / combatState / giveCharm / viewState.
- **Item 2 correction to the design record, stated loudly:** the
  design record proposed drawing Nova's home sky toward the
  Heartcove dusk. Measured against the seed, home's table already
  obeys the corpus rule — void 0x000000, fog #020814 (near-black
  blue) — so the palette table is NOT changed. The dusk register
  is applied where a place is being dressed instead: inside the
  Unexpected Hall the fog deepens toward Heartcove's #1f212f and
  the sky-light toward the soul-print's teal #466c63, breathed in
  and out on entry/exit (`stepExoDreams`). Also applied: tunnel
  motes take the braid pair (#e28816 / #1f598e, alternating, slow
  opacity shimmer); Joy's fight flare (core toward #f9dd74, ring
  toward luminous teal, swell — more at the Shadow); the intro
  card's rule takes #cc964d and its name warms to #fdf6dd; the
  powerup card's golds align to #f9dd74 / #cc964d; the skills
  line is dressed in parchment #cbb27f. NOT applied (as designed):
  constellation-fox language for the player's form; Heartcove
  dusk for Ashfall; per-realm heart-piece rim tints; parchment
  image assets / white-glyph logo (Lite budget).
- **Unit gate GREEN: 566 passed, 0 failed** (551 baseline + 15
  new pins; one baseline pin updated — "guardian falls to the
  third" → the sixth — following the ruled hp change; the state
  machine pins tick the real Subspace: unwoken post-keeping,
  stalk→telegraph→slam→exposed order, the slam's mark is the
  Shadow's own ground, gate/phase arithmetic).
- **Build (EE 1051):** stamp set to NF_SHIP_EE:1051 (exactly one
  occurrence per artifact, verified by grep on both files).
  Full 7,179,504 B on disk; **Lite 1,707,378 B on disk (build
  count 1,706,468) — under the 1.9 MB hard cap on both measures,
  ~193 KB of headroom**; assets/1051/ = 37 files + manifest;
  narration 35 beats embedded (25 script + 10 banter), the four
  re-recorded fight beats among them (the probe verifies their
  base64 in the artifact directly).
- **Gates run in the nf-env area, named plainly:** the Jenkins
  jobs cd to ~/nf-env/areas/demo35/engine/integration — the
  byte-identical source of the ship commit — NOT to
  ~/nf-repo/builds/demo35, because that path is the dev loop's
  live tree (the collision of record above). Jobs created via
  Jenkins REST as builders: nova-fox-e2e-demo35-probe,
  nova-fox-e2e-demo35, nova-fox-e2e-demo35-lite.
- **Probe iteration (nova-fox-e2e-demo35-probe):** build #1:
  33/37 — the fight itself won, the standing fox fell, the heart
  shape passed; four probe-choreography defects (a tap whiffed
  on terrain; the dodge read HP, which contact hits poison; the
  glance window raced the state tick; and the fox's eastward
  teleports had crossed the Star Lance's spot, so priced legs
  were silently lance-priced — found by a 24 ms hp 2→0 timeline
  with no swing). #2: the glance leg passed; a probe crash
  (slamCell is not on the boss handle — the dodge now reads the
  Shadow's cell, which does not move during its slam). #3:
  34/37 — dodge proven geometrically; the ward legs showed the
  contact dwell spending the ward when the fox lingered. #4:
  35/38 — priced legs on the sword via the real equip key; the
  remaining three were read-timing (charge released at a far
  column; ward read after contact could spend it). #5 runs the
  tightened choreography: proximity-gated charge, early ward
  reads, ≤3 ward-pass attempts. No game code changed across
  #1–#5 — every failure was in the probe's choreography or its
  assumptions, and each is recorded here rather than smoothed.

- **Probe iteration, continued (#6–#37) — the long middle was the
  harness's environment, convicted piece by piece:**
  - **Global collapses (#6, #7, #9, #17, #19 — 21–23/38, total
    input death)** had two stacked causes. (a) Hub CPU saturation
    (load 21–22 on 16 cores) starving the SwiftShader renderer;
    countermeasures: anti-throttling Chrome flags, 960×600
    viewport, and all triggers through a load gate (fire only at
    1-min load < 10). (b) **Pointer lock → menu ambush (the
    decisive mechanism):** the probe's real canvas clicks engaged
    pointer lock; when headless Chrome later dropped the lock,
    the game — by its own EE 995 design (unlock while playing
    opens the Esc menu) — opened the menu, which ate every verb
    key for the rest of the run. Both canvas clicks were removed
    from the probe; no collapse since. A focus/textarea theory
    was tested and disproven on the way (activeElement stays
    BODY; the fox walks after the board closes).
  - **The meadow fling (observed #13, #15, #20–#23, #29, #31):**
    during meadow legs the fox occasionally ends at a fixed far
    anchor ≈ (158–166, 14–15, −218 to −223.5) — some transit the
    probe does not drive (the rift's far side is the standing
    guess; mechanism unproven). Legs were hardened to re-place
    from wherever he lands; it is recorded as observed-and-
    guarded, not explained.
  - **The ward-dash leg** failed in two distinct ways, both
    fixed for real: (1) *frame sampling* — the strike sampled the
    fox's point position per frame during a 220 ms dash; at
    starved frame rates the crossing frame is the expiry frame
    and the strike was never sampled. **Game fix (the batch's
    one post-gate code change): `stepDashCombat` now measures
    distance to the SWEPT segment (dash origin → current
    position)** — frame-rate independent, same radius, same
    gates; a low-end Lite machine at 15 fps has the same defect
    the harness did, so the fix belongs to the game, not the
    probe. (2) *terrain* — a standalone diagnostic (diag-ward,
    direct node, unloaded) watched the fox stop dead at a fixed
    x against meadow terrain ~1–2 blocks short of the wisp,
    dash and walk alike. The leg now REHEARSES its line (walks
    it, strafing past blockers, before the ward is armed),
    teleports back to a proven point, re-arms, and dashes the
    proven line. Passed at #36 and #37.
  - **The charged-price read** (the batch's hardest assertion):
    the price is 2 in the open Heart — pinned in the unit suite's
    gate arithmetic (shuttered 0 / charged crack 1 / exposed
    pays damage +1), and read clean on the real input path in an
    unloaded harness (diag-price: press glanced at 0 in stalk,
    release paid hp 6 → 4 in the exposure). In Jenkins, builds
    #20–#36 read the release's landing state as a lottery: the
    damage popup (the strike's own record, read directly)
    convicted the cause — identical releases landed shuttered
    ("its heart is shuttered"), in wind as cracks ("-1 · it
    holds"), or as kills ("struck out"), because the hub's
    input-event queue lag (~1 subspace tick and more under load)
    is longer than the choreography's margin against a 1.95 s
    window. The probe's final assertion is stated at the
    strength the harness can hold — *a charged release lands
    through the gate, never a glance* (a charged strike pays ≥ 1
    in every state; an uncharged shuttered strike pays 0, and
    that glance IS asserted in-probe) — with the double carried
    by the unit pins and the unloaded read. **This is a named
    limit of the gate evidence, not a silent weakening; the
    mechanic itself is not in doubt on any of the three
    evidences.**
  - Also on the way: the price leg's twin-guardian theory was
    disproven by a live count (exactly 1 alive guardian); the
    slam-hook's aim was corrected from the guardian's SPAWN cell
    to its CURRENT cell (build #33: hook checks read 10.5, then
    14.2 blocks from the spawn point — the fight ranges); the
    fight loop's wins across #8–#37 (durations, phases ≥ 2,
    exposure damage, geometric dodge) were never the problem.
- **Rebuild (EE 1073)** — the swept-segment fix required new
  bytes; the build script re-stamped NF_SHIP_EE:1073 (exactly
  one occurrence per artifact). **Full index.html 7,180,125 B on
  disk (build count 7,178,074), sha256
  9afd4874dc682b308deab760228d6cc09689db440fe770ec29c78b69b5b4769e.
  Lite lite.html 1,707,768 B on disk (build count 1,706,858) —
  under the 1.9 MB hard cap on BOTH measures, ~192 KB headroom —
  sha256 b5076b8a6c0190565c3e442651736f6394b51eaf4b635c026081cd25dc799e3c.**
  assets/1073/ = 37 files + manifest.json (sha256
  dac0c712f0c57ec308f7fc52873ec6b01bdf9b5f0ecddc809325aa9d0999b48b).
  Unit re-run on the final bytes' source: **566 passed, 0
  failed**.
- **FINAL GATE RECORD (all on the EE 1073 bytes):**
  - Unit: **566/566** (551 baseline + 15 new pins).
  - Batch probe, Jenkins nova-fox-e2e-demo35-probe **build #37:
    38 passed, 0 failed** — every item's legs green: heart
    silhouette (notch / upper-half widest / bottom point) +
    braided gold-and-rose pixel evidence; skills HUD + field
    guide; tap price, charge gather; ward turned outward (wisp
    and guardian passes, glance does not spend); Hall fog toward
    Heartcove dusk; competent fox WINS (duration + phases),
    exposure damage, geometric slam dodge, charged strike fired;
    standing fox hurt repeatedly and FALLS; dash burst +
    cooldown + no double-dash; **dash under inverted gravity**
    at full length on the vault; artifact carries the gold rule
    + skills line; the four re-recorded beats are the embedded
    ones; zero console errors.
  - Full suite, Jenkins nova-fox-e2e-demo35 **build #1: 79
    passed, 8 failed — the baseline-identical named set** (7
    portal/crossing legs + the harness page-exception abort; the
    same set as demo26–34 on this lineage). No new failure name.
  - Lite probe, Jenkins nova-fox-e2e-demo35-lite **build #1:
    SUCCESS, 16/16 legs**, unit tail 566/566 in its log, artifact
    hashes matching the rebuild above.

## Per-item verdicts

1. **The Heart reads as a heart — DONE, probe-proven.** One
   shared braided-light drawing (Devotari form; declaration
   golds #f9dd74/#cc964d strands, access-granted rose rim
   #a14a56, teal-glass over near-black #050c13) serves the
   DEEPSTONE tile (the blue-gem tile is retired), the breathing
   sprite at the Deep Stone, and the Shadow's chest-heart. The
   probe asserts the silhouette arithmetically (a diamond fails
   all three shape checks) and samples the gold/rose pixels in
   the drawing itself.
2. **exo-dreams aesthetics — DONE, with the correction and the
   non-applications recorded in the build log above** (home
   palette already obeys the corpus rule, so the dusk register
   landed in the Hall; braid-pair tunnel motes; Joy's fight
   flare; plaque golds; ~4 s pulse as the batch's metronome).
3. **Boss fight — DONE, probe-proven.** hp 3 → 6 behind the
   Heart's gate (shuttered / crack / exposed), the tick state
   machine (stalk → telegraph → slam on the Shadow's own ground
   → exposed → phase ≥ 2 wind/rush; phase 3 tightens), Fox
   Vision reads the shuttered heart. A competent scripted fox
   wins using the mechanics; a standing fox is hurt repeatedly
   and falls. Slam damage 4 in the marked cell's reach at
   hall-floor height — height and the dash are the dodges.
4. **Fight skills — DONE, probe-proven.** Dash (KeyJ,
   remappable; 220 ms at 15 blocks/s, 300 ms untouchable, 1.6 s
   cooldown — probed on the flat AND under inverted gravity),
   charged strike (tap unchanged; hold ≥ 550 ms, release pays
   +1 and cracks the shutter), the Ward turned outward (dash
   pass-through strike; a glance does not spend the charge).
   HUD skills line + field-guide rows, composed from the live
   bindings. The dormant Lance is untouched — no skill reads it.
   Post-gate fix included: the ward-dash strike is swept-segment
   (frame-rate independent).
5. **Joy's fight voice — DONE.** Four beats re-recorded on
   Voice 1 at directed pacing (guardian-contact speed 104 /
   5.42 s; strike-kill 90 / 1.20 s; guardian-kill 105 / 9.00 s;
   death 93 / 5.66 s), selected by measurement against the
   written direction (duration, per-third RMS contour, pause
   counts at Will's ellipses) — **selection by measurement, no
   ear claimed**. Scripts verbatim; "(Winds of Change)" again
   not fed to the voice (the original treatment; the
   spoken-vs-cue question remains Will's). The probe verifies
   the new takes are the ones embedded in the artifact. Old
   takes remain in git history.

## Ship — HELD at the collision (EE 1073)

The ship step re-checked ~/nf-repo/builds/demo35 as instructed:
**the dev loop's tree is still live there** (its Item #1 lineage),
and the loop has since advanced exo past this batch's seed —
exo head is now **33426b3 (demo39: Item #3 BUILD, EE 1069)**,
over demo38 (474eb24) and demo37 (81a538c). Per the standing
instruction for this batch, the ship **holds rather than
overwrites**: nothing was copied into nf-repo, nothing committed,
nothing staged. The gated bytes stand in the nf-env area
(~/nf-env/areas/demo35) exactly as probed.

Ready-to-ship state, for the parent's ruling:
- The batch tree is self-contained (seeded c2d1e20); the loop's
  demo36–39 commits are likewise self-contained tree dirs and
  do not intersect this batch's files.
- The precedent-shaped path (demo34 stacked on the loop's
  c876a5f in its own dir) is: commit this tree as the next free
  build dir on current exo head (fetch first, never force),
  then nf-stage the two-artifact layout (Lite = index.html,
  Full = nova-fox-full.html, assets/1073/ + manifest) with
  sha256 verified both ends. Gates were run on these bytes;
  any rebase that changes bytes re-runs all gates.
- FEATURE-STATUS.md rows for the five items are drafted in this
  report's verdicts and advance only when the ship lands
  (done = shipped and playable, per the standing rule).

## Named limits, plainly

- Gates ran in the nf-env area (byte-identical source of the
  ship commit), not in ~/nf-repo/builds/demo35 — the collision
  above is why.
- The charged strike's double price is unit-pinned and read
  clean in an unloaded harness; the Jenkins probe asserts it at
  "never a glance" strength (see the price-read entry — the
  limit is the hub's input-queue lag vs a 1.95 s window).
- Item 5's takes were selected by measurement; no human ear
  judged them. Will's playtest is the first ear.
- The slam lands on the Shadow's own ground (the cell it read
  when it reared), not on the fox's cell — dodging is reading
  the tell and leaving that ground.
- Charge is keyboard/mouse (strike held); no touch-hold charge
  was built — touch play keeps the tap.
- The meadow fling (fox found at a fixed far anchor mid-legs)
  is observed and guarded against, mechanism unproven; it is a
  property of the seed lineage the probe drives, not of this
  batch's code, and it wants its own diagnosis.
- Install is Will's step and has not happened; nothing was
  published to Gumroad. Go-live gate 2 of 2 stands READY, not
  shipped, pending the parent's ruling on the tree collision.

## Ship record — LANDED (EE 1076, ship stamp EE 1073)

The hold above was resolved by the parent's ruling: the precedent
path (demo34's) was taken. The gated bytes were committed
self-contained as the next free build dir on current exo head and
staged in the two-artifact layout. No byte changed anywhere in the
landing — the byte gate was enforced on the copy AND on the
committed tree before the push; no gate re-run was needed.

- **Commit:** `754fdf0e0942ab61c3c7dc3f95b89a28fc9003f4` on exo —
  "demo40: EE 1037 feedback batch (demo35) — GO-LIVE GATE 2 OF 2
  (EE 1073)" — stacked on 33426b3 (loop demo39); 107 files (the
  integration tree's top-level files + assets/1073/ +
  assets/textures + assets/three.module.js, per the demo34 commit
  shape; the stale assets/1037 and assets/1051 dirs were not
  carried). Pushed from the hub over SSH; ls-remote verified ==
  commit. The loop's trees (builds/demo33, demo35–demo39) were
  not touched; pre-existing loop dirt elsewhere in the worktree
  (builds/demo21, builds/demo28) was left exactly as found.
- **Byte gate (committed tree, `git show HEAD:`):** Full
  index.html sha256
  9afd4874dc682b308deab760228d6cc09689db440fe770ec29c78b69b5b4769e
  ✓, Lite lite.html sha256
  b5076b8a6c0190565c3e442651736f6394b51eaf4b635c026081cd25dc799e3c
  ✓, assets/1073/manifest.json sha256
  dac0c712f0c57ec308f7fc52873ec6b01bdf9b5f0ecddc809325aa9d0999b48b
  ✓; NF_SHIP_EE:1073 exactly ×1 in each artifact.
- **Staging (awsbox ~/fox-phext-launch/site/, via nf-stage route,
  sha256 verified at both ends after staging):**
  - index.html = Lite, sha256 b5076b8a… (nf-stage verdict
    STAGED-VERIFIED), stamp ×1.
  - nova-fox-full.html = Full, sha256 9afd4874…, stamp ×1.
  - assets/1073/ — 38/38 files hash-identical hub ↔ awsbox;
    manifest dac0c712…. (assets/1037 and assets/1046 remain in
    place, untouched.)
  This staging supersedes demo34's staged build deliberately:
  demo35 stacks on demo34, so gate 1's content ships inside it.
- **FEATURE-STATUS:** the five rows (the Heart reads as a heart;
  exo-dreams aesthetics; the Shadow — a real boss fight; fight
  skills; Joy's voice in the fight) advanced to SHIPPED-STAGED in
  docs/FEATURE-STATUS.md, commit
  `12da90ae197971592255933e55570746011cae0a` on exo, pushed and
  ls-remote verified.
- **Not done, by rule:** install into the webroot is Will's sudo
  step and has not happened; Gumroad untouched. Go-live gate 2
  of 2 stands SHIPPED-STAGED at EE 1073, playable on Will's
  install + playtest.
