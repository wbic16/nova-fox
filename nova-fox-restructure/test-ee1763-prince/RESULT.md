# Nova Fox TEST — The Prince (Mesa redesign, F-GAME-90 slice 5, monster stream) — demo173

EE at start: 1763
EE at end: 1764
Item: The Prince, tree demo173, built in ~/nf-build-ee1761 (branch ee1761-prince-mesa-redesign @ dc65ba3e7a759bc075a5ce98ba961e4d45a6f010).
All execution hub-side on aletheia-core via fleet-ssh.sh + scp'd hub-*.sh scripts (this directory: verify.out, unit.out, materialize.out, trigger.out, poll.out, cleanup.out, runner.sh, hub-*.sh), following the test-ee1752-fgame114 pattern. No game/test code edited, no commit/push/merge, no staging/stamping, no awsbox/Gumroad/wiki, no direct e2e (Jenkins only).

## 1. VERIFY (verify.out) — all checks held, no mismatches

- Worktree ~/nf-build-ee1761, branch `ee1761-prince-mesa-redesign`, HEAD `dc65ba3e7a759bc075a5ce98ba961e4d45a6f010` — matches expected. `git status --porcelain`: clean.
- Remote branch: `ls-remote origin ee1761-prince-mesa-redesign` == `dc65ba3e7a759bc075a5ce98ba961e4d45a6f010` — pushed, matches.
- exo refs: origin/exo == ls-remote origin exo == `bba1e5648515553d92170dc7d25e570f029c284a` (EE 1757 stamp head, demo172 lineage) — **has NOT moved**; still unmoved after cleanup.
- demo173 hashes (all match build-ee1761-prince/RESULT.md):
  - index.html sha256 `ba3e5cce7a82918efbbb0bdf5d1e08543351b910b46325751c0a2c7eb01c0377`, size **6,662,368 B** — hash and size both match the build record exactly.
  - _built_module3.mjs `d3229b34d2589cd15c5f525395d96cb0b9830d5ba1442bcf695039a5966babf0`, lite.html `724bbf168c67539d20feeaf3788af4cccf842ae49d45e428fa35c7a5547c0a7e`, world.js `5b2202ca6627a81cb03e852411dc745ef15e9a913e8bcc8a02a674051b606f25`, game3.js `e461800ae835588b4dc37f4a3c3ea53776cc38a24597d64fba9f74037d3946a5`, test3.mjs `ddc985b6efc65b0d30feb4146a4115bba05cac7425b79bea31c017982eb1dd67`, build3.py `821e5fba367b539a2a24ece69df2b7ca42651ac8e1510154f78f0451abf1c537`, page3.html `a147ffe1c06fb647c7755ca7f615d58ff6ecc8e3e9aa0432df267d14dca08c38` — all match.
- NF_SHIP_EE:1757 count: exactly 1 in index.html, exactly 1 in lite.html, exactly 1 in game3.js (only NF_SHIP_EE token present in each; inherited stamp, producer never stamped).
- REBASE-NEEDED: count **0** across all top-level *.md in ~/nf-repo.
- Delta footprint vs demo172 (~/nf-ship-ee1757/builds/demo172, diff -rq excluding assets/): exactly world.js, game3.js, test3.mjs changed (source) plus regenerated built outputs index.html, lite.html, _built_module3.mjs differ; **build3.py and page3.html byte-identical** (cmp-verified). Inside assets/1757, the 3 regenerated snapshot files differ (manifest.json, nova-fox.phext, nova-fox.phext.gz) — the tree's own build output, as in prior ticks. Matches the briefed footprint exactly.
- Note (pre-existing, not this item): ~/nf-repo checked-out HEAD is `b3de164924ffb2a2ffdb7d52ae04f4f491a8bb38` (demo130 era); its status before materialize was 5 pre-existing untracked entries (builds/demo28/, demo74/, demo75/, demo76/, hub-verify-ee1080-readonly.sh). demo173 was absent there before materialize, as expected.
- Carried deviations from the build record stand as named, not failures: (4) ear-flick live trigger dormant — `syncPrince` reads `m._lastSoundAt`, which no shipped system writes; the delay discipline is unit-pinned and the sync wiring source-pinned. (5) `PRINCE_COLD_REALMS` is a builder-named measure (ashfall, ni-knight, halycon, trust).

## 2. UNIT (unit.out) — independently re-run

- Command: `cd ~/nf-build-ee1761/builds/demo173 && node test3.mjs` (hub-side, detached nohup with exit captured)
- Exit code: **0**
- Result: **2520 passed, 0 failed** — exactly matches the builder's own check (2520/0).
- prince pins: **15** `ok prince:` checks counted in the run, 0 prince failures — antler asymmetry/odd-left, head 12°/s at any distance, two speculars per eye, shadow 10° off realm sun, reposition only on ring crossing, reposition only in a blind interval, never through walls/occupied/onto the fox, branch-snap exactly once + ~40° pan, ear flick 0.5 s delay, breath cold-only at 0.8×, fight tables untouched (no MONSTER_ACCEL.mesa), mesh source, sync source, measures-not-reused, intro-card rename.

## 3. JENKINS E2E (materialize.out, trigger.out, poll.out)

- Materialize: `cp -a ~/nf-build-ee1761/builds/demo173 ~/nf-repo/builds/demo173` (did not pre-exist; no abort). Copy index.html sha256 matches source: `ba3e5cce7a82918efbbb0bdf5d1e08543351b910b46325751c0a2c7eb01c0377` (SHA_MATCH). In ~/nf-repo, demo173 showed only as untracked `?? builds/demo173/` (status total 6 lines during materialize).
- Trigger: REST POST to http://100.88.154.1:8080/job/nova-fox-e2e/buildWithParameters, token read hub-side from builders_api_token in /root/ldap-credentials.txt (length 34, value never recorded). Triggered immediately, no quiet-window wait.
  - HTTP: 201
  - Queue URL: http://100.88.154.1:8080/queue/item/841/
  - Queue ID: **841**
  - Port: **9596** (first free in 9596..9615)
  - Job state before trigger (from Jenkins itself): lastBuild 151, lastCompletedBuild 151, nextBuildNumber 152.
  - **Baseline verified from Jenkins:** #151 SUCCESS, duration 366,797 ms, params TREE=builds/demo172, HARNESS=cdp_test3.mjs, PORT=9596, console `E2E-SUMMARY: 265 passed, 0 failed`, **failure set empty**. This is the most recent prior completed build and matches the briefed baseline exactly.
- Build: **nova-fox-e2e #152**
  - Parameters: TREE=builds/demo173, HARNESS=cdp_test3.mjs, PORT=9596
  - Result: **SUCCESS**
  - Duration: **351,769 ms**
  - Console E2E-SUMMARY: `E2E-SUMMARY: 265 passed, 0 failed`
  - FAIL lines in consoleText: none — **failure set empty**
  - Baseline comparison: baseline #151 failure set = {} (empty); this run's failure set = {} (empty). **No new failure names.** Identical counts (265/0 both).

## 4. CLEANUP (cleanup.out)

- `rm -rf ~/nf-repo/builds/demo173` after build #152 completed: confirmed removed.
- ~/nf-repo status after cleanup: 5 lines, exactly the pre-existing untracked entries (demo28/, demo74/, demo75/, demo76/, hub-verify-ee1080-readonly.sh); tracked changes: 0; no demo173 residue.
- Hub head state after cleanup: nf-repo HEAD `b3de164924ffb2a2ffdb7d52ae04f4f491a8bb38` (pre-existing, unchanged), origin/exo == ls-remote exo == `bba1e5648515553d92170dc7d25e570f029c284a` (unmoved).
- Build worktree ~/nf-build-ee1761 untouched: HEAD dc65ba3e7a759bc075a5ce98ba961e4d45a6f010, branch ee1761-prince-mesa-redesign, status clean, index.html sha unchanged; remote branch still at dc65ba3e….

## TEST VERDICT: GREEN

Unit green (2520 passed / 0 failed, exit 0, including all 15 new prince: pins) AND Jenkins nova-fox-e2e #152 SUCCESS (265 passed / 0 failed) with no new failure names vs baseline #151 (failure set empty in both). All hub-side verification checks held with no mismatches — hashes, size, NF_SHIP_EE counts, delta footprint, and exo state all match the build record exactly. The two carried build deviations (dormant ear-flick live trigger; builder-named PRINCE_COLD_REALMS) are named gaps, not test failures. Item is ready for the MERGE-READY stage (producer's next tick).
