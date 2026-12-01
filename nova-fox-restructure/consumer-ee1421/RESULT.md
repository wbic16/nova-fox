# Consumer EE1421 (run EE 1421–1422) — RESULT: GATE FAIL → NOTHING SHIPPED

## Verdict
**GATE FAIL, charged to the demo83 build, NOT to the feature.** Unit gate passed 1410/0, but Jenkins nova-fox-e2e #77 returned FAILURE with E2E-SUMMARY **264 passed / 1 failed** — the failed check `monster contact drops HP (outside the ward)` is a **NEW failure name** vs the empty lineage baseline (#75/#76 were 265/0). Per the Consumer Gate Standard (EE 1088) a new failure name blocks the build and is never absorbed. **No stamp (no SHIP_EE computed for a ship, no stamp commit), nothing pushed, nothing staged.** The `crossHomeToNova` logging MR remains pending, NOT marked REBASE-NEEDED (its merge was verified clean — see §2); a later consumer window re-attempts the build. Evidence class: read-back / verified hashes.

## 1. Recon (hub-side, aletheia-core) — PASS (recon.out)
- ~/nf-repo HEAD == origin/exo == ls-remote == `2089be077a71bffba59e3764180f9eddbf68b1ea` (cadence EE 1420 daily pass), branch exo, tracked-dirty 0 — head **unchanged** since MR time, so no intervening-commit review was triggered. Pre-existing untracked only: builds/demo28/, demo74/, demo75/, demo76/, hub-verify-ee1080-readonly.sh.
- REBASE-NEEDED grep: **0** in every top-level *.md (BUILD-QUEUE.md, JOY-BANTER-DRAFT-EMISE.md, JOY-BANTER.md, MR-ENTRY.md, README.md).
- builds/demo82 present; demo82/index.html sha256 == `6987b08b5def6b653918c2003f98df9229d49994edf5ee8b0d70a3f98e414990` (expected, match); exactly 1 × NF_SHIP_EE:1414; title "Nova Fox (EE1414)". **builds/demo83 ABSENT** at recon — no overwrite stop triggered.
- Jenkins nova-fox-e2e idle (busyExecutors 0, queue 0, last build #76, next 77). Ports 9561, 9570–9580 all FREE; 9571 chosen.
- Awsbox staging BEFORE: site/index.html `4f48df0cf7111b056f8274973f94ed7825c4d714c5efbed19eac343bb3e80047` (the EE 1414 build), site/nova-fox-full.html `6987b08b5def6b653918c2003f98df9229d49994edf5ee8b0d70a3f98e414990`, assets top out at 1414. Webroot BEFORE: index `3e58ed8d275c042f06f3afa5d7b4f9f17387e4d191e4e439c6ba00d60dad9dce`, full `3ce145506502c7797a4af1e26e624f83eddb7ca89eea1551e17aa52f82911871` (the EE 1405 build still live; assets top out at 1405).

## 2. Merge — VERIFIED, nothing to land (recon.out)
- `git merge-base --is-ancestor c8e7068 HEAD` → **c8e7068 IS an ancestor of HEAD** (log: 2089be0 → c8e7068 → 500eb1d). The intervening cadence commit 2089be0 touches cadence/ only (per the EE 1420–1421 MR entry). No cherry-pick, no tree copy over head — exactly as the MR prescribed.

## 3. Build demo83 (build.out)
- Fresh `cp -a builds/demo82 builds/demo83` in ~/nf-repo at head 2089be0, exit 0; `diff -rq` demo82 vs demo83: **identical** (exit 0, no output); demo83/index.html sha256 `6987b08b…4990`, exactly 1 × NF_SHIP_EE:1414 (inherited, pre-stamp).
- Note on placement: demo83 was built in the ~/nf-repo working tree (the EE 1401/1404 hub-local landing precedent) because the Jenkins job runs against the hub tree; the EE 1413 worktree pattern applied there because demo81 was already committed on exo.

## 4. Gates (Consumer Gate Standard EE 1088) — FAIL (build.out, gates.out, poll.out)
- (a) Unit hub-side, builds/demo83: `node test3.mjs` exit 0 — **1410 passed, 0 failed** (expected count, no change).
- (b) E2E via Jenkins ONLY (cdp_test3.mjs never run directly): job **nova-fox-e2e**, build **#77**, queue item **673**, triggered EXACTLY ONCE via REST as builders (token read hub-side from /root/ldap-credentials.txt, never printed/logged, length 34; HTTP 201), params TREE=builds/demo83, HARNESS=cdp_test3.mjs, PORT=9571 (verified free; queue empty pre-trigger). Duration **381,733 ms**, result **FAILURE**. E2E-SUMMARY: **264 passed, 1 failed**.
- Failed check name set: { **`monster contact drops HP (outside the ward)`** } — console context: `timeout waiting for: monster contact` → `FAIL monster contact drops HP (outside the ward) hp=18`. This name appears in **neither** #75 nor #76 (both 265/0, empty failed set) → **NEW failure name vs the lineage baseline → gate FAILS.**
- Feature-side observation (not a gate input, recorded for the diagnosis that may follow): the feature's own instrumentation worked — 17 `crossHomeToNova attempt` snapshot lines in #77's console, with start/exit pairs and named reasons (dead, folded, crossed, timeout ×3 at the second call site, matching the EE 1419–1420 pattern). The failed check is a game-contact leg, and the feature delta is harness logging only (cdp_test3.mjs +15/−2; all game code byte-identical to demo81/demo82, which passed #75/#76 at 265/0) — but per the standard the failure is charged to the demo83 build regardless, never absorbed, and the feature is neither blamed nor shipped.
- (c) Verdict: **FAIL** → stamp, push, and stage steps were NOT executed.

## 5. Post-fail state (cleanup.out) — everything restored / untouched
- The untracked demo83 copy was removed from ~/nf-repo (`rm -rf builds/demo83`, exit 0) so the next consumer window starts from the recon state; tracked-dirty back to 0, untracked set identical to recon.
- exo unchanged: HEAD == origin/exo == ls-remote == `2089be077a71bffba59e3764180f9eddbf68b1ea` after a fresh fetch. No stamp commit exists; no SHIP_EE was assigned.
- Awsbox staging AFTER == BEFORE (index `4f48df0c…`, full `6987b08b…`, assets top 1414) and webroot AFTER == BEFORE (index `3e58ed8d…`, full `3ce14550…`, assets top 1405, no new asset directory) — the webroot was never written; nothing was installed.
- Install command: **none applies this tick (nothing shipped).** For the record, per the brief's instruction to copy it verbatim from the EE 1413–1414 pattern: **no exact install command text exists there** — consumer-ee1413/RESULT.md and the DEV-LOOP-LOG EE 1404–1414 entries use only the phrasing "Will runs the fixed install.sh on awsbox (his sudo step)", so none is invented here either.

## 6. Ship status of the feature — NOT SHIPPED
- `crossHomeToNova` per-attempt logging instrumentation (engine stream; tree builds/demo82, feature commit c8e7068 on delta base 500eb1d): **NOT SHIPPED** — its MR remains pending for the next consumer window. The producer does NOT close. Recommended next step (parent's call): a diagnosis tick on the `monster contact drops HP (outside the ward)` timeout in #77 (harness pacing vs game regression, EE 1397/1403 pattern), then a consumer re-gate.

## Evidence files (this directory)
recon.out, build.out, gates.out, poll.out, cleanup.out, hub-*.sh, run-*.sh. Hub-side: /tmp/e2e77-console.txt, /tmp/unit-ee1421.log on aletheia-core.
