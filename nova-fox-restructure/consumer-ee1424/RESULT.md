# Consumer EE1424 (run EE 1423–1425) — RESULT: GATE FAIL → NOTHING SHIPPED

## Verdict
**GATE FAIL, charged to the demo85 build, NOT to the feature.** Unit gate passed 1410/0, but Jenkins nova-fox-e2e #78 returned FAILURE with E2E-SUMMARY **264 passed / 1 failed** — the failed check `console: slope probe crosses on a standable rise (the carve)` is a **NEW failure name** vs the empty lineage baseline (#75/#76 were 265/0). Per the Consumer Gate Standard (EE 1088) a new failure name blocks the build and is never absorbed. **No stamp (no SHIP_EE computed for a ship, no stamp commit), nothing pushed, nothing staged.** The `crossHomeToNova` logging MR remains pending, NOT marked REBASE-NEEDED. Evidence class: read-back / verified hashes.

**EE 1423 special rule — NOT triggered:** the failed set does NOT contain `monster contact drops HP (outside the ward)`; that check **PASSED** in #78 (console line 112: `ok  monster contact drops HP (outside the ward)`), consistent with the EE 1423 flake diagnosis. So this is not a second consecutive monster-contact failure, and no producer harness-hardening item for that leg is mandated by this run. The new failure is a different check (slope-probe carve, console/geometry leg) on byte-identical game code (demo85 was a verified `cp -a` of demo82); it is charged to the demo85 build per the standard. Whether it is likewise a flake or a real signal is a diagnosis question for a later tick — this consumer window does not absorb it and does not diagnose it.

## 1. Recon (hub-side, aletheia-core) — PASS (recon.out)
- ~/nf-repo HEAD == origin/exo == ls-remote == `2089be077a71bffba59e3764180f9eddbf68b1ea` (cadence EE 1420), branch exo, tracked-dirty 0 — head unchanged since MR time. Pre-existing untracked only: builds/demo28/, demo74/, demo75/, demo76/, hub-verify-ee1080-readonly.sh.
- REBASE-NEEDED grep: **0** in every top-level *.md (BUILD-QUEUE.md, JOY-BANTER-DRAFT-EMISE.md, JOY-BANTER.md, MR-ENTRY.md, README.md) — no stop triggered.
- `git merge-base --is-ancestor c8e7068 HEAD` → **c8e7068 IS an ancestor of HEAD** (log: 2089be0 → c8e7068 → 500eb1d). Nothing to re-land.
- builds/demo82/index.html sha256 == `6987b08b5def6b653918c2003f98df9229d49994edf5ee8b0d70a3f98e414990` (expected, match); exactly 1 × NF_SHIP_EE:1414; title "Nova Fox (EE1414)".
- Jenkins nova-fox-e2e idle (busyExecutors 0, queue 0, last build #77, next 78). Ports 9561, 9570–9582 all FREE; **9572 chosen** (verified free again at trigger time).
- Awsbox staging BEFORE: site/index.html `4f48df0cf7111b056f8274973f94ed7825c4d714c5efbed19eac343bb3e80047` (EE 1414 build), site/nova-fox-full.html `6987b08b5def6b653918c2003f98df9229d49994edf5ee8b0d70a3f98e414990`, assets top out at 1414. Webroot BEFORE: index `3e58ed8d275c042f06f3afa5d7b4f9f17387e4d191e4e439c6ba00d60dad9dce`, full `3ce145506502c7797a4af1e26e624f83eddb7ca89eea1551e17aa52f82911871` (EE 1405 build live; assets top out at 1405).

## 2. Build tree — demo85 (build.out)
- Tree name choice: demo83 is claimed outside ~/nf-repo — present in ~/nf-accel/builds/demo83, ~/nf-hallname/builds/demo83, and ~/nf-portal52/builds/demo83 (chat-line worktrees); demo84 is also present in ~/nf-accel/builds/demo84. **demo85 was absent in ~/nf-repo and in every ~/nf-* worktree checked**, so demo85 was chosen.
- Fresh `cp -a builds/demo82 builds/demo85` in ~/nf-repo at head 2089be0, exit 0; `diff -rq` demo82 vs demo85: **identical** (exit 0, no output); demo85/index.html sha256 `6987b08b…4990`, exactly 1 × NF_SHIP_EE:1414 (inherited, pre-stamp).

## 3. Gates (Consumer Gate Standard EE 1088) — FAIL (build.out, gates.out, poll.out, cleanup.out)
- (a) Unit hub-side, builds/demo85: `node test3.mjs` exit 0 — **1410 passed, 0 failed**.
- (b) E2E via Jenkins ONLY (cdp_test3.mjs never run directly): job **nova-fox-e2e**, build **#78**, queue item **675**, triggered EXACTLY ONCE via REST as builders (token read hub-side from /root/ldap-credentials.txt, never printed/logged, length 34; HTTP 201), params TREE=builds/demo85, HARNESS=cdp_test3.mjs, PORT=9572 (verified free; queue empty pre-trigger). Duration **351,723 ms**, result **FAILURE**. E2E-SUMMARY: **264 passed, 1 failed**.
- Failed check name set: { **`console: slope probe crosses on a standable rise (the carve)`** } — console line 237, detail: "the two gates, measured: distance 0.010 vs trigger 1.118 — met · height |dy| 0.01 vs 2.4 — met." Neighbouring slope-probe checks (runs on a real rise; ring anchoring; no pre-carve story) all passed. This name appears in neither #75 nor #76 (both 265/0, empty failed set) → **NEW failure name vs the lineage baseline → gate FAILS.**
- The EE 1421–1422 failure did NOT recur: `monster contact drops HP (outside the ward)` passed in #78 (console line 112). The feature's instrumentation also ran: 14 `crossHomeToNova attempt` snapshot lines in #78's console.
- (c) Verdict: **FAIL** → stamp, push, and stage steps were NOT executed. No SHIP_EE, no stamp commit, no hashes for a shipped build.

## 4. Post-fail state (cleanup.out) — everything restored / untouched
- The untracked demo85 copy was removed from ~/nf-repo (`rm -rf builds/demo85`, exit 0) so the next consumer window starts from the recon state; tracked-dirty back to 0, untracked set identical to recon.
- exo unchanged: HEAD == origin/exo == ls-remote == `2089be077a71bffba59e3764180f9eddbf68b1ea` after a fresh fetch. No stamp commit exists; no SHIP_EE was assigned.
- Awsbox staging AFTER == BEFORE (index `4f48df0c…`, full `6987b08b…`, assets top 1414) and webroot AFTER == BEFORE (index `3e58ed8d…`, full `3ce14550…`, assets top 1405) — the webroot was never written; nothing was installed.
- Install command: none applies this tick (nothing shipped).

## 5. Ship status of the feature — NOT SHIPPED
- `crossHomeToNova` per-attempt logging instrumentation (engine stream; tree builds/demo82, feature commit c8e7068c7b5fbba15d84920d6d798ad897564395 on delta base 500eb1d, delta builds/demo82/cdp_test3.mjs only +15/−2 vs demo81): **NOT SHIPPED** — its MR remains pending for the next consumer window, NOT REBASE-NEEDED. The producer does NOT close. Recommended next step (coordinator's call): a diagnosis tick on the #78 `console: slope probe crosses on a standable rise (the carve)` failure (detail shows both measured gates "met" yet the check failed — a shape worth reading before a third re-gate), then a consumer re-gate.

## Evidence files (this directory)
recon.out, build.out, gates.out, poll.out, cleanup.out, hub-recon.sh, hub-build.sh, hub-gates.sh, hub-poll.sh, hub-cleanup.sh, run-recon.sh, run-build.sh, run-gates.sh, run-poll.sh, run-cleanup.sh. Hub-side: /tmp/e2e78-console.txt (312 lines), /tmp/unit-ee1424.log on aletheia-core.
