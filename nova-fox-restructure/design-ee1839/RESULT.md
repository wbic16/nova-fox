# Nova Fox — DESIGN investigation EE 1839: snapshot / persistence (Proposals 1 + 3)

Read-only investigation. Nothing edited, built, tested, committed, or pushed in the repo.
All evidence is from `origin/exo` on aletheia-core (`~/nf-repo`, wbic16/nova-fox),
read via `git show` / `git grep origin/exo -- …` so the hub working tree was not moved.

## 0. Tree / head state — IMPORTANT discrepancy

- Hub working checkout is **not** on exo: branch `ee1613-recoil-aggression`,
  HEAD `b3de164924ffb2a2ffdb7d52ae04f4f491a8bb38`. Its on-disk `builds/` stops at demo130-era names.
- After `git fetch origin`: **`origin/exo` = `8a2f2a369df7749fcc082c9969ebc04e23458c18`**
  (`8a2f2a3 cadence: EE 1830 daily pass …`).
- `builds/demo180` exists **only in `origin/exo`**, not on disk on the hub:
  `git ls-tree origin/exo builds/` ends `… demo176, demo178, demo180`;
  log: `24dca11 demo180: stamp NF_SHIP_EE:1809`, preceded by
  `482861d demo180: THE SMALL ONE … (F-GAME-90 §4 item 4)`.
- **No demo181+ tree exists**: none in `origin/exo` (`git ls-tree` — no demo181…demo199)
  and none on disk (`ls builds/demo181` → No such file or directory).
  Next build tree is therefore demo181, copied from demo180 in the exo tree.
- demo180 `.js`/`.mjs` files (`git ls-tree -r origin/exo builds/demo180`):
  game modules `game3.js, world.js, economy.js, identity.js, forms.js, ideas.js,
  collectibles.js, questgivers.js, solver.js, gdial.js, scheme.js, banter.js, mp.js,
  music.js, questgivers.js, shiplog.js, speedrun.js, telemetry.js, xfactor.js, feedback.js`,
  plus `test3.mjs`, probes (`probe-*.mjs`, `diag-*.mjs`, `cdp_test3.mjs`, `lite_e2e.mjs`,
  `menu_e2e.mjs`), built artifacts `_built_module3.mjs`, `index.html`, `assets/three.module.js`
  (vendored, ignore), and `build3.py` (the builder).

## 1. Persistence today

### 1a. Local: a single LS helper, many small records — no unified save object in play

`game3.js:1863-1875` — the whole local persistence idiom:

```js
const LS = {
  get(k, d) { try { const v = localStorage.getItem(k);
    return v === null ? d : JSON.parse(v); } catch (e) { return d; } },
  set(k, v) { try { localStorage.setItem(k, JSON.stringify(v)); } catch (e) {} },
};
const playerName = LS.get("nova-phox-name", null) || (() => {
  const n = "fox-" + Math.floor(1000 + Math.random() * 9000);
  LS.set("nova-phox-name", n); return n; })();
```

Distinct `LS.set` persist functions in game3.js (grep `function persist*`):
`persistEco()` :2219 → `nova-phox-economy`; `persistIdentity()` :2231 → `nova-phox-identity`;
`persistDial()` :2277, `persistMorse()` :2281; `persistEcoOutbox()` :2287 → `nova-phox-eco-outbox`;
`persistIdeaOutbox()` :2303 → `nova-phox-idea-outbox`; `persistOutbox()` :2593 →
`nova-phox-outbox` (+`-folded`, `-dropped`); `collectPersistQueue()` :3114 → `nova-phox-collect-queue`;
`persistQuestGivers()` :3355 → `QG_LS_KEY` (`nova-phox-quest-givers`, questgivers.js);
`persistForm()` :11743 → `nova-phox-form`; `banterPersist()` :1951 → `nova-phox-banter`.

Full localStorage key census (grep over game3.js + all pure modules, sorted unique):
`nf.scheme, nova-phox-banter, nova-phox-bindings, nova-phox-collect-queue, nova-phox-controls,
nova-phox-dial, nova-phox-economy, nova-phox-eco-outbox, nova-phox-form, nova-phox-guide,
nova-phox-idea-door-met, nova-phox-idea-outbox, nova-phox-identity, nova-phox-introduced,
nova-phox-morse-deck, nova-phox-mp, nova-phox-name, nova-phox-outbox, nova-phox-outbox-dropped,
nova-phox-outbox-folded, nova-phox-posted, nova-phox-quest-givers, nova-phox-runs,
nova-phox-save, nova-phox-save-, nova-phox-settings, nova-phox-standings, nova-phox-telemetry,
nova-phox-telemetry-class, nova-phox-token, nova-phox-world`.
Note: `state.introduced` (game3.js:~145) is a `Set` rehydrated directly from
`localStorage.getItem("nova-phox-introduced")` — a precedent for a persisted "seen" set.

There is **no position/realm save**: the comment at the save doors (game3.js:~12285) states
*"The current run's world is a session (v3's standing simplification) — as on any reload,
a fresh visit starts a fresh run with your record intact."* Spawn is always Arrival
(game3.js:169, `state.pos.set(ARRIVAL.nova.x + 0.5, …)`).

### 1b. Save copy (export/import) — `saveFileContents()` game3.js:12292

`{ kind:"nova-phox-save", version:3, exportedAt, name: playerName, standings,
outbox, folded, dropped, posted, economy: eco, ecoOutbox, form: formState, ideaOutbox }`,
downloaded as `nova-phox-save-<date>.json` (:12313); `loadLocalSave()` :12323 restores exactly
those keys and reloads. **Identity, quest-givers, banter, collect-queue are NOT in the copy.**
`NEW_GAME_KEYS` (game3.js:12551) lists the keys a new game clears (guide, name, standings,
introduced, outbox×3, posted, economy, eco-outbox, identity, quest-givers) — any new LS key
for this item must be added there or it will survive a new game.

### 1c. Backend: shared-chart scroll writes via the phext.tech gateway

`BACKEND` object, game3.js:2517-2555 (verbatim constants):

```js
const BACKEND = {
  base: "https://phext.tech", phext: "nova-phox-world",
  logCoord:      "1.1.1/1.1.1/1.1.1",  // inscription log
  boardCoord:    "1.1.1/1.1.2/1.1.1",  // leaderboard
  purchaseCoord: "1.1.1/1.1.3/1.1.1",  // purchase claims + identity lines
  ecoCoord:      "1.1.1/1.1.4/1.1.1",  // economy ledger
  gravityCoord:  "1.1.1/1.1.5/1.1.1",  // grav| and gdial|
  formCoord:     "1.1.1/1.1.6/1.1.1",  // forms
  ideaCoord:     "1.1.1/1.1.7/1.1.1",  // ideas (idea door)
  tunnelCoord:   "1.1.1/1.1.8/1.1.1",  // wormholes
  geoCoord:      "1.1.1/1.1.9/1.1.1",  // shaped-world geometry
  genCoord:      "1.1.1/1.1.10/1.1.1", // realmgen
  solverCoord:   "1.1.1/1.1.11/1.1.1", // solver solclaim/solresult/solcredit
  …
};
```

Write path (the pattern Proposal 1 would reuse): a pure module formats a `prefix|…` line;
glue queues it — `queueEcoLine(coord, line)` game3.js:2290 (`ecoOutbox.push({coord,line});
persistEcoOutbox()`) or `queueIdeaLine(line)` :2306 for ideas — and `backendFlush()`
(~:2769-2900) POSTs each segment to
`` `${BACKEND.base}/api/v2/insert?p=${BACKEND.phext}&c=${seg.coord}` `` with the login
token (`gameToken()`, LS `nova-phox-token`, taken from the URL fragment at :2558ff),
under a shared `insertBudget()`; reads are `GET /api/v2/select?p=…&c=…` (board :2827,
purchase :2888, gravity in `enterRealmGravity` :3515). All scrolls are **append-only**;
readers parse + resolve latest-per-key (e.g. `parseGravityScroll`, `resolveTunnels`,
`parseRealmGenScroll`/`resolveRealmGen` in world.js). No `/api/v2/update` writer exists.

### 1d. Snapshot mechanism today: NONE for player state

`git grep -i snapshot` in demo180 finds only: `banterSnapshot(bs, now)` (banter.js:213;
glue `banterPersist()` game3.js:1951 — Joy's mark registry, test3.mjs:2990-3001
*"persistence: the snapshot carries her memory across sessions"*); a build-time guard
`_snapshot_git_guard` (build3.py:452, GATE-RULES rule 6, about asset snapshot dirs);
and diagnostic "fox snapshot" comments in cdp_test3.mjs/probes. **No snapshot trigger,
index, or player-state snapshot exists. Proposal 1 is greenfield on top of the
outbox/scroll idiom above.**

### 1e. Real trigger points in code (candidate snapshot triggers — actual functions)

| Trigger | Real site | Evidence |
|---|---|---|
| Realm crossing (all arrivals funnel here) | `doCross(target, opts)` — realm branch calls `identityEnterRealm(target.realmId)` / `identityLeaveWorkshop(...)`, `sub.log("cross", …)`, then `enterRealmGravity(state.realm)` | game3.js calls at :9798, :9839; `identityEnterRealm` def :2257; `enterRealmGravity` def :3511 |
| Realm crossing via dial | `dialArrive(realmId, opts)` — same `identityEnterRealm/identityLeaveWorkshop` pair | game3.js:10150, :10154 |
| Rift walk | `openRift(target, opts)` :9197, `crossThroughRift(carriedPre)` :9287, `endTransit()` :9539; viewport step-through `viewportStep(now)` → `openRift`+`crossThroughRift` | game3.js |
| Death | `hurtPlayer(amount, fromPos, why)` hp≤0 branch: `playBeat("BEAT-death")`, `identityOnDeath()` :7656 → identity.js `applyDeath(st, realm, x, y, z, ts, …)` / `captureDeath` (already captures realm+pos+ts!); then `rescueArrive(deathRealm)` :7679 or `respawnAtArrival()` :7579 + `identityRespawnReset()` | game3.js:7730-7745, :7656-7679; identity.js `captureDeath/applyDeath` |
| Quest beat — Deep Stone | per-frame check `sub.checkQuest(bx, …)` → `playBeat("BEAT-quest")`, `sub.questDone` | game3.js:14084-14098 |
| Quest beat — giver quests | `giverTick()` → `qgApproach/qgAccept` (offer, `playBeat(giver.offerBeat)`) and `qgComplete` (complete, `sub.log(QG_OP, …)`) | game3.js:3388-3420 (`giverTick` ~:3395) |
| Any beat (single choke point) | `playBeat(id)` def :1755 — and speedrun wraps it: `const srPlayBeat = playBeat; playBeat = function(id){…}` :14972-14973. Beat ids include `BEAT-cross-<realm>`, `BEAT-barrow`, `BEAT-quest`, `BEAT-guardian-kill`, `BEAT-death`, `BEAT-sandmelt`, `BEAT-warmsand`, `BEAT-sandskill`, `BEAT-flip-up/down` | game3.js:1441-1447, :1827-1860 |
| Bench / crafting-table use | `craftingTableAimed()` :4751 / `craftingTableSpotAimed()` :4754 (Workshop only, `craftingTableSpotsFor("workshop")` world.js); use opens `toggleCrafting(true)` via `canvasClickAction()` :13210 and the strike dispatch :13518; `renderCrafting()` :4765+ (also the 168-tune reveal → `noteTuneRevealed(identity); persistIdentity()` :4786). **No recipes exist**: comment :4742ff — *"No recipes are implemented, because none are in the record."* `formBench` at :15338 is only a `window`-exposed test handle for the form editor, not an in-world bench. | game3.js |
| Rung change | `buyRungFromPanel(id)` :11464 → economy.js `buyRung(eco, id, ts)` :741 (exact-once, refusals named); granted rung: `grantRung(eco, "deep-stone-hat", …)` at game3.js:14335 when `sub.hatGranted` | economy.js:593 `LADDER_RUNGS`, :163 `eco.ladder` |
| Gravity shift | `flipGravityHere` path: `sub.flipGravity(...)` then `queueEcoLine(BACKEND.gravityCoord, gravityShiftLine(state.realm, dir, playerName, day, Date.now()))`, `playBeat("BEAT-flip-…")` | game3.js:~10320-10349 |
| Shaping / chisel | `tryChisel()` :8572 → `geo|` lines via ecoOutbox (world.js `geometryLine/parseGeometryScroll`); shaping strike shares its rate-limit counters | game3.js:2013, :8572 |
| Sand melt / warm sand | `trySandMelt()` :8253 → world.js `applyMelt(...)`; first-warm edge: `thermalTick(...)` returns `{firstWarm}` (world.js:1505) → glue :2043-2046 `playBeat("BEAT-warmsand")`; skill gain `sandSkillGainOnCharge` → `playBeat("BEAT-sandskill")` :8246 | game3.js:2025-2046, :8216-8287 |

Recommendation implied by the evidence: `playBeat` and `identityEnterRealm`/`doCross` are
the two choke points that already see every beat/crossing; `identityOnDeath` already
captures exactly (realm, x, y, z, ts) — a snapshot-index hook needs no new event plumbing.

## 2. Chemistry today: NO chemistry system exists in demo180

- `git grep -i chem` over game3.js/world.js/all pure modules: **zero hits** in game code
  (only `scheme.js` control-scheme noise and vendored three.module.js). No `Earth/Air/Wind/
  Water/Heart/Synthesis` element table exists anywhere: "Heart" hits are the Nova Heart
  lore object (`heartPath/heartCanvas` game3.js:4049ff, Deep Stone, guardian's chest-Heart),
  "Wind" is only `(Winds of Change)` in `BEAT-guardian-kill`. The six-part chemistry
  (Earth, Air, Wind, Water, Heart, Synthesis) is **design context only — unbuilt**.
- Closest shipped systems a "discovery state" would actually attach to:
  1. **ExoSand (world.js)** — the nearest thing to an interaction system:
     thermal field `newThermalField()` world.js:~1490 (`{realmId, cells:Map, sawWarm:false}`,
     explicitly *"SESSION state … NEVER written to the shared geometry record"*),
     `thermalTick(field, sub, realmId, foxX, foxZ)` :1505 returning `{firstWarm}`,
     `thermalStateOf(warmth)` → cold/warm/melt, `THERMAL_MELT_AT = 1.5`;
     melt layer `newMeltLayer()/applyMelt()/foxInMelt()` :1539ff (XS-2), skill
     `newSandSkill()` = `{held:false, taught:false}` (session-only, in game3.js:8231-8232
     `let xsSandSkill = newSandSkill(); let xsMeltLayer = newMeltLayer();` — **not persisted**),
     `sandGrainMix(realmId, x, y, z)` :1758 (procedural grain mix per cell).
  2. **Materials (economy.js)** — `MATERIAL_DEFS` :830 (15 block types: grass…sandstone,
     moss, shale, with flux values), `eco.materials` counts via `addMaterial/materialCount/
     heldMaterials/sellMaterial`; these ride `persistEco()`. This is an inventory, not a
     witnessed-interaction record.
  3. **Crafting tables (Workshop)** — see §1e: panel lists held materials only;
     no recipes, no bench-test verb.
- **Discovery/witnessed state today — what exists is adjacent, not chemical:**
  `identity.visitedLife[]` + `lastLifeVisited` (identity.js state :205, `noteVisited` :358,
  `beginLife` :365 — realms entered this life, persisted via `nova-phox-identity`);
  banter's `visitedRealms`/marks registry (game3.js:15246 `visitedRealms: [...bs.visitedRealms]`,
  banter.js `marksRegistryCap: 300`);
  `collectState.grants` (Homecoming first-meetings, collectibles.js — *"the grants set only
  grows on a first meeting"*); quest-giver progress in `qgState` (questgivers.js);
  `state.introduced` set (nova-phox-introduced). **Nothing records "interaction X witnessed"
  or "combination Y bench-tested" — Proposal 3's discovery set is also greenfield**; its
  natural shape, by precedent, is a persisted string-set like `visitedLife`/`introduced`,
  fed by `thermalTick`'s `firstWarm`, `applyMelt` outcomes, and `toggleCrafting` bench use.

## 3. Player identity / position — what an index entry reads from

An index entry `(trigger, EE, player, position)` can be filled entirely from live glue state:

- **Name**: `playerName` (game3.js:1875) — LS `nova-phox-name`, auto-minted `fox-NNNN`;
  *"the username of record … the name on the purchase claim, the gift-redemption line,
  and the board"* (:2225-2231 comment).
- **Player number**: two distinct numbers exist — use the right one and name it:
  (a) `eco.entitlement.purchaseNumber` (economy.js:156, set from
  `purchaseNumberFor(BACKEND.purchaseRows, playerName)` at game3.js:2998-3001) — the
  purchase-order number, null for unpaid players;
  (b) `identity.n` / `identity.id` — identity.js `playerIdFor(boardNumber, ee, coord)`
  returns `` `$${boardNumber + 1}:${ee}/${formatCoordinate(coord)}` `` (Will is $1, first
  player $2), issued once by `issueIdentity(...)` (identity.js:~260, called from
  `maybeIssueIdentity()` game3.js:2245) and persisted in `nova-phox-identity`.
  An index that must cover unpaid players cannot rely on (a)/(b) alone — `playerName`
  is the only universal key (every existing scroll line already keys on it:
  `gravityShiftLine(state.realm, dir, playerName, day, ts)`, `realmGenLine(r.id, playerName, ts)`).
- **Position**: `state.pos` — `THREE.Vector3` feet position, `state = { realm:"nova",
  pos: new THREE.Vector3(8.5, 20, 8.5), yaw, pitch, … }` game3.js:92-95. The canonical
  formatting precedent is the console readout, game3.js:14466:
  `` `${realmName(state.realm)} (${state.realm}) · pos ${state.pos.x.toFixed(1)}, ${state.pos.y.toFixed(1)}, ${state.pos.z.toFixed(1)} · scroll ${sx},${sy} · block ${Math.floor(state.pos.x)}, …` ``
  plus `playerScroll()` (`{sx, sy}`) used by the gravity writer. `identity.captureDeath`
  is the precedent for storing a position snapshot: `{realm, x, y, z, ts}` (identity.js).

## 4. EE in game: YES — a pure function already exists, but the glue barely uses it

- `identity.js:115-122`:
  ```js
  export const IDENTITY_EE_ORIGIN_UNIX = 1795327200; // EE 1 = 2026-11-22 00:00:00 CST
  export function currentEE(nowMs) {
    const ee = Math.floor((nowMs / 1000 - IDENTITY_EE_ORIGIN_UNIX) / 420) + 1;
    return Math.max(1, ee);
  }
  ```
  Pinned in test3.mjs:13493 (`currentEE(1795327200*1000) === 1 && currentEE(NOW) === 2001`)
  and imported by test3.mjs:80 from `./identity.js`.
- Its only production use is inside identity.js itself: `issueIdentity` stamps the issued
  ID with `currentEE(nowMs)` (:260). game3.js glue does **not** call `currentEE(Date.now())`
  anywhere today — but it is in the same concatenated built module (build3.py inlines
  identity.js), so a glue call site is a one-line addition, no new import machinery.
- `NF_SHIP_EE` is a **static build stamp, not a clock**: game3.js:23-24
  `const NF_SHIP_EE = "NF_SHIP_EE:1809"; const SHIP_EE = NF_SHIP_EE.split(":")[1];`
  used only for display (`nfPrint(… EE ${SHIP_EE} …)` :14478) and asserted exactly-once
  by build3.py:562-563 and test3.mjs. It must NOT be used as the snapshot EE.

## 5. Test surface: test3.mjs and the pure-module pattern

- `test3.mjs` is a Node unit suite that imports pure modules directly and drives them
  with hand-passed clocks/values — header: *"Nova Fox demo3 — headless playtest of the
  world module. Run: node test2.mjs (uses the real nova_core.wasm…)"*; imports at top:
  world.js (huge named import + `import * as WORLD`), economy.js, identity.js, solver.js,
  forms.js, speedrun.js, banter.js, scheme.js, gdial.js, ideas.js, collectibles.js,
  questgivers.js, xfactor.js, shiplog.js, feedback.js, mp.js, music.js…
- The pattern every pure module states in its header (economy.js:13, forms.js, ideas.js:10,
  identity.js:5, solver.js, collectibles.js, questgivers.js, gdial.js:9):
  *"This module is pure logic: no DOM, no storage, no clock of its own. The game glue
  (game3.js) owns persistence and the network; tests drive this file directly."*
  Line-format modules follow the ideas.js shape: caps/constants, `serialize…/parse…Line`,
  `parse…Scroll`, resolve-latest-per-key — e.g. ideas.js `serializeIdea/parseIdeaLine/
  serializeStatus/parseStatusLine/parseIdeaScroll`, solver.js `solverClaimLine/
  parseSolverScroll/resolveSolver`, world.js `gravityShiftLine/parseGravityScroll`,
  `geometryLine/parseGeometryScroll/resolveGeometry`, `realmGenLine/parseRealmGenScroll`.
- **No persistence/snapshot module exists** (`ls` of demo180: no `persistence.js`,
  `snapshot.js`, or `save.js`; grep confirms). Closest precedents to copy:
  `ideas.js` (append-only line + status states — the door's submitted/picked/shipped),
  `identity.js` (state + `load…State` sanitizer + death/visited records),
  `shiplog.js` (small read-only row logic).
- Adding a module has a build cost: `build3.py` concatenates each pure module into
  `_built_module3.mjs`/`index.html` by name — see build3.py:58-59
  (`economy = re.sub(r"^export ", "", read("economy.js")…)`, same for identity) and the
  module assembly at :349-368 (economy, identity, ideas, questgivers sections).
  A new `persistence.js` must be registered there, or the built game will not contain it
  (test3.mjs, which imports source files directly, would pass while the build lacks it).

## 6. Scroll registry — docs/SCROLL-REGISTRY.md (in ~/nf-repo, read at origin/exo)

Allocated in `nova-phox-world`, row `1.1.1/1.1.N/1.1.1`:

| N | Coord | Owner/semantics | Status in registry |
|---|---|---|---|
| 1 | 1.1.1/1.1.1/1.1.1 | Inscription log (`BACKEND.logCoord`) | Live |
| 2 | 1.1.1/1.1.2/1.1.1 | Leaderboard board (`boardCoord`) | Live |
| 3 | 1.1.1/1.1.3/1.1.1 | Purchase record (`purchaseCoord`) | Live |
| 4 | 1.1.1/1.1.4/1.1.1 | Economy ledger (`ecoCoord`) | Live |
| 5 | 1.1.1/1.1.5/1.1.1 | Gravity + gdial instrument (`gravityCoord`) | Built |
| 6 | 1.1.1/1.1.6/1.1.1 | Player forms (`formCoord`) | Staged |
| 7 | 1.1.1/1.1.7/1.1.1 | Player ideas (`ideaCoord`) | Allocated (adoption note C2) |
| 8 | 1.1.1/1.1.8/1.1.1 | Wormholes (`tunnelCoord`) | Built (demo34) |
| 9 | 1.1.1/1.1.9/1.1.1 | Mutable subspace geometry (`geoCoord`) | Built (demo45) |
| 10 | 1.1.1/1.1.10/1.1.1 | Realmgen (`genCoord`) | Built (P-5) |
| 11 | (named in Free ranges only) | Solver (P-6) — matches `solverCoord` 1.1.1/1.1.11/1.1.1 in code | — |

**Next free coordinate, verbatim from the registry's Free ranges section:**
*"**Next free: N = 12** — `1.1.1/1.1.12/1.1.1`, then 13, 14, … in order.
Allocate sequentially; do not skip numbers to 'save' them, and do not squat a
coordinate in code before its registry entry lands."*

Allocation rules (registry §Allocation rule, paraphrase-tight):
1. Registry first — a new shared scroll exists only when the registry names it; the entry
   lands in the same commit as, or before, the first code that writes the coordinate.
2. Unregistered writes are defects that block the merge carrying them.
3. One owner per coordinate — a second feature takes its own coordinate, never a
   namespace/prefix inside another owner's scroll. (So Proposal 1's index may NOT ride
   the log/eco/ideas scrolls; it needs N=12 if it writes the shared chart.)
4. Coordinates are never reused.
5. Builder briefs cite the registry coordinates they read/write.
Out of scope of the registry: *"local per-player storage"* — a purely local (LS-only)
discovery set / snapshot index needs **no** allocation; only a shared-chart writer does.
**No coordinate was claimed by this investigation.**

## 7. Proposed hot-files list for the BUILD (design-notes line)

New tree: `builds/demo181/` (copied from demo180 on exo; never edit demo180).

| File | Why (grounded above) |
|---|---|
| **NEW `builds/demo181/persistence.js`** (pure module) | Proposal 1 line format + parse/resolve (`snap|` index line: trigger, EE, player, realm, pos — following ideas.js/solver.js serialize/parse precedent) and Proposal 3 discovery state (new/load/sanitize + witnessed/bench-tested set, following identity.js `visitedLife` precedent). No DOM/storage/clock. |
| **`builds/demo181/game3.js`** (the hot file) | `BACKEND` gains the new coord constant (only if shared-chart; §6 rule 3 → N=12); LS persist fn + `NEW_GAME_KEYS` entry + save-copy inclusion decision; trigger call sites: `playBeat` wrapper / `identityEnterRealm` (:2257) / `doCross` / `identityOnDeath` (:7656) / `giverTick` / `toggleCrafting` (bench) / `trySandMelt` + `thermalTick` firstWarm leg (:2043); EE via existing `currentEE(Date.now())`. |
| **`builds/demo181/build3.py`** | Register `persistence.js` in the module concatenation (:58-59, :349-368 pattern) or the built game silently lacks it. |
| **`builds/demo181/test3.mjs`** | Import the new module; pin line round-trip, resolve-latest, discovery set semantics, `currentEE` reuse — following test3.mjs:2990 (banter snapshot) and :13493 (currentEE) pins. |
| **`docs/SCROLL-REGISTRY.md`** (repo root, not in tree) | Registry entry for N=12 `1.1.1/1.1.12/1.1.1` — must land same commit as or before the first writer (rule 1). Only if the index writes the shared chart. |
| `builds/demo181/world.js` — **only if** Proposal 3 hooks ExoSand events at the source | `thermalTick` (:1505, `{firstWarm}` return), `applyMelt`/melt layer (:1539ff), `sandGrainMix` (:1758). If discovery is recorded purely from glue-side outcomes (beat/melt/bench call sites in game3.js), world.js stays untouched — preferred, keeps the delta small. |
| NOT hot | `economy.js`, `identity.js`, `ideas.js` — read-only precedents; identity already supplies `currentEE` and the death-capture shape. `index.html` / `lite.html` / `_built_module3.mjs` are build3.py outputs, never hand-edited. |

### Open design questions the evidence forces (for the design notes, not rulings)
1. Shared vs local: a shared-chart index needs registry N=12 + the ecoOutbox/budget path;
   an LS-only index needs no allocation but is invisible to other foxes and absent from
   the save copy unless explicitly added (precedent: identity is absent from the copy today).
2. Player key: `playerName` (universal) vs purchase number / `identity.id` (paid/issued
   only) — see §3.
3. Trigger set size: `playBeat` sees every beat including non-milestones; a curated
   trigger list (cross/death/quest/bench/rung/flip) at the named call sites is the
   smaller, honest index.
4. Proposal 3's "chemistry interactions" have no shipped chemistry to witness (§2) —
   in demo180 terms the witnessable interactions are ExoSand warm/melt, chisel shaping,
   and Workshop table use; naming them "chemistry" in the record would get ahead of the code.
