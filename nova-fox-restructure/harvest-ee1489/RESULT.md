# Nova Fox Harvest Verification — EE 1489 tick (2026-11-29 ~05:30 CST)

Read-only verification only. No code edited, no commit/push/stamp/stage/merge, no Jenkins trigger.

Context verified: EE 1488 CLOSED THE THICKET (shipped EE 1487, demo94, stamp commit b658c761656a4a56e5546e9dc10b6938c31a7686) per DEV-LOOP-LOG.md tail. No loop-line item mid-pipeline and no loop-line MR pending in that close entry; this tick is HARVEST + CHOOSE, rotation points to ENGINE (last loop-line item THE THICKET, monster stream).

## 1. Hub — aletheia-core, ~/nf-repo (via fleet-ssh.sh, scripts scp'd and invoked by bare path)
Evidence: `hub-check.txt`, `hub-check.sh`, `mr-entry.txt`, `jenkins-final.txt` (+ `hub-jenkins*.sh`, `jenkins.txt`, `jenkins2.txt`)

- `git fetch origin`: exit 0
- HEAD: `b658c761656a4a56e5546e9dc10b6938c31a7686` (short `b658c76`) — exactly the EE 1487 THICKET stamp commit named in the task
- origin/exo: `b658c761656a4a56e5546e9dc10b6938c31a7686` — matches HEAD
- `git ls-remote origin refs/heads/exo`: `b658c761656a4a56e5546e9dc10b6938c31a7686` — matches HEAD
- Branch: `exo`
- Tracked-dirty count: **0**
- REBASE-NEEDED grep across top-level `*.md` in ~/nf-repo: **total 0**
  (BUILD-QUEUE.md:0, JOY-BANTER-DRAFT-EMISE.md:0, JOY-BANTER.md:0, MR-ENTRY.md:0, README.md:0)
- MR-pending evidence: DEV-LOOP-LOG EE 1488 CLOSE states no MR pending; hub top-level MR-ENTRY.md is the historical EE 1351 X-FACTOR entry (demo73, base c51efdd) — not a pending loop-line MR, and carries 0 REBASE-NEEDED. No other pending-MR evidence found.
- Builds: highest demo tree in hub `builds/` = **demo94** → **next free tree = demo95**
  Note: EE 1484–1487 consumer ticks used demo95 as a *gate copy* (`cp -a` from demo94, removed after gating, verified absent in EE 1484–1485 entry) — it is not a committed tree in `builds/`, so demo95 remains the next free tree number by the highest+1 convention. Gaps below 94 exist (67, 83, 84, 87, 89 absent in the sorted list in hub-check.txt).

### Jenkins nova-fox-e2e (read-only REST via hub builders token, evaluated hub-side; token never printed — only TOKEN_LEN=34 recorded)
Evidence: `jenkins-final.txt` (HTTP 200)
- lastBuild: **#95** — result **SUCCESS**, building=false, timestamp 1795951076873
- lastCompletedBuild: #95; lastSuccessfulBuild: **#95**; lastFailedBuild: #94
- nextBuildNumber: **96**
- Method note: first probes failed for local reasons, not Jenkins reasons — hub proxy env vars and curl globbing of the `tree=` brackets. Final script (`hub-jenkins3.sh`) unsets proxy vars, sets no_proxy, and uses `curl -g`; Jenkins listens only on 100.88.154.1:8080 on the hub (ss output in jenkins2.txt). GET only — nothing triggered. #95 SUCCESS matches the EE 1487 consumer re-gate record in DEV-LOOP-LOG.md.

## 2. Gateway harvest — https://phext.tech/api/v2/select?p=nova-phox-world
Evidence: `gw-ideas.txt`, `gw-board.txt`, `gw-purchase.txt`, `gw-ledger.txt`, `gw-summary.txt`

| Scroll | Coord | HTTP | Bytes | sha256 (full) | IDEA\| count |
|---|---|---|---|---|---|
| ideas | 1.1.1/1.1.7/1.1.1 | 200 | 125,946 | d7892cd781a679382814e391ee04cf76f60f233cd8ce2fb8766b2165e11b0eeb | **0** |
| board | 1.1.1/1.1.2/1.1.1 | 200 | 3,524 | 304225cb303c85ef92edeb0ce9580f61f3ce78e47db29dd46cea8aaa09e792df | n/a |
| purchase | 1.1.1/1.1.3/1.1.1 | 200 | 65 | cf5562d4bcd1bcb91153386972e15ef21c65b8aa404caeae1e6714f256be0df1 | n/a |
| ledger | 1.1.1/1.1.4/1.1.1 | 200 | 362 | b98fa544c8ee8290a4de443209725e3ca199becbe03067dd140fd55632e2b67f | n/a |

- Ideas vs EE 1480 harvest record (125,946 B, sha256 d7892cd781a679382814e391ee04cf76f60f233cd8ce2fb8766b2165e11b0eeb, 0 IDEA lines): **byte-identical by full sha256 — UNCHANGED**. No new player ideas.
- What the ideas scroll actually contains (inspected this tick before body cleanup): 1,235 lines, first line `mutual-registry|1232|ee1395`, 1,232 lines starting `person|` — it is the mutual-registry occupancy, not player ideas. This is the known ideas-coordinate reconciliation issue (see §4, candidate C), unchanged.
- All other scrolls also byte-identical to the EE 1480 values above.

## 3. Dated note — ~/memory/2026-11-29.md after 05:29 CST (EE 1488 CLOSE)
Evidence: `dated-note-check.txt`
- **No Nova Fox entries and no player-idea intake after 05:29 CST** at check time.
- The only entry timestamped after 05:29 is the QTS timeline-shenanigans watch at 05:30 CST (EE 1488, SILENT) — unrelated.
- The most recent Nova Fox dated-note entry remains the EE 1487 THICKET ship/stage line (before the cutoff).

## 4. Engine-stream candidate evidence (no candidates invented)

**No dedicated standing-weakness-list / engine-queue document exists** in ~/workspace/nova-fox-restructure/: a grep for "weakness" across all top-level *.md finds only DEV-LOOP.md:41, DEV-LOOP-LOG.md (historical), and unrelated SOLVER.md uses. The standing queue definition is DEV-LOOP.md §"The three standing streams", item 3 (lines 38–42): "performance, the gesture/flute/draw systems, the shared-world machinery, mobile, audio — chosen from the standing weakness list, measured before and after where measurement exists."

Concrete named-but-unbuilt engine follow-ups found:

- **A. Gesture recognizer classifier-seam fragility (game-side, unpatched).** DEV-LOOP-LOG.md EE 976 entry, lines ~805–812: "`classifyStroke` counts corners on a strided walk including the closing segment; a stroke starting exactly on a vertex can lose that vertex's corner at the seam … **Named as a genuine game-side fragility** (the recognizer is point-count luck at the seam) — NOT patched: a hub rebuild degrades the build (EE 969 caution), so a game-code seam fix belongs in a tree built where the narration/film assets exist." Harness workarounds shipped instead; the game-code fix itself is still unbuilt. Caveat for the coordinator: the stated precondition (a tree built where narration/film assets exist) must be checked at DESIGN.
- **B. slopeOut hp / death-source instrumentation — CONDITIONAL ONLY, condition NOT met.** DEV-LOOP-LOG.md EE 1486 entry (line 22422 in file): "If a re-gate fails on this same name again, the single resolving step is a producer BUILD instrumenting hp-at-walk-start and death source in slopeOut." The EE 1487 re-gate (Jenkins #95) PASSED with the rift-slope failure not recurring, so this step is **not triggered** — listed so it is not mistaken for an active candidate.
- **C. Ideas-coordinate reconciliation — owed, but explicitly NOT a loop build item.** DEV-LOOP-LOG.md EE 1430 harvest (line 21826) and EE 1469 harvest (line 22268), repeated at many ticks: "The ideas-coordinate reconciliation (1.1.7: ideas allocation vs mutual-registry occupancy) remains owed to the scroll planner … a planner reconciliation, not a loop build item, and it does not block this tick's choice." Still live this tick (§2: the scroll still holds the mutual registry). Coordinator should not choose it as the engine build item; it is planner work.
- **D. AUDIT.md §4 "Open items on the game (verified)" — older design-doc items, engine-adjacent, none loop-chosen since:** AUDIT.md lines 70–118, esp. #8 "Frame rate on real hardware unmeasured. Both perf passes used a software-rendered harness … a GPU-side frame measurement remains the honest follow-up (V5-REPORT §Performance)"; #1 "Hand-drawn textures not wired" (`makeAtlas()` still procedural; wiring specced in TEXTURES.md, "explicitly left undone"); #7 audio pronunciation "not ear-verified — no listening pass has ever been possible in this pipeline." These are sourced candidates only in the AUDIT sense; several are measurement/verification tasks rather than code builds, and AUDIT predates the loop — DESIGN would need to re-ground them in demo94.
- **Excluded (not loop-choosable):** F-GAME-66 (open, CLAIMED-BY-CHAT, DESIGN landed EE 1446) and F-GAME-63/64/65 (await chat-line design passes) — named in the EE 1488 CLOSE next-tick line; they belong to the chat line, not the loop's engine choice.

## Summary for coordinator
- Hub HEAD b658c76 (= EE 1487 THICKET stamp commit), clean (tracked-dirty 0), exo = origin/exo = ls-remote.
- REBASE-NEEDED: 0. No loop-line MR pending (log EE 1488 CLOSE + hub MR-ENTRY.md is historical EE 1351 only).
- Jenkins nova-fox-e2e: lastBuild #95 SUCCESS, building=false, lastSuccessful #95, lastFailed #94, nextBuildNumber 96. GET only.
- Ideas: 0 IDEA| lines, 125,946 B, sha256 d7892cd7… — byte-identical to EE 1480, unchanged; content is the mutual registry (1,232 `person|` lines), no player ideas waiting.
- Board/purchase/ledger: all HTTP 200, byte-identical to EE 1480.
- Dated-note intake after 05:29 CST: none (no Nova Fox, no player-idea).
- Next free demo tree: demo95.
- Engine candidates: (A) classifyStroke seam game-side fix — the one concrete unbuilt engine follow-up named in the log (DEV-LOOP-LOG EE 976), with its build-location precondition; (B) slopeOut hp/death instrumentation is conditional-only and NOT triggered (#95 passed); (C) ideas-coordinate reconciliation is owed to the scroll planner, explicitly not a loop build item; (D) AUDIT.md §4 items #8/#1/#7 as older sourced leads needing re-grounding. No dedicated weakness-list file exists — DEV-LOOP.md lines 38–42 are the standing queue definition.
