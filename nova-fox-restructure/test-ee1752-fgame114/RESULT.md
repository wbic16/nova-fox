# Nova Fox TEST — F-GAME-114 "the guardian never enters the wall" (engine stream) — demo171

EE at start: 1752
EE at end: 1754
Item: F-GAME-114, tree demo171, built in ~/nf-build-ee1747 (branch ee1747-fgame114-guardian-wall @ 0689864350cb77e0b8b53c953e97fcb8379b0c10).
All execution hub-side on aletheia-core via fleet-ssh.sh + scp'd hub-*.sh scripts (this directory: verify.out, unit.out, materialize.out, trigger.out, poll.out, cleanup.out, runner.sh, hub-*.sh), following the test-ee1739-longears pattern. No game/test code edited, no commit/push/merge, no staging/stamping, no awsbox/Gumroad/wiki, no direct e2e (Jenkins only). One hatch service restart interrupted the first poll call; the poll was re-run (idempotent, build number read from hub state) and completed — recorded here, not absorbed.

## 1. VERIFY (verify.out) — all checks held except one size mismatch (hash matches)

- Worktree ~/nf-build-ee1747, branch `ee1747-fgame114-guardian-wall`, HEAD `0689864350cb77e0b8b53c953e97fcb8379b0c10` — matches expected. `git status --porcelain`: clean (feature committed, as built).
- Remote branch: `ls-remote origin ee1747-fgame114-guardian-wall` == `0689864350cb77e0b8b53c953e97fcb8379b0c10` — pushed, matches.
- exo refs: origin/exo == ls-remote origin exo == `bc23c7f4084f6b8337b18ef0a492a20492f23f92` (EE 1743 stamp head) — **has NOT moved**; still unmoved after cleanup.
- demo171 hashes (all match build-ee1747-fgame114/RESULT.md):
  - index.html sha256 `a7aacda78466a25ef57e7f3ddd18efb3f393d9ac82effbcc89cb667880134fba` — matches expected.
  - world.js `9a56c614944a0773bb0a038be1add64b0701bc4e32248c6772d7723502c8fbf9`, test3.mjs `147405837dda7c76cc9e37a44d84f29c985ae231de31e45d34e0d13fc50d2d7d`, lite.html `b73df7b23c342bf1630a7ef70d864cacfdef99067776d5d7427b0502335f9e09`, _built_module3.mjs `0271ec1a4c8dcf47c3a9ebbaeee4b0b00f54d2f85249a9a1f46720349cea3bcc`, game3.js `af5d5749678aec89f8f644b1203f85dfd38a2f818cd8556c0132304c4f02518d`, build3.py `821e5fba367b539a2a24ece69df2b7ca42651ac8e1510154f78f0451abf1c537`, page3.html `8be22b283a3acffa266b4895b980903d982bf15209362afd07da29f12f4c5a7f` — all match.
- **MISMATCH (size only):** index.html actual size on hub is **6,646,212 B**, not the 6,641,655 B stated in build-ee1747-fgame114/RESULT.md (difference 4,557 B). The sha256 matches exactly, so the content is the builder's content; the size figure in the build record is wrong, not the tree. (Same record-keeping pattern as the EE 1739 TEST.)
- NF_SHIP_EE:1743 count: exactly 1 in index.html, exactly 1 in lite.html (only NF_SHIP_EE token present in each; inherited stamp, producer never stamped).
- REBASE-NEEDED: count **0** across all top-level *.md in ~/nf-repo (also 0 in ~/nf-build-ee1747 and ~/nf-ship-ee1743).
- Delta footprint vs demo170 (~/nf-ship-ee1743/builds/demo170, diff -rq excluding assets/): exactly world.js and test3.mjs changed (source) plus regenerated built outputs index.html, lite.html, _built_module3.mjs differ; **build3.py, page3.html and game3.js byte-identical** (cmp-verified). Inside assets/1743, the 3 regenerated snapshot files differ (manifest.json, nova-fox.phext, nova-fox.phext.gz) — the tree's own build output, as in prior ticks. Matches the briefed footprint exactly.
- Note (pre-existing, not this item): ~/nf-repo checked-out HEAD is `b3de164924ffb2a2ffdb7d52ae04f4f491a8bb38` (demo130 era); its status before materialize was 5 pre-existing untracked entries (builds/demo28/, demo74/, demo75/, demo76/, hub-verify-ee1080-readonly.sh). demo171 was absent there before materialize, as expected.

## 2. UNIT (unit.out) — independently re-run

- Command: `cd ~/nf-build-ee1747/builds/demo171 && node test3.mjs` (hub-side, detached nohup with exit captured)
- Exit code: **0**
- Result: **2505 passed, 0 failed** — exactly matches the builder's own check (2505/0).
- fgame114 pins: **19** `ok fgame114:` checks counted in the run, 0 fgame114 failures — the half-extent constant pin plus, per phase (hp 30/20/10 → phases 1/2/3): _monsterPassable refusal/admission, stalk-pursuit body-clear, strike-recoil-carried body-clear, rush never tunnels/enters, settle-carried body-clear, and the open-floor slam-reach regression.

## 3. JENKINS E2E (materialize.out, trigger.out, poll.out)

- Materialize: `cp -a ~/nf-build-ee1747/builds/demo171 ~/nf-repo/builds/demo171` (did not pre-exist; no abort). Copy index.html sha256 matches source: `a7aacda78466a25ef57e7f3ddd18efb3f393d9ac82effbcc89cb667880134fba` (SHA_MATCH). In ~/nf-repo, demo171 showed only as untracked `?? builds/demo171/` (status total 6 lines during materialize).
- Trigger: REST POST to http://100.88.154.1:8080/job/nova-fox-e2e/buildWithParameters, token read hub-side from builders_api_token in /root/ldap-credentials.txt (length 34, value never recorded). Triggered immediately, no quiet-window wait.
  - HTTP: 201
  - Queue URL: http://100.88.154.1:8080/queue/item/837/
  - Queue ID: **837**
  - Port: **9596** (first free in 9596..9615)
  - Job state before trigger (from Jenkins itself): lastBuild 149, lastCompletedBuild 149, nextBuildNumber 150.
  - **Baseline verified from Jenkins:** #149 SUCCESS, duration 366,760 ms, params TREE=builds/demo170, HARNESS=cdp_test3.mjs, PORT=9596, console `E2E-SUMMARY: 265 passed, 0 failed`, **failure set empty**. This is the most recent prior SUCCESS and matches the briefed EE 1743 consumer baseline exactly.
- Build: **nova-fox-e2e #150**
  - Parameters: TREE=builds/demo171, HARNESS=cdp_test3.mjs, PORT=9596
  - Result: **SUCCESS**
  - Duration: **366,768 ms**
  - Console E2E-SUMMARY: `E2E-SUMMARY: 265 passed, 0 failed`
  - FAIL lines in consoleText: none — **failure set empty**
  - Baseline comparison: baseline #149 failure set = {} (empty); this run's failure set = {} (empty). **No new failure names.** Identical counts (265/0 both).

## 4. CLEANUP (cleanup.out)

- `rm -rf ~/nf-repo/builds/demo171` after build #150 completed: confirmed removed.
- ~/nf-repo status after cleanup: 5 lines, exactly the pre-existing untracked entries (demo28/, demo74/, demo75/, demo76/, hub-verify-ee1080-readonly.sh); tracked changes: 0; no demo171 residue.
- Hub head state after cleanup: nf-repo HEAD `b3de164924ffb2a2ffdb7d52ae04f4f491a8bb38` (pre-existing, unchanged), origin/exo == ls-remote exo == `bc23c7f4084f6b8337b18ef0a492a20492f23f92` (unmoved).
- Build worktree ~/nf-build-ee1747 untouched: HEAD 0689864350cb77e0b8b53c953e97fcb8379b0c10, branch ee1747-fgame114-guardian-wall, status clean, index.html sha unchanged; remote branch still at 06898643….

## TEST VERDICT: GREEN

Unit green (2505 passed / 0 failed, exit 0, including all 19 new fgame114 pins) AND Jenkins nova-fox-e2e #150 SUCCESS (265 passed / 0 failed) with no new failure names vs baseline #149 (failure set empty in both). One recorded mismatch: the build record's index.html size (6,641,655 B) does not match the hub-measured size (6,646,212 B) even though the sha256 matches exactly — a record-keeping error in the size figure, not a content divergence. Item is ready for the MERGE-READY stage (producer's next tick).
