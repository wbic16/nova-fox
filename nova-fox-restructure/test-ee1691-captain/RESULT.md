# Nova Fox TEST — The Captain (guardian redesign, F-GAME-90 slice 2, monster stream) — demo159

EE at start: ~1691-1692 (per brief)
EE at end: 1693
Item: The Captain, tree demo159, built in ~/nf-build-ee1690 (branch ee1690-captain).
All execution hub-side on aletheia-core via fleet-ssh.sh + scp'd hub-*.sh scripts (this directory: verify.out, unit.out, materialize.out, trigger.out, poll.out, cleanup.out, runner.sh, hub-*.sh), following the test-ee1680-variants pattern exactly. No game code edited, no commit/push, no staging/stamping, no awsbox/Gumroad/wiki, no direct e2e.

## 1. VERIFY (verify.out) — all checks held, no mismatches
- Worktree ~/nf-build-ee1690, branch `ee1690-captain`, HEAD `7a64ec35f50cedcd3a82d8d19df133babc748cfa` (matches expected exo head, EE 1685 stamp head).
- `git status --porcelain`: only `?? builds/demo159/` (uncommitted, no push).
- demo159/index.html sha256: `12bc44fe20cec0647004eccd0905191619b2ef1c3be700dba4a751fd3aabf594` (matches expected). Also: lite.html `cb9071205b41b9a83db2439fd7f0176625da7eab3d7b36d57fe30c24430b0f9d`, _built_module3.mjs `3094e22b1480bd7a6d3d5a34ac8a1d7097f4a5667a712ab2b126cced7ed7722a`, world.js `019ceaba9562a20b606d0afcb04dd7ab9a0fece2654b49d38d6fe5a277d993ad`, game3.js `37612e46d085ff487fb766b2e00d75348cd3e5c384ee055a4a51f9d462aba4c8`, test3.mjs `7a0baca4791a23b1eda732623ee58813e717145dac4315459ea5186678740e93` — all match build-ee1690/RESULT.md.
- NF_SHIP_EE:1685 count: exactly 1 in index.html, exactly 1 in lite.html, exactly 1 in game3.js (only NF_SHIP_EE token present in each; never stamped by producer).
- REBASE-NEEDED: grep of top-level *.md in ~/nf-repo — count 0, no files matched (expected 0).
- exo refs: origin/exo == ls-remote origin exo == `7a64ec35f50cedcd3a82d8d19df133babc748cfa`.
- Delta footprint vs demo158 (~/nf-ship-ee1685/builds/demo158, diff -rq excluding assets/1685 snapshot): exactly world.js, game3.js, test3.mjs changed plus regenerated built outputs index.html, _built_module3.mjs, lite.html differ; build3.py and page3.html byte-identical (cmp-verified). Matches expected footprint.
- Note (pre-existing, not this item, same as EE 1680): ~/nf-repo checked-out HEAD is `b3de164924ffb2a2ffdb7d52ae04f4f491a8bb38`, not the exo head; its tracked status was clean with 5 pre-existing untracked entries (builds/demo28/, demo74/, demo75/, demo76/, hub-verify-ee1080-readonly.sh). demo159 was absent there before materialize, as expected.

## 2. UNIT (unit.out) — independently re-run
- Command: `cd ~/nf-build-ee1690/builds/demo159 && node test3.mjs`
- Exit code: 0
- Result: **2413 passed, 0 failed** — exactly matches builder's own check (2413/0).
- captain: pins present: 26 `ok captain:` checks counted in output (captain_ok_count: 26), covering limp, head scale, never-blink, head-lag, still phase, grip, face, mouth, held note, peg-late, roar, shipped fight stands, mesh care, syncCaptain and sfx.

## 3. JENKINS E2E (materialize.out, trigger.out, poll.out)
- Materialize: `cp -a ~/nf-build-ee1690/builds/demo159 ~/nf-repo/builds/demo159` (did not pre-exist; no abort). Copy index.html sha256 matches source: `12bc44fe20cec0647004eccd0905191619b2ef1c3be700dba4a751fd3aabf594` (SHA_MATCH). In ~/nf-repo, demo159 showed only as untracked `?? builds/demo159/` (status total 6 lines during materialize).
- Trigger: REST POST to http://100.88.154.1:8080/job/nova-fox-e2e/buildWithParameters, token read hub-side from builders_api_token in /root/ldap-credentials.txt (length 34, value never recorded), following test-ee1680 pattern.
  - HTTP: 201
  - Queue URL: http://100.88.154.1:8080/queue/item/811/
  - Queue ID: 811
  - Port: 9596 (first free in 9596..9615)
  - Job lastBuild before trigger: 136
- Build: **nova-fox-e2e #137**
  - Parameters: TREE=builds/demo159, HARNESS=cdp_test3.mjs, PORT=9596
  - Result: **SUCCESS**
  - Duration: 321787 ms
  - Console E2E-SUMMARY: `E2E-SUMMARY: 265 passed, 0 failed`
  - FAIL lines in consoleText: none — **failure set empty**
  - Baseline comparison: Jenkins #136 was 265 passed / 0 failed, failure set empty — identical counts, **no new failure names**.

## 4. CLEANUP (cleanup.out)
- `rm -rf ~/nf-repo/builds/demo159` after build #137 completed: confirmed removed.
- ~/nf-repo status after cleanup: 5 lines, exactly the pre-existing untracked entries (demo28/, demo74/, demo75/, demo76/, hub-verify-ee1080-readonly.sh); tracked changes: 0; no demo159 residue.
- Hub head state after cleanup: nf-repo HEAD `b3de164924ffb2a2ffdb7d52ae04f4f491a8bb38` (pre-existing, unchanged), origin/exo == ls-remote exo == `7a64ec35f50cedcd3a82d8d19df133babc748cfa` (unmoved).
- Build worktree ~/nf-build-ee1690 untouched: HEAD 7a64ec3..., branch ee1690-captain, status only `?? builds/demo159/`, index.html sha unchanged.

## TEST VERDICT: GREEN
Unit green (2413 passed / 0 failed, exit 0, including 26 captain: pins) AND Jenkins nova-fox-e2e #137 SUCCESS (265 passed / 0 failed) with no new failure names vs baseline #136 (failure set empty in both). No mismatches in verification.
