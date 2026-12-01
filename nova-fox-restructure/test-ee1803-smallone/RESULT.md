# Nova Fox TEST — The Small One (NEW KIND `smallone`, F-GAME-90 §4 item 4, monster stream) — demo179

EE at start: 1802 (directory named for EE 1803 tick)
EE at end: 1804
Item: The Small One, tree demo179, in hub worktree ~/nf-build-ee1797 (branch ee1797-smallone @ commit 827077b65a0c818acaa66e141f5642e12c0f0752, parent/base = exo head e3e9c39227dff607d647d8ead59eddb3ef031f08, the EE 1792 stamp head).
All execution hub-side on aletheia-core via fleet-ssh.sh + scp'd hub-*.sh scripts (this directory: verify.out, unit.out, materialize.out, trigger.out, poll.out, cleanup.out, runner.sh, hub-*.sh), following the test-ee1788-bouncer pattern and the build-ee1797-smallone record. No game/test code edited, no commit/push/merge, no staging/stamping, no awsbox/Gumroad/wiki, no direct e2e (Jenkins only).

## 1. VERIFY (verify.out) — all checks held, no mismatches

- Worktree ~/nf-build-ee1797, branch `ee1797-smallone`, HEAD `827077b65a0c818acaa66e141f5642e12c0f0752` — matches expected. `git status --porcelain`: **0 lines** — worktree clean.
- Remote branch: `git ls-remote origin ee1797-smallone` == `827077b65a0c818acaa66e141f5642e12c0f0752` == worktree HEAD.
- exo refs: origin/exo == ls-remote origin exo == `e3e9c39227dff607d647d8ead59eddb3ef031f08` — **has NOT moved**; still unmoved after cleanup.
- demo179 hashes (all match build-ee1797-smallone/RESULT.md):
  - index.html sha256 `884006232af3195ce90bd1cc7050a31098704f7b27918bc7e9471646a34b2c63`
  - lite.html `e98a48b282522376c0f6cbc8aecb07fb22b3c869c048c80ba8d797bc58a3cb77`
  - world.js `64dc3b77581966a822a121c24a0e468ddd464195a482de0330bdb0ac00829f56`
  - game3.js `58bdf83c5513e6f3004154a3a0015fbbd1d7569e5a30b642a6c266af185099c5`
  - test3.mjs `dabfc0832c645767a0cd0a0ec600f12740844b15711bcc157ba83c8f2dd325`
  - (also: build3.py `821e5fba367b539a2a24ece69df2b7ca42651ac8e1510154f78f0451abf1c537`, page3.html `6573f3833eab15dbfb8d6277a60a6ee5f33bdb13dc82c43e16b54fbea28d177e`, _built_module3.mjs `e2feb57f64081ff1bda5a2ed09b2eb90fdcdf80ca57e26fe13a9cf8276b4a69b` — build3.py/page3.html byte-identical to demo178.)
- NF_SHIP_EE:1792 count: exactly 1 in index.html, exactly 1 in lite.html, exactly 1 in game3.js (and exactly 1 in _built_module3.mjs; only NF_SHIP_EE token present in each; inherited stamp, producer never stamped).
- REBASE-NEEDED: count **0** across all top-level *.md in ~/nf-repo.
- Delta footprint vs demo178 (same worktree, diff -rq excluding assets/): exactly world.js, game3.js, test3.mjs changed (source) plus regenerated built outputs index.html, lite.html, _built_module3.mjs differ; **build3.py and page3.html byte-identical** (cmp-verified). demo179/assets/1792 is the tree's own regenerated lite snapshot directory — build output, as in prior ticks. Matches the briefed footprint exactly.
- Note (pre-existing, not this item): ~/nf-repo checked-out HEAD is `b3de164924ffb2a2ffdb7d52ae04f4f491a8bb38` (demo130 era); its status before materialize was 5 pre-existing untracked entries (builds/demo28/, demo74/, demo75/, demo76/, hub-verify-ee1080-readonly.sh). demo179 was absent there before materialize, as expected.

## 2. UNIT (unit.out) — independently re-run

- Command: `cd ~/nf-build-ee1797/builds/demo179 && node test3.mjs` (hub-side, detached nohup with exit captured)
- Exit code: **0**
- Result: **2621 passed, 0 failed** — exactly matches the expected count and the builder's own check (2572 demo178 baseline + 49 new smallone checks).
- smallone pins: **49** `ok smallone:` checks counted in the run, 0 smallone failures — covering kind tables [5,15] Huddled/Startled/Scattered + actions lunge/spit/guard + base 5; 18-kind cast with all 17 existing kinds' tables unchanged; hp 2; MONSTER_ACCEL 2.0; no-visible-branch, no-role-entry, and spit-range source pins; rise hash determinism + 1-in-4 rate; chain ordering flicker → bouncer → smallOne (source + live); effective 3/20 rate; live seeding in Nova only (none in Logos/Ashfall); cap counting; no sight aggro then strike-aggro, first action lunge, morph Scattered at 15; spit at 11 not 12; solitary in both directions + pack memory; guard glance; phase-0 visibility; carriable + native unrewritten; scar-only on death; carried scar naming Nova Prime; home scar naming the Small One while other kinds' home scars stay generic; measures 120/1.25/0.6; flinch pose window shape; mesh-only source pin; swing-keyed Map writes in tryStrike/applyStrikeHit; voice exactly once per flinch Map-gated; sync/mesh/intro/sound/cuteMotion source pins; Prince ear-flick / F-GAME-95 untouched source pins.
- (The unit.out "FAIL lines" grep matched only the word "failure" inside passing check names, e.g. "a named parse failure" — the suite summary is 0 failed.)

## 3. JENKINS E2E (materialize.out, trigger.out, poll.out)

- Materialize: `cp -a ~/nf-build-ee1797/builds/demo179 ~/nf-repo/builds/demo179` (did not pre-exist; no abort). Copy index.html sha256 matches source: `884006232af3195ce90bd1cc7050a31098704f7b27918bc7e9471646a34b2c63` (SHA_MATCH). In ~/nf-repo, demo179 showed only as untracked `?? builds/demo179/` (status total 6 lines during materialize).
- Trigger: REST POST to http://100.88.154.1:8080/job/nova-fox-e2e/buildWithParameters, token read hub-side from builders_api_token in /root/ldap-credentials.txt (length 34, value never recorded). Triggered immediately, no quiet-window wait.
  - HTTP: 201
  - Queue URL: http://100.88.154.1:8080/queue/item/853/
  - Queue ID: **853**
  - Port: **9596** (first free in 9596..9615)
  - Job state before trigger (from Jenkins itself): lastBuild 157, lastCompletedBuild 157, nextBuildNumber 158.
  - **Baseline verified from Jenkins (actual lastCompleted, not assumed):** #157 SUCCESS, duration 366,761 ms, params TREE=builds/demo178, HARNESS=cdp_test3.mjs, PORT=9596, console `E2E-SUMMARY: 265 passed, 0 failed`, **failure set empty**. (Note: the brief's expected #156 was the prior Bouncer TEST build itself; #157, the demo178 build, superseded it as lastCompleted before this trigger — the actual Jenkins state was used.)
- Build: **nova-fox-e2e #158**
  - Parameters: TREE=builds/demo179, HARNESS=cdp_test3.mjs, PORT=9596
  - Result: **SUCCESS**
  - Duration: **366,790 ms**
  - Console E2E-SUMMARY: `E2E-SUMMARY: 265 passed, 0 failed`
  - FAIL lines in consoleText: none — **failure set empty**
  - Baseline comparison: baseline #157 failure set = {} (empty); this run's failure set = {} (empty). **No new failure names.** Identical counts (265/0 both).

## 4. CLEANUP (cleanup.out)

- `rm -rf ~/nf-repo/builds/demo179` after build #158 completed: confirmed removed.
- ~/nf-repo status after cleanup: 5 lines, exactly the pre-existing untracked entries (demo28/, demo74/, demo75/, demo76/, hub-verify-ee1080-readonly.sh); tracked changes: 0; no demo179 residue.
- Hub head state after cleanup: nf-repo HEAD `b3de164924ffb2a2ffdb7d52ae04f4f491a8bb38` (pre-existing, unchanged), origin/exo == ls-remote exo == `e3e9c39227dff607d647d8ead59eddb3ef031f08` (unmoved).
- Build worktree ~/nf-build-ee1797 untouched: HEAD 827077b65a0c818acaa66e141f5642e12c0f0752, branch ee1797-smallone, status 0 lines (clean), demo179 hashes unchanged (index/lite/world/game3/test3 re-verified in cleanup.out); ls-remote ee1797-smallone still at 827077b.

## TEST VERDICT: GREEN
