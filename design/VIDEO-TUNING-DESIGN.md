# Nova Fox — Video Settings: the Tuning Surface (F-GAME-75)

Will's feedback (EE 1522 build, received EE 1530, verbatim):
"Video settings should have all sorts of parameter tuning,
for science"

Fixture: F-GAME-75 in
~/workspace/nova-fox-restructure/ACCEPTANCE-FIXTURES.md —
the Esc Video settings panel exposes a broad set of tunable
rendering/video parameters, each taking effect live in the
view, so a player can experiment "for science". This design
names the set: every parameter the renderer actually has,
each with its range and its live-apply path.

DESIGN ONLY (EE 1531). No code, no build, no staging. The
build dispatches separately, after this pass.

Sources, all read back this pass (evidence class: read-back),
hub ~/nf-repo/builds/demo99 (the current tree):

- The panel (page3.html:1163–1172): #video-panel, three
  rows — Render scale (#vid-scale), View distance
  (#vid-view), Fullscreen (#vid-full) — under the sub:
  "Only what the engine really does — each of these takes
  effect the moment you choose it." **That sub is the
  panel's contract, and this design holds it:** no row is
  admitted that cannot take effect the moment it is chosen.
- The two knobs (game3.js:10952–10963): RENDER_SCALES =
  [1, 0.75, 0.5] cycling into renderer.setPixelRatio(
  min(devicePixelRatio, 2) × scale) + setSize;
  VIEW_DISTANCES = [3, 4, 2] cycling into RENDER_R, which
  chunk maintenance re-reads every frame.
- SETTINGS (game3.js:2160–2163): Object.assign over
  defaults {master, narration, music, renderScale: 1,
  viewDistance: 3}, persisted by saveSettings() to
  localStorage "nova-phox-settings" — saved on this
  machine, the keeping every existing row already uses.
  Note: the load performs no clamping; §4 answers that.
- The panel idioms: discrete sets cycle on ghost buttons
  (video rows; refreshMenuStates at game3.js:10457–10463
  re-labels them); continuous values ride
  `<input type="range">` in .setrow (the audio panel,
  page3.html:1174–1183; .setrow input[type=range] CSS:
  width 180px, accent-color #00a3ff), firing on "input"
  with saveSettings() per move (game3.js:10980ff).
- The renderer's real parameters, inventoried from the
  code this pass: camera fov 74 (game3.js:3868); fog built
  from the realm palette's fogNear/fogFar in
  applyRealmPalette (game3.js:3968; magnitudes per realm
  in world.js REALM_PALETTES — HOME 34/110); hemisphere
  and sun intensities pal.hemiI / pal.sunI applied at the
  same site (init 0.95 / 1.6, game3.js:3873–3876); the
  sky's star points (SKY_STAR_COUNT 1400, world.js:4617;
  built once into skyStars by buildSky, game3.js:4027)
  and galaxy points (allGalaxyPoints(140, realm),
  world.js:4863; buildSky + refreshSkyForRealm), their
  PointsMaterials (sizes 1.7 / 4.2, opacity 0.95, colors
  re-set from atmosphereFor tints by updateSkyForPalette,
  game3.js:4103–4104) and the galaxy glow planes'
  materials (skyGalaxyGlows, additive, per-galaxy);
  head-bob amplitude 0.055 at the camera step
  (game3.js:11974; phase rate at 5751). Antialias is
  creation-time false (game3.js:3869); no tone-mapping or
  output-color-space configuration exists anywhere.

---

## 1. The parameter set

EXISTING-KNOB = the parameter and its live path already
exist; the row is already there or its set widens.
NEEDS-SEAM = the parameter exists in the code as a constant
or a palette-applied value; the named seam wires a SETTINGS
value into its application path. Every default reproduces
today's picture exactly.

| # | Parameter | Range (default) | Class | Live-apply path |
|---|---|---|---|---|
| 1 | Render scale | cycle [1.5, 1.25, 1, 0.75, 0.5, 0.35] (1) | EXISTING-KNOB, set widened | SETTINGS.renderScale → renderer.setPixelRatio + setSize, as today; effective ratio capped at 2.5 (today's min(dpr, 2) cap becomes min(dpr, 2) × scale, clamped 2.5) |
| 2 | View distance | cycle [2, 3, 4, 5] — near / standard / far / farther (3) | EXISTING-KNOB, set widened | SETTINGS.viewDistance → RENDER_R, re-read every frame by chunk maintenance, as today |
| 3 | Field of view | slider 50–110° (74) | NEEDS-SEAM | Seam: SETTINGS.fov read at camera creation (74 today, game3.js:3868); on input: camera.fov = v; camera.updateProjectionMatrix() — the standard three.js live path, no reload |
| 4 | Fog distance | slider ×0.25–×2.0 (×1) | NEEDS-SEAM | Seam: SETTINGS.fogScale multiplies pal.fogNear/fogFar where scene.fog is constructed in applyRealmPalette (game3.js:3968); on input, re-apply via applyRealmPalette(state.realm) — the same path realm entry uses, so the multiplier survives crossings by construction. The dial scene's fog (game3.js:7075) is built by the same construction and takes the same multiplier through the extracted helper (§3) |
| 5 | Brightness (light level) | slider ×0.4–×1.8 (×1) | NEEDS-SEAM | Seam: SETTINGS.brightness multiplies pal.hemiI / pal.sunI at their assignment in applyRealmPalette (hemi.intensity, sun.intensity); on input, re-apply via applyRealmPalette(state.realm). Scope named honestly: the realm's two lights only — emissive materials and the sky dome are not dimmed |
| 6 | Star density | slider 0–100% (100%) | NEEDS-SEAM | Seam: skyStars.geometry.setDrawRange(0, round(1400 × f)) — the 1400 points are already in the geometry (buildSky via starField); drawRange is live, no rebuild, no re-projection. The seeded subspace order makes a prefix a fair thinning |
| 7 | Sky brightness | slider ×0–×2 (×1) | NEEDS-SEAM | Seam: SETTINGS.skyBrightness multiplies the tints where updateSkyForPalette sets skyStars.material.color / skyGalaxies.material.color (game3.js:4103–4104) — applied inside that function so palette changes keep it — and scales each skyGalaxyGlows material's opacity (clamped 0–1); on input, call updateSkyForPalette(viewPalette(state.realm)) |
| 8 | Galaxy density | slider 10–200% (100% = 140/galaxy) | NEEDS-SEAM | Seam: the per-galaxy count in allGalaxyPoints(perGalaxy, realm) is parameterized from SETTINGS at BOTH call sites (buildSky, refreshSkyForRealm); on "change" (slider release — not per input tick) the skyGalaxies geometry is rebuilt through the existing refresh path. Live without reload; release-applied because a rebuild per tick would churn geometry |
| 9 | Head-bob | slider ×0–×2 (×1) | NEEDS-SEAM | Seam: the amplitude constant 0.055 at game3.js:11974 is extracted (BOB_AMP) and multiplied by SETTINGS.bobScale where bobY is computed — read per frame, so a change lands mid-stride; ×0 is a steady camera |

Fullscreen stays as its row (it is a window act, not a
tuning parameter; removing it is not this design's move).

## 2. Considered and excluded — named, not silently absent

- **Antialias.** The renderer is created with
  antialias: false (game3.js:3869); in WebGL that flag is
  creation-time only — no live-apply path exists short of
  recreating the renderer and every GPU resource with it.
  A row that only bites at the next boot would break the
  panel's own sub ("each of these takes effect the moment
  you choose it"). Excluded on that ground; if Will wants
  it anyway, it returns as an honestly-labelled
  next-boot row under a changed sub — his call, not made
  here.
- **Gamma / exposure.** The code configures no
  toneMapping and no outputColorSpace — there is no gamma
  parameter to expose, and inventing a color pipeline to
  create one is a renderer change, not a tuning surface.
  Brightness (#5) is the light knob the code really has.
- **Galaxy point SIZE / star point size** (PointsMaterial
  sizes 1.7 / 4.2): real and live-settable, but they are
  the same experiment as sky brightness at panel scale;
  excluded to keep the panel a science bench, not a
  parts bin. Recorded here so the exclusion is a decision
  on the record, not an oversight.

## 3. Panel shape

- Rows in .setrow, in this order: Render scale, View
  distance, Field of view, Fog distance, Brightness, Star
  density, Sky brightness, Galaxy density, Head-bob,
  Fullscreen. Sliders carry a value readout at the row's
  right (the cycle buttons already self-label;
  refreshMenuStates extends to write the slider readouts —
  degrees for FOV, ×N.N for multipliers, % for densities).
- The two widened cycle sets (#1, #2) keep their buttons
  and their refreshMenuStates labels (near / standard /
  far, plus "farther" for 5).
- The fog construction is extracted to one helper used by
  both fog sites (applyRealmPalette and game3.js:7075),
  so the multiplier cannot land in one scene and not the
  other.
- **Reset row:** "reset video defaults" ghost button in
  the btnrow (the bindings panel's reset is the idiom) —
  restores §1's defaults, re-applies every path at once,
  saves.
- The sub's sentence stands unchanged — after this build
  it is true of nine tuning rows instead of two.

## 4. Persistence and safety

- **Saved, like everything on the surface:** every new
  value joins SETTINGS under its own key and rides
  saveSettings() to "nova-phox-settings" — the existing
  rows' keeping (both current video knobs persist; a
  session-only science bench would be a new rule invented
  for this panel — see open question 1).
- **Clamping at apply, not at storage:** SETTINGS loads by
  raw Object.assign today, so a hand-edited or stale
  stored value reaches the apply sites unfiltered. Every
  apply path in §1 clamps to its stated range first (fov
  to 50–110, multipliers to their spans, densities to
  0–100 / 10–200). A value outside its range can never
  reach the renderer.
- **Realm crossings re-apply, never reset:** fog and
  brightness live inside applyRealmPalette, which realm
  entry already calls; the Workshop's lights register
  (viewPalette / workshopPalette) flows through the same
  site, so the multipliers compose with the Workshop's
  all-white / all-dark palettes exactly as they compose
  with every other realm's.

## 5. Hot files

- `page3.html` — #video-panel rows (sliders in the audio
  panel's markup shape), value readouts, reset button.
- `game3.js` — SETTINGS defaults + apply sites:
  RENDER_SCALES / VIEW_DISTANCES widened (10952–10963);
  refreshMenuStates video labels (10457–10463); camera
  creation reads SETTINGS.fov (3868); applyRealmPalette
  fog + light seams and the extracted fog helper (3968,
  7075); updateSkyForPalette sky-brightness seam
  (4103–4104) + glow opacities; buildSky /
  refreshSkyForRealm drawRange + per-galaxy count
  (4027, 4116ff); BOB_AMP at the camera step (11974);
  slider wiring in the video-panel block (10952ff) in the
  audio sliders' pattern.
- `test3.mjs` — pins: defaults reproduce today's constants
  (fov 74, fog ×1 = palette values, bob 0.055); clamping
  at each apply seam; drawRange count from density;
  per-galaxy count from SETTINGS at both sky call sites.
- Built artifacts regenerate via build3.py as usual.

## 6. How F-GAME-75's check reads against this design

Played path, on the shipping build, screenshot evidence
per row: open Esc → Video settings — nine tuning rows
beyond Fullscreen. Drag Field of view: the view widens
and narrows live, no reload. Fog distance: the realm's
fog wall visibly advances and retreats. Brightness: the
scene's light rises and falls. Star density to 0: the
sky empties of stars while the galaxies remain; Sky
brightness to 0: points and glows go dark together.
Galaxy density: on release, the galaxies' point clouds
thin and thicken. Head-bob to ×0: walk — the camera rides
steady; back to ×1: the stride bob returns. Cross a rift:
fog and brightness settings survive the crossing
(re-applied from the palette path, not reset). Reload the
page: every value is as left. That is the fixture's
"broad set, each taking effect live", made executable.

## 7. Open questions for Will — flagged, not decided here

1. **Saved vs session.** This design persists every knob
   in SETTINGS, following the panel's existing rule. "For
   science" may argue the opposite — experiments that
   reset on reload, so a player can wreck the sky and
   recover by refreshing. If Will wants the tuning rows
   session-only, the persistence section inverts for the
   new rows (the original two keep their keeping); the
   design's seams are identical either way.
2. **The widened sets on the original two rows.** Render
   scale gains supersampling steps (1.25 / 1.5) and a
   lower floor (0.35); view distance gains "farther" (5).
   If Will wants the two shipped rows frozen exactly as
   they cycle today, the widening drops and all new
   science stands below them — the rest of the design is
   unaffected.
