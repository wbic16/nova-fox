# Nova Fox TEST — The Bouncer (NEW KIND `bouncer`, F-GAME-90 §4 item 4, monster stream) — demo177

EE at start: 1788 (tick window named in the brief)
EE at end: 1789
Item: The Bouncer, tree demo177, in hub worktree ~/nf-build-ee1783 (branch ee1783-bouncer @ commit 85e533267e42318ea61d6921a6ad9b4902ab02dd, parent/base = exo head 4d88d85d16e22a22ae87b9dd7cbbe72f46ff7f6c, the EE 1779 stamp head).
All execution hub-side on aletheia-core via fleet-ssh.sh + scp'd hub-*.sh scripts (this directory: verify.out, unit.out, materialize.out, trigger.out, poll.out, cleanup.out, runner.sh, hub-*.sh), following the test-ee1775-earflick pattern and the build-ee1783-bouncer record. No game/test code edited, no commit/push/merge, no staging/stamping, no awsbox/Gumroad/wiki, no direct e2e (Jenkins only).

## 1. VERIFY (verify.out) — all checks held, no mismatches

- Worktree ~/nf-build-ee1783, branch `ee1783-bouncer`, HEAD `85e533267e42318ea61d6921a6ad9b4902ab02dd` — matches expected. `git status --porcelain`: **0 lines** — worktree clean (demo177 committed, unlike the previous item's uncommitted state).
- Remote branch: `git ls-remote origin ee1783-bouncer` == `85e533267e42318ea61d6921a6ad9b4902ab02dd` == worktree HEAD.
- exo refs: origin/exo == ls-remote origin exo == `4d88d85d16e22a22ae87b9dd7cbbe72f46ff7f6c` — **has NOT moved**; still unmoved after cleanup.
- demo177 hashes (all match build-ee1783-bouncer/RESULT.md):
  - index.html sha256 `72ed2e47fccb8542bd508b893e1ca828556f024203818680cef765c625a2606d`
  - lite.html `46a02d40863973f7789783627d73c4fbcb130217e3e2bed6dae2eee7a0ee9c27`
  - world.js `744ce1ce1242ec7ec06e79f21557cd814e18cbe7d6367641a512f4c8172ad8b8`
  - game3.js `56a4887d10dcc8286fadf46be4fd376c72ab93d77add6210f0cc04bddaffd853`
  - test3.mjs `f9ba00b7891b9268c9e71417c39e3c05e13530057bb1cfd8626e4936d77945f3`
  - (also: build3.py `821e5fba367b539a2a24ece69df2b7ca42651ac8e1510154f78f0451abf1c537`, page3.html `d7174ac8a26d2889314fc6c8d7eba1bae90bdf0d3f91f809ba5baeb4ca4fe284`, _built_module3.mjs `2b9475894d9056768dd935198e08c8b53c4c46cd020fcbb6f274a0f9ede13790` — all match the build record / demo176 identity where applicable.)
- NF_SHIP_EE:1779 count: exactly 1 in index.html, exactly 1 in lite.html, exactly 1 in game3.js (and exactly 1 in _built_module3.mjs; only NF_SHIP_EE token present in each; inherited stamp, producer never stamped).
- REBASE-NEEDED: count **0** across all top-level *.md in ~/nf-repo.
- Delta footprint vs demo176 (same worktree, diff -rq excluding assets/): exactly world.js, game3.js, test3.mjs changed (source) plus regenerated built outputs index.html, lite.html, _built_module3.mjs differ; **build3.py and page3.html byte-identical** (cmp-verified). demo177/assets/1779 is the tree's own regenerated lite snapshot directory (demo176 carries assets/1768) — build output, as in prior ticks. Matches the briefed footprint exactly.
- Note (pre-existing, not this item): ~/nf-repo checked-out HEAD is `b3de164924ffb2a2ffdb7d52ae04f4f491a8bb38` (demo130 era); its status before materialize was 5 pre-existing untracked entries (builds/demo28/, demo74/, demo75/, demo76/, hub-verify-ee1080-readonly.sh). demo177 was absent there before materialize, as expected.

## 2. UNIT (unit.out) — independently re-run

- Command: `cd ~/nf-build-ee1783/builds/demo177 && node test3.mjs` (hub-side, detached nohup with exit captured)
- Exit code: **0**
- Result: **2572 passed, 0 failed** — exactly matches the expected count and the builder's own check (2525 demo176 baseline + 47 new bouncer checks).
- bouncer pins: **47** `ok bouncer:` checks counted in the run, 0 bouncer failures — covering kind tables [6,18] Crouched/Sprung/Loose + actions lunge/spit/guard + base 5; 17-kind cast with all 16 existing kinds' tables unchanged; hp 2; accel default; no-visible-branch and spit-range source pins; rise hash determinism + 1-in-4 rate; chain ordering after flickerRises (source + live); effective 1/5 rate; live seeding in Nova only (none in Logos/Ashfall); cap counting; hunter/solitary (both directions + pack memory); guard glance; first action lunge; morph Loose at 18; spit at 11 not 12; phase-0 visibility; carriable + native unrewritten; scar-only on death + carried scar naming Nova Prime; measures 350/47/1.02/180; cycle wrap; arc hang span; mesh-only source pin; landing without compression; stripe count constant + spacing ×1.02^n; spring at landing−180 exactly once per bounce; sync/mesh/intro/sound source pins.
- (The unit.out "FAIL lines" grep matched only the word "failure" inside passing check names, e.g. "a named parse failure" — the suite summary is 0 failed.)

## 3. JENKINS E2E (materialize.out, trigger.out, poll.out)

- Materialize: `cp -a ~/nf-build-ee1783/builds/demo177 ~/nf-repo/builds/demo177` (did not pre-exist; no abort). Copy index.html sha256 matches source: `72ed2e47fccb8542bd508b893e1ca828556f024203818680cef765c625a2606d` (SHA_MATCH). In ~/nf-repo, demo177 showed only as untracked `?? builds/demo177/` (status total 6 lines during materialize).
- Trigger: REST POST to http://100.88.154.1:8080/job/nova-fox-e2e/buildWithParameters, token read hub-side from builders_api_token in /root/ldap-credentials.txt (length 34, value never recorded). Triggered immediately, no quiet-window wait.
  - HTTP: 201
  - Queue URL: http://100.88.154.1:8080/queue/item/849/
  - Queue ID: **849**
  - Port: **9596** (first free in 9596..9615)
  - Job state before trigger (from Jenkins itself): lastBuild 155, lastCompletedBuild 155, nextBuildNumber 156 — no builds later than #155 existed, so #155 is both the latest and the lineage baseline.
  - **Baseline verified from Jenkins:** #155 SUCCESS, duration 366,784 ms, params TREE=builds/demo176, HARNESS=cdp_test3.mjs, PORT=9596, console `E2E-SUMMARY: 265 passed, 0 failed`, **failure set empty**.
- Build: **nova-fox-e2e #156**
  - Parameters: TREE=builds/demo177, HARNESS=cdp_test3.mjs, PORT=9596
  - Result: **SUCCESS**
  - Duration: **366,762 ms**
  - Console E2E-SUMMARY: `E2E-SUMMARY: 265 passed, 0 failed`
  - FAIL lines in consoleText: none — **failure set empty**
  - Baseline comparison: baseline #155 failure set = {} (empty); this run's failure set = {} (empty). **No new failure names.** Identical counts (265/0 both).

## 4. CLEANUP (cleanup.out)

- `rm -rf ~/nf-repo/builds/demo177` after build #156 completed: confirmed removed.
- ~/nf-repo status after cleanup: 5 lines, exactly the pre-existing untracked entries (demo28/, demo74/, demo75/, demo76/, hub-verify-ee1080-readonly.sh); tracked changes: 0; no demo177 residue.
- Hub head state after cleanup: nf-repo HEAD `b3de164924ffb2a2ffdb7d52ae04f4f491a8bb38` (pre-existing, unchanged), origin/exo == ls-remote exo == `4d88d85d16e22a22ae87b9dd7cbbe72f46ff7f6c` (unmoved).
- Build worktree ~/nf-build-ee1783 untouched: HEAD 85e533267e42318ea61d6921a6ad9b4902ab02dd, branch ee1783-bouncer, status 0 lines (clean), demo177 hashes unchanged (index/lite/world/game3/test3 re-verified in cleanup.out); ls-remote ee1783-bouncer still at 85e5332.

## TEST VERDICT: GREEN
