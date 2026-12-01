# Nova Fox Harvest Verifier — EE 1583–1584 (2026-11-29 ~16:33–16:40 CST) — READ-ONLY

## One-line verdicts
- Hub repo: UNCHANGED — HEAD == origin/exo == ls-remote == dd3e97fdecd70805c20e58300d44e32f2e58b694 ("demo114: stamp NF_SHIP_EE:1581"), fetch exit 0, tracked dirty 0, REBASE-NEEDED total 0.
- QG S2/S3 MRs: NONE PENDING — no MERGE REQUEST for Bard/Mytheon/QG S2/QG S3 in DEV-LOOP-LOG.md; both stand BUILT-AWAITING-PLAYED-PATH in ACCEPTANCE-FIXTURES.md.
- Jenkins: #119 SUCCESS as expected — lastBuild/lastSuccessful #119 (building=false), lastFailed #117, nextBuildNumber 120, TOKEN_LEN=34 (value never printed).
- Ideas scroll: UNCHANGED vs EE1534 — ideas 125,946 B / sha256 d7892cd7…0eeb / 0 IDEA lines; board/purchase/ledger byte sizes also match.
- Engine triggers: NONE NEWLY MET — #119 console is 265 passed / 0 failed, no fox-vision, menu-gate, or rift-slope/slope FAIL names; one crossHome attempt-1 crossed=false (timeout) was retried and crossed=true, overall PASS.
- Dated note intake: NONE — no Nova Fox / player-idea intake in ~/memory/2026-11-29.md after 16:37 CST; CLAIMED-BY-CHAT items are not loop intake.
- Idea door: SHIPPED / PRESENT in demo114 — shipped EE 1056 per DEV-LOOP-LOG, markers present in demo114 index.html, 15/15 idea-door checks PASS in Jenkins #119.
- EE_NOW (hub, at check): 1583 (unix 1795991811).

## 1. Hub ~/nf-repo (evidence: hub-check.txt, hub-check.sh)
- Branch exo; `git fetch origin` exit 0.
- HEAD dd3e97fdecd70805c20e58300d44e32f2e58b694 == origin/exo == ls-remote refs/heads/exo. Log -1: `dd3e97f demo114: stamp NF_SHIP_EE:1581`. Matches expected; not moved.
- Tracked dirty count: 0. Untracked only: builds/demo28/, demo74/, demo75/, demo76/, hub-verify-ee1080-readonly.sh.
- REBASE-NEEDED grep across all top-level *.md in ~/nf-repo: total 0 (BUILD-QUEUE.md, JOY-BANTER-DRAFT-EMISE.md, JOY-BANTER.md, MR-ENTRY.md, README.md all 0).
- Highest build on exo head: builds/demo114 (ls-tree tail: demo111, demo114; demo112/113/115 are producer branches, not on exo).
- demo114/index.html: sha256 3113f6d451500a9a80e508532f670906ee46c2acbd7e9362d81d8ef3d56d056e, 6,442,966 bytes. NF_SHIP_EE string occurrences: 4 total, exactly 1 valued occurrence: NF_SHIP_EE:1581.

## 2. QG S2/S3 MR check (evidence: local grep of DEV-LOOP-LOG.md + ACCEPTANCE-FIXTURES.md excerpt)
- Grep hits for Bard/Mytheon/QG S2/QG S3/branch names occur only in queue-state / priority-check prose (EE 1581–1583 entries) explicitly stating NO merge request is recorded for them — no MERGE REQUEST entry for either.
- ACCEPTANCE-FIXTURES.md F-GAME-84: Bard — Status (EE 1580): BUILT-AWAITING-PLAYED-PATH, branch ee1579-qg-s2-bard @ 2303288df02db31c7c339ff9487049fb72347545, tree builds/demo113, unit 2009/0. Mytheon — Status (EE 1582): BUILT-AWAITING-PLAYED-PATH, branch ee1580-qg-s3-mytheon @ 02f641334b64b07413e7d8c6cc135e223a76f1be, tree builds/demo115, unit 2041/0. Played path not yet run for either.
- Consumer does not fire on these; expected state confirmed.

## 3. Jenkins nova-fox-e2e (evidence: jenkins.txt, jenkins2.txt, jenkins-119-console.txt)
- Read-only GET hub-side, base http://100.88.154.1:8080 (same base as ~/hub-japi.sh), auth builders:$TOKEN from /root/ldap-credentials.txt, TOKEN_LEN=34 only.
- api/json HTTP 200: lastBuild #119, lastSuccessfulBuild #119, lastFailedBuild #117, lastCompletedBuild #119, nextBuildNumber 120.
- #119 api/json HTTP 200: number 119, result SUCCESS, building false, duration 382151, timestamp 1795990599399.
- Note: first tree-filtered api/json call returned empty body; unfiltered api/json succeeded — recorded in jenkins.txt vs jenkins2.txt.

## 4. Ideas scroll via gateway (evidence: gateway.txt, ideas.raw, board.raw, purchase.raw, ledger.raw)
All GET https://phext.tech/api/v2/select?p=nova-phox-world&c=<coord>, HTTP 200:
- ideas 1.1.1/1.1.7/1.1.1: 125,946 B, sha256 d7892cd781a679382814e391ee04cf76f60f233cd8ce2fb8766b2165e11b0eeb, '^IDEA|' lines 0 — IDENTICAL to EE1534 known values.
- board 1.1.1/1.1.2/1.1.1: 3,524 B, sha256 304225cb303c85ef92edeb0ce9580f61f3ce78e47db29dd46cea8aaa09e792df, IDEA lines 0 — size matches EE1534 (3,524 B).
- purchase 1.1.1/1.1.3/1.1.1: 65 B, sha256 cf5562d4bcd1bcb91153386972e15ef21c65b8aa404caeae1e6714f256be0df1, IDEA lines 0 — size matches (65 B).
- ledger 1.1.1/1.1.4/1.1.1: 362 B, sha256 b98fa544c8ee8290a4de443209725e3ca199becbe03067dd140fd55632e2b67f, IDEA lines 0 — size matches (362 B).
- Verdict: ideas scroll UNCHANGED; no new player ideas to harvest.

## 5. Engine-stream triggers (evidence: jenkins-119-console.txt, 29,787 B, retrieved read-only)
- Console accessible read-only (HTTP 200). Overall: "265 passed, 0 failed", "Finished: SUCCESS". FAIL string count: 0.
- fox-vision: no occurrences / no FAIL. menu-gate: no such strings / no FAIL (menu checks shown ok). rift-slope/slope: no FAIL — slope checks ok ("portal regression: the slope leg's ground really rises…", "console: slope probe crosses on a standable rise", etc.).
- crossHome crossed=false: PRESENT once as diagnostic — crossHomeToNova attempt 1 exit crossed=false reason=timeout, then "attempt 1 failed; retrying", attempt 2 exit crossed=true. This is the known retry pattern inside a passing test, not a failure name; no other crossed=false anomalies.
- Verdict: no engine trigger newly met.

## 6. Dated note ~/memory/2026-11-29.md
- Last Nova Fox entry is the EE 1581 QG S1 ship line (16:28 CST section). Entries after 16:37 CST: none found for Nova Fox / player-idea intake (post-16:31 entries are watchdog/site-watch/ATW/QTS/font/Time-Computer items).
- No new loop intake from the dated note. CLAIMED-BY-CHAT standing items noted in the log are explicitly NOT counted as loop intake.

## 7. Idea door (evidence: hub-check.txt IDEA_DOOR_DEMO114, DEV-LOOP-LOG.md, jenkins-119-console.txt)
- DEV-LOOP-LOG: Item #1 in-game idea door TEST+SHIP EE 1055–1056, CLOSE EE 1057 ("the in-game idea door — CLOSED at ship EE 1056").
- demo114/index.html markers: "idea" count 239; ideaCoord ×4, idea-door ×2, #ideas ×5, coordinate 1.1.1/1.1.7 ×1.
- Jenkins #119 console: all idea-door checks ok (door stands in Nova Prime, panel opens, writes to ideas scroll 1.1.1/1.1.7/1.1.1, outbox/flush/read-back/picked/shipped states).
- Verdict: idea door is built and present in the current build (demo114). Staged-not-installed status of builds generally is unchanged — webroot install remains Will's step (out of scope, not contacted).

## Evidence files in this directory
hub-check.sh, hub-check.txt (sanitized — credential values redacted), hub-jenkins.sh, hub-jenkins2.sh, jenkins.txt, jenkins2.txt, jenkins-119-console.txt, gateway.txt, ideas.raw, board.raw, purchase.raw, ledger.raw, RESULT.md.
No game-tree edits, commits, pushes, stamps, staging, Jenkins triggers, or awsbox contact were performed.
