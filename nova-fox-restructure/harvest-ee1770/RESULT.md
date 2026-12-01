# Nova Fox Harvest Investigator — EE 1770 (2026-11-30 ~14:22–14:25 CST) — READ-ONLY

Evidence class: **read-back / live GETs** — phext.tech gateway GETs live from this VM (raw bodies saved in this directory as `ideas.out` / `board.out` / `purchase.out` / `ledger.out`), hub-side read-only checks on aletheia-core via fleet-ssh.sh (scripts `hub-check.sh`, `hub-sound.sh`; outputs `hub.out`, `hub-sound.out` in this directory), local DEV-LOOP-LOG.md / design-doc / dated-note reads. No edits to DEV-LOOP-LOG.md, no build/commit/push/stage, no game-tree change. Only files written are in this directory. EE computed at investigation: 1770 (unix 1796070255 local; hub clock 2026-11-30T14:25:36-06:00 also EE 1770).

## One-line verdicts
- Queue: REBASE-NEEDED total **0** hub-side; origin/exo **unmoved** at the EE 1768 stamp head; MR queue **EMPTY** per EE 1769 CLOSE — priorities (1) and (2) do not fire.
- Player ideas: **NONE — no unshipped player ideas exist.** Ideas scroll byte-identical to EE 1677 and EE 1759, 0 `IDEA|` lines, still occupied by the mutual-registry.
- Dated note: no NEW player-idea submission or unrecorded loop intake. The flux capacitor (EE 1762) is **NOT choosable** — recipe and function are UNRULED.
- **Recommended CHOOSE (engine stream): wire a sound-event writer for the Prince's dormant ear-flick trigger — write `m._lastSoundAt` when a Prince (mesa) strike/spit sound actually plays, so `syncPrince`'s already-pinned 0.5 s ear-flick fires live.** Verified dormant: the field is only ever read, never written, in the shipped EE 1768 tree.

## 1. Priority checks (hub-side, aletheia-core via fleet-ssh.sh)

Transport: SUCCESS (scp + fleet-ssh.sh, exit 0, hostname/repo reached; `hub.out`).

- **(a) REBASE-NEEDED in top-level `*.md` in `~/nf-repo`: total occurrences = 0.** Per-file: `BUILD-QUEUE.md:0`, `JOY-BANTER-DRAFT-EMISE.md:0`, `JOY-BANTER.md:0`, `MR-ENTRY.md:0`, `README.md:0`. → Priority (1) does NOT fire.
- **(b) Exo head — UNMOVED.** `git fetch origin` succeeded; `origin/exo = 07369836a7a2ccac2c01de9a1aa102662d1c3018`; `git ls-remote origin exo = 07369836a7a2ccac2c01de9a1aa102662d1c3018 refs/heads/exo` — exactly the expected EE 1768 stamp head; head subject `demo174: stamp NF_SHIP_EE:1768`; expected hash is ancestor (rc=0), `rev-list expected..origin/exo = 0`. Hub worktree `HEAD = b3de164924ffb2a2ffdb7d52ae04f4f491a8bb38` is the stale producer-branch checkout noted in every prior harvest, NOT the branch of record — origin/exo above is.
- **(c) MR queue:** DEV-LOOP-LOG.md tail, last entry EE 1769 CLOSE (The Prince), states verbatim in substance: "MR queue EMPTY. No REBASE-NEEDED flags open." Hub-side corroboration: no top-level `*.md` in `~/nf-repo` contains "MERGE REQUEST". → Priority (2) consumer window does NOT fire; no item is mid-pipeline, so this tick is HARVEST + CHOOSE.

## 2. Harvest — ideas scroll (phext.tech /api/v2 gateway, phext `nova-phox-world`)

Method (same as EE 1677 / EE 1759): `GET https://phext.tech/api/v2/select?p=nova-phox-world&c=<coord>` — live GETs this tick.

| Scroll | Coord | HTTP | Bytes | sha256 (short … full in .out) | `^IDEA|` lines | Changed vs newest baseline (EE 1759, identical to EE 1677) |
|---|---|---|---|---|---|---|
| ideas | 1.1.1/1.1.7/1.1.1 | 200 | 125,946 | d7892cd7…0eeb (`d7892cd781a679382814e391ee04cf76f60f233cd8ce2fb8766b2165e11b0eeb`) | 0 | NO — byte-identical |
| board | 1.1.1/1.1.2/1.1.1 | 200 | 3,524 | 304225cb…92df (`304225cb303c85ef92edeb0ce9580f61f3ce78e47db29dd46cea8aaa09e792df`) | 0 | NO — byte-identical |
| purchase | 1.1.1/1.1.3/1.1.1 | 200 | 65 | cf5562d4…df1 (`cf5562d4bcd1bcb91153386972e15ef21c65b8aa404caeae1e6714f256be0df1`) | 0 | NO — byte-identical |
| ledger | 1.1.1/1.1.4/1.1.1 | 200 | 438 | 62811ab4…73a (`62811ab4489b953f5f37d537615b5784cb9ba6250937def6c11a5f962dd7373a`) | 0 | NO — byte-identical |

- Newest baseline used: EE 1759 harvest (which itself matched EE 1677 for ideas/board/purchase/ledger; the ledger's 362→438 B change had already happened by EE 1677). All four match EE 1759 exactly — nothing has changed since.
- Ideas content still begins `mutual-registry|1232|ee1395`, then `policy|…`, `fields|…`, `person|…` rows — it is the mutual-registry, not player-idea content.
- **Player-idea verdict: NO unshipped player ideas exist.** The set is empty; oldest-first is moot. The idea door is built/shipped; the channel is simply empty.

## 3. Harvest — day's dated note ~/memory/2026-11-30.md

Read/grepped whole file (3,657 lines at check): `IDEA|` occurrences = 0.

- **No NEW player-idea submission and no new loop intake not already in DEV-LOOP-LOG.** Entries after the EE 1769 CLOSE window are routine bookkeeping only (ATW watch — no message, awsbox site-watch — all up, task-progress tick 4160, watchdog, Softmax watch series, a Reboot-thread flush) — none is Nova Fox loop intake.
- **Flux capacitor (EE 1762): NOT choosable pipeline work.** Both records agree: DEV-LOOP-LOG EE 1762 — "the flux capacitor is a Workshop crafted item (Will); recipe and function UNRULED; no fixture, no build", recorded in design.6duml ch. 17 / Appendix M §7 with two open questions; dated note (line ~3540 and extraction claim 3a34b24a…) — "Its recipe and its function are NOT yet ruled — recipes are Will's to give; nothing invented." The loop builds *around* unruled questions, never *through* them: choosing it would require inventing recipe/function, which is exactly what the record forbids. It stays a Will-ruling wait, not a pipeline item.
- Other dated-note Nova Fox content is already-recorded direction/ship bookkeeping (monster care/Uncanny direction, 6DUML/modularization, playtest feedback, ship lines) — already in the pipeline record, not new intake.
- **Dated-note verdict: yields no CHOOSE candidate.**

## 4. Choose-candidate analysis (engine stream)

Rotation per EE 1769 next-tick note: last stream chosen was monster (The Prince, EE 1759); this tick tries player-idea first (§2 — yields nothing), then **engine**.

### (a) PRIMARY — Prince ear-flick sound-event writer (`m._lastSoundAt`) — engine item, verified

- Named gap, carried in the log at EE 1761–1769 (DESIGN/BUILD/TEST/MERGE-READY/CLOSE): "ear-flick live trigger dormant by construction (`m._lastSoundAt` written by no shipped system yet)"; CLOSE EE 1769 repeats it as a carried named gap, unchanged.
- **Verified hub-side at the EE 1768 stamp commit `07369836…` (builds/demo174), read-back from git objects (demo174 is not materialized in the hub worktree — `demo174_absent_in_nf_repo` — so the stamp tree was read via `git show`/`git grep` at the commit):**
  - `_lastSoundAt` occurs **exactly once in source**: `game3.js:6486` — `const snd = m._lastSoundAt || 0;` inside `syncPrince(m, mesh, now, dt)` (game3.js:6473). The other two hits are generated copies of the same line (`_built_module3.mjs`, `index.html`).
  - `git grep _lastSoundAt <stamp> -- builds/demo174/` returns **only that read — no assignment/write anywhere** (`m._lastSoundAt = …` does not exist). Confirmed: the field is never written by any shipped system.
  - Consumer logic is complete and unit-pinned except for the live trigger: `syncPrince` comment states the intended semantics — "any strike/spit sound from this thing is a causing sound; the ears flick 0.5 s after it, never at it" — then `u.princeSoundSeen` / `u.princeEarFlickAt = princeEarFlickAt(snd)` / `princeEarFlickDue(...)` drive the ear meshes for 220 ms. The pure helpers are pinned in `test3.mjs` ("prince: ear flicks 0.5 s after their causing sound": `PRINCE_EAR_FLICK_DELAY_MS === 500 && princeEarFlickAt(1000) === 1500 && …`) — but that pin tests the helpers with a synthetic timestamp, never a live writer.
  - **Sound systems that could write it exist in the same file:** the `sfx` object (`game3.js:205`, WebAudio: `AudioContext` ×3, `noise()` at :288, `tone()`), with monster/strike/spit voices — e.g. `strikeHit()` (:335), the monster-kind sound at ~:408 (mesa frequency 550 named in its kind table), and the Prince's own `sfx.princeBranchSnap(bearingDeg)` (:~505, called from `syncPrince` on first engagement). There is no separate `audio.js`/`sound.js` in demo174 (verified absent); `music.js` shares sfx's context. So the natural writer is at the mesa's strike/spit sfx call sites (and arguably the branch-snap call): set `m._lastSoundAt = now` (the `performance.now()` clock `syncPrince` already compares against) when that monster's sound actually plays.
  - **Is it an engine item? Yes.** It wires a shipped monster's presentation to the shared sound system — no new monster, no new design surface, no ruling needed: the causing-sound semantics, the 0.5 s delay, and the flick are already designed, built, and pinned; only the event writer is missing. It is the Prince's own named, carried remainder, in the same class as prior engine remainders the loop has chosen.
  - **Hot files (one line, for later producers):** hand-edits in the fresh tree only — `game3.js` (the mesa strike/spit sfx call sites that should stamp `m._lastSoundAt`, plus any `syncPrince` wiring if the DESIGN tick prefers stamping inside the sfx dispatch; `syncPrince` itself at :6473–6505 otherwise untouched) and `test3.mjs` (new live-writer pins: a played mesa sound sets the field, the flick follows 0.5 s later in sync); regenerated by build3.py: `_built_module3.mjs`, `index.html`, `lite.html`. NOT touched: `world.js` (the `princeEarFlickAt/Due` helpers already exist and are pinned), any other monster's sync, fight tables.

### (b) Other named open engine remainders — checked, ranked below the primary

- **`classifyStroke` seam (EE 976) — CLOSED, not open.** The EE 976 fragility was chosen EE 1489, designed EE 1490, built EE 1491 (cyclic corner walk, `firstDir` seam turn), shipped EE 1494, CLOSED EE 1495. Verified still fixed at the EE 1768 stamp: `game3.js:13130 classifyStroke` with `firstDir` captured at :13154–13158 and the seam turn counted at :13188–13192. Its only residue is the stride-alignment dilution the EE 1490 design *explicitly accepted as out-of-scope* with no trigger commissioned (repeatedly re-checked in later harvests, e.g. EE 1502–1530s engine groundings) — not choosable.
- **Conditional instrumentations — triggers unmet:** fox-vision premise pin (EE 1502 §6) and slopeOut hp/death-source instrumentation (EE 1486) are conditional on named e2e failures recurring; the lineage has run 265/0 since (Jenkins #153 at EE 1768/1769, failure-name set empty) — no trigger.
- **AUDIT.md §4 leads** (#8 GPU frame-rate unmeasured, #1 hand-drawn textures not wired, #7 audio pronunciation not ear-verified): old, never re-grounded in the current tree, #7 not ear-verifiable in this pipeline — not choosable without a re-grounding pass, per the EE 1489+ precedent.
- **`PRINCE_COLD_REALMS` builder-named measure** (the Prince's other carried gap): a naming/measure note, not a behaviour gap — at most a rider on the primary item's DESIGN, not a standalone item.
- **Harness ports:** the Item #5 harness-port lineage (EE 1089–1096+) is historical/closed work, not a named open remainder in the log tail or the restructure docs — no open harness-port item found.
- **Gumroad leg for EE 1768:** still BLOCKED/owed (connector not connected, product DRAFT) — a per-ship leg, not pipeline work, and not choosable.
- **Monster fallback (not engine):** if the parent rejects the engine primary, the standing monster queue's next named slice is the F-GAME-90 §4 item 4 subspace pair (Bouncer, Small One) — the Prince was the last of §4 item 3. Named here only as the cross-stream fallback; no new monster is invented.

### Ranked CHOOSE recommendation

1. **PRIMARY (engine): Prince ear-flick live trigger — write `m._lastSoundAt` at the mesa's strike/spit sound call sites in `game3.js` (+ pins in `test3.mjs`).** One-line reason: it is the only concrete, named, still-open item in the record, verified dormant by direct read of the shipped tree (one read, zero writes), with its semantics and delay already designed and pinned — only the writer is missing.
2. Fallback A (monster): F-GAME-90 §4 item 4 — the subspace pair (Bouncer, Small One) redesigns, the standing next monster slices.
3. Fallback B (engine, weak): re-ground one AUDIT.md §4 lead in demo174 at a DESIGN tick before any choose — not choosable as-is.
- Explicitly NOT chosen: the flux capacitor (recipe/function UNRULED — Will's ruling needed first); any player idea (none exist); `classifyStroke` (already shipped/closed EE 1494/1495).

## 5. Rulings check

Nothing in these findings touches: **the Lance** (stays unruled/dormant — not mentioned by any candidate), **token parameters (n)/(o)** (keep draft behaviour — untouched), or **price** ($6 via Gumroad only — untouched; the Gumroad leg remains blocked/owed, nothing published or spent). The primary candidate touches only the Prince's sound-event wiring in `game3.js`/`test3.mjs`.

## Blockers / errors
- None. All gateway GETs HTTP 200; fleet-ssh transport succeeded on both hub scripts (exit 0). Hub grep no-match semantics noted where relevant (REBASE counts are explicit `grep -c` per-file zeros, not a hidden error).
