# Harvest EE 1745 — Nova Fox dev loop (read-only investigator)

- Tick: EE 1745 (hub clock 2026-11-30T11:31:09-06:00 reported EE=1745; gateway/dated-note checks same window, America/Chicago).
- Scope: read-only. No edits to DEV-LOOP-LOG.md or any log/memory file. No build/test/stage/commit/push performed.
- Hub evidence: `hub-check.sh` / `hub.out` in this directory (script scp'd to aletheia-core, invoked by bare path via fleet-ssh.sh, pattern from harvest-ee1730 / close-ee1744).
- Context verified in DEV-LOOP-LOG.md tail: The Long-Ears shipped EE 1743 in demo170, CLOSED EE 1744 (11:26 CST); its named next tick is this HARVEST + CHOOSE; last stream chosen was monster (EE 1730).

## 1. Priority checks (hub-side, aletheia-core via fleet-ssh.sh)

Transport: SUCCESS — fleet-ssh.sh to aletheia-core (100.88.154.1, user wbic16) completed, exit 0. No transport error.

- **REBASE-NEEDED in top-level `*.md` in `~/nf-repo`: total occurrences = 0** (total lines = 0).
  Per-file: `BUILD-QUEUE.md:0`, `JOY-BANTER-DRAFT-EMISE.md:0`, `JOY-BANTER.md:0`, `MR-ENTRY.md:0`, `README.md:0`.
  → Priority (1) does NOT fire: no REBASE-NEEDED flag open.
- **Hub exo head — UNMOVED past the EE 1743 stamp:**
  - `origin/exo` = `bc23c7f4084f6b8337b18ef0a492a20492f23f92`
  - `git ls-remote origin exo` = `bc23c7f4084f6b8337b18ef0a492a20492f23f92  refs/heads/exo` — matches origin/exo.
  - Stamp commit `bc23c7f4084f6b8337b18ef0a492a20492f23f92` (EE 1743 stamp) is ancestor of origin/exo (rc=0); rev-list stamp..origin/exo = **0**; log stamp..origin/exo empty. Head subject: "demo170: stamp NF_SHIP_EE:1743".
  - (Local `HEAD` in ~/nf-repo = `b3de164924ffb2a2ffdb7d52ae04f4f491a8bb38`, same subject line as in prior harvests; canonical origin/exo / ls-remote value above is the head of record.)
  → Exo has NOT moved past the EE 1743 stamp.
- **MR queue:** EMPTY (per DEV-LOOP-LOG.md EE 1743 ship record and EE 1744 CLOSE record; hub-side checkable only as git state — no top-level *.md in ~/nf-repo contains "MERGE REQUEST").
  → Priority (2) consumer window does NOT fire. No item is mid-pipeline (Long-Ears CLOSED EE 1744), so this tick is HARVEST + CHOOSE.

## 2. Ideas scroll harvest (phext.tech /api/v2 gateway, phext `nova-phox-world`)

All GETs `https://phext.tech/api/v2/select?p=nova-phox-world&c=<coord>`:

| Scroll | Coord | HTTP | Bytes | sha256 | Lines starting `IDEA\|` |
|---|---|---|---|---|---|
| ideas | 1.1.1/1.1.7/1.1.1 | 200 | 125,946 | `d7892cd781a679382814e391ee04cf76f60f233cd8ce2fb8766b2165e11b0eeb` | 0 |
| board | 1.1.1/1.1.2/1.1.1 | 200 | 3,524 | `304225cb303c85ef92edeb0ce9580f61f3ce78e47db29dd46cea8aaa09e792df` | 0 |
| purchase | 1.1.1/1.1.3/1.1.1 | 200 | 65 | `cf5562d4bcd1bcb91153386972e15ef21c65b8aa404caeae1e6714f256be0df1` | 0 |
| ledger | 1.1.1/1.1.4/1.1.1 | 200 | 438 | `62811ab4489b953f5f37d537615b5784cb9ba6250937def6c11a5f962dd7373a` | 0 |

- Ideas scroll vs prior known (125,946 B, sha256 `d7892cd781a679382814e391ee04cf76f60f233cd8ce2fb8766b2165e11b0eeb`, 0 IDEA lines): **BYTE-IDENTICAL — unchanged.** Content still begins with the mutual-registry record (`mutual-registry|1232|ee1395…`), not player ideas. Board/purchase/ledger hashes also match the EE 1730 harvest exactly.
- → Player-idea stream yields **nothing**: no unshipped player idea exists to choose.

## 3. Dated note ~/memory/2026-11-30.md

- Lines starting `IDEA|`: **0**. Total occurrences of `IDEA|`: **0** (grep, file not read whole).
- Scan for any player-idea submission or new Nova Fox loop intake after the EE 1744 CLOSE (11:26 CST): **none found.** Post-close entries are routine bookkeeping only — EE 1744 task-concurrency watchdog (11:27 CST), ATW play-test watch (11:28 CST, no ATW inbound), and an EE 1745 awsbox-site-watch (all up). The only Nova Fox entry in the window is the already-recorded EE 1743 Long-Ears ship line.
- → Dated note yields no player idea and no new loop intake.

## 4. Engine candidates (ACCEPTANCE-FIXTURES.md, cross-checked vs DEV-LOOP-LOG.md)

All fixtures below carry an explicit OPEN status in ACCEPTANCE-FIXTURES.md. Fixture-OPEN is distinct from pipeline state: several fixtures stay OPEN by rule until Will's played verdict on an installed carrying build, even after their pipeline item shipped and CLOSED. Those are excluded from the recommendation per the brief.

- **F-GAME-105 — "a fox can dance, and another fox can see it"** (filed EE 1635): OPEN as a fixture, but its pipeline item **SHIPPED EE 1654 (demo153) and CLOSED EE 1655** in DEV-LOOP-LOG.md; EE 1704 evaluator note: two-client played legs UNREACHABLE in that harness. → Already shipped/closed as a pipeline item; awaiting played evidence only. **Excluded.**
- **F-GAME-106 — "hops feel genuine: liftoff and landing answer the hop itself"** (filed EE 1641): OPEN; audio-feedback enhancement (fixed 300 Hz jump / landing only past |vy|>9 in the ground state). **Built, not shipped:** producer branch `ee1641-audio-feedback` (demo146, unit 2301/0, core legs played-verified) in `audio-feedback-ee1640/RESULT.md` + `MR-ENTRY.md`; the EE 1663 wiki record calls audio feedback "built merge-ready, unshipped", and no MR/ship/close for it appears in DEV-LOOP-LOG.md. → Built-but-unlanded feature work, not a fresh unbuilt defect; its remaining bar is played audio verdict. Not recommended as this tick's fresh CHOOSE.
- **F-GAME-107 — "the greeter's pulse sounds when it is sent"** (filed EE 1641): OPEN; sender-side pulse was silent (`mpPulse()` made no sfx call). Same status as F-GAME-106: built on `ee1641-audio-feedback`, played-verified in-session per audio-feedback-ee1640/RESULT.md, unshipped, no log MR/ship/close. Not a fresh candidate.
- **F-GAME-108 — "panels and the sign-in card answer the hand"** (filed EE 1641): OPEN; board/ideas/realms/sign-in card were silent. Same audio branch: built, board leg played-verified, card legs pinned, unshipped, no log MR/ship/close. Not a fresh candidate.
- **F-GAME-109 — "a Homecoming meeting sounds"** (filed EE 1641): OPEN; meeting was a silent toast (`collectMeet()` called no sound). Same audio branch: built, harness-verified, played leg awaits a gateway-backed session, unshipped, no log MR/ship/close. Not a fresh candidate.
- **F-GAME-110 — "the light itself tells you which realm you are in"** (filed EE 1649): OPEN as a fixture, **BUILT EE 1652** (atmosphere slice 1, `sunDirFor`), **SHIPPED EE 1659 (demo154) as part of the atmosphere stack and pipeline-CLOSED EE 1669**; EE 1706 evaluator note PARTIAL (light-direction leg not established in play). → Already shipped/closed; awaiting Will's played verdict only. **Excluded.**
- **F-GAME-111 — "Delta Wood's river is water, not a dry ditch"** (filed EE 1649): OPEN as a fixture, **BUILT EE 1652** (atmosphere slice 2, `waterSurfaceY`), **SHIPPED EE 1659 (demo154, atmosphere stack) and pipeline-CLOSED EE 1669**; EE 1706 evaluator note PARTIAL (no water surface distinguishable in frames). → Already shipped/closed; awaiting played verdict only. **Excluded.**
- **F-GAME-112 — "the winds of change are in the air, and every fox feels the same wind"** (filed EE 1649): OPEN as a fixture, **BUILT EE 1652** (atmosphere slice 3, `windFor`/motes), **SHIPPED EE 1659 (demo154, atmosphere stack) and pipeline-CLOSED EE 1669**; EE 1706 evaluator note PARTIAL (cross-client determinism not established; code-read notes each client feeds `windFor` a tick from its own `performance.now()` clock). → Already shipped/closed; awaiting played verdict only. **Excluded.**
- **F-GAME-114 — "the guardian never enters the wall"** (filed EE 1652): **OPEN — verified carefully, still unshipped and unclosed.** See §4a.
- Also OPEN, for completeness: **F-GAME-113** (earlier Nova Foxes drop-down — built, shipped EE 1659, variants trim shipped EE 1705 / closed EE 1707, plus the EE 1685 registry-regeneration follow-on closed EE 1687; fixture awaits Will's played verdict — excluded), **F-GAME-115/116/117/118** (telemetry set, filed EE 1652 — built + played/proven EE 1660, telemetry shipped EE 1665 in demo156 and pipeline-closed EE 1667; fixtures await Will's verdict / non-producer replay — excluded), **F-GAME-119** (shipped EE 1734, pipeline-closed EE 1735; fixture OPEN for Will's landscape played verdict — excluded) and **F-GAME-120** (shipped EE 1728, pipeline-closed EE 1729; fixture OPEN for played-path verification — excluded).

### 4a. F-GAME-114 — careful status verification

- Fixture (ACCEPTANCE-FIXTURES.md, filed EE 1652): Will's played failure on the EE 1648 build (demo148, installed) — "the boss glitched into the wall and I was able to collect the heart without killing him". CHECK: during the Hall boss fight, at **every** phase (all three exact-thirds phases), under **every** movement source (pursuit/pathing, F-GAME-96 recoil, phase-transition movement, rush/slam), the guardian's body never enters, clips, or sticks in wall geometry. Heart-collection gating is explicitly NOT in scope (Will's separate ruling).
- Diagnosis on record (`diagnosis-fgame114/RESULT.md`, EE 1652, also summarised in DEV-LOOP-LOG.md EE 1652 entry): named fix sites in **world.js** — `_monsterPassable` gives the guardian only the DUNGEON bounding box inset one block (bx ∈ [41,62], bz ∈ [27,44]) and never consults the Hall's real solid geometry; `_monsterMove` tests only the single destination cell, so pursuit, the phase-2+ rush (~1.94 cells/tick, can skip a 1-cell feature), and recoil all move under the rectangle test, and once the centre is in a wall cell nothing reports or recovers it. Fix shape named: passability must consult real Hall solidity for destination **and crossed** cells; staged Hall replay pins must FAIL on demo148 code and PASS on the fix, across all three phases.
- DEV-LOOP-LOG.md cross-check: **no DESIGN/BUILD/TEST/MERGE-READY/ship/CLOSE pipeline entry for F-GAME-114 as an item.** Log mentions are only: its filing/diagnosis (EE 1652), a producer branch `ee1652-fgame114-guardian-wall` *seen on fetch* at EE 1655–1657 recon with the explicit notes "no MR in the log, not merged", and later Captain-design/build entries stating F-GAME-114 is OPEN and untouched by that work. No consumer ever landed it; exo (now at the EE 1743 stamp) carries no F-GAME-114 ship.
- → F-GAME-114 is a genuine, unbuilt/unshipped, concrete OPEN **defect** — not a built-but-unlanded feature (contrast F-GAME-106–109) and not merely awaiting a played verdict on an already-shipped build (contrast F-GAME-105/110/111/112/113/115–120).

## 5. Monster stream — next slice after Long-Ears (for the record)

- Per `~/workspace/nova-fox/MONSTER-REDESIGN-UNCANNY.md` §3.5 + §4 build order item 3 ("The Honeybear (glimmer), the Long-Ears (Pillar), the Prince (Mesa)"): the next monster slice after the Long-Ears is **the Prince (Mesa redesign, §3.5 — Salten's stag / Prince of the Forest)**. Not chosen this tick: rotation puts engine next.

## 6. Rotation reasoning & CHOOSE recommendation

- Rotation player-idea → monster → engine; last stream chosen was monster (EE 1730, Long-Ears — shipped EE 1743, closed EE 1744). Player-idea yields nothing again (ideas scroll byte-identical, 0 IDEA lines; dated note 0 IDEA lines, no intake after the EE 1744 CLOSE). No REBASE-NEEDED, MR queue empty, nothing mid-pipeline. → Engine is next.
- **CHOOSE recommendation: F-GAME-114 — "the guardian never enters the wall" (engine stream).**
- One-line reason: it is the earliest-filed concrete OPEN defect that is neither already shipped/closed as a pipeline item nor built-but-unlanded — Will's own played failure, with a named diagnosis and fix site (`_monsterPassable` / `_monsterMove` in world.js) and a clear replay acceptance check (guardian never enters wall geometry in any of the three fight phases, under any movement source; pins FAIL on demo148, PASS on the fix).
