# Nova Fox — Portraits (G-12 art leg): DESIGN

- **Status:** DESIGN ONLY — no game code in this leg. The build leg follows this page.
- **Authority:** Will, EE 1338, verbatim: *"portraits for sure"* — the G-12 portrait art leg is ON.
- **Fixture:** F-GROK-12 in `~/workspace/nova-fox-restructure/ACCEPTANCE-FIXTURES.md`. Its
  visibility leg already PASSes (EE 1291, played, demo71): the HUD portrait is on screen at
  default boot, extras off, 72×72 at (29,25); fix g8-card `a7780e5` removed the `.opt` gating
  and held `drawPortrait()` byte-identical. This page is the **art leg** that fixture left
  "WAITING on Will" — now called.
- **Code read (grounding):** hub `~/nf-repo`, `builds/demo73` — `game3.js`, `page3.html`,
  `world.js`, `banter.js`. Read at EE 1339. Note: the brief named head `0cd784f`
  ("demo73: stamp NF_SHIP_EE:1333"); the hub checkout at read time stood at `bb9ee49`
  (demo73 MW-4, two commits past the stamp). The portrait lineage below was read from that
  checkout; `drawPortrait()` itself is unchanged by the MW commits per their messages.
- **Design stamp:** EE 1339.

---

## 1. What exists today (the lineage being designed over)

### 1.1 The one portrait that exists: the fox, in the HUD

- Surface: `<canvas id="portrait" width="72" height="72">` in `#topleft`
  (`page3.html`), CSS `border-radius: 8px; background: #000a18`, beside hearts / HP /
  realm name. It carries **no `.opt` class** — the extras toggle never hides it
  (F-GROK-12 comment in the markup).
- Renderer: `drawPortrait()` in `game3.js` — pure canvas-2D flat shapes, no image
  assets, no texture. Called on every HUD sync (`syncHud()`), on form-frame changes
  (`formStep()`, `refreshFormSurfaces()`), and at boot.
- Two modes, in order:
  1. **Worn-form mode (demo6 lineage):** if `formState.text` is set, the current form
     animation frame is fitted into the 72×72 box (`scale = min(72/w, 72/h)`,
     bottom-aligned, standing on its floor) over a `#0d1526` plate. The worn form *is*
     the fox's face while it lasts.
  2. **Fox-face mode (the default):** the flat vector fox transcribed exactly in §4.1,
     with the hat layer added iff `sub.hatGranted`.
- The unwired third fox of F-GROK-12 — `portrait-fox-288.png`, the 288×288 hand-drawn
  asset from the demo3 texture pass (`~/workspace/nova-fox/TEXTURES.md`, sha256
  `de88c4a2…`) — is **not** used by any build. This design keeps the portrait
  code-drawn (see §3.3); the PNG stays unwired and is not a reference for geometry —
  the code fox is the game's fox.

### 1.2 Joy: a voice with a body, but no portrait

Joy is the game's only speaking character besides the fox's silent presence:

- She speaks through three surfaces, none of which carries an image of her:
  - the **guide panel** (`#guide`, bottom bar): headed only by the text label
    `.who` — *"Joy — your aperture shift"* — over `#guide-lines`;
  - the **banter line** (`#banter-line`): her ambient hundred lines (`banter.js`,
    `JOY-BANTER.md`);
  - the **gravity dial's Joy line** (`#gdial-joy`, italic) and her recorded narration.
- She is visually present **in the world** since EE 995 item 8 ("Joy should be
  present, visually"): `buildJoy()` / `stepJoy()` — an **aperture wisp**: a bright
  octahedron core (`0xfff3c4`, radius 0.16) turning inside a thin torus ring
  (`0x00d9ff`, radius 0.34, tube 0.045, tilted `rotation.x = π/2.4`), hovering at the
  fox's shoulder. While she speaks she swells (scale → 1.45) and the core whitens;
  in a fight the core kindles toward the declaration's gold (`JOY_GOLD 0xf9dd74`)
  and the ring deepens toward a luminous teal (`JOY_TEAL 0x2fae94`).
- Her portrait in §4.2 is a 2D transcription of exactly that form — nothing about
  her appearance is invented here.

### 1.3 The monsters: met, introduced by text card, never speaking

Four kinds are actually presented by the current game (`buildMonsterMesh()`,
`MONSTER_INTROS`, `world.js` fight stages). None has dialogue — their "voices" are
synth timbres and fight-log lines written about them, not by them. They are met,
not conversed with, and each already gets a featured introduction: `#introcard`
(name in 40px serif + epithet, 2.1 s, world dims around it) — currently text only.

| Kind (code) | Presented as | Where met |
|---|---|---|
| `wisp` | THE TRAINING WISP — "pale, patient, harmless" | Nova meadow, east of spawn; the guide's fight lesson |
| `surface` | THE GLIMMER — "a thing that lives between glimpses" | surface realms generally |
| `guardian` | THE KEEPER OF THE DEEP ROOM; in fight, **the Shadow** | the Unexpected Hall, guarding the Deep Stone |
| `husk` | THE CINDER HUSK — "a glimmer that burned and did not go out" | as built (item #6) |

### 1.4 What is NOT in scope — said plainly

- **The collectibles roster** (`COLLECTIBLES-DESIGN.md`: 77 collectibles + registry,
  EE 1325) gets **no portraits in this design**. Those characters are collected via
  the ENCOUNTER leg, which is a later leg; the current game does not present any of
  them as characters. Designing 77 portraits now would be designing for a surface
  that does not exist. When ENCOUNTER lands, it extends this page's idiom (§3) —
  it does not reopen it.
- **The dragon** is referenced (flight / dial gates, `sub.dragonKilled`) but is
  never presented, drawn, or spoken to in the current build. No portrait. **Flagged,
  not invented** (§7).
- **Remote foxes** (multiplayer co-presence) are other players' foxes, rendered in
  the world from primitives with a name sprite. They have no dialogue surface and
  get no portrait; the fox portrait (§4.1) already *is* the fox design they share.
- No other NPC exists in the current build: no villager, shopkeeper, or second
  speaker appears in `game3.js` / `world.js` / `banter.js`. Joy and the fox are
  the only speakers; the four monster kinds are the only other presented characters.

---

## 2. The roster (6 portraits)

| # | Character | Why a portrait | Surface(s) | Status |
|---|---|---|---|---|
| 1 | **The Fox** (the player) | Is the player; the standing HUD identity | HUD `#portrait` | EXISTS — re-specified, not redesigned (§4.1) |
| 2 | **Joy**, the aperture shift | Speaks — guide, banter, narration, dial | Guide panel; banter line (small form) | NEW (§4.2) |
| 3 | **The Training Wisp** (`wisp`) | Is met; has a featured introduction | Intro card | NEW (§4.3) |
| 4 | **The Glimmer** (`surface`) | Is met; has a featured introduction | Intro card | NEW (§4.4) |
| 5 | **The Keeper / the Shadow** (`guardian`) | Is met; the quest's boss; has fight phases | Intro card (+ phase state in fight, §4.5) | NEW (§4.5) |
| 6 | **The Cinder Husk** (`husk`) | Is met; has a featured introduction | Intro card | NEW (§4.6) |

Roster rule, for the build and for future legs: a character earns a portrait by
**speaking** in the current game, **being the player**, or **being met** with a
featured introduction in the current game. Mere mention (the dragon), mere
collection-in-a-future-leg (the 77), and mere co-presence (remote foxes) do not.

---

## 3. The idiom (applies to every portrait)

### 3.1 Code-drawn, flat, canvas 2D — the game's own idiom

Every portrait is drawn by canvas-2D shape calls (`fillRect`, `ellipse`,
`beginPath` polygons, stroked ellipses) in one function per character, in the
manner of the existing `drawPortrait()` fox: flat fills, no gradients, no
shadows, no image files, no external assets. A portrait is a *transcription of
the character's in-world form* into this flat idiom, using the in-world colors
as the source of truth — the same relationship the fox portrait already has to
the fox.

### 3.2 One logical box

Every portrait is authored in a **72×72 logical box** (the existing portrait
canvas size), coordinates in this page are in that box, origin top-left, y down.
Display size is a surface property (§5), never an authoring property: a surface
may scale the 72-box (CSS size on the canvas element), but no portrait is
re-authored per surface.

### 3.3 Why not the 288 PNG, and why not per-character artwork files

F-GROK-12's open art question was "cover fox vs the game's foxes". This design
answers it: **the game's fox** — the code-drawn one the player already sees —
is the portrait. Wiring `portrait-fox-288.png` in would put a third,
differently-drawn fox on the HUD next to the fox the world shows. Code-drawn
also keeps portraits stateful for free (hat, worn form, Joy speaking, the
Keeper's phase) — states a static file cannot express without multiplying files.

### 3.4 Expression / state range — only states the game already has

No portrait gains a mood system. Each portrait has exactly the states the game
already puts that character in, and no others:

- Fox: default / hat-granted / worn-form (all existing).
- Joy: quiet / speaking / fight-flare (all existing in `stepJoy()`).
- Keeper: its fight stages and Heart states (existing in `world.js` /
  `syncGuardianHeart()`).
- Wisp, Glimmer, Husk: one state each. (The world already flashes monsters red
  when struck — `monsterHitAt` / `RED_HOT 0xff2418` — but the intro-card portrait
  is an introduction, not a combat readout; no hit state is specified for it.)

---

## 4. Per-character designs (builder-precise, verifier-comparable)

All coordinates are in the 72×72 box. Colors are hex fills exactly as written.
"Plate" = the portrait's background fill, drawn first (§5.3 for its color rule).

### 4.1 The Fox — EXISTING, transcribed verbatim (do not redesign)

Source: `drawPortrait()` fox-face mode, `game3.js` (demo73). The build leg
keeps this geometry byte-for-byte in effect; this transcription is the
verifier's reference.

1. Clear 72×72. (Canvas CSS background `#000a18` shows through the clear.)
2. Ears + head, fill `#2f7fe0` (the blue fox of PALETTE-V4):
   - left ear polygon: (14,30) → (24,8) → (34,26) → close;
   - right ear polygon: (58,30) → (48,8) → (38,26) → close;
   - head: ellipse center (36,42), rx 22, ry 19, full sweep (the code passes
     end-angle `7` rad > 2π — a full ellipse; keep the effect, the literal
     constant is not load-bearing).
3. Muzzle, fill `#d8f1ff`: ellipse center (36,52), rx 12, ry 9.
4. Eyes + nose, fill `#04101e`:
   - left eye ellipse (27,40) rx 3 ry 4; right eye ellipse (45,40) rx 3 ry 4;
   - nose ellipse (36,50) rx 3.4 ry 2.6.
5. Hat, **only if `sub.hatGranted`** (the Deep Stone quest's reward):
   - fill `#00a3ff`: brim `fillRect(12,20,48,6)`; crown `fillRect(22,4,28,17)`;
   - fill `#005f8f`: band `fillRect(22,16,28,5)`.
   - Note the hat overdraws the ear tips — that layering is the current,
     shipped look and is kept.
6. Worn-form mode (existing, kept): plate `#0d1526` filled over the full box,
   then the current form frame fitted by `min(72/w, 72/h)`, horizontally
   centered, bottom-aligned. No fox shapes are drawn in this mode.

Distinguishing read at a glance: blue fox, two triangular ears, ice muzzle,
near-black eyes/nose, and — after the quest — the neon-blue hat.

### 4.2 Joy — the aperture wisp, transcribed from `buildJoy()` / `stepJoy()`

Her form is not a face; the portrait draws the form itself, centered, on the
plate. No face, no body, no invented features.

**Quiet state (default):**
1. Plate.
2. **Ring:** stroke (no fill) an ellipse centered (36,36), rx 26, ry 11,
   line width 4, color `#00d9ff` (the torus, seen at its built tilt
   `rotation.x = π/2.4` — a wide, shallow ellipse, not a circle).
3. **Core:** a diamond (octahedron in profile), fill `#fff3c4`, polygon
   (36,16) → (49,36) → (36,56) → (23,36) → close.
4. **Core heart:** a smaller diamond, fill `#ffffff`, polygon
   (36,27) → (42,36) → (36,45) → (30,36) → close.

**Speaking state** (while `narration.speakingId` is set — the same signal
`stepJoy()` uses): the ring's ry grows to 15 and rx to 28 (she *opens*);
the core heart diamond fills the core's full diamond (step 4 drawn at
step 3's polygon) and the core color goes to `#ffffff` — mirroring the
in-world swell to 1.45× and the core whitening. Ring color unchanged.

**Fight-flare state** (guardian encounter, or `battleOn` — the same `fight`
weight `stepJoy()` computes): core fill lerps to the declaration's gold
`#f9dd74`, ring stroke to the luminous teal `#2fae94`. At portrait scale this
is specified as a two-step read, not a continuous lerp: if a guardian
encounter is active, draw the full flare colors; else if `battleOn`, draw
the core gold and keep the ring cyan. Speaking overrides core color to
white when both apply (as in-world, where speaking whitening and flare
compose — the verifier checks the speaking state and the flare state
separately, never a blend).

Distinguishing read: a pale-gold diamond inside a cyan elliptical ring —
recognizably the same object that hovers at the fox's shoulder.

### 4.3 The Training Wisp (`wisp`) — from `buildMonsterMesh("wisp")`

The brick-built body, flattened: a pale rounded block with four studs,
seen front-on (the mesh's eyes face +x in-world; the portrait takes the
eye side as the front, as §4.4–4.6 do).

1. Plate.
2. **Body:** fill `#d6ecff`, rounded rect x 14→58, y 22→62 (44×40), corner
   radius 5.
3. **Studs:** fill `#f2faff`, four circles radius 4.5 at (24,18), (36,18),
   (48,18) — three across the top edge (the mesh's 2×2 stud square read
   front-on collapses to its top row doubled; draw **four** studs as two
   pairs to keep the 2×2 read: circles at (25,17) and (47,17) r 4.5, and
   at (25,24) and (47,24) r 3.5, the lower pair partly behind the body's
   top edge). Verifier checks: four studs, pale-on-paler.
4. **Eyes:** fill `#bfe8ff` (its emissive eye color), two ellipses rx 3
   ry 4.5 at (29,42) and (43,42). No mouth — the mesh has none.
5. No legs in portrait (the portrait box is a bust, §4.4 note).

Distinguishing read: the only pale monster — light body on the dark plate,
gentle cyan eyes, no warm color anywhere.

### 4.4 The Glimmer (`surface`) — from `buildMonsterMesh("surface")`

1. Plate.
2. **Body:** fill `#0a1230`, rounded rect x 14→58, y 22→62, radius 5;
   stroke it 1.5 px in `#0033aa` (its emissive) so the near-black body
   reads against the plate — the in-world emissive does this job in 3D;
   the stroke is its flat transcription, not a new feature.
3. **Studs:** fill `#101c44` with the same 1.5 px `#0044cc` stroke, four
   circles placed exactly as §4.3 step 3.
4. **Eyes:** fill `#ff7a00` (Tron orange — the antagonist register of
   PALETTE-V4), two ellipses rx 3 ry 4.5 at (29,42) and (43,42).

Bust convention (all monsters): body + studs + eyes only; the mesh's four
legs are below the portrait's crop and are not drawn.

Distinguishing read: dark block, blue-glow studs, orange eyes.

### 4.5 The Keeper of the Deep Room / the Shadow (`guardian`)

The Glimmer's body at the Keeper's scale and colors, plus the Heart it
bears — the one monster portrait with a state.

1. Plate.
2. **Body:** as §4.4 but the rounded rect is x 10→62, y 16→64 (the mesh
   scales the guardian 1.7×; in the shared 72-box the Keeper simply
   fills more of the frame — the size difference *is* the read).
3. **Studs:** as §4.3 step 3, shifted to the larger body: circles at
   (23,13) and (49,13) r 5, and (23,21) and (49,21) r 4.
4. **Eyes:** fill `#ff9500` (amber-orange, the Keeper's eye emissive),
   ellipses rx 3.5 ry 5 at (27,38) and (45,38).
5. **The Heart, on the chest:** drawn from the game's own heart canvas
   (`heartCanvas()` / `heartTexture()` — the same art the Deep Stone's
   emblem and the in-world chest plane use), fitted into a 20×20 box
   centered (36,53). The build must reuse that canvas, never redraw a
   heart. Its opacity is the fight tell, exactly as `syncGuardianHeart()`:
   - at introduction / shuttered: opacity **0.16**;
   - exposed (the Heart bared): opacity **1.0**.
   The intro-card portrait uses the shuttered state; a future fight
   surface may use the exposed state. No third state is specified.
6. Fight stages (world.js `FIGHT_STAGE_NAMES.guardian`: Keeper → Woken →
   Heart-Bared) do **not** change the portrait beyond the Heart opacity:
   stage 3 "Heart-Bared" *is* the exposed state. No cracks, no wounds —
   none exist in the mesh.

Distinguishing read: the biggest block, amber eyes, and a dim heart on
the chest that can flare — the only portrait with a weak point drawn on it.

### 4.6 The Cinder Husk (`husk`) — from `buildMonsterMesh("husk")`

1. Plate.
2. **Body:** fill `#0b0908`, rounded rect x 12→60, y 19→63, radius 5
   (the mesh scales the husk 1.3× — between Glimmer and Keeper),
   stroke 1.5 px in `#ff4400` at 35% alpha-equivalent flat fill
   `#591d08`-on-plate effect — simpler and verifiable: stroke color
   `#7a2800`. (Builder note: canvas stroke with `globalAlpha` is also
   acceptable; the verifier checks hue family, not the mechanism.)
3. **Studs:** fill `#2a1408`, stroke `#ff6a00` 1.5 px, four circles as
   §4.3 step 3 scaled to this body: (24,15) and (48,15) r 4.5;
   (24,22) and (48,22) r 3.5.
4. **Crack seams:** fill `#ff5500`, three thin rects on the body's right
   half, transcribing the mesh's three seams: (50,30,3,16), (44,42,3,10),
   (52,48,3,7) (x, y, w, h).
5. **Eyes:** fill `#ff5a00`, ellipses rx 3 ry 4.5 at (29,40) and (43,40)
   — banked/dimmer than the Glimmer's: draw them at the flat color
   given (the dimness is in the hue, not in alpha).

Distinguishing read: blackened block, ember studs and cracks, banked
orange eyes — a Glimmer that burned.

---

## 5. Palette discipline

### 5.1 Decision: character-fixed identity colors; realm-derived plate only

**Portrait character shapes use character-fixed colors — never
`paletteFor()`.** The realm palettes are coordinate-derived (wg7:
`derivedPaletteFor()` in `world.js` — every color from the realm's rift
coordinate via `k(v) = ((v−1) mod 15 + 1) × 17` over the coordinate
triplets; Nova itself derives neutral grey, no home exception). That
system colors **places**. Portraits are **persons**, and the two must not
be mixed, for three grounded reasons:

1. **Identity must survive travel.** The fox crosses rifts constantly;
   a realm-derived fox would change fur color at every crossing (and be
   grey in Nova, whose derived accent is grey). The shipped fox is a
   *blue* fox (PALETTE-V4) in every realm today — realm-deriving it
   would be a redesign, not a port.
2. **The characters' colors are already canon in code, as constants:**
   the fox's `#2f7fe0` / `#00a3ff`, Joy's `JOY_GOLD 0xf9dd74` /
   `JOY_TEAL 0x2fae94` / ring `0x00d9ff`, the monsters' body/eye
   emissives in `buildMonsterMesh()`. None of these reads `paletteFor()`
   today. This design keeps that fact.
3. **Recognition is the portrait's job.** A portrait that recolors by
   realm fails the glance test §4 ends each design with; a verifier
   also could not hold a fixed color checklist against a moving target.

### 5.2 The one realm-derived element: the plate

The background plate behind the character (and, on the intro card, the
portrait's 2 px inner frame) takes the **current realm's** derived
palette: plate fill = `paletteFor(state.realm).fog` darkened no further
(it is already `dark(K(T1), 0.16)`), frame = `paletteFor(state.realm).accent`.
This is deliberate: the *place* tints the backdrop, the *person* keeps
their colors — the same split the world itself uses (Joy's ring and the
fox's hat do not recolor per realm; the fog and light do). Where a
portrait is shown for a character in another realm (the Keeper met in
Nova is the only cross-case, and Nova is its realm) the plate follows
the realm the portrait is *displayed in*, i.e. the player's current realm.

Exceptions, kept from the existing code: the fox's worn-form plate stays
`#0d1526` and the HUD canvas CSS background stays `#000a18` — both are
shipped, verified surfaces (F-GROK-12's played check measured the HUD
portrait on screen as-is); the build leg does not re-plate them. The
plate rule applies to the new surfaces (guide-panel Joy, intro-card
monsters) and to Joy's banter-line mini-portrait.

### 5.3 Palette table (the verifier's fixed reference)

| Color | Used for |
|---|---|
| `#2f7fe0` / `#d8f1ff` / `#04101e` | Fox fur / muzzle / eyes+nose |
| `#00a3ff` / `#005f8f` | Fox hat crown+brim / band |
| `#fff3c4` / `#ffffff` / `#00d9ff` | Joy core / core-heart & speaking core / ring |
| `#f9dd74` / `#2fae94` | Joy fight-flare core / ring |
| `#d6ecff` / `#f2faff` / `#bfe8ff` | Wisp body / studs / eyes |
| `#0a1230` / `#0033aa` / `#101c44` / `#0044cc` / `#ff7a00` | Glimmer body / body stroke / studs / stud stroke / eyes |
| `#ff9500` | Keeper eyes |
| `#0b0908` / `#2a1408` / `#ff6a00` / `#ff5500` / `#ff5a00` | Husk body / studs / stud stroke / seams / eyes |

No other colors may appear in a character's shapes. (Plate and frame
colors are realm-derived per §5.2 and are checked against `paletteFor()`,
not against this table.)

---

## 6. Surfaces, sizes, and the API the build should keep/extend

### 6.1 Surfaces and display sizes

| Portrait | Surface | Canvas (logical) | Display size | When shown |
|---|---|---|---|---|
| Fox | HUD `#portrait` in `#topleft` | 72×72 (existing element) | 72×72 CSS px (existing) | Always, from boot (F-GROK-12) |
| Joy | Guide panel `#guide`, left of `#guide-lines`, aligned with the `.who` label | new 72×72 canvas | 56×56 CSS px | Whenever the guide panel is shown |
| Joy (mini) | Banter line `#banter-line`, inline before the line's text | same drawing, own small canvas | 28×28 CSS px | While a banter line is displayed |
| Wisp / Glimmer / Keeper / Husk | Intro card `#introcard`, centered above `#intro-name` | new 72×72 canvas | 96×96 CSS px | For the card's 2.1 s introduction of that kind |

No portrait is added to: the board, the realms panel, the Esc menu, the
dial, or any collectibles surface (out of scope, §1.4). The intro-card
portrait rides the card's existing `introin` animation and timing —
it does not extend the card's 2.1 s, dim the world further, or add input.

### 6.2 API shape

Keep the existing entry point and extend it by parameter, not by new
globals:

```js
// Existing (keep the name, the no-arg HUD behavior, and every call site):
drawPortrait()                       // = drawPortraitFor("fox", $("portrait"))

// The build's extension (one renderer, per-character draw functions):
drawPortraitFor(who, canvas, opts)   // who ∈ "fox" | "joy" | "wisp" |
                                     // "surface" | "guardian" | "husk"
                                     // opts: { speaking, fight, heartOpacity }
```

Rules for the build leg:

- `drawPortrait()` must keep drawing the fox (with worn-form and hat
  states) onto `#portrait` exactly as today — F-GROK-12's played check
  and the form-mode call sites (`formStep`, `refreshFormSurfaces`,
  `syncHud`) depend on it.
- Monster `who` values are the **world.js kind strings** (`"wisp"`,
  `"surface"`, `"guardian"`, `"husk"`) so `startIntro(kind)` can pass
  its kind through without a translation table.
- State is passed in `opts`, never read from new globals: Joy's
  speaking/fight from the same signals `stepJoy()` uses; the Keeper's
  `heartOpacity` ∈ {0.16, 1.0} per §4.5.
- Redraw triggers: fox — existing triggers, unchanged. Joy — on guide
  panel render (`renderGuide()`), on banter line show/clear, and on
  speaking start/stop. Monsters — once per introduction, in
  `startIntro()` beside the name/epithet fill.
- All drawing stays in `game3.js` canvas-2D; no image assets are added
  (the Keeper's Heart reuses the existing `heartCanvas()`).

---

## 7. Flags — what could not be grounded (not invented)

1. **The dragon** — mentioned as a gate and a kill flag, never presented
   or described visually anywhere in the current build or the design
   docs read. No portrait designed. If Will wants one, its appearance
   needs a ruling first.
2. **Joy has no face in any source** — she is an aperture wisp in code,
   a voice in the docs. This design portraits the wisp form only. Any
   "Joy as a girl/fox/face" portrait would be invention; none is offered.
3. **Monster fronts** — `buildMonsterMesh()` places the eyes on the +x
   side of a symmetric block; there is no canonical "front portrait"
   view in code. §4.3–4.6 take the eye side as the front — a
   transcription choice, named here, not a discovered fact.
4. **The collectibles cast** — grounded as a roster (77, COLLECTIBLES-
   DESIGN.md) but deliberately **not** designed here (§1.4): the current
   game presents none of them. Not a gap in this page — a scope line.
5. **Head discrepancy** — the brief's `0cd784f` vs the hub's actual
   `bb9ee49` at read time (§ header). The portrait code read is from the
   live checkout; if the build leg starts from the stamp commit instead,
   `drawPortrait()` should be diffed once before building.

---

## 8. Verification method (for the build leg's verifier)

Played path only — rendered screenshots, per the dispatch delivery gate;
a code read or a unit pass does not close any item below. One screenshot
set per character, taken in the shipped build in a real client:

**Setup shots**
- [ ] Default boot, extras off: HUD fox portrait on screen at 72×72
      (F-GROK-12 re-check — must not regress).
- [ ] Same boot, before the quest: fox has **no hat**. After reaching
      the Deep Stone: fox **has** the hat (brim, crown, band colors
      per §5.3).

**Per-character checklist** (each item: screenshot + the §4 spec open
beside it; a single mismatch fails that character, not the set)
- [ ] **Fox:** ear polygons, head/muzzle ellipses, eye/nose positions
      match §4.1 within ±2 px at 72×72; colors sampled from the render
      match §5.3 exactly (sample fur, muzzle, hat where present).
- [ ] **Fox, worn form:** with a form worn, the portrait shows the form
      frame on the `#0d1526` plate, bottom-aligned — and no fox shapes.
- [ ] **Joy (guide):** guide panel open — diamond core + elliptical ring
      beside the "Joy — your aperture shift" label; colors per §5.3.
- [ ] **Joy (speaking):** captured while narration is speaking — ring
      opened (ry visibly larger), core white.
- [ ] **Joy (banter):** a banter line on screen carries the 28 px mini
      portrait; it clears when the line clears.
- [ ] **Joy (flare):** in a guardian encounter — core gold, (in a lesser
      fight: core gold, ring cyan). Optional if the encounter cannot be
      reached in the verifier's session; then it is reported as
      UNVERIFIED, not passed.
- [ ] **Wisp / Glimmer / Husk:** each intro card screenshotted inside its
      2.1 s window — portrait above the name, body/stud/eye colors per
      §5.3, distinguishing read (§4) confirmed by a human glance:
      pale / dark-orange-eyed / blackened-ember.
- [ ] **Keeper:** intro card in the Unexpected Hall — largest body,
      amber eyes, Heart visible at low opacity (shuttered, §4.5);
      sampled Heart opacity ≈ 0.16 against the plate.
- [ ] **Palette discipline:** in two different realms, the fox and Joy
      portraits keep identical character colors (sampled), while the
      new-surface plates differ and each matches
      `paletteFor(currentRealm).fog` / `.accent` sampled from the
      build's own test handle.
- [ ] **No-asset check:** the build adds no image files for portraits;
      `portrait-fox-288.png` remains unwired.
- [ ] **Regression:** existing unit + Jenkins e2e suites green; the
      F-GROK-12 fixture's played check re-run and still PASS.

Evidence class for every box: **played / rendered** (screenshot from the
played path), never report-only.

— Design leg, EE 1339. No game code was written or changed.
