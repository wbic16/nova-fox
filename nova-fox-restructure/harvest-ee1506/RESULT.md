# Nova Fox Harvest Verification — EE 1506 tick (2026-11-29 ~07:34 CST)

Read-only verification only. No edits to DEV-LOOP-LOG.md, no game-tree edits, no commit/push/merge/stamp/stage, no Jenkins trigger (GET only).

Context: EE 1505 CLOSE closed THE WITHE (monster stream, shipped EE 1504, demo96, stamp 8d9d5c83f01fc7a1cba50145daabe3e933083058) per DEV-LOOP-LOG.md lines 22611–22620. That CLOSE states no MR pending and no REBASE-NEEDED open; next tick is HARVEST + CHOOSE, rotation points to ENGINE (last loop-line item was monster).

## One-line verdicts
- REBASE-NEEDED count: **0** (all 5 top-level *.md in ~/nf-repo)
- MR pending?: **No** — WITHE MR carried EE 1504, closed EE 1505; hub MR-ENTRY.md is only the historical EE 1351 X-FACTOR entry
- Hub head match: **YES** — HEAD == origin/exo == ls-remote == `8d9d5c83f01fc7a1cba50145daabe3e933083058`, subject "demo96: stamp NF_SHIP_EE:1504"
- Ideas yield: **Unchanged, 0 new IDEA lines** — 125,946 B, sha256 identical to EE 1496/1489
- Dated-note intake after 07:31 CST: **None** — no Nova Fox / player-idea intake
- Next free tree: **demo97** (highest in hub builds/ = demo96; demo97 absent — it was the EE 1501/1503–1504 gate copy, removed after gating)
- Jenkins state: **lastBuild #100 SUCCESS** (building=false), lastCompleted #100, lastSuccessful #100, lastFailed #99, nextBuildNumber 101
- EE_NOW: **1506 by formula hub-side** (UNIX_NOW=1795959442; EE=floor((1795959442−1795327200)/420)+1=1506) — formula and sequential tick label agree this tick
- Engine choose grounding: **No candidate has a met trigger** — see §7

## 1. Hub — aletheia-core, ~/nf-repo (via fleet-ssh.sh, scripts scp'd and invoked by bare path)
Evidence: `hub-check.txt`, `hub-check.sh`, `run-hub.sh`, `hub-extra.txt`, `hub-extra.sh`, `jenkins-final.txt`, `hub-jenkins3.sh`

- `git fetch origin`: exit 0
- HEAD: `8d9d5c83f01fc7a1cba50145daabe3e933083058` (short `8d9d5c8`), subject `demo96: stamp NF_SHIP_EE:1504`
- origin/exo: `8d9d5c83f01fc7a1cba50145daabe3e933083058` — matches HEAD
- `git ls-remote origin refs/heads/exo`: `8d9d5c83f01fc7a1cba50145daabe3e933083058` — matches HEAD
- Branch: `exo`
- Tracked-dirty count: **0**
- REBASE-NEEDED grep across top-level `*.md` in ~/nf-repo: **total 0** (BUILD-QUEUE.md:0, JOY-BANTER-DRAFT-EMISE.md:0, JOY-BANTER.md:0, MR-ENTRY.md:0, README.md:0) — exactly the 5 files prior ticks counted
- Builds: highest demo tree in hub `builds/` = **demo96** → **next free tree = demo97** (hub-extra confirms demo97 absent, demo96 present)

### MR pending check
- DEV-LOOP-LOG EE 1505 CLOSE (line 22613): "no merge request pending — THE WITHE's MR was carried by the EE 1504 consumer build and is no longer pending"
- Hub `MR-ENTRY.md` present (8,675 B) but is the historical **EE 1351 X-FACTOR LEG B** entry (demo73, base c51efdd) — not a pending loop-line MR, 0 REBASE-NEEDED. Same finding as EE 1489/1496 harvests.
- **No pending MR.**

### Jenkins nova-fox-e2e (read-only REST via hub builders token, evaluated hub-side; token never printed — only TOKEN_LEN=34 recorded)
Evidence: `jenkins-final.txt` (HTTP 200)
- lastBuild: **#100** — result **SUCCESS**, building=false, timestamp 1795958222248
- lastCompletedBuild: #100; lastSuccessfulBuild: **#100**; lastFailedBuild: **#99**
- nextBuildNumber: **101**
- Method: `hub-jenkins3.sh` as in prior harvests — unsets proxy vars, `curl -g`, Jenkins at 100.88.154.1:8080. GET only — nothing triggered. #100 SUCCESS matches the EE 1503–1504 consumer re-gate record.

### Jenkins console evidence hub-side (#98/#99/#100 pattern check)
Evidence: `hub-extra.txt`
- `/tmp/e2e100-console.txt` present (315 lines, md5 8c65b0e23cd381ad3cd44f38c6d77bdc): 265 passed / 0 failed, exactly 1 `crossed=false` line (normal crossHome attempt-1 background), no FAIL lines.
- `/tmp/e2e99-console.txt` present (318 lines, md5 ba53eb39445b124b40ea47267faaacf7 — matches EE 1502 diagnosis): 264/1, sole FAIL `fox vision: out of phase, the Keeper is not seen the ordinary way`, 1 `crossed=false`.
- No `/tmp/e2e98-console.txt` on hub (not in the /tmp listing; #98's 265/0 record stands in DEV-LOOP-LOG EE 1499 and the EE 1502 normalized #98-vs-#99 diff).
- No recurring timeout/flake pattern: no crossHome exhaustion cascade in #99/#100 (1 failed attempt each, vs 9 in the EE 1445–1446 cascade), no repeated failure name across #98→#100 except the single #99 fox-vision occurrence, which did not recur in #100.

## 2. Gateway harvest — https://phext.tech/api/v2/select?p=nova-phox-world
Evidence: `gw-ideas.txt`, `gw-board.txt`, `gw-purchase.txt`, `gw-ledger.txt`, `gw-summary.txt`, `gw-fetch.sh`

| Scroll | Coord | HTTP | Bytes | sha256 (full) | IDEA\| count |
|---|---|---|---|---|---|
| ideas | 1.1.1/1.1.7/1.1.1 | 200 | 125,946 | d7892cd781a679382814e391ee04cf76f60f233cd8ce2fb8766b2165e11b0eeb | **0** |
| board | 1.1.1/1.1.2/1.1.1 | 200 | 3,524 | 304225cb303c85ef92edeb0ce9580f61f3ce78e47db29dd46cea8aaa09e792df | n/a |
| purchase | 1.1.1/1.1.3/1.1.1 | 200 | 65 | cf5562d4bcd1bcb91153386972e15ef21c65b8aa404caeae1e6714f256be0df1 | n/a |
| ledger | 1.1.1/1.1.4/1.1.1 | 200 | 362 | b98fa544c8ee8290a4de443209725e3ca199becbe03067dd140fd55632e2b67f | n/a |

- All four scrolls **byte-identical by full sha256 to the EE 1496 values** — UNCHANGED. Ideas is also identical to EE 1489 (125,946 B, d7892cd7…). No new player ideas; ideas content remains the mutual-registry `person|` occupancy noted since EE 1489, 0 `IDEA|` lines.

## 3. Dated note — ~/memory/2026-11-29.md after 07:31 CST (EE 1505 CLOSE)
Evidence: `dated-note-check.txt`, `dated-note-tail.txt`
- **No entries after 07:31 CST carrying Nova Fox or player-idea intake.** Headings after the cutoff are only Site Watch EE 1505 (07:33) and Task progress tick 3975 (07:33), plus 07:32 discord-presence and 07:33 ATW lines — all unrelated watches.
- Most recent Nova Fox dated-note content remains the EE 1504 ship/stage record (before the cutoff).

## 4. CLAIMED-BY-CHAT standing (from log tail, EE 1505 line 22620)
- **F-GAME-66 open** in the chat line (DESIGN landed EE 1446, build dispatch separate) — not loop-choosable.
- **F-GAME-63/64/65 await their own design passes** in the chat line — not loop-choosable.
- Confirmed unchanged at EE 1506.

## 5. Engine-candidate grounding
Full analysis: `engine-candidates.txt` (with `recent-followups.txt` / `devlog-followup-grep.txt` grep evidence). Summary:

- **A. Fox-vision premise pin/log (EE 1502 §6)** — conditional only; trigger = re-gate fails on the fox-vision name again. **NOT met**: #100 passed 265/0, log line 22605 explicitly commissions no instrumentation BUILD.
- **B. slopeOut hp/death-source instrumentation (EE 1486 §6)** — conditional only; trigger = re-gate fails on the rift-slope name again. **NOT met**: #95 passed, no slope recurrence in #96–#100.
- **C. classifyStroke stride-alignment residual (EE 1490/1491)** — real known limitation (mid-edge diamond at stride 2 misreads), but the EE 1490 design **explicitly accepted it as out-of-scope** with no trigger condition; not commissioned.
- **D. AUDIT.md §4 leads** — AUDIT.md lives in ~/workspace/nova-fox-restructure/ (hub-extra: **no AUDIT.md in ~/nf-repo**). #8 GPU frame-rate unmeasured, #1 hand-drawn textures not wired (specced in TEXTURES.md, "small, well-specified build leg"), #7 audio pronunciation not ear-verified (no listening pass possible in this pipeline). EE 1489 (log line 22453) already ruled these "older and need re-grounding in demo94 before they are choosable"; no re-grounding in demo96 has occurred since — status unchanged.
- **E. Ideas-coordinate reconciliation** — owed to the scroll planner, repeatedly and explicitly **not a loop build item**.
- **F. crossHomeToNova** — closed (fixes shipped EE 1427/1477); #99/#100 consoles show only the normal 1-attempt background, no cascade, no new follow-up.

**Ranked recommendation:** No engine candidate is well-grounded with a met trigger. (1) Least-bad grounded path, per EE 1489 precedent: DESIGN re-grounds AUDIT §4 **#1 hand-drawn textures** in demo96 first — the only sourced, build-shaped, non-conditional lead; fall to #8 if #1 no longer matches the tree. (2) If the coordinator judges that insufficient to choose (as EE 1489 passed over the AUDIT leads when a concrete unbuilt fix existed), the precedent when a stream yields nothing is to take the next stream in rotation (EE 1496: player-idea empty → monster taken). Here rotation points to engine and engine yields no triggered item, so precedent suggests advancing past engine — player-idea also yields nothing this harvest (0 IDEA lines) — to **monster (a new monster type)**. That choice is the coordinator's; this verifier invents no engine item.

## Summary for coordinator
- REBASE-NEEDED: 0. MR pending: No.
- Hub head match: YES — 8d9d5c8, clean (tracked-dirty 0), exo = origin/exo = ls-remote, EE_NOW formula = 1506.
- Ideas yield: unchanged, 0 new IDEA lines (125,946 B, sha256 d7892cd7…); board/purchase/ledger also byte-identical to EE 1496.
- Dated-note intake after 07:31 CST: none.
- Next free tree: demo97.
- Jenkins: #100 SUCCESS, building=false, lastSuccessful #100, lastFailed #99, nextBuildNumber 101, GET only. Consoles #99/#100 show no recurring flake pattern.
- CLAIMED-BY-CHAT: F-GAME-66 open; F-GAME-63/64/65 await design — untouched, not loop-choosable.
- Engine: no triggered/well-grounded candidate — conditional instrumentations A/B not triggered, stride residual C out-of-scope by design, AUDIT leads D still need demo96 re-grounding (#1 ranked first), E is planner work. Fallback precedent (next-stream rotation → monster) stated in §5 for the coordinator's choose.
