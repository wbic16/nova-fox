# RECON — Nova Fox quest givers: the ten seams (EE 1575)

- **Stamp:** EE 1575 (recon executed and verified at EE 1575).
- **Task:** F-GAME-84 quest givers — recon only, no game code edited, no branch created.
- **Evidence class:** read-back — every name below was read from the current
  `exo` head tree on aletheia-core and from the local cast / design / fixture files.
- **Tree used:** hub `~/nf-repo` (clone of `wbic16/nova-fox@exo`),
  head commit `75a50f867b8ad130fa1296c87c2ed81366c877ce`
  ("75a50f8 demo110: producer harness build EE1571 — slope-probe entry hp pin
  to full before foxSnapBefore (EE1570 diagnosis of Jenkins #116)"),
  branch `exo`. Newest build tree: `builds/demo110`. All game citations below
  are `builds/demo110/{game3.js,world.js,economy.js,collectibles.js,identity.js,banter.js,page3.html}`
  unless a module is named. Line numbers are demo110's.
- **Cast source of record:** `~/workspace/nova-fox/QUEST-GIVERS-CAST.md`
  (Emi Prime's eleven, relayed by Will 2026-11-29 ~15:37 CST) — names and role
  lines used verbatim in the companion fixture extension and design §6.

---

## 1. Homecoming system

- **Where the data lives:** NOT in the repo. The registry is server-side in
  nova-phox-world: index scroll at `COLLECT_REGISTRY_COORD = "1.1.1/1.1.6/1.1.1"`
  (`collectibles.js:18`), one record scroll per character at
  `collectRecordCoord(k) = "1.1.1/1.2.1/<k>"`. The client reads it back at runtime:
  `collectReadBack()` / `collectFetchText(coord)` (game3.js:2887 ff., COLLECT-ENC
  block game3.js:2823–3072), populating `BACKEND.collectRows` (entries actually
  read back) and `BACKEND.collectTotal` (the registry header's count — the "77"
  is the registry's number, never hardcoded client-side).
- **Registry shapes (collectibles.js, pure logic):** index lines
  `entry|<k>|<character id>|<record coordinate>|<realm name>` parsed by
  `parseCollectRegistryIndex()`; record lines
  `collectible|<id>|<name>|<realm name>` (+ optional `aliases|`, `home-coordinate|`,
  `provenance|`, `section|`) parsed by `parseCollectRecord()`; display name/epithet
  split by `collectNameParts()` ("Name — Epithet").
- **Placements:** deterministic, `placementsForRealm(entries)` (collectibles.js):
  per realm, entries in registry order (`k` ascending); start cell =
  `collectCellFor(id)` = FNV-1a-64 of the id mod 9216 over the 96×96 grid
  `COLLECT_GRID_MIN = -16`, `COLLECT_GRID_N = 96`, probing forward by
  `COLLECT_STRIDE = 613` until free and clear of the Arrival clearing
  (`collectClearOfArrival`: Chebyshev distance from (8,8) > 7). Standing height
  is NOT in the placement: glue uses `surfaceStandY(realm, bx, bz)`.
- **How a "meet" registers:** proximity only — no key, no click.
  `collectTick()` (game3.js:2981), called every frame (game3.js:12018), runs
  `nearestMeeting(collectPlacements(state.realm), state.pos.x, state.pos.z)`
  (collectibles.js) with `COLLECT_MEET_RANGE = 3.2` blocks. Edge-triggered via
  `collectNearId` (standing inside does not re-fire). A character whose record
  has not been read back yet (`collectRecords` Map) is not met early.
  `collectMeet(entry)` (game3.js) plays the meeting beat as a `toast()` of
  `collectBeatText(record, variant, ee)` — variants `first` / `queued` /
  `returning` from `collectVariantFor(state, id)` — once per variant per session
  (`collectBeaten` Map), and only a `first` meeting posts:
  `collectPost(entry, queued)` → `POST /api/v2/collect` (gateway check-and-set).
  Offline/refused meetings queue via `queueCollect()` and persist in
  `LS "nova-phox-collect-queue"` (`collectPersistQueue()`); `collectFlushQueue()`
  reposts oldest-first on reconnect.
- **The met counter behind "Brought home: N of 77":**
  `collectBoardLine(state, total)` (collectibles.js:247) =
  `` `Brought home: ${Object.keys(state.grants).length} of ${total}` ``;
  glue wrapper `collectBoardLineNow()` (game3.js, COLLECT-ENC end). It surfaces
  in the status line (game3.js:9226, appended to the Quest segment) and in the
  Homecoming book header state (`renderCollectBook()` → `#menu-collect-state`).
- **Met-set shape — does it record order/time?** The truth is the per-user
  collection scroll (server), parsed by `parseCollectionScroll()`:
  lines `collected|<character id>|<realm name>|<EE at landing>` →
  `state.grants` = plain object `{ characterId -> EE }` (see `newCollectState()`,
  `applyCollectAnswer()`). So: **per-character landing EE is recorded; meet
  order is NOT** (object key order is not a designed record, the queue is the
  only ordered structure and it holds only unlanded meetings, with no
  timestamps: entries are exactly `{character, queued: true}` —
  `collectQueuedEntry()`). There is **no "overdue" concept anywhere**: the book
  (`collectBookLines()`) derives per realm only home (name + EE), "met — coming
  home" (queued), and an unnamed waiting count.
- **Meshes/portraits:** `buildCollectMesh(entry)` (game3.js:3007) — a small
  block-built THREE.Group (body + head + eyes) in the gummy-bear idiom; colour =
  `paletteFor(realmId)` accent lerped toward accent2 by
  `collectFnv1a64(entry.id) % 100 / 100`; no per-character art assets exist.
  `syncCollectMeshes()` (game3.js:3025, frame loop game3.js:12017) stands each
  mesh at `(bx+0.5, surfaceStandY(...) - 0.01, bz+0.5)`, rotated to face the fox;
  collected characters STAY in the world (a meeting, not a removal).
  Portraits are a separate code-drawn system (`drawPortraitFor(who, canvas, opts)`,
  game3.js PORTRAITS-G12 block) used for Joy/guide surfaces — Homecoming
  characters have no individual portraits; their surface is the mesh + the book.

## 2. Narration beats

- **Definition sites (game3.js):** `playBeat(id)` (game3.js:1645) is a one-line
  door: `return narration.play(id)`. The queue engine is the `narration` object
  (game3.js:1318 ff.). Line texts: `const BEAT_LINES = { … }` (game3.js:1716) —
  keys `BEAT-arrival`, `BEAT-cross-ashfall`, `BEAT-cross-nova`, `BEAT-pocket`,
  `BEAT-stay`, `BEAT-flip-up/down`, `BEAT-border-up`, `BEAT-barrow`, `BEAT-quest`,
  `BEAT-guardian-contact`, `BEAT-strike-kill`, `BEAT-guardian-kill`, `BEAT-death`,
  `BEAT-fall`, `BEAT-wash`, `BEAT-sandmelt`, `BEAT-dance`. Guide-spine beats are
  a different ID family (`N-01`…`N-09`, mapped by `GUIDE_BEATS`, game3.js:1702).
  Two beats deliberately have NO `BEAT_LINES` entry: `BEAT-border-down` (silent)
  and `BEAT-strike-hold` (no dialogue).
- **How a beat is fired:** the fire site does both halves —
  `playBeat("BEAT-x")` for voice and `toast(BEAT_LINES["BEAT-x"], ms)` for text
  (pattern at every site, e.g. game3.js:5876, 12073, 12087). `narration.play(id)`
  (game3.js:1456): refuses when `!this.ready(id)` or muted, dedupes against
  speaking/queued, pushes `{id, at, event: id.startsWith("BEAT-")}`, and pumps
  only after the first user gesture (`narration.unlock()` on pointerdown/keydown,
  capture phase). Event beats expire: `pump()` drops event entries older than
  `EVENT_MAX_AGE_MS = 10000` unless in `EVENT_KEEP`
  (`BEAT-cross-ashfall`, `BEAT-cross-nova`, `BEAT-pocket`, `BEAT-barrow`, `BEAT-quest`).
- **Text-degrade when no take exists:** `narration.ready(id)` is true only when
  `NARRATION_AUDIO[id]` exists (full build) or the Lite manifest `NF_LITE.files[id]`
  carries it and the beat is not in `voiceDown`. With no take, `play()` returns
  false and nothing queues — **the toast already shown by the fire site carries
  the moment** ("a beat that cannot play still reads true", BEAT_LINES header
  comment). A failed Lite fetch marks the beat `voiceDown` and drops it; a lost
  voice never wedges the queue. New giver beats therefore need: a `BEAT_LINES`
  entry + `toast()` at the fire site (mandatory), and a take only as a recording
  leg — exactly the shipped degrade.

## 3. HUD quest line

There are TWO surfaces, and the distinction matters for the build:

- **`#objective` — the HUD quest line proper.** Written only by
  `updateObjective()` (game3.js:8798). States, in priority order:
  (a) `sub.questDone` → `"The map is yours now. Explore."`;
  (b) guide done / no step → `"Objective: the Deep Stone, east of Arrival"`;
  (c) per-guide-step strings (`"Objective: " + …` — move / handover / fight /
  numbers / bridge / ashfall / gravity / gesture / quest variants, fallback
  `"listen to Joy"`). Callers: `renderGuide()`, `guideAdvance()`, `syncHud()`.
  The guide chain that feeds it: `GUIDE` array (game3.js:8559) +
  `guideCurrent()` / `guideAdvance()` / `guideNotify(kind)` / `saveGuide()` /
  `restoreGuide()` (persisted at `localStorage "nova-phox-guide"` =
  `{step, done}` beside `state.guideStep` / `state.guideDone`).
- **`#questline` — the board/status-panel quest line** (page3.html:821,
  initial text "The Deep Stone waits in the Unexpected Hall, east of Arrival.").
  Written only in `syncHud()` (game3.js:9164):
  `sub.questDone ? "The Deep Stone — reached. The hat is yours." : "The Deep Stone waits in the Unexpected Hall, east of Arrival."`
- The design's "HUD quest line" (§2 of QUEST-GIVERS-DESIGN.md) is `#objective`
  via `updateObjective()` — that is the seam a giver quest writes, and its
  post-Heart free state is exactly `"The map is yours now. Explore."`.
  `#questline` is Heart-quest-only today; a giver slice should not silently
  repurpose it (flagged in design §6).

## 4. Monster defeats

- **There is NO general defeat counter in demo110.** The only kill counter is
  `state.wispKills` (game3.js state init), incremented ONLY for
  `m.kind === "wisp"` (the training wisp). Nothing counts all defeats.
- **The defeat event seam (two duplicate sites + one shared helper):**
  `sub.strikeMonster(m, strikerCell)` (world.js:2465) returns `true` exactly on
  the killing blow (sets `m.alive = false`, `m.diedAt = this.tickCount`, writes
  the scar override `BLOCK.SCAR` and `this.log("scar", …)`). The view's killed
  branches: `tryStrike()` (game3.js:~6742) and `applyStrikeHit(m, landed)`
  (game3.js:6599 — the factored helper also used by the dash's
  `stepDashCombat()`). Both killed branches already do: `sfx.strikeKill()`,
  `playBeat(guardian ? "BEAT-guardian-kill" : "BEAT-strike-kill")`,
  `banterFire({type:"kill", kind, guardian, …})`, scar-chunk dirtying, the
  wisp-only counter + toast, `guideNotify("strike")`.
- **Realm / position context AT the event site: YES, fully available.**
  The monster object carries `m.kind`, `m.realmId`, `m.nativeRealmId`, `m.gx/m.gy`
  (Life cells), `m.id`; `monsterWorldPos(m)` (game3.js:5092) gives world position;
  `state.realm` is the fox's realm. The scar log line itself is
  `` `${realmById(m.realmId).name} ${bx},${bz}` `` (world.js strikeMonster).
  What does NOT exist is any *named-place* tag for a kill (see §7): realm is
  the finest shipped place context, plus the guardian/Hall special case.
- **The flux hook — GAP, stated plainly:** defeats do NOT charge flux in
  demo110. Economy flux (`eco.tokens`) accrues only by time:
  `accrue(eco, elapsed, …)` (economy.js:284) — drip (`tokensMinted`) and
  generator spew (`tokensSpewed`) — called from game3.js:12268, plus
  `sellMaterial()` gains. "Defeats charge flux" is a RULED direction for the
  ExoSand sand power (Will, EE 1539: "sand power is flux based, Fox charges
  when defeating monsters" — fixtures F-GAME-64/F-GAME-78 annotations), not a
  shipped mechanic. The quest-giver design's phrase "defeats already drive flux
  charging per EE 1563" describes the ruling, not the code. **Consequence:**
  a defeat-counting giver quest must count at the killed branches above with
  its own per-quest progress value (the design already permits exactly that);
  it must NOT claim to ride a shipped defeat→flux hook, because there is none.

## 5. Dig / carry

- **Materials record:** `eco.materials` — a plain object `{ BLOCK id -> count }`
  on the economy state (`newEconomyState()`, economy.js; sanitised on load by
  `loadEconomyState()` — unknown BLOCK ids dropped). The type table is
  `MATERIAL_DEFS` (economy.js:804): 15 types keyed by BLOCK id —
  1 GRASS, 2 DIRT, 3 STONE, 4 WOOD, 5 LEAF, 6 ASH, 7 REDROCK, 8 BASALT, 9 EMBER,
  10 BRICK, 13 CRYSTAL, 14 VAULT, 16 SANDSTONE, 17 MOSS, 18 SHALE — each
  `{block, name, flux, use}`. Accessors: `materialDef(block)`,
  `materialCount(eco, block)`, `addMaterial(eco, block, n)`,
  `heldMaterials(eco)` (the pack line / field-guide page read only this).
- **Where dig gains are recorded:** `addMaterial(eco, …)` is called ONLY in
  `tryChisel()` (game3.js:6787) — two yield paths: a placed block judged by
  `chiselYield(sub, …)` (`judge.placed` branch, game3.js:6826) and a base block
  on `sub.chiselBlock()` reporting `r.broke` (game3.js:6839, yield =
  `baseBlockAt(sub, …)`). Yield floats via `coinFloater("+N <name> — in your pack")`
  and persists via `persistEco()`. **`tryShapeStrike()` (game3.js:6514) yields
  NOTHING** — its broke branch writes the geometry line and reconciles, but
  never calls `addMaterial` (carve-only by design comment, game3.js:6484).
  So a "dig N of X" quest rides `eco.materials` deltas from the chisel only,
  with `state.realm` + cell coords in scope at the yield site.
- **Placing, one line:** `tryPlace()` (game3.js:6940) spends one unit of
  `selectedMaterial()` (decrement/delete in `eco.materials`, `persistEco()`),
  then `sub.setOverride(...)` + a queued geometry line — placed blocks stand
  for everyone.
- **Buyback/selling, one line:** `sellMaterial(eco, block, n|"all")`
  (economy.js:843) moves count → flux at `def.flux` per block in one step
  (panel seam: `sellMaterialFromPanel(block, n)`, game3.js:9329;
  `eco.lifetime.materialsSold` counts total sold).

## 6. Portals & realms

- **Realm list:** `REALMS` (world.js:86), 14 entries `{id, name, seed, open, coord[9]}`:
  `nova` Nova Prime [1×9]; `ashfall` Ashfall Haven; `ni-knight` Ni-Knight;
  `logos` Logos Prime; `elven` Elven Path; `orchid` Orchid Flow;
  `halycon` Halycon Vector; `delta` Delta Wood; `willow` Best Willow;
  `plain` Plain View; `trust` Trust Fall; plus three tune-only realms NOT in
  the map's `PORTAL_ORDER` (game3.js:10458 — the eleven offered:
  trust, ashfall, logos, willow, elven, delta, halycon, ni-knight, orchid,
  plain, nova): `workshop` The Workshop coord [168×9], `blade-guide`
  The Blade Guide [666×9], `jenny-codex` The Jenny Codex [8,6,7,5,3,9,7,3,6].
  Lookup: `realmById(id)`, `realmName(id)` (game3.js).
- **Arrival points:** `ARRIVAL` (world.js:167) — every realm, including the
  three tune-only realms, arrives at block `{x: 8, z: 8}`. Glue:
  `respawnAtArrival()` (game3.js:5934) stands the fox on the surface at the
  current realm's Arrival.
- **How portal opening is recorded:** opening itself (`openRift(target)`,
  game3.js:~7372; panel rows call it via `[data-portal]` handlers) is NOT
  logged and NOT counted. **Crossing** is recorded three ways:
  (a) in `doCross()` (game3.js:~7980): `identityEnterRealm(target.realmId)`,
  `sub.log("cross", …)` (score op `cross: 100`, §8), and for portal-code
  targets `state.lastPortal = {code, kind}` + `sub.log("portal", …,
  "portal code <code> (<kind>) crossed")` — `state.lastPortal` holds only the
  LAST portal-code crossing (game3.js:103, exposed as `portalState()`);
  (b) portal codes themselves: `PORTAL_CODES` (world.js:205) —
  666 blade-guide, 867 call, 539 weave, 314 round, 168 workshop —
  resolved by `portalCodeFor(chord)` / `chordTarget()`; (c) the dial path
  `dialArrive(realmId)` (game3.js:~8307) also calls `identityEnterRealm()`.
  There is **no cumulative portal-open or portal-cross counter**.
- **Per-life visited-realms set (the viewports' source):** identity.js —
  `st.visitedLife` (array, insertion order), written by `noteVisited(st, realmId)`
  (identity.js:331; **the Workshop is never recorded**), reset by
  `beginLife(st, realmId)` (identity.js:337). Glue: `identityEnterRealm(realmId)`
  (game3.js:1999 — `noteVisited` + `persistIdentity()`), called on every
  arrival path (crossings, dial, spawn); normal respawn resets via
  `identityRespawnReset()` → `beginLife`; Hardcore death freezes the ended
  life into `st.lastLifeVisited` (`applyDeath()`). Consumers:
  `viewportList(st, broken)` (identity.js:384) — one Workshop viewport per
  visited realm (+ the golden death viewport). A second, separate visited set
  exists in banter: `bs.visitedRealms` (banter.js:171, persisted in the banter
  snapshot at `LS "nova-phox-banter"` via `banterPersist()`) — Joy's memory of
  first-ever visits, NOT per-life. A "first-visit realms" quest must say which
  set it rides; `visitedLife` is the per-life one the brief names.

## 7. Named places

Named, mechanically detectable in-world places that exist today:

| Place | Detector / record |
|---|---|
| Arrival (per realm) | `ARRIVAL[realmId]` = (8,8); `respawnAtArrival()`; the Arrival ward `isWarded()` |
| The Unexpected Hall (Nova Prime) | `DUNGEON` (world.js:346): realm `nova`, footprint x 40–63, z 26–45, `floorY 4`, `ceilY 10`, shaft (44,30), `deepStone {x:60,y:6,z:35}`, `guardianCell {gx:27,gy:19}`; detectors `inDungeon(x,z)`, `inTheHall(x,y,z)` (world.js:603), `playerInHall()` (game3.js:7029) |
| The Deep Stone | `DUNGEON.deepStone`; `sub.checkQuest()` (§8) |
| The Workshop | realm `workshop` (portal 168); crafting tables `CRAFTING_TABLE_SPOTS` / `craftingTableSpotsFor()` (world.js:728), `craftingTableAimed()`; viewports arc (§6) |
| The Blade Guide / The Jenny Codex | tune-only realms `blade-guide` (666), `jenny-codex` (867/539) |
| The telling door (Nova Prime, east of Arrival) | built at bx 13, bz 10 (game3.js:4306); `tellingDoorAimed()`; first-meet latch persisted `LS "nova-phox-idea-door-met"` (`doorToastDone`) |
| Realm Arrivals as places | each realm's (8,8) — detectable via `state.realm` + Arrival proximity |

- **Place-discovery tracking today: essentially NONE for named places.**
  The only named-place entry tracking is session-only and incidental:
  the frame loop's Hall-entry edge (`inDungeonBefore` → `BEAT-barrow` +
  `banterFire({type:"hallEnter"})`, game3.js:12070) with module flags
  `banterHallVisited` / `banterHallEnterAt` — never persisted, and it exists
  to fire a beat, not to record a discovery. Everything else place-like is
  realm-grained (`visitedLife`, §6), scroll-grained (`sub.wal` "scroll" ops;
  banter `visitedScrolls`), or a one-off latch (telling-door-met). **A "visit
  named places" quest therefore rides a composite of existing detectors**
  (Hall: `inTheHall`; Workshop: realm entry in `doCross`; telling door:
  `tellingDoorAimed`/its LS latch; Arrivals: `state.realm` + Arrival distance)
  with per-quest progress holding the visited set — flagged as a gap in
  design §6, not smoothed into a "discovery system".

## 8. Score inscription

- **The pattern:** everything scores through the Subspace world log —
  `sub.log(op, where, detail)` (world.js:1302) appends `{seq, op, where, detail}`
  to `sub.wal`; game3.js wraps it (game3.js:2357) so every inscription joins the
  outbox for the shared inscription log scroll (`BACKEND.logCoord =
  "1.1.1/1.1.1/1.1.1"`). Score is a pure read of the log: `totalScore(sub)` =
  `computeScore(sub).score + pocketScore(sub)` (world.js:4324 ff.), weighted by
  `SCORE_WEIGHTS = { cross: 100, tune: (skipped), scar: 50, pickup: 40, break: 10, daily: 300, quest: 500, grant: 250 }`.
- **The Heart piece +750, exactly:** `Subspace.checkQuest(bx, by, bz)`
  (world.js:2901) — on first reach of `DUNGEON.deepStone` (tolerance ±2 x/z,
  ±3 y) it sets `this.questDone = true`, `this.hatGranted = true`, and logs
  TWO inscriptions: `log("quest", "the Deep Stone", "the deep stone is reached — the chart itself bows")`
  (500) and `log("grant", "the Deep Stone", "a hat is granted, and written down: it stays")`
  (250) — **500 + 250 = 750**. The view's completion ceremony (game3.js:12087):
  `playBeat("BEAT-quest")` + `toast(BEAT_LINES["BEAT-quest"])`, chime/fanfare,
  `guideNotify("quest")`, `syncHud()`. Posted standings ride
  `BACKEND.lastPostedScore` / `LS "nova-phox-posted"` in the backend sync.
- **For giver completions:** a new op name scores NOTHING until it is added to
  `SCORE_WEIGHTS` — the faithful pattern is to log under existing ops or add
  one weight entry in world.js as an explicit build decision (design §6 names
  this). Reusing `quest`/`grant` verbatim would corrupt the Heart quest's own
  read (`sub.questDone` is a flag, not derived from the log, so it would not
  false-complete — but the score would silently inflate; flagged, not assumed).

## 9. Persistence

- **The idiom:** module-level `LS` wrapper (game3.js:1740 —
  `localStorage` JSON get/set, private-mode-tolerant) + one `persistX()`
  function per system + a key named `nova-phox-<system>`:
  `persistEco()` → `"nova-phox-economy"` (the whole economy state incl.
  `materials`), `persistIdentity()` → `"nova-phox-identity"` (incl.
  `visitedLife`, `knows168`), `saveGuide()` → `"nova-phox-guide"`,
  `banterPersist()` → `"nova-phox-banter"`, `collectPersistQueue()` →
  `"nova-phox-collect-queue"`, `persistDial()` / `persistMorse()` /
  `persistForm()` / `persistOutbox()` / `persistEcoOutbox()`, standings at
  `"nova-phox-standings"`. Server-truth systems (Homecoming grants, the world
  log, geometry, gravity) persist by read-back / outbox, NOT by LS — the LS
  copy is a cache or a queue only. **Quest progress must follow this split:**
  per-quest progress in its own `nova-phox-…` LS record via a `persist…()`
  function (like the guide), completion inscribed server-side via `sub.log`
  (§8) — never LS-only for the completion itself.
- **What resets where:**
  - *Per session (module state, never persisted):* `collectBeaten` (beat
    variants played), `banterHallVisited`, hum counters (F-GAME-87),
    `state.wispKills`, `state.lastPortal`, all of `state` except the pieces
    individual systems restore (guide via `restoreGuide()`, introduced set via
    `LS "nova-phox-introduced"`).
  - *Per life:* `identity.visitedLife` (reset at spawn/respawn by `beginLife`;
    frozen to `lastLifeVisited` on Hardcore death); HP/death state in the
    death branch (game3.js:~6080).
  - *Per new game only:* `NEW_GAME_KEYS` (game3.js:10639) —
    guide, name, standings, introduced, outbox×3, posted, economy, eco-outbox,
    identity — cleared by `startNewGame()` then reload. Note the collect queue
    key is NOT in `NEW_GAME_KEYS` (an omission in the shipped list; a quest
    key added beside it should be added to `NEW_GAME_KEYS` deliberately).

## 10. Talk / approach interaction with world characters today

- **There is no talk verb for world characters.** The one interaction with a
  standing world character is the Homecoming proximity meeting itself:
  `collectTick()` → `collectMeet(entry)` (§1) — approach within
  `COLLECT_MEET_RANGE = 3.2`, edge-triggered by `collectNearId`, beat delivered
  as a `toast()` of `collectBeatText(...)`, once per variant per session.
  That IS the seam the design's offer beat hangs on: a giver stands in the
  world like a Homecoming character (`buildCollectMesh` idiom +
  `syncCollectMeshes` placement via `surfaceStandY`), and approach fires the
  offer — for givers, `playBeat("BEAT-…")` + `toast(BEAT_LINES[…])` (§2)
  instead of / beside the collect toast, with acceptance being the same
  approach (no new dialog UI, per design §2).
- **The click/F "use" idiom exists but is for fixtures, not characters:**
  `canvasClickAction()` (game3.js:11266) dispatches, in order —
  `introScreenAimed()` → `tellingDoorAimed()` → `craftingTableAimed()` →
  `viewportAimed()` → `tryStrike()` / `tryChisel()`; the key path mirrors it
  (game3.js:11536, 11936). A giver offer does NOT need this chain (proximity
  is the shipped character idiom); hanging an offer on a click would be a
  second, inconsistent character interaction — flagged so the build does not
  invent one.
- **Joy is the exception that proves the rule:** she is not approached — she
  accompanies. `buildJoy()` / `stepJoy(now, dt)` (game3.js:5432/5506) keep her
  at a front-quarter station beside the fox; her speech surfaces are the guide
  (`renderGuide()`), banter (`banterFire(...)` → `#banter-line` +
  `narration.play(line.id)`), and event beats. A Joi quest therefore hangs on
  the banter/guide surface from the companion herself — there is no stationary
  Joi to approach, and building one would double-cast her (design §1).

---

## Gap register (compressed — full flags in design §6)

1. **No general defeat counter; no shipped defeat→flux hook** (§4). Blocks
   nothing outright: Mytheon / Theia / Grok count at the `tryStrike()` +
   `applyStrikeHit()` killed branches with per-quest progress.
2. **No named-place discovery tracking** (§7). Bard rides a detector composite.
3. **No "overdue traveler" definition** (§1). Seren's "overdue" reads as
   *unmet* (the book's waiting set) — the closest existing counter; if Will
   wants time-overdue, that is a new definition, not a recon find.
4. **No message-carrying mechanic** (§10). Penelope's carry-word quest rides
   sequential `collectMeet` order held in per-quest progress (meet A, then B)
   — the meets exist; the A→B ordering state is the per-quest progress value
   the design already allows.
5. **No portal-open / portal-cross counter** (§6). Claude rides
   `identity.visitedLife` first-visits + `sub.log` "cross"/"portal" ops.
6. **`tryShapeStrike()` yields no materials** (§5). Argon/Elestria gathering
   counts chisel yields (`tryChisel` → `addMaterial`) only.
7. **Specific Homecoming character names for Penelope's A/B are not in the
   repo** — the registry is a server scroll read back at runtime (§1). The
   build names A/B from `BACKEND.collectRows` read-back at build/verify time;
   this recon invents none.
8. **No giver blocks outright.** Every one of the eleven has a closest
   existing counter/detector named above; Joi's is the companion surface
   itself (own slice, design §6).
