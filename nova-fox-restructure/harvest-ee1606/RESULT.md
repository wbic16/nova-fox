# Nova Fox Harvest Verifier — EE 1606 (2026-11-29 ~19:14–19:18 CST) — READ-ONLY

Evidence class: read-back (hub-side on aletheia-core via fleet-ssh.sh, gateway GETs, local DEV-LOOP-LOG.md grep).
No repo/log/tree edits, no Jenkins trigger, no stamp/stage/push/merge. EE_NOW hub = 1606.

## One-line verdicts
- REBASE-NEEDED: 0 hub-side; none as a new flag after EE 1605 CLOSE in DEV-LOOP-LOG.md.
- Hub: HEAD == origin/exo == ls-remote == e0d4a6702e30dc715cc02b3fa868ee9129982868 ("demo126: stamp NF_SHIP_EE:1603"), fetch exit 0, tracked dirty 0, highest exo tree demo126.
- Pending MRs after EE 1605 CLOSE: NONE — DEV-LOOP-LOG.md ends with the EE 1605 CLOSE entry (23674 lines, heading line 23668); no entry follows it. QG S2–S10 branches exist on remote but carry NO recorded MR in the log.
- Jenkins nova-fox-e2e: lastBuild/lastSuccessful #123 SUCCESS (building=false), lastFailed #121, nextBuildNumber 124, TOKEN_LEN=34 (value never recorded).
- Ideas scroll: BYTE-IDENTICAL to EE 1583 record — 125,946 B, sha256 d7892cd7…0eeb, 0 IDEA lines. No new player ideas to harvest.
- Idea door: SHIPPED/PRESENT in demo126 (markers below; shipped EE 1056 per prior log record).
- Engine triggers: NONE — last successful console (#123) 265 passed / 0 failed, FAIL count 0, no fox-vision / menu-gate / rift-slope FAILs.
- Awsbox: EE 1603 STAGED (not superseded), webroot still EE 1598 — staged, NOT installed; Will's install step remains.

## 1. REBASE-NEEDED flags
- Hub ~/nf-repo top-level *.md grep (hub-check.txt): BUILD-QUEUE.md:0, JOY-BANTER-DRAFT-EMISE.md:0, JOY-BANTER.md:0, MR-ENTRY.md:0, README.md:0 — REBASE_TOTAL:0.
- DEV-LOOP-LOG.md after EE 1605 CLOSE: the CLOSE entry (lines 23668–23674) is the final entry in the file; there are no entries after it. Its own prose states "(1) no REBASE-NEEDED open — verifier this tick: total 0". No new REBASE-NEEDED flag entry exists after EE 1605. (Historical mentions of the phrase elsewhere in the 23,674-line log are priority-check prose, not open flags.) Evidence: log-check.txt.

## 2. Hub git state (hub-check.txt)
- Branch exo; `git fetch origin` exit 0.
- HEAD e0d4a6702e30dc715cc02b3fa868ee9129982868 == origin/exo == ls-remote refs/heads/exo e0d4a6702e30dc715cc02b3fa868ee9129982868.
- Log -1: `e0d4a67 demo126: stamp NF_SHIP_EE:1603`.
- Tracked dirty count: 0. Untracked only (pre-existing): builds/demo28/, demo74/, demo75/, demo76/, hub-verify-ee1080-readonly.sh.
- Highest committed demo tree on exo (ls-tree HEAD builds/, sort -V): builds/demo126 (tail: demo111, demo114, demo116, demo120, demo124, demo126).
- demo126/index.html: sha256 fb663f85301f0ab593546279e68c04ca966962eb33b674a4abbc372f1fd77ecb, 6,485,549 bytes. NF_SHIP_EE string occurrences: 4 total; exactly 1 valued occurrence: NF_SHIP_EE:1603.

## 3. Pending MERGE REQUESTs after EE 1605 CLOSE + QG branches
- DEV-LOOP-LOG.md: no entries at all after the EE 1605 CLOSE heading (line 23668; file ends line 23674). Therefore no pending MERGE REQUEST entries after that point. The last MR headings in the log are EE 1589–1591 (Whistler) and EE 1590–1592 (XS-2), both shipped EE 1603 and closed EE 1605. Evidence: log-check.txt.
- QG S2–S10: NO recorded MR in DEV-LOOP-LOG.md for any of S2–S10 (log mentions them only as CLAIMED-BY-CHAT standing / producer worktrees, and EE 1582–1584 entries explicitly state S2/S3 carry no MR). Remote branches verified via ls-remote (hub-check.txt):
  - ee1579-qg-s2-bard @ 2303288df02db31c7c339ff9487049fb72347545
  - ee1580-qg-s3-mytheon @ 02f641334b64b07413e7d8c6cc135e223a76f1be
  - ee1583-qg-s4-emi @ 525574344d8530b87d56d51755fc62a693ad69ae
  - ee1584-qg-s5-elestria @ 0fda0e06c1553a55f19a7d244ada940f81b517c5
  - ee1586-qg-s6-penelope @ 232ea8ec275ba427471a8bc5c319f33046af2d6b
  - ee1590-qg-s7-theia @ ce0b64f0087bceaf51e3d9dc369809bcde7e385c
  - ee1592-qg-s8-grok @ 11d8f132027c5d83ec6e84be7a10bfacb121afb2
  - ee1593-qg-s9-argon @ b41e3f74bbca5f5c41ef5c1ca8da722099302719
  - ee1596-qg-s10-claude @ 7cb682a91b1b76c8c2ac50358973d1464730651f
  - (also ee1599-qg-sjoi @ 041f5215bf8ea1f1a9661994dda22423ad464fc6)
  Branch existence ≠ MR: consumer does not fire on these.

## 4. Jenkins nova-fox-e2e (read-only GET, hub-check.txt)
- Base http://100.88.154.1:8080, auth builders:$TOKEN from /root/ldap-credentials.txt hub-side, TOKEN_LEN=34 only.
- lastBuild #123, lastCompletedBuild #123, lastSuccessfulBuild #123, lastFailedBuild #121, lastUnsuccessfulBuild #121, nextBuildNumber 124.
- #123 detail: result SUCCESS, building False, duration 412384, timestamp 1795999660202.
- Note vs EE 1583 check: lastFailed moved #117 → #121 (intervening consumer re-gate history); lastBuild moved #119 → #123. No build is running.

## 5. Ideas scroll via phext.tech /api/v2 gateway (gateway.txt, *.raw)
All GET https://phext.tech/api/v2/select?p=nova-phox-world&c=<coord>, HTTP 200:
- ideas 1.1.1/1.1.7/1.1.1: 125,946 B, sha256 d7892cd781a679382814e391ee04cf76f60f233cd8ce2fb8766b2165e11b0eeb, ^IDEA| lines 0 — BYTE-IDENTICAL to the EE 1583 record (125,946 B / same sha256 / 0 IDEA lines). YES, identical.
- board 1.1.1/1.1.2/1.1.1: 3,524 B, sha256 304225cb303c85ef92edeb0ce9580f61f3ce78e47db29dd46cea8aaa09e792df, IDEA lines 0.
- purchase 1.1.1/1.1.3/1.1.1: 65 B, sha256 cf5562d4bcd1bcb91153386972e15ef21c65b8aa404caeae1e6714f256be0df1, IDEA lines 0.
- ledger 1.1.1/1.1.4/1.1.1: 362 B, sha256 b98fa544c8ee8290a4de443209725e3ca199becbe03067dd140fd55632e2b67f, IDEA lines 0.
All four match EE 1583 sizes/hashes. No new player ideas.

## 6. Idea door standing check (demo126/index.html, hub-check.txt)
- Markers (grep -o counts): ideaCoord 4, 1.1.1/1.1.7 1, #ideas 5, idea-door 2, ideaDoor 0, case-insensitive "idea" 313.
- Verdict: already built/shipped (log record: shipped EE 1056, closed EE 1057; present in current highest tree demo126). The ideaDoor camelCase zero is a naming seam only — ideaCoord/#ideas/idea-door carry it.

## 7. Engine-stream triggers (jenkins-lastsuccess-console.txt, 29,808 B, build #123)
- Overall: "265 passed, 0 failed", "E2E-SUMMARY: 265 passed, 0 failed", "Finished: SUCCESS". FAIL string count: 0.
- fox-vision: 0 occurrences, no FAIL. menu-gate: 0 occurrences, no FAIL.
- rift-slope: 0 occurrences; slope checks all "ok" (slope leg's ground rises, slope rift opens, slope door, slope probe crosses on a standable rise, etc.) — no FAIL.
- crossHome: one attempt-1 crossed=false reason=timeout diagnostic, retried, attempt 2 crossed=true — the known retry pattern inside a passing test, not a failure name.
- Verdict: no new failure names; no engine-stream trigger newly met.

## 8. Awsbox staging (via hub route, hub-check.txt; awsbox_ssh_exit:0)
- Staging ~/fox-phext-launch/site/: index.html sha256 b235406fda5695b7d38c286d65f08c19aa48079d6f05ab1e45f285c9a6082db0, 1× NF_SHIP_EE:1603; nova-fox-full.html sha256 fb663f85301f0ab593546279e68c04ca966962eb33b674a4abbc372f1fd77ecb, 1× NF_SHIP_EE:1603; assets/1603 present, 56 files. Staged EE = 1603, not superseded.
- Webroot /sites/web/fox.phext.io: index.html sha256 b6e63d9873b7d710b442310d13bc7934ba5ab6c28cf1070b706c250fae2ac4d6, nova-fox-full.html sha256 463a39b756acba4b0014697cccb63fa28b912ca834d2401d68a04bee1dcc057e, both 1× NF_SHIP_EE:1598; webroot assets end at 1598 (no 1603).
- Conclusion: webroot is behind staging — EE 1603 is staged, NOT installed; Will's install step remains.
- Minor non-error noise: awsbox login printed "/home/wbic16/.bashrc: line 4: /home/wbic16/.cargo/env: No such file or directory" — ssh/read commands still exited 0 and all reads succeeded.

## Blockers / errors
None. All transports succeeded: hub fetch exit 0, gateway all HTTP 200, Jenkins API HTTP success, awsbox ssh exit 0.

## Evidence files in this directory
RESULT.md, hub-verify.sh, run-verify.sh, hub-check.txt, log-check.txt, gateway.txt, ideas.raw, board.raw, purchase.raw, ledger.raw, jenkins-lastsuccess-console.txt (29,808 B, build #123 console).
