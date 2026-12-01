# Nova Fox TEST — The Long-Ears (Pillar redesign, F-GAME-90 slice 4, monster stream) — demo169

EE at start: 1739
EE at end: 1740
Item: The Long-Ears, tree demo169, built in ~/nf-build-ee1736 (branch ee1736-longears).
All execution hub-side on aletheia-core via fleet-ssh.sh + scp'd hub-*.sh scripts (this directory: verify.out, unit.out, materialize.out, trigger.out, poll.out, cleanup.out, runner.sh, hub-*.sh), following the test-ee1723-fgame120 pattern. No game code edited, no commit/push, no staging/stamping, no awsbox/Gumroad/wiki, no direct e2e (Jenkins only).

## 1. VERIFY (verify.out) — all checks held except one size mismatch (hash matches)
- Worktree ~/nf-build-ee1736, branch `ee1736-longears`, HEAD `5c3baaac84bbd869dff27b20bd44b2e0b9c69062` (matches expected exo head, EE 1734 stamp head).
- `git status --porcelain`: only `?? builds/demo169/` (uncommitted, no push).
- demo169/index.html sha256: `881b97575fbb174396cffc3077fc619b5dfbede3ef8439b5e285974988fec870` — matches expected and build-ee1736-longears/RESULT.md. Also: _built_module3.mjs `7b06115bdc4d0112e3377c98a0811f638380ab5690e8ef50dd872a90702b3f1c`, lite.html `a9ff004a53dbbf72f09024b4f598cdd65eebcb0638605e1347c9d5a538e555a1`, world.js `eb573584c5a81c676b253ab47787c1ae67a8b9d7f0f3599a2f8fd2e6f673a9a9`, game3.js `754a00e503c262568d432911c3a5102c7e768c5c3ec4becf68cff507b64c584e`, test3.mjs `b7a404c836cbbe94c488aa7da6c24433c8936ba0f5122404aae88d007e19ebab` — all match build-ee1736-longears/RESULT.md.
- **MISMATCH (size only):** index.html actual size on hub is **6,641,634 B**, not the briefed / build-RESULT-stated 6,637,097 B (difference 4,537 B). The sha256 matches exactly, so the content is the builder's content; the size figure in the brief/build record is wrong, not the tree.
- NF_SHIP_EE:1734 count: exactly 1 in index.html, exactly 1 in lite.html, exactly 1 in game3.js (only NF_SHIP_EE token present in each; never stamped by producer).
- REBASE-NEEDED: count 0 in top-level *.md of ~/nf-repo (also 0 in ~/nf-ship-ee1734, ~/nf-consumer-ee1715, and ~/nf-build-ee1736 — no files matched in any clone).
- exo refs: origin/exo == ls-remote origin exo == `5c3baaac84bbd869dff27b20bd44b2e0b9c69062`.
- Delta footprint vs demo168 (~/nf-ship-ee1734/builds/demo168, diff -rq excluding assets/1734 snapshot): exactly world.js, game3.js, test3.mjs changed plus regenerated built outputs index.html, _built_module3.mjs, lite.html differ; build3.py and page3.html byte-identical (cmp-verified). Inside assets/1734, the 3 regenerated snapshot files differ (manifest.json, nova-fox.phext, nova-fox.phext.gz) — the tree's own build output, as briefed. Matches expected footprint.
- Note (pre-existing, not this item): ~/nf-repo checked-out HEAD is `b3de164924ffb2a2ffdb7d52ae04f4f491a8bb38` (demo130 era), not the exo head; its tracked status was clean with 5 pre-existing untracked entries (builds/demo28/, demo74/, demo75/, demo76/, hub-verify-ee1080-readonly.sh). demo169 was absent there before materialize, as expected.

## 2. UNIT (unit.out) — independently re-run
- Command: `cd ~/nf-build-ee1736/builds/demo169 && node test3.mjs` (hub-side, detached nohup with exit captured)
- Exit code: 0
- Result: **2486 passed, 0 failed** — exactly matches builder's own check (2486/0).
- longears: pins present: 25 `ok longears:` checks counted in output (longears_ok_count: 25), covering ear lags 0.3 s / 0.9 s distinct, ear target discipline (one fox / one behind), behind-point math, lagged-yaw reads, binary accel 0-or-ceiling, stride desired at ceiling, one-stride / six-still-ticks / one-more-stride sequence, spent stride sets rest, final approach lands ON target, hunt path NOT gated, body pillar-still, gate wiring, eye-close directions, blink shape, face opacity, mesh (ear columns, white face, vertical ovals, seam), lid construction, ear sync, tick discipline (range 6, exactly two offsets), sfx/sync firing, charm-motion exemption, fight tables untouched incl. no MONSTER_ACCEL.pillar entry, spawned pillar kind/hp, measures-not-reused, intro-card THE LONG-EARS.

## 3. JENKINS E2E (materialize.out, trigger.out, poll.out)
- Materialize: `cp -a ~/nf-build-ee1736/builds/demo169 ~/nf-repo/builds/demo169` (did not pre-exist; no abort). Copy index.html sha256 matches source: `881b97575fbb174396cffc3077fc619b5dfbede3ef8439b5e285974988fec870` (SHA_MATCH). In ~/nf-repo, demo169 showed only as untracked `?? builds/demo169/` (status total 6 lines during materialize).
- Trigger: REST POST to http://100.88.154.1:8080/job/nova-fox-e2e/buildWithParameters, token read hub-side from builders_api_token in /root/ldap-credentials.txt (length 34, value never recorded), following the test-ee1723 pattern. Triggered immediately, no quiet-window wait.
  - HTTP: 201
  - Queue URL: http://100.88.154.1:8080/queue/item/833/
  - Queue ID: 833
  - Port: 9596 (first free in 9596..9615)
  - Job lastBuild before trigger: 147 — verified baseline: #147 SUCCESS, duration 366,782 ms, console `E2E-SUMMARY: 265 passed, 0 failed`, failure set empty. Matches the briefed expectation exactly.
- Build: **nova-fox-e2e #148**
  - Parameters: TREE=builds/demo169, HARNESS=cdp_test3.mjs, PORT=9596
  - Result: **SUCCESS**
  - Duration: 366759 ms
  - Console E2E-SUMMARY: `E2E-SUMMARY: 265 passed, 0 failed`
  - FAIL lines in consoleText: none — **failure set empty**
  - Baseline comparison: Jenkins #147 was 265 passed / 0 failed, failure set empty — identical counts, **no new failure names**.

## 4. CLEANUP (cleanup.out)
- `rm -rf ~/nf-repo/builds/demo169` after build #148 completed: confirmed removed.
- ~/nf-repo status after cleanup: 5 lines, exactly the pre-existing untracked entries (demo28/, demo74/, demo75/, demo76/, hub-verify-ee1080-readonly.sh); tracked changes: 0; no demo169 residue.
- Hub head state after cleanup: nf-repo HEAD `b3de164924ffb2a2ffdb7d52ae04f4f491a8bb38` (pre-existing, unchanged), origin/exo == ls-remote exo == `5c3baaac84bbd869dff27b20bd44b2e0b9c69062` (unmoved).
- Build worktree ~/nf-build-ee1736 untouched: HEAD 5c3baaa..., branch ee1736-longears, status only `?? builds/demo169/`, index.html sha unchanged.

## TEST VERDICT: GREEN
Unit green (2486 passed / 0 failed, exit 0, including 25 longears: pins) AND Jenkins nova-fox-e2e #148 SUCCESS (265 passed / 0 failed) with no new failure names vs baseline #147 (failure set empty in both). One recorded mismatch: the briefed index.html size (6,637,097 B) does not match the hub-measured size (6,641,634 B) even though the sha256 matches exactly — a record-keeping error in the size figure, not a content divergence. Item is ready for the MERGE-READY stage (producer's next tick).
