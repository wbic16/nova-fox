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
