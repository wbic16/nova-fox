# Nova Fox TEST — Wire the Prince's dormant ear-flick trigger (engine stream) — demo175

EE at start: 1774 (computed at tick start; the tick spans the EE 1775 window named in the brief)
EE at end: 1776
Item: ear-flick trigger wiring, tree demo175, in hub worktree ~/nf-build-ee1773 (branch ee1773-earflick @ exo head 07369836a7a2ccac2c01de9a1aa102662d1c3018).
All execution hub-side on aletheia-core via fleet-ssh.sh + scp'd hub-*.sh scripts (this directory: verify.out, unit.out, materialize.out, trigger.out, poll.out, cleanup.out, runner.sh, hub-*.sh), following the test-ee1763-prince pattern and the build-ee1773-earflick record. No game/test code edited, no commit/push/merge, no staging/stamping, no awsbox/Gumroad/wiki, no direct e2e (Jenkins only).

## 1. VERIFY (verify.out) — all checks held, no mismatches

- Worktree ~/nf-build-ee1773, branch `ee1773-earflick`, HEAD `07369836a7a2ccac2c01de9a1aa102662d1c3018` — matches expected. `git status --porcelain`: exactly 1 line, `?? builds/demo175/` — demo175 UNCOMMITTED in the worktree, exactly as briefed (unlike the previous item's committed branch; no remote branch check applies).
- exo refs: origin/exo == ls-remote origin exo == `07369836a7a2ccac2c01de9a1aa102662d1c3018` — **has NOT moved**; still unmoved after cleanup.
- demo175 hashes (all match build-ee1773-earflick/RESULT.md):
  - index.html sha256 `4b3cd43d1f0f22f7d4f5ed3a4b0963ab8fc754c168b6d8ff1b7dd56894978053`
  - lite.html `1ce2670ad73892565addfb0370c1f5d388579c0b0ac3090eb989070f00ed9f46`
  - game3.js `4d037d1c09e4b2c1665828985202762d41ac650a35910f47571a094c71231af6`
  - test3.mjs `5f9f09fbd5f92c0970483fa2ccda38770c55885c1db0fb6850e194014c7d1926`
  - (also: world.js `5b2202ca6627a81cb03e852411dc745ef15e9a913e8bcc8a02a674051b606f25`, build3.py `821e5fba367b539a2a24ece69df2b7ca42651ac8e1510154f78f0451abf1c537`, page3.html `151a4954bc9dc543ce92ba5bf317b1ee9b066e1167851f1a62efaf28a6b6abf8`, _built_module3.mjs `b019a6698591189ac7af3b31ded25d97f25ea0b08917dd39a5057dd771ae6a1c` — all match the build record.)
- NF_SHIP_EE:1768 count: exactly 1 in index.html, exactly 1 in lite.html, exactly 1 in game3.js (only NF_SHIP_EE token present in each; inherited stamp, producer never stamped).
- REBASE-NEEDED: count **0** across all top-level *.md in ~/nf-repo.
- Delta footprint vs demo174 (~/nf-ship-ee1768/builds/demo174, diff -rq excluding assets/): exactly game3.js, test3.mjs changed (source) plus regenerated built outputs index.html, lite.html, _built_module3.mjs differ; **world.js, build3.py and page3.html byte-identical** (cmp-verified). Inside assets/1768, the 3 regenerated snapshot files differ (manifest.json, nova-fox.phext, nova-fox.phext.gz) — the tree's own build output, as in prior ticks. Matches the briefed footprint exactly.
- Note (pre-existing, not this item): ~/nf-repo checked-out HEAD is `b3de164924ffb2a2ffdb7d52ae04f4f491a8bb38` (demo130 era); its status before materialize was 5 pre-existing untracked entries (builds/demo28/, demo74/, demo75/, demo76/, hub-verify-ee1080-readonly.sh). demo175 was absent there before materialize, as expected.

## 2. UNIT (unit.out) — independently re-run

- Command: `cd ~/nf-build-ee1773/builds/demo175 && node test3.mjs` (hub-side, detached nohup with exit captured)
- Exit code: **0**
- Result: **2525 passed, 0 failed** — exactly matches the expected count and the builder's own check (2520 demo174 baseline + 5 new pins).
- prince pins: **20** `ok prince:` checks counted in the run, 0 prince failures — including all 5 new ear-flick writer pins:
  - `prince: ear-flick writer — a connecting spit writes the sound ledger (stepFightEvents)`
  - `prince: ear-flick writer — a landed strike writes the sound ledger (applyStrikeHit)`
  - `prince: ear-flick writer — a landed strike writes the sound ledger (tryStrike, best form)`
  - `prince: ear-flick writers are mesa-gated at every site`
  - `prince: ear-flick writers use the performance.now() clock — never Date.now() or the audio clock`

## 3. JENKINS E2E (materialize.out, trigger.out, poll.out)

- Materialize: `cp -a ~/nf-build-ee1773/builds/demo175 ~/nf-repo/builds/demo175` (did not pre-exist; no abort). Copy index.html sha256 matches source: `4b3cd43d1f0f22f7d4f5ed3a4b0963ab8fc754c168b6d8ff1b7dd56894978053` (SHA_MATCH). In ~/nf-repo, demo175 showed only as untracked `?? builds/demo175/` (status total 6 lines during materialize).
- Trigger: REST POST to http://100.88.154.1:8080/job/nova-fox-e2e/buildWithParameters, token read hub-side from builders_api_token in /root/ldap-credentials.txt (length 34, value never recorded). Triggered immediately, no quiet-window wait.
  - HTTP: 201
  - Queue URL: http://100.88.154.1:8080/queue/item/845/
  - Queue ID: **845**
  - Port: **9596** (first free in 9596..9615)
  - Job state before trigger (from Jenkins itself): lastBuild 153, lastCompletedBuild 153, nextBuildNumber 154.
  - **Baseline verified from Jenkins:** #153 SUCCESS, duration 351,765 ms, params TREE=builds/demo174, HARNESS=cdp_test3.mjs, PORT=9596, console `E2E-SUMMARY: 265 passed, 0 failed`, **failure set empty**.
- Build: **nova-fox-e2e #154**
  - Parameters: TREE=builds/demo175, HARNESS=cdp_test3.mjs, PORT=9596
  - Result: **SUCCESS**
  - Duration: **366,819 ms**
  - Console E2E-SUMMARY: `E2E-SUMMARY: 265 passed, 0 failed`
  - FAIL lines in consoleText: none — **failure set empty**
  - Baseline comparison: baseline #153 failure set = {} (empty); this run's failure set = {} (empty). **No new failure names.** Identical counts (265/0 both).

## 4. CLEANUP (cleanup.out)

- `rm -rf ~/nf-repo/builds/demo175` after build #154 completed: confirmed removed.
- ~/nf-repo status after cleanup: 5 lines, exactly the pre-existing untracked entries (demo28/, demo74/, demo75/, demo76/, hub-verify-ee1080-readonly.sh); tracked changes: 0; no demo175 residue.
- Hub head state after cleanup: nf-repo HEAD `b3de164924ffb2a2ffdb7d52ae04f4f491a8bb38` (pre-existing, unchanged), origin/exo == ls-remote exo == `07369836a7a2ccac2c01de9a1aa102662d1c3018` (unmoved).
- Build worktree ~/nf-build-ee1773 untouched: HEAD 07369836a7a2ccac2c01de9a1aa102662d1c3018, branch ee1773-earflick, status exactly `?? builds/demo175/`, demo175 hashes unchanged (index/lite/game3/test3 re-verified in cleanup.out).

## TEST VERDICT: GREEN

Unit green (2525 passed / 0 failed, exit 0, including all 5 new `prince:` ear-flick writer pins; 20 prince pins total) AND Jenkins nova-fox-e2e #154 SUCCESS (265 passed / 0 failed) with no new failure names vs baseline #153 (failure set empty in both). All hub-side verification checks held with no mismatches — worktree/branch/HEAD, uncommitted demo175 state, hashes, NF_SHIP_EE:1768 counts, delta footprint, REBASE-NEEDED 0, and exo state all match the build record exactly. Item is ready for the MERGE-READY stage (producer's next tick).
