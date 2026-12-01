# Consumer EE1381 (run EE 1381–1384) — RESULT: GATE FAIL → NOTHING STAGED, NOTHING PUSHED

Verdict: the consumer build (builds/demo77) FAILED the e2e gate twice with the identical
ladder trio. Per procedure step 6 the failure is charged to the consumer BUILD, not to the
features. Nothing was stamped, nothing staged to awsbox, nothing pushed to exo.
Tuning v2 + Flicker + harness fix are therefore NOT shipped by this tick.

## 1. Recon (hub-side, aletheia-core) — PASS
- ~/nf-repo HEAD == origin/exo == git ls-remote origin exo ==
  b6550d4b5654bd8238f2515023a47e3f33a00c7d (tuning v2 head) before landing.
- ~/nf-harnessfix HEAD == b6a97195e142112c19899dd923748dbadd05690c, parent b6550d4,
  delta = builds/demo73/cdp_test3.mjs only, +40/−4. Verified.
- ~/nf-flicker HEAD == e648ae6c41e7d969045ca5c8f06cd310e884ece8 (Flicker rebased onto
  b6550d4, tree builds/demo74). Verified.
- REBASE-NEEDED: no open flag found — the log's recent record shows the Flicker flag
  cleared (EE 1373 rebase) and the EE 1379/1380 ticks naming the consumer re-gate as
  next step; grep hits in DEV-LOOP-LOG.md are historical/priority-check lines only.
- Harness hashes: nf-repo demo73 cdp_test3.mjs (unfixed) sha256
  205d5f66faedfd286004b76fb49d490379cdf656064af03711f531a8713aed78;
  fixed (nf-harnessfix) sha256
  16e9af77ac8e3f0da9ec7f75729e355d299ec5e9156b32f0b5e85276ed311786;
  nf-flicker demo74 cdp_test3.mjs == unfixed 205d5f66… (as the MR stated).
- Next free demo tree: demo77 (demo74/75/76 already exist in ~/nf-repo as untracked
  trees; demo77 absent). Build tree = builds/demo77.

## 2. Landing MR (1) — harness fix — DONE (local, unpushed)
- Applied ONLY the b6a9719 diff (git apply --check OK) to builds/demo73/cdp_test3.mjs
  in ~/nf-repo; resulting file sha256 == fixed harness 16e9af77… (byte-identical).
- Landing commit: bbe90349c9dd7f87d6933469a8e505a9da7a15c8
  "demo73 harness EE 1379: touch crossing mirrors crossHomeToNova (consumer landing
  of b6a9719)", 1 file, +40/−4, parent b6550d4.
- NOT pushed (push is sequenced after gates pass; gates failed).

## 3. Consumer build tree — builds/demo77 — DONE (local, unpushed)
- Copied ~/nf-flicker builds/demo74 (e648ae6 content) to ~/nf-repo/builds/demo77;
  then overwrote demo77/cdp_test3.mjs with the fixed harness — sha256 16e9af77…,
  byte-identical to b6a9719's fixed file (verified).
- world.js / game3.js / test3.mjs verified identical to the Flicker tree (diff -q).
- Commit: 847444224dfc9792b8819eac5c2c950ea29e826e
  "demo77: consumer build tree = tuned demo73 (b6550d4) + THE FLICKER (e648ae6) +
  harness touch fix (bbe9034)", 538 files (full tree, mirroring demo74's commit shape).
- No application conflicts; no REBASE-NEEDED candidates.
- exo head after (local only): 847444224dfc9792b8819eac5c2c950ea29e826e.
  Remote exo head after: UNCHANGED b6550d4b5654bd8238f2515023a47e3f33a00c7d
  (ls-remote read-back after the gate failure).

## 4. Gates (Consumer Gate Standard EE 1088)
- (a) Unit, hub-side, builds/demo77: `node test3.mjs` exit 0 — 1350 passed, 0 failed.
  PASS (matches the Flicker MR's 1350/0).
- (b) E2E via Jenkins ONLY (cdp_test3.mjs never run directly):
  - Job nova-fox-e2e, params verified (TREE / HARNESS=cdp_test3.mjs / PORT),
    triggered via REST as builders (token read hub-side from
    /root/ldap-credentials.txt, never printed/logged), HTTP 201.
  - Build #65: TREE=builds/demo77 PORT=9544, queue item 649, duration 366752 ms,
    result FAILURE — E2E-SUMMARY: 262 passed, 3 failed. Failed names (exactly the
    ladder trio):
    1. ladder: ten conversions through the panel mint ten credits
    2. ladder: buying the pip through its button charges 5, once, and records the rung
    3. ladder: a Beat 2 rung is refused through the shop's own path, purse untouched
  - Flake-hypothesis re-run (the single re-run the task allows for exactly this
    previously-diagnosed set — EE 1333 harness absolute-balance flake; EE 1360
    precedent #56 trio → #57 SUCCESS; reasoning recorded in rerun-reasoning.txt):
  - Build #66: TREE=builds/demo77 PORT=9546, queue item 651, duration 396731 ms,
    result FAILURE — E2E-SUMMARY: 262 passed, 3 failed, failed names IDENTICAL
    ladder trio (same 3 names, no others).
  - The touch set PASSED in both runs (all touch: names ok, incl. "the touch tests
    cross to Ashfall" after 1 retry) — the harness fix works in demo77.
  - GATE VERDICT: FAIL. Baseline is the lineage 265/0 empty failure set
    (#57/#59/#64); the ladder trio did not clear on the one authorized re-run, so
    the build does not meet the no-new-failure-names standard this tick. No third
    run was made (not authorized).

## 5. Stamp / stage / push — NOT DONE (gate failed)
- Ship EE: none (no stamp computed/applied; run ended EE 1384).
- Stamp commit: none. Push: none — local commits bbe9034 + 8474442 remain on the
  hub's ~/nf-repo exo branch, unpushed; remote exo still b6550d4.
- Staged sha256s: none — awsbox staging slot untouched (the EE 1361 staged build
  remains the latest staged build).
- Webroot: untouched (never installed).

## 6. Ship status
- Tuning v2: already on exo at b6550d4 (landed previously); its staged build remains
  EE 1361. This tick shipped nothing new.
- THE FLICKER (e648ae6): NOT shipped — carried only by the failed demo77 build.
- Harness touch-crossing fix (b6a9719): NOT shipped — landed locally as bbe9034,
  unpushed; its e2e effect is verified (touch set green in #65/#66).
- Failure charged to: consumer build builds/demo77 (EE 1381 window), NOT to either
  feature. Open question for the next tick/coordinator: the ladder trio now fails
  deterministically (2/2 runs) on the Flicker-carrying tree while passing on the
  tuned-only tree at #64 — a producer-side diagnosis of ladder-vs-Flicker interaction
  (or a renewed flake diagnosis with new evidence) is needed before a re-gate.

## Evidence files (this directory)
land-harness.out, build-tree.out, commit-demo77.out, unit.out, jenkins-job.out,
jenkins-params.out, trigger.out, poll.out (#65), rerun-reasoning.txt, trigger2.out,
poll2.out (#66; poll 1 is a transient 404 HTML page before build 66 was created —
polls 2–15 are the real build), failure-detail.out, touch-check.out.
Hub-side consoles: /tmp/e2e65-console.txt, /tmp/e2e66-console.txt on aletheia-core;
unit output /tmp/unit-demo77.out on aletheia-core.
