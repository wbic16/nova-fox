# Nova Fox — Falsifiable Loop, Verifier Pass 1 (Whistler + ExoSand)

- **Verifier run:** EE 1609–1628 · **Report stamped:** EE 1631
- **Target:** EE 1603 consumer build — `builds/demo126` in the hub clone `~/nf-repo`
  on aletheia-core (`wbic16/nova-fox@exo`), the tree staged to awsbox and shipped
  at EE 1603 (Whistler + ExoSand XS-2 + Sand Power).
- **Role:** verifier only. No game files were modified; no fixes were made.
  The harness `cdp_test3.mjs` was read and followed as the driving idiom, not changed.
- **Method (real-client walk):** the demo126 tree was served locally on the hub
  (`python3 -m http.server 8917`, 127.0.0.1) and driven in headless Chromium
  (Playwright chromium-1255, the harness's own `CHROME_BIN` discovery) over CDP,
  in five passes (`verify.mjs`, `verify2.mjs`, `verify3.mjs`, `verify4.mjs`,
  `verify5.mjs` in this directory; hub copies in `~/verifier-ee1609/`).
  The game was driven through its real surfaces: splash button click, guide
  dismissal through its own "let me explore on my own" button, WASD-scheme keys
  (strike = `KeyF`, melt = `Backslash`), `NOVA_FOX3.teleportTo` /
  `sub.spawnMonster` (the same state surfaces the shipped harness itself uses),
  and observed through client state (`NOVA_FOX3.sandSkill()`, `meltState()`,
  `sfxStats()`, `ecoState()`, narration state, DOM text), rendered pixels
  (CDP screenshots + `Page.startScreencast` frame streams, analysed with PIL),
  and the WebAudio graph (oscillator `setValueAtTime` / gain-ramp instrumentation
  installed via `Page.addScriptToEvaluateOnNewDocument` before page load —
  observation only). Zero console errors in every pass.
- **Evidence in this directory:** `verify-output.json` … `verify5-output.json`,
  `verify*.log`, `frames2/` (98), `frames3/` (122), `frames5/` (147) screencast
  frames, `frames3-analysis.json`, `frames5-analysis.json`, `warm*.png`,
  `flicker-*.png`, `whistler-closeup-crop.png`, all scripts.

---

## 1. THE WHISTLER (F-GAME-90) — **HELD in part; two sub-legs UNVERIFIABLE-IN-CLIENT**

Encounter driven in-client in every pass: a flicker-kind monster spawned beside
the fox in Nova Prime (`sub.spawnMonster('nova', 7, 4, 'flicker')`), fox aimed
and distance-pinned through `teleportTo`; the monster hunted the fox across the
realm (gx 7 → −6 in pass 3), engaged (first engagement at dist 2.55 blocks),
opacity phased 0 → 1 as designed for a glimpse-creature.

### (c) Whistle — **HELD**, measured in the client's audio graph
Three complete phrases captured in pass 2 (client `sfxStats().whistles` = 3;
also 1 in pass 1, 3 in pass 5). Per phrase, five notes at **exactly 240 ms**
spacing, each a sine fundamental + octave double:

| note | measured Hz | design |
|---|---|---|
| 1 | 784.00 | 784 (base) |
| 2 | 880.01 | +2 semitones |
| 3 | 987.78 | +4 semitones |
| 4 | 1174.67 | +7 semitones |
| 5 | **1280.99** | +9 semitones −50 cents |

- Semitone pattern [0, 2, 4, 7, 9] — pentatonic, as designed.
- Fifth note: true +9-semitone pitch is 1318.51 Hz; measured 1280.99 Hz =
  **−50.0 cents**, as designed.
- Gain: every note's gain envelope peaked at exactly **0.16** (fundamental) and
  **0.048** (octave = 0.3 × 0.16), in all three phrases — including phrases that
  fired while the monster stood 6.52 blocks away. **Distance-independent, as designed.**

### (b) Grin while engaged — **HELD**, measured in rendered frames
Pass 3, frame `frames3/f0065.jpg` (monster engaged, dist ≈1.6 blocks, blink-cycle
phase 3403 ms): the Whistler is resolved full-frame — 1928-style round-eared
silhouette, long snout, two tall oval eyes with pupils and one eye-shine point
each, and a **wide grin with a row of separated upper teeth** (crop:
`whistler-closeup-crop.png`). Measured on that frame (grey-bright pixels,
800×500): left eye 205 px, right eye 214 px (both open — consistent with phase
3403 lying outside both blink windows); teeth band y 310–322, x-span 428–462.
The grin is present on the played path, with teeth, as designed.
The **×1.15 grin widening** is not separately measurable in the client: no
non-widened reference grin exists in the shipped client to A/B against.

### (b′) Grin hold — ×1.15 grin held 2500 ms past disengage — **UNVERIFIABLE-IN-CLIENT**
Blocker, stated exactly: a disengaged Whistler cannot be kept in view while
disengaged. The client's re-engagement rule (`REENGAGE_CLOSE_CELLS = 18` cells
= 36 blocks) re-engages it **at once** on the next 650 ms subspace tick anywhere
inside 36 blocks — observed in passes 2 and 3: after a range disengage and a
return to 10.51 blocks, `engaged` was true again within one sample interval
(≤ ~1–3 s, including the return teleport). Beyond 36 blocks the head subtends
only a few pixels and the teeth are unresolvable. The attempts made: pass 1 —
first post-disengage screenshot landed at **+4106 ms** after disengage (already
past the 2500 ms hold); pass 3 — return frames during the hold window
(perf 68490–69490, monster disengaged) did not contain the monster in frame.
The grin-visible state itself lives only in the monster mesh's `userData`
(`whistlerGrin.visible`), which no `NOVA_FOX3` surface exposes. This leg is
therefore not decidable from the client as shipped — distinct from FALSE:
nothing observed contradicts the hold; no client surface lets it be seen.

### (a) Blink split — 220 ms, never together while in phase — **UNVERIFIABLE-IN-CLIENT**
Blocker, stated exactly: the eye state (`whistlerEyes.left/right.scale.y`) lives
only in the monster mesh's unexposed `userData`; the only route is rendered
pixels. Across 122 (pass 3) + 147 (pass 5) screencast frames of live encounters,
**no frame that fell inside a predicted blink window contained a resolvable
head**: window-phase frames (perf mod 3600 ∈ {58, 75, 109, 120, 175, 224, 244,
254, 258, 274, 292, 352}) show the monster occluded by the HUD/quest panel or
the "THE GLIMMER" intro card, off-centre, or too distant. Two structural limits
compound this: the screencast runs at ~3 fps under SwiftShader against 140 ms
blink-close windows, and frame metadata timestamps lag the page's
`performance.now()` clock by ~0.5 s — larger than the 220 ms split being
measured. Automated eye-cluster detection in the head band was also shown to
lock onto static UI elements instead (identical 33/30 px and 84/78 px cluster
pairs repeated across frames in which the monster had moved). The one frame
with an unambiguously resolved head (pass 3, f0065, phase 3403 — outside both
windows) shows both eyes open, 205/214 px — consistent with the design, but it
cannot decide the split. Not FALSE: nothing observed shows the eyes blinking
together; the split is simply not observable through the surfaces the client
exposes.

**Scenario 1 summary:** whistle HELD (all three design values measured);
grin-on-engage HELD (grin + teeth rendered, measured); blink split and
grin-hold UNVERIFIABLE-IN-CLIENT (blockers above).

---

## 2. WARM SAND (F-GAME-77) — **FALSE** (visible-tint bar), recognition leg HELD

Driven in passes 1, 3, 4, 5: fox teleported onto sand-bearing ground in Nova
Prime (cell (12,4), sandstone surface verified through the tree's own
`isSandBearingAt` against the live subspace; 5,760 sand-bearing cells in the
scanned 160×160 area; nearest sand cell centre to spawn is 4.24 blocks, outside
the 3-block warm radius, so spawn standing does not pre-fire the field).

- **Recognition / teaching leg — HELD.** The guide's first-warm-sand line fired
  in the client every time the fox stood on sand: toast text *"The sand is
  warming under your paws, Fox — this ground notices you."* Pass 3 poll
  bracket: absent at +56 ms after teleport, present at +3047 ms (poll cadence
  was screenshot-bound); pass 5: the toast is already visible in the first
  screencast frame rendered after the teleport frame (≤ ~0.6 s, including
  measured frame lag) — consistent with the field's first tick (120 ms cadence,
  +0.25 warmth/tick, cap 1.0 at ≈480 ms). Ambient behaviour respected: standing
  warmth never produced a melt (melt layer stayed empty; no geometry changed).
- **Visible tint leg — FALSE as measured.** Design values read from the shipped
  client itself (`world.js` via the served tree): Nova's derived accent is
  0xffffff, so `warmTintFor('nova')` = 0xffffff and
  `thermalWarmMultiplier('nova', 1)` = **[1.2, 1.2, 1.2]** — at the ambient cap
  the warmed top faces should render at ×1.20 luminance (a neutral +20% lift;
  no hue shift is possible in Nova by construction). Measured in the rendered
  client (pass 5 screencast ramp, fixed viewpoint looking down at the patch,
  frame timestamps on the page clock): ground-region mean luminance
  **69.71 → 70.01 (+500 ms) → 70.42 (+833 ms) → 70.42 (plateau)** in the
  left-ground region (+1.0% total) and 63.69 → 65.54 (+2.9%) in the
  centre-bottom region — then flat for 5 s. Screenshot passes agree: pass 1
  ground region 50.65 → 49.27 over 26 s at (12,4); pass 3 near/far ratio
  1.2522 → 1.1898. **No +20% shift appears in the rendered client; the measured
  change (+1–3%, within the settling drift seen across passes) is not a visible
  warming.** The sand does not visibly warm in play, even though the field's
  recognition beat fires.
- **Cooling leg — not decisively measured.** The pass-5 cooling watch (fox
  repositioned to (17,4) looking west) changed viewpoint and region content
  (region luminance 70.32 → 76.54, dominated by different, newly-warmed ground),
  so no cooling number is claimed either way.

**Scenario 2 summary:** FALSE — the fixture's bar is that the sand *warms
visibly*; in the shipped client the recognition toast fires but the rendered
tint shift measures +1–3% against a designed ×1.20, i.e. the warmth is not
visible in play. (This matches, and now quantifies, Will's EE 1603 played
verdict: "no exo sand to speak of.")

---

## 3. SAND POWER (F-GAME-89) — **HELD**, all values exact

Pass 1, one continuous session, driven by keys:

- **Before the skill, no melt verb (gate leg):** with `sandSkill()` =
  {name "Sand Power", held **false**, taught false, flux 0}, pressing
  `Backslash` on sand changed nothing: `meltState()` stayed
  {cells [], events 0}, flux stayed 0.
- **The defeat:** the wisp (the teaching fight) was killed through the real
  strike path — fox aimed via its own facing, `KeyF` strikes — in **2346 ms**.
- **On that first defeat:** `sandSkill()` → {held **true**, taught **true**,
  flux **10**}; economy state tokens 0 → **10**, lifetime tokensEarned **10** —
  exactly `FLUX_PER_DEFEAT = 10` through the single credit seam. "Sand Power"
  present in the page's rendered text after the gain (HUD/toast surface);
  narration recorded the kill beat (`BEAT-strike-kill` ended) and the shaping
  teaching fires on this charge per the same glue that set `taught: true`.
- The skill is therefore acquired through play, named, held, and charged
  exactly as the fixture bars. (The field-guide page's "yours" line was not
  separately opened; the held/taught state surface, the flux ledger, and the
  in-page "Sand Power" text are the surfaces observed.)

---

## 4. THE MELT (F-GAME-78) — **HELD**, all values inside design bounds

Same pass-1 session, skill held, flux 10. Fox teleported to slope sand at
(18,7) (height 16, lowest neighbour 15, drop 1). Ground height read through the
client's own `sub.groundHeightAt('nova', x, z)`; melt invoked by the real key
(`Backslash`, the shipped `sandMelt` binding):

| measure | before | after | design |
|---|---|---|---|
| ground height at fox's ground | 16 | **15** | slump toward lowest neighbour |
| fox Y (standing line) | 17.0001 | **16.0001** | sunk **1.0 below the pre-melt line** |
| melt layer cells | [] | **7 cells, each delta 1**: (18,5) (18,6) (18,7) (19,5) (20,5) (20,8) (21,7) | \|delta\| ≤ 2 per event ✓ |
| melt events | 0 | **1** | one activation, one event |
| flux | 10 | **5** | `MELT_FLUX_COST = 5` ✓ |
| `foxInMelt` | false | **true** | fox wading in his own melt |
| onGround after settling | true | true | fox stands in the pool |

The melt cue fired through the shipped seam: narration state after the melt =
`speaking: "BEAT-sandmelt"` ("whoa! you made sand melt!"). Slump, pooling
(hollow cells at the low level did not yield — the changed set is the ring of
higher cells), sink below the pre-melt line, and the flux cost all measure as
designed. Exclusion-zone behaviour was not separately exercised in this pass.

---

## Verdict table

| Scenario | Verdict | Headline numbers |
|---|---|---|
| F-GAME-90 whistle | **HELD** | 784 / 880.01 / 987.78 / 1174.67 / 1280.99 Hz; 240 ms spacing; 5th note −50.0 cents; gain 0.16 at all distances |
| F-GAME-90 grin (engaged) | **HELD** | grin + upper teeth rendered (f0065); eyes 205 / 214 px, teeth band x 428–462 |
| F-GAME-90 blink split 220 ms | **UNVERIFIABLE-IN-CLIENT** | eye state unexposed; ~3 fps stream, ~0.5 s timestamp lag vs 140 ms windows; no window frame resolved the head |
| F-GAME-90 grin hold 2500 ms | **UNVERIFIABLE-IN-CLIENT** | re-engagement is immediate inside 36 blocks (`REENGAGE_CLOSE_CELLS = 18` cells); beyond that the grin is a few px; first post-disengage shot landed at +4106 ms |
| F-GAME-77 warm sand | **FALSE** (tint leg) / HELD (recognition leg) | toast fires ≤ ~0.6–3 s on sand; rendered tint +1.0–2.9% vs designed ×1.20 multiplier |
| F-GAME-89 sand skill | **HELD** | pre-skill melt refused; real kill in 2346 ms; flux 0 → 10; held + taught true |
| F-GAME-78 melt | **HELD** | ground 16 → 15; fox Y 17.0001 → 16.0001; 7 cells × delta 1 (≤ 2); flux 10 → 5; foxInMelt true |

## Method notes & limits

- Sessions were fresh-profile boots of the shipped `index.html`; the scheme was
  pinned to WASD via the game's own stored preference, as the shipped harness
  does. Monsters were placed with `sub.spawnMonster` and the fox repositioned
  with `NOVA_FOX3.teleportTo` — both are surfaces the shipped e2e harness itself
  uses; all verbs under test (strike, melt, guide dismissal) went through real
  key/button events.
- Pixel measurements are from the SwiftShader-rendered client at 800×500 /
  1280×800; where a measurement could not be made decisive, the report says so
  and names the blocker rather than rounding it into a verdict.
- Cleanup: the hub HTTP server started for this pass (port 8917) and every
  Chrome instance the verifier launched have been stopped; no verifier
  processes remain on the hub. Other agents' servers/Chrome on the hub were
  left untouched.
