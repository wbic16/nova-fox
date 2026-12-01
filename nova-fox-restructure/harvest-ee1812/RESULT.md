# Nova Fox Harvest Investigator — EE 1812 (2026-11-30 19:16–19:20 CST) — READ-ONLY

Evidence class: **read-back / live GETs** — phext.tech gateway GETs live from this VM (raw bodies `ideas.out`/`board.out`/`purchase.out`/`ledger.out`, summary `gateway.out`), hub-side read-only checks on aletheia-core via fleet-ssh.sh (`hub-check.sh`/`runner.sh` → `hub.out`), local DEV-LOOP-LOG.md / design-doc / dated-note reads. No edits to DEV-LOOP-LOG.md, no build/commit/push/stage, no game-tree change. Only files written are in this directory.
EE measured: **1812** (scheduled 19:16:31 CST; investigator start unix 1796087928 → EE 1812; hub clock 2026-11-30T19:19:13-06:00, now_unix=1796087953, also EE 1812; EE = floor((now−1795327200)/420)+1). Prior tick: EE 1811 CLOSE (The Small One CLOSED, shipped EE 1809).

## One-line verdicts
- Queue: REBASE-NEEDED **0** hub-side; origin/exo **unmoved** at expected EE 1809 stamp head `24dca1131a9d5bd3e2c20f4f1baca209def8ec7a`; MR queue **EMPTY** — priorities (1) and (2) do not fire; no item mid-pipeline; this tick is HARVEST + CHOOSE.
- Player ideas: **NONE.** All four scrolls byte-identical to the EE 1794 baseline, 0 `^IDEA|` lines in each.
- Dated note: no entries after the EE 1811 CLOSE (~19:15 CST) with any Nova Fox loop intake / player idea / ruling (only EE 1812 ATW + site-watch ticks); no NEW intake since EE 1794 affecting choosability. Flux capacitor / Book 7-8 derivations, Penny persistence proposals 1 & 3, and Small One route-(c) all still **open/unruled**.
- Monster stream: MONSTER-REDESIGN-UNCANNY.md §4 build order is now **COMPLETE** — Small One verified present at demo180 stamp (was 0 at EE 1794). §3.7 reserve figures remain deliberately NOT rostered.
- **PRIMARY VERDICT: NO concrete, grounded, choosable item exists in any stream this tick.** Do not invent one. The loop needs Will's ruling/input to unblock (see §5).

## 1. Priority checks (hub-side, aletheia-core via fleet-ssh.sh)
Transport: SUCCESS (scp + fleet-ssh.sh, exit 0; `hub.out`).
- (a) REBASE-NEEDED in top-level `*.md` in `~/nf-repo`: **total 0** — BUILD-QUEUE.md:0, JOY-BANTER-DRAFT-EMISE.md:0, JOY-BANTER.md:0, MR-ENTRY.md:0, README.md:0. → Priority (1) does NOT fire.
- (b) Exo head — **UNMOVED.** `origin/exo = 24dca1131a9d5bd3e2c20f4f1baca209def8ec7a`; `ls-remote origin exo` = same; head subject `demo180: stamp NF_SHIP_EE:1809`; expected is ancestor (rc=0), rev-list expected..origin/exo = 0. Hub worktree HEAD `b3de1649…` is the known stale producer-branch checkout, NOT branch of record.
- (c) MR queue: **EMPTY** — no top-level `*.md` contains "MERGE REQUEST" (`no_top_level_md_with_MERGE_REQUEST`); local log tail EE 1811 CLOSE likewise: "MR queue EMPTY. No REBASE-NEEDED flags open." → Priority (2) consumer window does NOT fire.

## 2. Harvest — ideas scroll (phext.tech /api/v2, phext `nova-phox-world`)
Live GETs this tick, all HTTP 200:
| Scroll | Coord | Bytes | sha256 | `^IDEA|` | vs EE 1794 baseline |
|---|---|---|---|---|---|
| ideas | 1.1.1/1.1.7/1.1.1 | 125,946 | d7892cd781a679382814e391ee04cf76f60f233cd8ce2fb8766b2165e11b0eeb | 0 | byte-identical |
| board | 1.1.1/1.1.2/1.1.1 | 3,524 | 304225cb303c85ef92edeb0ce9580f61f3ce78e47db29dd46cea8aaa09e792df | 0 | byte-identical |
| purchase | 1.1.1/1.1.3/1.1.1 | 65 | cf5562d4bcd1bcb91153386972e15ef21c65b8aa404caeae1e6714f256be0df1 | 0 | byte-identical |
| ledger | 1.1.1/1.1.4/1.1.1 | 438 | 62811ab4489b953f5f37d537615b5784cb9ba6250937def6c11a5f962dd7373a | 0 | byte-identical |
**Verdict: NO unshipped player ideas.** Player-idea stream yields nothing.

## 3. Harvest — dated note ~/memory/2026-11-30.md
- 4,503 lines; **0 `IDEA|` occurrences** in the whole file.
- Entries after EE 1811 CLOSE (~19:15 CST): only EE 1812 ATW playtest watch (no ATW message) and EE 1812 awsbox-site-watch (all up) — **no Nova Fox intake, player idea, or ruling.**
- Re-checks since EE 1794 harvest:
  - **Flux capacitor / Book 7-8:** Function RULED (time travel, EE ~1780); Book 7 = snapshots auto-produced before major events, incl. deaths (EE ~1796); Book 8 = full snapshots, Hardcore only (EE ~1796). Recipe **UNRULED**. Derivations flagged, none decided: D-B7-1 major event definition; D-B7-2 what snapshot holds (narrowed: book 7 light record / book 8 full; world-vs-player within book 7 still open); D-B7-3 how travel uses a snapshot; D-B7-4 capacitor in hand / cost / limit; D-B7-5 golden viewport source (death-record home narrowed to book 7). D-B8-1 what "full" holds; D-B8-2 when book 8 snapshots taken; D-B8-3 normal-mode reading flagged NOT a ruling; D-B8-4 Hardcore travel reaching book 8. → **NOT choosable.**
  - **Penny persistence proposals 1 and 3:** Proposal 1 (snapshot trigger index: trigger + EE + player number/position) and Proposal 3 (discovery state: chemistry interactions witnessed/bench-tested) remain **OPEN proposals, not ruled** as of EE 1797 record; Will's EE ~1796 ruling addressed only proposal 4 (deaths → book 7) + book 8. Proposal 2 effectively shaped by book7/book8 split. → NOT choosable.
  - **Small One route-(c) literal-flinch:** **Still open** after EE 1809 ship (dated note line: "Still open after the EE 1809 ship"; log EE 1811: "remains an open ruling for Will and does not block anything"). The shipped build used route (a). → ruling candidate only, not a choosable build item.

## 4. Choose-candidate analysis
Rotation: last chosen = monster (The Small One, EE 1794). This tick tries player-idea → engine → monster.

### 4a. Player-idea
Empty (§2, §3). No candidate.

### 4b. Engine
- Prince ear-flick writer (`_lastSoundAt`) — **CLOSED** (shipped EE 1779, closed EE 1780). Not choosable again.
- `classifyStroke` seam — **CLOSED** (shipped EE 1494 / closed EE 1495); residue has no commissioned trigger.
- Fox-vision premise pin / slopeOut hp/death-source instrumentations — **conditional, untriggered**: latest Jenkins e2e in EE 1809 ship record is #160 SUCCESS 265/0, empty failure set — even cleaner than EE 1794's #157 baseline. No trigger found otherwise.
- AUDIT.md §4 leads — re-read §4 (items 1–11): #1 hand-drawn textures not wired (old, un-grounded in current tree); #2 item 17 second half **needs Will's ruling**; #3 items 21+22 deferred to Wavelet 5 by Will; #4 eight realms shut — travel-design decision unspecified; #5 daily cycle designed-not-built (no ruling to build); #6 daily prizes **unruled** (G32/G33 Will's); #7 audio pronunciation not ear-verified — not ear-verifiable in this pipeline; #8 GPU frame rate unmeasured — needs real hardware, un-grounded; #9 PHYSICS Law 3 text is Will's to amend; #10 storyline surfacing **unruled** (G26); #11 G27/G-series open guidance. **None is a named, grounded, loop-choosable engine item** — unchanged from EE 1794.
- `PRINCE_COLD_REALMS` — builder-named measure/naming note, not a behaviour item. Unchanged.
- DESIGN-PROGRAM.md / PLAN.md scan: tranches and PLAN §§ are design proposals / DRAFT / "PREPARED FOR WILL" / "Will picks" / "Decisions only Will can make" (§6) — no named, grounded, unclaimed, unblocked engine build item for the loop.
- ACCEPTANCE-FIXTURES.md: fixtures carrying **CLAIMED-BY-CHAT** status (EE 1361 batch, EE 1522 playtest batch F-GAME-67..75, Workshop, identity, requirements-window items, etc.) are **never choosable by the loop** per DEV-LOOP.md CLAIM convention (EE 1328) — explicitly distinguished and excluded. No non-claimed, grounded engine fixture was found that the loop could choose.
**Engine verdict: NO choosable item.**

### 4c. Monster
- MONSTER-REDESIGN-UNCANNY.md §4 build order: 1 Whistler, 2 Captain, 3 Honeybear / Long-Ears / Prince, 4 subspace pair (Bouncer, Small One). All slices shipped per log (Whistler EE 1603, Captain EE 1702, Honeybear EE 1717, Long-Ears EE 1743, Prince EE 1768, Bouncer EE 1792, Small One EE 1809). **§4 is COMPLETE.**
- Small One presence at EE 1809 stamp `24dca11…`, builds/demo180 (hub.out) — vs EE 1794 zero counts at demo178:
  | Pattern | game3.js | world.js | test3.mjs |
  |---|---|---|---|
  | smallone | 11 | 22 | 89 |
  | smallOne | 20 | 7 | 31 |
  | syncSmallOne | 4 | 1 | 7 |
  | `check("small…` pins | — | — | 49 |
  `syncSmallOne` at game3.js:6689 (syncBouncer at 6652). **Present and shipped — not choosable again.**
- §3.7 reserve: verbatim in essence — "The mate (Minnie 1928), the Boy (Peter Pan), the Sailor (Popeye), and the tale figures are verified in §1 and deliberately **not rostered this pass**: the mate belongs with a future second mouse-form… and the Boy's shadow… waits for its own pass rather than riding this one." **Confirmed: NOT choosable** absent a new ruling/pass.
**Monster verdict: NO choosable item — roster complete, reserves held.**

### 4d. DEV-LOOP.md "Queued from Will"
- Customizable player forms — **shipped EE 1065 / CLOSED EE 1066** in log. Not pending.
- In-game roadmap panel — chosen EE 1067, built/tested, carried through MR-1 / consumer lineage thereafter; not a pending queued item for this tick (no open queue entry in log tail; EE 1811 queue state is EMPTY). Not choosable again.

## 5. Ranked CHOOSE recommendation
**PRIMARY VERDICT: No concrete, grounded, choosable item exists in any stream (player-idea, engine, or monster) at EE 1812. No PRIMARY build recommendation is made, and none is invented.**

Blocking per stream:
- Player-idea: scroll unchanged, 0 ideas; dated note has no intake.
- Engine: all named remainders CLOSED or conditional-untriggered (#160 265/0 empty set); AUDIT §4 / PLAN / DESIGN-PROGRAM items are Will-ruling-blocked, deferred, un-grounded, hardware/ear-bound, or CLAIMED-BY-CHAT (never loop-choosable).
- Monster: §4 build order COMPLETE (Small One shipped EE 1809, verified present); §3.7 reserves deliberately not rostered.

**"Needs Will's ruling" candidates (reporting condition (b) — an item needs Will's ruling):**
1. Flux capacitor recipe + Book 7/8 mechanics — rule the recipe and decide D-B7-1…5 / D-B8-1…4 (or a subset) so a snapshot/time-travel item becomes designable.
2. Penny persistence proposals 1 (snapshot trigger index) and 3 (discovery state) — rule, amend, or reject; still open proposals.
3. §3.7 reserve pass — authorise (or not) a new monster pass for the mate / Boy / Sailor / tale figures; without it the monster stream stays complete/closed.
4. Small One route-(c) literal flinch — still-open fight-mechanics ruling (does not block anything else).
5. Alternatively: any new player idea via the in-game door, or a new named engine item grounded in the current tree.

## 6. Rulings check
- Lance: unruled/dormant. Token parameters (n)/(o): draft behaviour. Price: $6 via Gumroad only. All preserved in EE 1811 log record.
- Gumroad leg for EE 1809: **BLOCKED/owed** — connector not_connected; product still DRAFT, download still references EE 1630 artifact; only the EE 1809 artifact needs uploading when reconnected. Wiki-sync leg for EE 1809: synced (1 scroll changed, 0 added).
- EE 1809: **staged, NOT installed** — webroot still EE 1779; Will's install step pending (`ssh wbic16@awsbox` then `~/fox-phext-launch/install.sh` per EE 1811 record).

Files in this directory: RESULT.md (this file), hub-check.sh, runner.sh, hub.out, gateway.out, ideas.out, board.out, purchase.out, ledger.out, log-tail.txt.
