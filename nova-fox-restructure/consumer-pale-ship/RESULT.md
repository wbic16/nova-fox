# Consumer for THE PALE (EE 1528 MR, consumer tick executed EE 1528–1529) — RESULT: GATE FAIL — NOT SHIPPED

## Verdict
**GATE FAIL — consumer build NOT shipped.** Unit gate passed fully (1853/0), but the Jenkins e2e gate introduced **2 NEW failure names** vs the lineage baseline 265/0 (empty set), which blocks the build under the Consumer Gate Standard (EE 1088). Per the task's step 3: the demo100 gate copy was removed, **nothing was staged, nothing was stamped, nothing was pushed**. The failure is **charged to the consumer build, NOT to THE PALE feature**; THE PALE's merge request (EE 1528) **remains pending** for the next consumer window. No ship EE was computed or used (stamp step never ran).

- Unit: **1853 passed / 0 failed** (gate copy demo100, hub-side `node test3.mjs`, exit 0)
- Jenkins: **nova-fox-e2e #106 — FAILURE**, queue item **737**, triggered exactly once via builders-token REST hub-side (token read hub-side from /root/ldap-credentials.txt, value never recorded; TOKEN_LEN:34), params TREE=builds/demo100, HARNESS=cdp_test3.mjs, PORT=9595 (first free in 9595–9615, verified free hub-side), trigger HTTP 201, duration **306,729 ms**
- E2E: **263 passed / 2 failed** (E2E-SUMMARY, 316 console lines). Full FAIL failure-name list:
  1. `menu: a new game asks first — nothing is wiped yet`
  2. `menu: keeping playing disarms the gate, record intact`
- **Baseline comparison:** lineage baseline (Jenkins #104 and #105) = 265/0, failure-name set empty. Both names above are **NEW** → Consumer Gate Standard NOT met → build blocked. (Note: THE PALE's own TEST-stage run, Jenkins #105 on builds/demo99, was SUCCESS 265/0 — the new names appeared only on this consumer gate run against the byte-identical demo100 copy; per the standard they are charged to the consumer build, never absorbed, and the feature is not charged.)

## 1. Recon (recon.out) — PASS, all expected values MATCH
- Hub EE at recon: 1528 (unix 1795968827, 2026-11-29T10:13:47-06:00). Fetch exit 0.
- ~/nf-repo HEAD == origin/exo == ls-remote == `e334234c2761bbe49d136b9f175b6b78e14b6fc5` ("demo99: THE PALE (monster stream) — build, unit 1853/0"), branch exo, tracked-dirty 0 (pre-existing untracked only: demo28/74/75/76, hub-verify script). Parent/delta base `bd6e4471250c2527cd42304d9e3e3e07a67adad1` (EE 1522 stamp) — MATCH.
- REBASE-NEEDED total across top-level *.md (BUILD-QUEUE.md, JOY-BANTER-DRAFT-EMISE.md, JOY-BANTER.md, MR-ENTRY.md, README.md): **0**.
- builds/demo99/index.html sha256 `866058b34e892f8b17316612aeae51d07567ca5b2f6c10b6310f3b83a60957e3`, 6,276,820 bytes, exactly 1× valued NF_SHIP_EE:1522, title "Nova Fox (EE1522)" — MATCH.
- demo100 **ABSENT** verified explicitly in ~/nf-repo and all ~/nf-ship-ee* worktrees.
- Jenkins read-only: lastBuild #105, nextBuildNumber 106, queue items 0. Ports 9595–9615 all FREE; chosen 9595.
- Awsbox BEFORE (via hub route, read-only):
  - Staging slot ~/fox-phext-launch/site/: index `5b17d00ae07eac518a218cbfbb1229896dca843fc08d17879ad82e0602845c8d`, full `54981ed8e79da75bb2836e5d789a3693d67cf9562e65227120289660fff916d9`, cover `4509036b850d4d94970b4838e9b61b0a8cef2417e2bc83426f5c6584ce82faeb`; assets/1522 phext `5e68557812b5fe70ef07c710a4ad2cad53181e59b1c29d384f5bc45da7742bf6`, phext.gz `ed7bd9daf8bdba33fd42993e5292808bde2f19f6aec89821ed1528bf0d0d6965`, manifest `c6adcd20d9ba831cab11d706a75e5e6d05ff726475ca46c4f2f6ecdae7e2a31c`; NF_SHIP_EE:1522 ×1 in both slot files; assets top 1522 (EE 1522 staged build still in the slot).
  - Webroot BEFORE: index `bccecf3ebd14eeabe1ba46c6b810f86056dfea80486e10293d3f5495d8e2bde4`, full `10bb5078493db367a87332b7456c2f287b51ffe0df519333defb71a67ba0f735`; assets top 1440.

## 2. Landing
None needed and none attempted — verified only: THE PALE feature commit e334234 (delta base bd6e447) was already the exo tip at recon and remained so throughout.

## 3. Gates (build.out, gates.out, poll.out) — FAIL (e2e)
- Fresh gate copy `cp -a builds/demo99 builds/demo100` (cp exit 0); `diff -rq` exit 0, no output — byte-identical; demo100 index sha256 = demo99's `866058b3…57e3`, NF_SHIP_EE:1522 ×1.
- Unit hub-side in demo100: **1853 passed / 0 failed**, exit 0 — PASS.
- E2E VIA JENKINS ONLY (cdp_test3.mjs never run directly): nova-fox-e2e **#106 FAILURE**, queue item **737**, duration **306,729 ms**, E2E-SUMMARY **263 passed / 2 failed**, failure names listed in the Verdict — **2 new failure names vs baseline 265/0 → GATE FAIL**.

## 4. Stamp + ship — NOT EXECUTED
Gates failed, so per step 3: no ship worktree was created (no ~/nf-ship-ee1529+ exists from this run; latest ship worktrees remain ee1504/1513/1522), no NF_SHIP_EE stamp, no commit, no push. Ship EE: **none**. Final HEAD state (cleanup.out, after gate-fail cleanup): HEAD == origin/exo == ls-remote == `e334234c2761bbe49d136b9f175b6b78e14b6fc5`, tracked-dirty 0; demo99 index sha256 unchanged `866058b3…57e3`, NF_SHIP_EE:1522 ×1 (feature tree untouched, unstamped).

## 5. Stage + verify — NOT EXECUTED; staging slot unchanged, webroot change NOT by this consumer
- Nothing was staged. Post-cleanup read-back: staging slot index `5b17d00a…45c8d`, full `54981ed8…16d9`, cover `4509036b…faeb` — **identical to BEFORE**; slot assets top remains 1522; no new assets/<EE> directory created by this run.
- **Webroot changed during the window, but NOT by this consumer run** — recorded plainly: at cleanup (10:20 CST) the webroot read index `5b17d00ae07eac518a218cbfbb1229896dca843fc08d17879ad82e0602845c8d` / full `54981ed8e79da75bb2836e5d789a3693d67cf9562e65227120289660fff916d9` with assets now including 1504/1513/1522 (BEFORE: index `bccecf3e…bde4` / full `10bb5078…f735`, assets top 1440). The new webroot hashes are exactly the EE 1522 staged slot's hashes — consistent with Will's install step for the EE 1522 build having run between recon (10:13) and cleanup (10:20). This consumer executed no staging, no scp to awsbox, and no webroot write of any kind (its only awsbox contact was the two read-only hash reads); the change is external to this run and is flagged here for the coordinator rather than hidden.
- Gate copy demo100 removed (rm exit 0; `ls builds/demo100` → No such file or directory).

## Disposition
- THE PALE merge request (EE 1528) remains **PENDING** — the next consumer window should re-run the consumer gates from the same head e334234 (fresh demo100 gate copy, unit + one Jenkins trigger) and ship only if the e2e failure-name set is empty vs baseline.
- The two new failure names (`menu: a new game asks first — nothing is wiped yet`; `menu: keeping playing disarms the gate, record intact`) are charged to this consumer build (EE 1528–1529 gate run, Jenkins #106). They did not occur in Jenkins #105 (demo99, 265/0) — whether they are flaky/timing or a real regression on this run's conditions is not established by this run's evidence and is not absorbed.

## Evidence files (this directory)
RESULT.md, recon.out, build.out, gates.out, poll.out, cleanup.out, hub-*.sh, run-*.sh. (No stamp.out / commit.out / stage.out / verify.out — the PASS path was never entered.) Hub-side: /tmp/e2e106-console.txt (= /tmp/e2e-pale-console.txt), /tmp/unit-pale.log.
