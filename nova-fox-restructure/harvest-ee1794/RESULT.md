# Nova Fox Harvest Investigator — EE 1794 (2026-11-30 ~17:11–17:15 CST) — READ-ONLY

Evidence class: **read-back / live GETs** — phext.tech gateway GETs live from this VM (raw bodies in this directory: `ideas.out`/`board.out`/`purchase.out`/`ledger.out`, summary `gateway.out`), hub-side read-only checks on aletheia-core via fleet-ssh.sh (`hub-check.sh`/`runner.sh` → `hub.out` in this directory), local DEV-LOOP-LOG.md / design-doc / dated-note reads. No edits to DEV-LOOP-LOG.md, no build/commit/push/stage, no game-tree change. Only files written are in this directory. EE at investigation: **1794** (unix 1796080320 at tick start; hub clock 2026-11-30T17:13:30-06:00, now_unix=1796080410, also EE 1794; EE = floor((now−1795327200)/420)+1).

## One-line verdicts
- Queue: REBASE-NEEDED total **0** hub-side; origin/exo **unmoved** at the expected EE 1792 stamp head `e3e9c39227dff607d647d8ead59eddb3ef031f08`; MR queue **EMPTY** — priorities (1) and (2) do not fire; this tick is HARVEST + CHOOSE, as the EE 1793 CLOSE record directed.
- Player ideas: **NONE.** All four scrolls byte-identical to the EE 1781 baseline, 0 `^IDEA|` lines in each.
- Engine stream (next in rotation after player-idea): **no concrete choosable remainder** — the EE 1770/EE 1781 engine remainders are unchanged or now closed (the ear-flick writer, the last concrete engine item, shipped EE 1779 and is verified present at the EE 1792 stamp; see §4b).
- Dated note: no NEW player-idea submission, no new Nova Fox loop intake, and no new ruling after the EE 1793 close (~17:07 CST); the flux capacitor status is unchanged from EE 1781 (function RULED as time travel + Book 7 snapshots, recipe UNRULED, mechanics unstated derivations D-B7-1…5) — still **NOT choosable**.
- **Recommended CHOOSE (monster fallback, the only concrete choosable item): The Small One — F-GAME-90 §4 item 4, second of the subspace pair, MONSTER-REDESIGN-UNCANNY.md §3.6, slice 7.** Verified still unbuilt at the EE 1792 stamp head (all counts 0 in game3.js/world.js/test3.mjs at demo178; see §4c). Named DESIGN gaps are listed, not filled.

## 1. Priority checks (hub-side, aletheia-core via fleet-ssh.sh)

Transport: SUCCESS (scp + fleet-ssh.sh, exit 0; `hub.out`).

- **(a) REBASE-NEEDED in top-level `*.md` in `~/nf-repo`: total occurrences = 0.** Per-file `grep -c`: `BUILD-QUEUE.md:0`, `JOY-BANTER-DRAFT-EMISE.md:0`, `JOY-BANTER.md:0`, `MR-ENTRY.md:0`, `README.md:0`. → Priority (1) does NOT fire.
- **(b) Exo head — UNMOVED.** `git fetch origin` succeeded; `origin/exo = e3e9c39227dff607d647d8ead59eddb3ef031f08`; `git ls-remote origin exo` = same hash, `refs/heads/exo`; head subject `demo178: stamp NF_SHIP_EE:1792`; expected hash is ancestor (rc=0), `rev-list expected..origin/exo = 0`. Hub worktree `HEAD = b3de164924ffb2a2ffdb7d52ae04f4f491a8bb38` is the known stale producer-branch checkout, NOT the branch of record.
- **(c) MR queue:** hub-side corroboration — no top-level `*.md` contains "MERGE REQUEST" (`no_top_level_md_with_MERGE_REQUEST`). Local log tail EE 1793 CLOSE likewise states "MR queue EMPTY. No REBASE-NEEDED flags open." → Priority (2) consumer window does NOT fire; no item mid-pipeline.

## 2. Harvest — ideas scroll (phext.tech /api/v2 gateway, phext `nova-phox-world`)

`GET https://phext.tech/api/v2/select?p=nova-phox-world&c=<coord>` — live GETs this tick.

| Scroll | Coord | HTTP | Bytes | sha256 | `^IDEA|` | vs EE 1781 baseline |
|---|---|---|---|---|---|---|
| ideas | 1.1.1/1.1.7/1.1.1 | 200 | 125,946 | `d7892cd781a679382814e391ee04cf76f60f233cd8ce2fb8766b2165e11b0eeb` | 0 | byte-identical (`d7892cd7…`) |
| board | 1.1.1/1.1.2/1.1.1 | 200 | 3,524 | `304225cb303c85ef92edeb0ce9580f61f3ce78e47db29dd46cea8aaa09e792df` | 0 | byte-identical (`304225cb…`) |
| purchase | 1.1.1/1.1.3/1.1.1 | 200 | 65 | `cf5562d4bcd1bcb91153386972e15ef21c65b8aa404caeae1e6714f256be0df1` | 0 | byte-identical (`cf5562d4…`) |
| ledger | 1.1.1/1.1.4/1.1.1 | 200 | 438 | `62811ab4489b953f5f37d537615b5784cb9ba6250937def6c11a5f962dd7373a` | 0 | byte-identical (`62811ab4…`) |

Ideas content still begins `mutual-registry|1232|ee1395` — the mutual-registry, not player-idea content; no IDEA/STATUS lines were found in any scroll. **Player-idea verdict: NO unshipped player ideas exist; oldest-first is moot.**

## 3. Harvest — day's dated note ~/memory/2026-11-30.md

- `IDEA|` occurrences in the whole file: **0** (4,087 lines at check).
- Entries at/after the EE 1793 close (~17:03–17:07 CST) are routine bookkeeping only: ATW play-test watch (no new message, 17:03 and 17:08), awsbox-site-watch (all up), the EE 1792 ship line, EE 1792/1793 watchdogs, task-progress tick 4176, and the skills-phext-freshness check (EE 1793). **No NEW player-idea submission and no new/unrecorded Nova Fox loop intake after the EE 1793 close.**
- **Flux capacitor — status UNCHANGED since EE 1781:** dated-note line 3540 (EE ~1762: Workshop crafted item; recipe and function then UNRULED) and line 3826 (EE ~1780), as recorded in DEV-LOOP-LOG.md's EE 1781 RULING RECORDED entry: function **RULED** — "the flux capacitor enables time travel, obviously. add book 7 for snapshots, which are produced automatically before major events." Book 7 = snapshots, produced automatically before major events. **Recipe still UNRULED.** Mechanics remain expressly unstated derivations, flagged not decided in Appendix M §8: D-B7-1 major-event trigger set · D-B7-2 what a snapshot holds · D-B7-3 how travel uses a snapshot · D-B7-4 capacitor in hand + any cost/limit · D-B7-5 golden-viewport relation. Nothing in the dated note or the log after EE 1781 changes any of that. **Still NOT choosable** — choosing it would require inventing recipe/mechanics.
- **Dated-note verdict: yields no CHOOSE candidate and no new ruling affecting choosability.**

## 4. Choose-candidate analysis

Rotation per the EE 1793 next-tick note: last stream chosen was monster (The Bouncer, EE 1781); this tick tries **player-idea first, then engine**. Player-idea yields nothing (§2).

### (a) Player-idea stream
Empty (§2). No primary from this stream.

### (b) Engine stream — remainders re-checked, none now concrete/choosable

Carried from harvest-ee1781 §4 / harvest-ee1770 §4(b), re-checked against the log tail and, where noted, the EE 1792 stamp tree:

- **Prince ear-flick sound-event writer (`m._lastSoundAt`) — CLOSED, no longer a remainder.** It was the EE 1770 engine choose, shipped EE 1779, closed EE 1780. Verified present at the EE 1792 stamp (`hub.out`): one reader in `syncPrince` (game3.js:6569 in demo178) plus exactly three mesa-gated writers `m._lastSoundAt = performance.now()` / `best._lastSoundAt = performance.now()` (game3.js:7767, 8305, 8441), with its pins in test3.mjs. Not choosable again.
- **`classifyStroke` seam — CLOSED** (shipped EE 1494 / closed EE 1495); its accepted out-of-scope residue has no commissioned trigger. Unchanged.
- **Conditional instrumentations — triggers still unmet:** fox-vision premise pin and slopeOut hp/death-source instrumentation are conditional on named e2e failures recurring; the lineage's latest run is Jenkins #157 SUCCESS 265/0 with an empty failure-name set (EE 1792 ship record) — no trigger.
- **AUDIT.md §4 leads** (#8 GPU frame-rate unmeasured, #1 hand-drawn textures not wired, #7 audio pronunciation not ear-verified): still old, un-grounded in the current tree, #7 not ear-verifiable in this pipeline — not choosable as-is without a re-grounding pass (unchanged from EE 1770/1781).
- **`PRINCE_COLD_REALMS`:** a builder-named measure/naming note, not a behaviour item. Unchanged.
- **No other named, grounded engine item** was found in the DEV-LOOP-LOG tail (EE 1791–1793 are consumer/CLOSE records for the Bouncer only, naming no new engine remainder) or in the standing restructure docs checked (DEV-LOOP.md queued items are the already-built idea door's successors — customizable player forms and the in-game roadmap panel, both ruled to enter "behind the idea door"; neither is named in the log as a queued, grounded next engine item for this tick, and this harvest does not promote either on its own inference).

**Engine verdict: the rotation's engine slot yields NO choosable item this tick.** That is a finding, not a gap to fill by invention.

### (c) Monster fallback — The Small One, verified unbuilt

Source of record: `~/workspace/nova-fox/MONSTER-REDESIGN-UNCANNY.md` §3.6 and §4 build order item 4 (the subspace pair: Bouncer, Small One). Slices 1–5 shipped (Whistler EE 1603, Captain EE 1702, Honeybear EE 1717, Long-Ears EE 1743, Prince EE 1768); slice 6, the Bouncer, shipped EE 1792 / closed EE 1793 as a NEW kind `bouncer`. **The Small One (slice 7) is §4's only remaining named monster item.**

§3.6 substance (verbatim in essence): The Small One (Piglet, Shepard 1926) — very small, very fast; his wrongness is kindness: he *flinches* from the fox, a full-body startle **120 ms before** the fox's own action lands, as if he heard it first; ears **+25%**; sound: a small voice-shaped noise, never resolved into a word. Teaches: not everything in subspace is a threat; the fight verbs are a choice — the roster's mercy lesson; killing him is permitted and recorded (the book remembers).

**Hub-side verification at the EE 1792 stamp commit `e3e9c39…` (builds/demo178, via git objects; `hub.out`):**

| Pattern | game3.js | world.js | test3.mjs |
|---|---|---|---|
| `Small One` / `smallOne` / `small_one` / `SmallOne` / `piglet` | 0 | 0 | 0 |
| `syncSmallOne` | 0 | 0 | 0 |
| case-insensitive `small one`; `check("small…` pins | 0 | 0 | 0 |

Contrast at the same stamp, proving the check discriminates: `bouncer` = 41 / 44 / 123 and `syncBouncer` present (game3.js:6602) — the Bouncer is built, the Small One is not. → **The Small One is still unbuilt/unshipped.**

**Named DESIGN gaps (for the DESIGN tick; this harvest fills none of them):**
- §3.6 pins **no underlying kind id** for the Small One (same omission as for the Bouncer). The Bouncer's DESIGN tick (EE 1782–1783) resolved its own case by evidence as a NEW-KIND verdict (kind `bouncer`) — that verdict was for the Bouncer; whether the Small One likewise introduces a kind or maps to an existing one is a DESIGN-tick determination from the full record, not a harvest inference.
- §3.6 states **no drops**, and no realm/rise rule, hp/stages/actions, size/speed measures, flinch implementation (how a startle 120 ms *before* the fox's action is triggered), or mechanism for "the book remembers" a kill. DESIGN must establish each from the record/precedent or name it unstated — none is invented here.

## 5. Ranked CHOOSE recommendation

1. **PRIMARY (monster fallback — the only concrete choosable item): The Small One — F-GAME-90 §4 item 4, second of the subspace pair (§3.6; slice 7 in sequence).** One-line reason: player-idea is empty and the engine rotation slot yields no concrete remainder, while the Small One is fully named and designed in §3.6 (pre-action 120 ms flinch, ears +25%, voice-shaped unresolved sound; teaches the mercy lesson) and verified unbuilt at the EE 1792 stamp (0 code/pin hits, against the Bouncer's positive counts at the same stamp).
   - **Hot files (one line):** hand-edits in the fresh tree only — `world.js` (kind mapping/tables as DESIGN determines) and `game3.js` (Small One mesh + sync: pre-action flinch, +25% ears, voice-shaped sound) and `test3.mjs` (new pins for the Small One); regenerated by build3.py: `_built_module3.mjs`, `index.html`, `lite.html`.
   - DESIGN must first state: the underlying kind mapping §3.6 omits, plus drops and the other §3.6-unstated measures listed in §4c.
2. **Fallback (engine, weak):** re-ground one AUDIT.md §4 lead in demo178 at a DESIGN tick — not choosable as-is (unchanged from EE 1770/1781).

**Explicitly NOT chosen, and why:**
- Any player idea — none exist (all scrolls byte-identical, 0 `IDEA|`).
- Any engine item as primary — no concrete named remainder exists: ear-flick writer CLOSED (shipped EE 1779, verified at the stamp), `classifyStroke` CLOSED, conditional instrumentations untriggered (Jenkins #157 265/0, empty failure set), AUDIT.md §4 leads un-grounded, `PRINCE_COLD_REALMS` a measure note only.
- The flux capacitor / Book 7 snapshots — function RULED as time travel, but recipe UNRULED and snapshot/travel mechanics expressly unstated (derivations D-B7-1…5, none decided); Will's ruling still needed — do not invent.
- §3.7 reserve figures (the mate, the Boy, the Sailor, tale figures) — explicitly "held in reserve / deliberately not rostered this pass."
- The Bouncer — already shipped EE 1792 and CLOSED EE 1793.
- Any invented monster, engine item, mapping, or mechanic — none created here.

## 6. Rulings check

Nothing here touches: **the Lance** (unruled/dormant), **token parameters (n)/(o)** (draft behaviour), or **price** ($6 via Gumroad only). **Gumroad leg for EE 1792 remains BLOCKED/owed** pending Gumroad connector reconnection (per the EE 1792 ship and EE 1793 CLOSE records: connector not connected, product still DRAFT, download still references the EE 1630 artifact; only the EE 1792 artifact needs uploading when reconnected) — a per-ship leg, noted, not pipeline work. EE 1792 build remains staged, not installed (webroot still EE 1779; install is Will's step).

## Blockers / errors
- None in the investigation: all gateway GETs HTTP 200; fleet-ssh transport exit 0. No transport failures to report.
