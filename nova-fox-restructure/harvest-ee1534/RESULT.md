# Nova Fox Harvest Verification — EE 1534 tick (2026-11-29 ~10:54 CST)

Read-only verification only. No edits, no commits, no Jenkins triggers (GET only), no staging, no awsbox contact. Token never printed (TOKEN_LEN=34 only).

## One-line verdicts
- REBASE-NEEDED total: **0** (5 top-level *.md in ~/nf-repo)
- Hub head match: **YES** — HEAD == origin/exo == ls-remote == `ffa651fbcdaa98fec6abb36f869513a3a2e6fb33`, subject "demo99: stamp NF_SHIP_EE:1532"
- Highest committed tree: **demo99** (as expected); demo100 **absent**
- demo99 index.html: sha256 `b21f58f51f1e7133c52acfebb29341280b750cca23b0f091e3a931f5c9cd60bd`, 6,276,820 B, valued NF_SHIP_EE occurrences **1 × NF_SHIP_EE:1532** (raw "NF_SHIP_EE" string count 4, valued count 1)
- Hub EE at execution: **1534** (UNIX_NOW=1795971267; floor((1795971267−1795327200)/420)+1=1534)
- Jenkins: lastBuild **#107 SUCCESS**, building=false, lastSuccessful **#107**, lastFailed **#106**, nextBuildNumber **108**
- Ideas yield: **unchanged, 0 IDEA| lines** — 125,946 B, sha256 identical to EE 1523
- Dated-note intake after 10:49 CST: **None**
- Engine triggers A–F: **none met** (see §5)

## 1. REBASE-NEEDED + Hub state
Evidence: `hub-check.txt`, `hub-check.sh`, `hub-extra.txt`, `hub-extra.sh`, `run-hub.txt`
- REBASE-NEEDED per file: BUILD-QUEUE.md:0, JOY-BANTER-DRAFT-EMISE.md:0, JOY-BANTER.md:0, MR-ENTRY.md:0, README.md:0 — **total 0**
- `git fetch origin`: exit 0
- HEAD: `ffa651fbcdaa98fec6abb36f869513a3a2e6fb33` (short ffa651f) — matches expected EE 1532 PALE stamp
- origin/exo: `ffa651fbcdaa98fec6abb36f869513a3a2e6fb33`; `git ls-remote origin refs/heads/exo`: same
- Branch: `exo`; tracked-dirty count: **0**
- Builds: highest = **demo99**; demo98 present, demo99 present, **demo100 absent**
- demo99/index.html: sha256 `b21f58f51f1e7133c52acfebb29341280b750cca23b0f091e3a931f5c9cd60bd` (matches the staged-full-sha prefix b21f58f5… recorded in the dated note for EE 1532), bytes 6,276,820, NF_SHIP_EE valued count **1**, value NF_SHIP_EE:1532, NF_SHIP_EE:1532 count 1; raw NF_SHIP_EE substring count 4 (unvalued/code mentions in addition to the 1 valued stamp)

## 2/3. Jenkins nova-fox-e2e (read-only GET, hub builders token, TOKEN_LEN=34)
Evidence: `jenkins-final.txt`, `hub-jenkins.sh`
- Job: lastBuild #107 result SUCCESS building=false timestamp 1795970052797; lastCompleted #107; lastSuccessful #107; lastFailed #106; nextBuildNumber 108; HTTP 200
- **#107**: SUCCESS, building=false, duration 321,711 ms, console 315 lines / 28,931 B — E2E-SUMMARY **265 passed, 0 failed**; FAIL grep count **0**, all_FAIL_lines none; "fox vision" count 10, fox-vision FAIL 0; rift-slope count **0**, slope count 7 (all ok, no slope FAIL); menu names both ok (1 each, see §5B); crossed=false **1**
- **#106**: FAILURE, building=false, duration 306,729 ms, console 316 lines / 29,003 B — E2E-SUMMARY **263 passed, 2 failed**; FAIL grep count **3** (= 2 test FAIL lines + "Finished: FAILURE"); the 2 FAIL lines are exactly: `menu: a new game asks first — nothing is wiped yet` and `menu: keeping playing disarms the gate, record intact`; "fox vision" count 10, fox-vision FAIL 0; rift-slope **0**, slope 7 all ok; crossed=false **1**

## 4. Ideas scroll — phext.tech /api/v2 gateway (nova-phox-world)
Evidence: `gw-*.txt`, `gw-summary.txt`, `gw-fetch.sh`

| Scroll | Coord | HTTP | Bytes | sha256 | IDEA\| |
|---|---|---|---|---|---|
| ideas | 1.1.1/1.1.7/1.1.1 | 200 | 125,946 | d7892cd781a679382814e391ee04cf76f60f233cd8ce2fb8766b2165e11b0eeb | **0** |
| board | 1.1.1/1.1.2/1.1.1 | 200 | 3,524 | 304225cb303c85ef92edeb0ce9580f61f3ce78e47db29dd46cea8aaa09e792df | 0 |
| purchase | 1.1.1/1.1.3/1.1.1 | 200 | 65 | cf5562d4bcd1bcb91153386972e15ef21c65b8aa404caeae1e6714f256be0df1 | 0 |
| ledger | 1.1.1/1.1.4/1.1.1 | 200 | 362 | b98fa544c8ee8290a4de443209725e3ca199becbe03067dd140fd55632e2b67f | 0 |

- Ideas: **byte-identical to EE 1523** — YES (sha256 d7892cd7… and 125,946 B both match the EE 1523 values given).
- Board/purchase/ledger sizes match EE 1523 expectations exactly: board 3,524 B, purchase 65 B, ledger 362 B (sha256s also identical to EE 1523 harvest).

## 5. Engine-stream candidates
Evidence: `engine-candidates.txt`, `jenkins-final.txt`, `hub-extra.txt`
- **A fox-vision premise pin (EE 1502): NOT MET** — #107 SUCCESS 265/0, fox-vision FAIL 0.
- **B menu-gate instrumentation BUILD (EE 1530 residue): NOT MET** — #107 (the re-gate) passes both menu names as ok; #106 failed both, but that is the pre-re-gate build, not a re-gate failure.
- **C slopeOut instrumentation (EE 1486): NOT MET** — rift-slope count 0 in #107 and #106; slope lines (7 each) all ok, no slope FAIL.
- **D classifyStroke stride residual (EE 1490/1491): no new trigger** — accepted out-of-scope as recorded, not commissioned; nothing new in consoles/hub.
- **E AUDIT.md §4 leads: AUDIT.md absent** from ~/nf-repo (no AUDIT* top-level); **no re-grounding in demo99** (no AUDIT mention in demo99 top files).
- **F crossHomeToNova: no follow-up failure** — crossed=false = 1 in each of #107 (reason=timeout, retry succeeded attempt 2) and #106 (reason=dead, retry succeeded); normal attempt-1 background, no cascade; #106's failure was menu-only.

## 6. Dated note — ~/memory/2026-11-29.md (local VM)
Evidence: `dated-note-check-before.txt`, `dated-note-check.txt`
- Before hub: 3,277 lines / 764,829 B. After hub: 3,286 lines / 765,772 B (new lines are ATW + site-watch at 10:53 CST, not Nova Fox).
- **No Nova Fox / player-idea intake entries after 10:49 CST** (EE 1533 CLOSE) in either check. Last Nova Fox entry is the EE 1531–1532 PALE ship record (10:43 CST context).
- EE 1530 playtest batch **F-GAME-67..75: CLAIMED-BY-CHAT** — standing recorded per instruction; not treated as loop intake.

## Summary for coordinator
REBASE-NEEDED 0; hub HEAD ffa651f matches expected, clean, exo aligned; EE hub formula 1534; demo99 highest, demo100 absent, demo99 stamp 1× NF_SHIP_EE:1532 sha b21f58f5…; Jenkins #107 SUCCESS 265/0 (lastFailed #106, next 108), #106 was 263/2 failing only the two menu names; ideas/board/purchase/ledger all byte-identical to EE 1523, 0 IDEA| lines; no dated-note intake after 10:49; engine triggers A–F all NOT MET / unchanged; F-GAME-67..75 claimed-by-chat.
