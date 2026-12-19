# Nova Fox — MODULES

Copyright Phext, Inc.

The grid: 10 families × 10 modules × 4 template methods = 400 methods. Each module is 4 template methods + its data scrolls; the second coordinate group addresses per-template instance data.

## 1 · KERNEL — pure functions, no state, callable by every module
1.1 Twelfths — the twelve-stage time math
1.2 Scent Classes — S-GLIMMER, S-EMBER, S-GROWTH, S-COLD, S-METAL tables
1.3 Recall Glow — candLegsRecallGlow and kin, kept once
1.4 Random — seeded RNG, shuffles, picks
1.5 Geometry — boxes, arcs, twelfths fill, hex shapes
1.6 Strings — names, labels, formatting
1.7 Hash & Stamp — lite hashes, NF stamps, manifests
1.8 Queues — typed message queues, one-shot pending lists; the four lanes (Input / Sense / Sync / Persist)
1.9 Handles — cold-data handles, asset lookup by name
1.10 Numbers — clamps, curves, easing, ranges

## 2 · BOOT & SHELL — runs once, then leaves the frame path
2.1 Loader — lite loader, module assembly order
2.2 Intro — the opening, Joy's first card
2.3 Narration — narration parts and voice lists
2.4 Page Frame — the HTML shell, canvas, HUD frame
2.5 Assets — three.js and asset intake
2.6 Fonts & Text — love font, text rendering setup
2.7 Settings — options, volumes, toggles store
2.8 Sign-In — the SSO card and session start
2.9 Main — the entry point, boot sequence
2.10 Credits — the "what the world is made of" page

## 3 · WORLD — the place everything stands on
3.1 Realms — realm registry, realm switching
3.2 Terrain — ground, slopes, the slope record
3.3 Fields — patchField, field growth
3.4 Water — rivers, ponds, crossings
3.5 Melt — melt systems, thaw
3.6 Tunnels — tunnelKey, passages between realms
3.7 Prince — the prince's systems
3.8 Captain — the captain's systems
3.9 Sky & Weather — light, weather, day staging
3.10 Gates — portal codes, realm doors, crossings

## 4 · RENDER — reads the snapshot, writes nothing back
4.1 Render Core — the render heart
4.2 Cull — frustum and distance culling
4.3 Batch — draw-list build, sort by material + scent class
4.4 Materials — materials, galaxy material, form materials
4.5 Lighting — light sources, dissipating sparks light
4.6 Sparks & Particles — trails at/behind the fox
4.7 Camera — camera moves, framing
4.8 Three Bridge — the three.js boundary
4.9 Visual Bar — the action bar and its folds
4.10 Glass & Post — glass, overlays, post effects

## 5 · SIMULATION — fixed step, writes state arrays, never draws
5.1 Step — the fixed-step loop
5.2 Solver — the solver
5.3 Physics — movement, forces, transitions weight
5.4 Collision — hits, wards, immunity
5.5 Pathing — routes, seeking, wandering
5.6 Spawner — arrivals, respawn at full HP
5.7 Speedrun — speedrun state and one-shot events
5.8 Timing — clocks, staging timers, AFK rules
5.9 Difficulty — pressure, boss pressure
5.10 AI Ticks — actor decision ticks

## 6 · ACTORS — each actor family its own state
6.1 Fox — the player fox, movement lessons
6.2 Joy — Joy the guide, objective, rescue pull
6.3 Monsters — monster systems
6.4 Questgivers — givers and their cards
6.5 Bouncer — the Bouncer and his halo
6.6 Guardians — guardian dormancy, wardens
6.7 Creatures — small creatures, husks
6.8 Portraits — portrait plates and their staging
6.9 Bosses — boss immunity, boss encounters
6.10 Crowds — background actors, stands, watchers

## 7 · ECONOMY — ticks on sim events, not per frame
7.1 Economy Core — the economy heart
7.2 Items — item definitions and use
7.3 Collectibles — pickups
7.4 Prices — diag-price, charges, costs
7.5 Shop — the purchase board, flight unlock
7.6 Inventory — carried things, bags
7.7 Crafting — making, combining
7.8 Rewards — quest rewards, standings race
7.9 Trade — exchanges between actors
7.10 Notes — ecoNote and the economy log

## 8 · SENSORY — the six legs as channels; consumes the event queue
8.1 Scent — scent colour on events
8.2 Music — music, transitions touch
8.3 Voice — playRow voices, A10 envelopes, hums
8.4 Sound Mix — volumes, calm, audio balance
8.5 Touch — touch events, hand reaching, keyframes touch
8.6 Taste & Shape — taste mapped to shape, glyph fills
8.7 Time Staging — how events stage in twelfths for the senses
8.8 Smell Events — struck scents, swing scents, step scents
8.9 Sense Bus — the event queue all channels drain
8.10 Banter — Joy's lines, spoken flavour

## 9 · ROW FEATURES — one module per row band; a row touches the world only through gates
9.1 Rows 1–13 — Arrival band
9.2 Rows 14–26 — first systems band
9.3 Rows 27–39
9.4 Rows 40–52
9.5 Rows 53–65
9.6 Rows 66–78
9.7 Rows 79–91
9.8 Rows 92–104
9.9 Rows 105–117
9.10 Rows 118–129 + B/D rows — the far band

## 10 · STATE & INTERFACE — boundaries only
10.1 Persistence — save/load
10.2 Identity — the player-identity record, its renewal
10.3 Sync — multiplayer state
10.4 Ship Log — shiplog, standings, race state
10.5 Forms — sheets and panels
10.6 Input Keys — the bar, key bindings
10.7 Dial — the portal dial, menus dials
10.8 Menus — menufold, boardfold, menu flow
10.9 Feedback — toasts, correction holds
10.10 Telemetry — probes' home, diagnostics out

<!-- F6-GENERATED:BEGIN - generated by redesign/docs-gen.py from nova-fox.phext; do not hand-edit numbers inside this block -->

## Generated from the phext (F6)

Generated at EE 5700 by `redesign/docs-gen.py` from `nova-fox.phext` (SHA-256 `9d68b04696fc2cc3fedaec522f3b0f663a5dfd3b5882e184e67d5790ea16e88a`). Every number below is recomputed from the phext on each run; recompute by running the generator.

- Phext bytes: 2,896,637
- Non-empty scrolls: 3,584
- Body bytes (sum of non-empty scroll bodies): 2,854,798
- Kind census (D9): kind 1 = 3,264, kind 2 = 130, kind 3 = 130, kind 4 = 60
- Module-index scrolls (kind 2): 130 - 85 modules, 45 sub-modules
- Residue scrolls (kind 4, family 11): 60

### Per-family non-empty scroll counts

- Family 1: 307
- Family 2: 255
- Family 3: 575
- Family 4: 339
- Family 5: 318
- Family 6: 258
- Family 7: 234
- Family 8: 252
- Family 9: 619
- Family 10: 367
- Family 11: 60

### Module index (kind-2 scrolls, coordinate order)

- `1.2.1/1.1.1/1.1.2` (module) # 1.2 Scent Classes — family 1 KERNEL
- `1.3.1/1.1.1/1.1.2` (module) # 1.3 Recall Glow — family 1 KERNEL
- `1.4.1/1.1.1/1.1.2` (module) # 1.4 Random — family 1 KERNEL
- `1.5.1/1.1.1/1.1.2` (module) # 1.5 Geometry — family 1 KERNEL
- `1.6.1/1.1.1/1.1.2` (module) # 1.6 Strings — family 1 KERNEL
- `1.7.1/1.1.1/1.1.2` (module) # 1.7.1 Hash, Stamp & Manifest — sub-module of 1.7 Hash & Stamp, family 1 KERNEL
- `1.7.1/1.1.2/1.1.2` (sub-module) # 1.7.2 World & Economy Glue — sub-module of 1.7 Hash & Stamp, family 1 KERNEL
- `1.7.1/1.1.3/1.1.2` (sub-module) # 1.7.3 Shape Frames — sub-module of 1.7 Hash & Stamp, family 1 KERNEL
- `1.7.1/1.1.4/1.1.2` (sub-module) # 1.7.4 Strokes & Gestures — sub-module of 1.7 Hash & Stamp, family 1 KERNEL
- `1.7.1/1.1.5/1.1.2` (sub-module) # 1.7.5 Pointer Capture — sub-module of 1.7 Hash & Stamp, family 1 KERNEL
- `1.7.1/1.1.6/1.1.2` (sub-module) # 1.7.6 Chunk Generation — sub-module of 1.7 Hash & Stamp, family 1 KERNEL
- `1.8.1/1.1.1/1.1.2` (module) # 1.8 Queues — family 1 KERNEL
- `2.1.1/1.1.1/1.1.2` (module) # 2.1 Loader — family 2 BOOT & SHELL
- `2.2.1/1.1.1/1.1.2` (module) # 2.2 Intro — family 2 BOOT & SHELL
- `2.3.1/1.1.1/1.1.2` (module) # 2.3 Narration — family 2 BOOT & SHELL
- `2.6.1/1.1.1/1.1.2` (module) # 2.6 Fonts & Text — family 2 BOOT & SHELL
- `2.7.1/1.1.1/1.1.2` (module) # 2.7 Settings — family 2 BOOT & SHELL
- `2.8.1/1.1.1/1.1.2` (module) # 2.8 Sign-In — family 2 BOOT & SHELL
- `2.10.1/1.1.1/1.1.2` (module) # 2.10 Credits — family 2 BOOT & SHELL
- `3.1.1/1.1.1/1.1.2` (module) # 3.1.1 Realm Registry & Visits — sub-module of 3.1 Realms, family 3 WORLD
- `3.1.1/1.1.2/1.1.2` (sub-module) # 3.1.2 Reports, Traces & TV Marks — sub-module of 3.1 Realms, family 3 WORLD
- `3.1.1/1.1.3/1.1.2` (sub-module) # 3.1.3 Realm Travel & Entry — sub-module of 3.1 Realms, family 3 WORLD
- `3.1.1/1.1.4/1.1.2` (sub-module) # 3.1.4 Realm Session Glue — sub-module of 3.1 Realms, family 3 WORLD
- `3.1.1/1.1.5/1.1.2` (sub-module) # 3.1.5 World Cells & Life — sub-module of 3.1 Realms, family 3 WORLD
- `3.1.1/1.1.6/1.1.2` (sub-module) # 3.1.6 Realm Palette & Light — sub-module of 3.1 Realms, family 3 WORLD
- `3.1.1/1.1.7/1.1.2` (sub-module) # 3.1.7 Realm Generation — sub-module of 3.1 Realms, family 3 WORLD
- `3.1.1/1.1.8/1.1.2` (sub-module) # 3.1.8 Chisel & Blocks — sub-module of 3.1 Realms, family 3 WORLD
- `3.1.1/1.1.9/1.1.2` (sub-module) # 3.1.9 Actor Positions & Poses — sub-module of 3.1 Realms, family 3 WORLD
- `3.1.1/1.1.10/1.1.2` (sub-module) # 3.1.10 Viewport Panes — sub-module of 3.1 Realms, family 3 WORLD
- `3.1.1/1.1.11/1.1.2` (sub-module) # 3.1.11 Scores & Status — sub-module of 3.1 Realms, family 3 WORLD
- `3.1.1/1.1.12/1.1.2` (sub-module) # 3.1.12 Multiplayer Realm State — sub-module of 3.1 Realms, family 3 WORLD
- `3.1.1/1.1.13/1.1.2` (sub-module) # 3.1.13 Snapshot Lines — sub-module of 3.1 Realms, family 3 WORLD
- `3.1.1/1.1.14/1.1.2` (sub-module) # 3.1.14 Dial & Lock — sub-module of 3.1 Realms, family 3 WORLD
- `3.2.1/1.1.1/1.1.2` (module) # 3.2 Terrain — family 3 WORLD
- `3.3.1/1.1.1/1.1.2` (module) # 3.3 Fields — family 3 WORLD
- `3.4.1/1.1.1/1.1.2` (module) # 3.4 Water — family 3 WORLD
- `3.5.1/1.1.1/1.1.2` (module) # 3.5 Melt — family 3 WORLD
- `3.6.1/1.1.1/1.1.2` (module) # 3.6 Tunnels — family 3 WORLD
- `3.7.1/1.1.1/1.1.2` (module) # 3.7 Prince — family 3 WORLD
- `3.8.1/1.1.1/1.1.2` (module) # 3.8 Captain — family 3 WORLD
- `3.9.1/1.1.1/1.1.2` (module) # 3.9 Sky & Weather — family 3 WORLD
- `3.10.1/1.1.1/1.1.2` (module) # 3.10 Gates — family 3 WORLD
- `4.1.1/1.1.1/1.1.2` (module) # 4.1.1 Dial & Solver Surfaces — sub-module of 4.1 Render Core, family 4 RENDER
- `4.1.1/1.1.2/1.1.2` (sub-module) # 4.1.2 Render Glue & Utilities — sub-module of 4.1 Render Core, family 4 RENDER
- `4.1.1/1.1.3/1.1.2` (sub-module) # 4.1.3 Portraits, Meshes & Glyphs — sub-module of 4.1 Render Core, family 4 RENDER
- `4.1.1/1.1.4/1.1.2` (sub-module) # 4.1.4 Viewport & Rift View — sub-module of 4.1 Render Core, family 4 RENDER
- `4.1.1/1.1.5/1.1.2` (sub-module) # 4.1.5 Frame, Raster & Trails — sub-module of 4.1 Render Core, family 4 RENDER
- `4.1.1/1.1.6/1.1.2` (sub-module) # 4.1.6 Panels & Boards — sub-module of 4.1 Render Core, family 4 RENDER
- `4.1.1/1.1.7/1.1.2` (sub-module) # 4.1.7 World Scroll Fields — sub-module of 4.1 Render Core, family 4 RENDER
- `4.1.1/1.1.8/1.1.2` (sub-module) # 4.1.8 Guides & Lessons — sub-module of 4.1 Render Core, family 4 RENDER
- `4.1.1/1.1.9/1.1.2` (sub-module) # 4.1.9 Bars, Speedrun & Debug Surfaces — sub-module of 4.1 Render Core, family 4 RENDER
- `4.1.1/1.1.10/1.1.2` (sub-module) # 4.1.10 Form Canvas — sub-module of 4.1 Render Core, family 4 RENDER
- `4.1.1/1.1.11/1.1.2` (sub-module) # 4.1.11 Scroll Text & Phext Parsing — sub-module of 4.1 Render Core, family 4 RENDER
- `4.4.1/1.1.1/1.1.2` (module) # 4.4 Materials — family 4 RENDER
- `4.5.1/1.1.1/1.1.2` (module) # 4.5 Lighting — family 4 RENDER
- `4.6.1/1.1.1/1.1.2` (module) # 4.6 Sparks & Particles — family 4 RENDER
- `4.7.1/1.1.1/1.1.2` (module) # 4.7 Camera — family 4 RENDER
- `4.9.1/1.1.1/1.1.2` (module) # 4.9 Visual Bar — family 4 RENDER
- `4.10.1/1.1.1/1.1.2` (module) # 4.10 Glass & Post — family 4 RENDER
- `5.1.1/1.1.1/1.1.2` (module) # 5.1.1 Step Core & Glue — sub-module of 5.1 Step, family 5 SIMULATION
- `5.1.1/1.1.2/1.1.2` (sub-module) # 5.1.2 Grain & Atmosphere Steps — sub-module of 5.1 Step, family 5 SIMULATION
- `5.1.1/1.1.3/1.1.2` (sub-module) # 5.1.3 Actor & Guide Steps — sub-module of 5.1 Step, family 5 SIMULATION
- `5.1.1/1.1.4/1.1.2` (sub-module) # 5.1.4 World Passage Steps — sub-module of 5.1 Step, family 5 SIMULATION
- `5.1.1/1.1.5/1.1.2` (sub-module) # 5.1.5 Combat Steps — sub-module of 5.1 Step, family 5 SIMULATION
- `5.1.1/1.1.6/1.1.2` (sub-module) # 5.1.6 Creature Steps — sub-module of 5.1 Step, family 5 SIMULATION
- `5.1.1/1.1.7/1.1.2` (sub-module) # 5.1.7 Viewport & UI Steps — sub-module of 5.1 Step, family 5 SIMULATION
- `5.1.1/1.1.8/1.1.2` (sub-module) # 5.1.8 Multiplayer Steps — sub-module of 5.1 Step, family 5 SIMULATION
- `5.2.1/1.1.1/1.1.2` (module) # 5.2 Solver — family 5 SIMULATION
- `5.3.1/1.1.1/1.1.2` (module) # 5.3 Physics — family 5 SIMULATION
- `5.4.1/1.1.1/1.1.2` (module) # 5.4 Collision — family 5 SIMULATION
- `5.5.1/1.1.1/1.1.2` (module) # 5.5 Pathing — family 5 SIMULATION
- `5.6.1/1.1.1/1.1.2` (module) # 5.6 Spawner — family 5 SIMULATION
- `5.7.1/1.1.1/1.1.2` (module) # 5.7 Speedrun — family 5 SIMULATION
- `5.8.1/1.1.1/1.1.2` (module) # 5.8.1 Transit — sub-module of 5.8 Timing, family 5 SIMULATION
- `5.8.1/1.1.2/1.1.2` (sub-module) # 5.8.2 Actor Ticks — sub-module of 5.8 Timing, family 5 SIMULATION
- `5.8.1/1.1.3/1.1.2` (sub-module) # 5.8.3 System Ticks — sub-module of 5.8 Timing, family 5 SIMULATION
- `5.8.1/1.1.4/1.1.2` (sub-module) # 5.8.4 Tick Tables & Glue — sub-module of 5.8 Timing, family 5 SIMULATION
- `5.8.1/1.1.5/1.1.2` (sub-module) # 5.8.5 World Tick — sub-module of 5.8 Timing, family 5 SIMULATION
- `5.9.1/1.1.1/1.1.2` (module) # 5.9 Difficulty — family 5 SIMULATION
- `6.1.1/1.1.1/1.1.2` (module) # 6.1 Fox — family 6 ACTORS
- `6.2.1/1.1.1/1.1.2` (module) # 6.2 Joy — family 6 ACTORS
- `6.3.1/1.1.1/1.1.2` (module) # 6.3.1 Kinds, Voices & Registry — sub-module of 6.3 Monsters, family 6 ACTORS
- `6.3.1/1.1.2/1.1.2` (sub-module) # 6.3.2 Combat & Damage — sub-module of 6.3 Monsters, family 6 ACTORS
- `6.3.1/1.1.3/1.1.2` (sub-module) # 6.3.3 Mesh Construction — sub-module of 6.3 Monsters, family 6 ACTORS
- `6.3.1/1.1.4/1.1.2` (sub-module) # 6.3.4 Mesh Sync & State — sub-module of 6.3 Monsters, family 6 ACTORS
- `6.3.1/1.1.5/1.1.2` (sub-module) # 6.3.5 Perception & Contact — sub-module of 6.3 Monsters, family 6 ACTORS
- `6.3.1/1.1.6/1.1.2` (sub-module) # 6.3.6 Carrying & Rifts — sub-module of 6.3 Monsters, family 6 ACTORS
- `6.3.1/1.1.7/1.1.2` (sub-module) # 6.3.7 Movement & Kinematics — sub-module of 6.3 Monsters, family 6 ACTORS
- `6.4.1/1.1.1/1.1.2` (module) # 6.4 Questgivers — family 6 ACTORS
- `6.5.1/1.1.1/1.1.2` (module) # 6.5 Bouncer — family 6 ACTORS
- `6.6.1/1.1.1/1.1.2` (module) # 6.6 Guardians — family 6 ACTORS
- `6.7.1/1.1.1/1.1.2` (module) # 6.7 Creatures — family 6 ACTORS
- `6.8.1/1.1.1/1.1.2` (module) # 6.8 Portraits — family 6 ACTORS
- `6.9.1/1.1.1/1.1.2` (module) # 6.9 Bosses — family 6 ACTORS
- `6.10.1/1.1.1/1.1.2` (module) # 6.10 Crowds — family 6 ACTORS
- `7.1.1/1.1.1/1.1.2` (module) # 7.1 Economy Core — family 7 ECONOMY
- `7.2.1/1.1.1/1.1.2` (module) # 7.2 Items — family 7 ECONOMY
- `7.3.1/1.1.1/1.1.2` (module) # 7.3 Collectibles — family 7 ECONOMY
- `7.4.1/1.1.1/1.1.2` (module) # 7.4 Prices — family 7 ECONOMY
- `7.5.1/1.1.1/1.1.2` (module) # 7.5 Shop — family 7 ECONOMY
- `7.7.1/1.1.1/1.1.2` (module) # 7.7 Crafting — family 7 ECONOMY
- `7.9.1/1.1.1/1.1.2` (module) # 7.9 Trade — family 7 ECONOMY
- `7.10.1/1.1.1/1.1.2` (module) # 7.10 Notes — family 7 ECONOMY
- `8.1.1/1.1.1/1.1.2` (module) # 8.1 Scent — family 8 SENSORY
- `8.2.1/1.1.1/1.1.2` (module) # 8.2 Music — family 8 SENSORY
- `8.3.1/1.1.1/1.1.2` (module) # 8.3 Voice — family 8 SENSORY
- `8.4.1/1.1.1/1.1.2` (module) # 8.4 Sound Mix — family 8 SENSORY
- `8.5.1/1.1.1/1.1.2` (module) # 8.5 Touch — family 8 SENSORY
- `8.7.1/1.1.1/1.1.2` (module) # 8.7 Time Staging — family 8 SENSORY
- `8.10.1/1.1.1/1.1.2` (module) # 8.10 Banter — family 8 SENSORY
- `9.1.1/1.1.1/1.1.2` (module) # 9.1 Rows 1–13 — family 9 ROW FEATURES
- `9.2.1/1.1.1/1.1.2` (module) # 9.2 Rows 14–26 — family 9 ROW FEATURES
- `9.3.1/1.1.1/1.1.2` (module) # 9.3 Rows 27–39 — family 9 ROW FEATURES
- `9.4.1/1.1.1/1.1.2` (module) # 9.4 Rows 40–52 — family 9 ROW FEATURES
- `9.5.1/1.1.1/1.1.2` (module) # 9.5 Rows 53–65 — family 9 ROW FEATURES
- `9.6.1/1.1.1/1.1.2` (module) # 9.6 Rows 66–78 — family 9 ROW FEATURES
- `9.7.1/1.1.1/1.1.2` (module) # 9.7 Rows 79–91 — family 9 ROW FEATURES
- `9.8.1/1.1.1/1.1.2` (module) # 9.8 Rows 92–104 — family 9 ROW FEATURES
- `9.9.1/1.1.1/1.1.2` (module) # 9.9 Rows 105–117 — family 9 ROW FEATURES
- `9.10.1/1.1.1/1.1.2` (module) # 9.10 Rows 118–129 + B/D rows — family 9 ROW FEATURES
- `10.1.1/1.1.1/1.1.2` (module) # 10.1 Persistence — family 10 STATE & INTERFACE
- `10.2.1/1.1.1/1.1.2` (module) # 10.2 Identity — family 10 STATE & INTERFACE
- `10.3.1/1.1.1/1.1.2` (module) # 10.3 Sync — family 10 STATE & INTERFACE
- `10.4.1/1.1.1/1.1.2` (module) # 10.4 Ship Log — family 10 STATE & INTERFACE
- `10.5.1/1.1.1/1.1.2` (module) # 10.5 Forms — family 10 STATE & INTERFACE
- `10.6.1/1.1.1/1.1.2` (module) # 10.6 Input Keys — family 10 STATE & INTERFACE
- `10.7.1/1.1.1/1.1.2` (module) # 10.7 Dial — family 10 STATE & INTERFACE
- `10.8.1/1.1.1/1.1.2` (module) # 10.8 Menus — family 10 STATE & INTERFACE
- `10.9.1/1.1.1/1.1.2` (module) # 10.9 Feedback — family 10 STATE & INTERFACE
- `10.10.1/1.1.1/1.1.2` (module) # 10.10 Telemetry — family 10 STATE & INTERFACE

### Residue - family 11 (kind-4 scrolls)

Family 11 holds 60 residue scrolls, counted from the current phext. Reconciled at EE 5661 (panel fix F10): the placement-v2 residue list (36 entries) records a different placement pass - 4 of its entries are residue here, 32 are placed in this phext, and the remaining 56 scrolls below were placed under v2's rules. The record of record is redesign/f10-residue-manifest.json; redesign/f10-residue-check.py enforces it in the unit gate.

- `11.1.1/8.1.1/1.1.4` // RESIDUE — owner unresolved, not guessed into a module
- `11.1.2/8.1.1/1.1.4` // RESIDUE — owner unresolved, not guessed into a module
- `11.1.3/8.1.1/1.1.4` // RESIDUE — owner unresolved, not guessed into a module
- `11.1.4/8.1.1/1.1.4` // RESIDUE — owner unresolved, not guessed into a module
- `11.1.5/8.1.1/1.1.4` // RESIDUE — owner unresolved, not guessed into a module
- `11.1.6/8.1.1/1.1.4` // RESIDUE — owner unresolved, not guessed into a module
- `11.1.7/8.1.1/1.1.4` // RESIDUE — owner unresolved, not guessed into a module
- `11.1.8/8.1.1/1.1.4` // RESIDUE — owner unresolved, not guessed into a module
- `11.1.9/8.1.1/1.1.4` // RESIDUE — owner unresolved, not guessed into a module
- `11.1.10/8.1.1/1.1.4` // RESIDUE — owner unresolved, not guessed into a module
- `11.1.11/8.1.1/1.1.4` // RESIDUE — owner unresolved, not guessed into a module
- `11.1.12/8.1.1/1.1.4` // RESIDUE — owner unresolved, not guessed into a module
- `11.1.13/8.1.1/1.1.4` // RESIDUE — owner unresolved, not guessed into a module
- `11.1.14/8.1.1/1.1.4` // RESIDUE — owner unresolved, not guessed into a module
- `11.1.15/8.1.1/1.1.4` // RESIDUE — owner unresolved, not guessed into a module
- `11.1.16/8.1.1/1.1.4` // RESIDUE — owner unresolved, not guessed into a module
- `11.1.17/8.1.1/1.1.4` // RESIDUE — owner unresolved, not guessed into a module
- `11.1.18/8.1.1/1.1.4` // RESIDUE — owner unresolved, not guessed into a module
- `11.1.19/8.1.1/1.1.4` // RESIDUE — owner unresolved, not guessed into a module
- `11.1.20/8.1.1/1.1.4` // RESIDUE — owner unresolved, not guessed into a module
- `11.1.21/8.1.1/1.1.4` // RESIDUE — owner unresolved, not guessed into a module
- `11.1.22/8.1.1/1.1.4` // RESIDUE — owner unresolved, not guessed into a module
- `11.1.23/8.1.1/1.1.4` // RESIDUE — owner unresolved, not guessed into a module
- `11.1.24/8.1.1/1.1.4` // RESIDUE — owner unresolved, not guessed into a module
- `11.1.25/8.1.1/1.1.4` // RESIDUE — owner unresolved, not guessed into a module
- `11.1.26/8.1.1/1.1.4` // RESIDUE — owner unresolved, not guessed into a module
- `11.1.27/8.1.1/1.1.4` // RESIDUE — owner unresolved, not guessed into a module
- `11.1.28/8.1.1/1.1.4` // RESIDUE — owner unresolved, not guessed into a module
- `11.1.29/8.1.1/1.1.4` // RESIDUE — owner unresolved, not guessed into a module
- `11.1.30/8.1.1/1.1.4` // RESIDUE — owner unresolved, not guessed into a module
- `11.1.31/8.1.1/1.1.4` // RESIDUE — owner unresolved, not guessed into a module
- `11.1.32/8.1.1/1.1.4` // RESIDUE — owner unresolved, not guessed into a module
- `11.1.33/8.1.1/1.1.4` // RESIDUE — owner unresolved, not guessed into a module
- `11.1.34/8.1.1/1.1.4` // RESIDUE — owner unresolved, not guessed into a module
- `11.1.35/8.1.1/1.1.4` // RESIDUE — owner unresolved, not guessed into a module
- `11.1.36/8.1.1/1.1.4` // RESIDUE — owner unresolved, not guessed into a module
- `11.1.37/8.1.1/1.1.4` // RESIDUE — owner unresolved, not guessed into a module
- `11.1.38/8.1.1/1.1.4` // RESIDUE — owner unresolved, not guessed into a module
- `11.1.39/8.1.1/1.1.4` // RESIDUE — owner unresolved, not guessed into a module
- `11.1.40/8.1.1/1.1.4` // RESIDUE — owner unresolved, not guessed into a module
- `11.1.41/8.1.1/1.1.4` // RESIDUE — owner unresolved, not guessed into a module
- `11.1.42/8.1.1/1.1.4` // RESIDUE — owner unresolved, not guessed into a module
- `11.1.43/8.1.1/1.1.4` // RESIDUE — owner unresolved, not guessed into a module
- `11.1.44/8.1.1/1.1.4` // RESIDUE — owner unresolved, not guessed into a module
- `11.1.45/8.1.1/1.1.4` // RESIDUE — owner unresolved, not guessed into a module
- `11.1.46/8.1.1/1.1.4` // RESIDUE — owner unresolved, not guessed into a module
- `11.1.47/8.1.1/1.1.4` // RESIDUE — owner unresolved, not guessed into a module
- `11.1.48/8.1.1/1.1.4` // RESIDUE — owner unresolved, not guessed into a module
- `11.1.49/8.1.1/1.1.4` // RESIDUE — owner unresolved, not guessed into a module
- `11.1.50/8.1.1/1.1.4` // RESIDUE — owner unresolved, not guessed into a module
- `11.1.51/8.1.1/1.1.4` // RESIDUE — owner unresolved, not guessed into a module
- `11.1.52/8.1.1/1.1.4` // RESIDUE — owner unresolved, not guessed into a module
- `11.1.53/8.1.1/1.1.4` // RESIDUE — owner unresolved, not guessed into a module
- `11.1.54/8.1.1/1.1.4` // RESIDUE — owner unresolved, not guessed into a module
- `11.1.55/8.1.1/1.1.4` // RESIDUE — owner unresolved, not guessed into a module
- `11.1.56/8.1.1/1.1.4` // RESIDUE — owner unresolved, not guessed into a module
- `11.1.57/8.1.1/1.1.4` // RESIDUE — owner unresolved, not guessed into a module
- `11.1.58/8.1.1/1.1.4` // RESIDUE — owner unresolved, not guessed into a module
- `11.1.59/8.1.1/1.1.4` // RESIDUE — owner unresolved, not guessed into a module
- `11.1.60/8.1.1/1.1.4` // RESIDUE — owner unresolved, not guessed into a module

<!-- F6-GENERATED:END -->
