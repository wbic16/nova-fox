# Nova Fox TEST — F-GAME-120 "a standing rift crosses from its own cell's ground" (engine stream) — demo165

EE at start: 1723
EE at end: 1724
Item: F-GAME-120, tree demo165, built in ~/nf-build-ee1721 (branch ee1721-fgame120).
All execution hub-side on aletheia-core via fleet-ssh.sh + scp'd hub-*.sh scripts (this directory: verify.out, unit.out, materialize.out, trigger.out, poll.out, cleanup.out, runner.sh, hub-*.sh), following the test-ee1712-honeybear pattern. No game code edited, no commit/push, no staging/stamping, no awsbox/Gumroad/wiki, no direct e2e (Jenkins only).

## 1. VERIFY (verify.out) — all checks held, no mismatches
- Worktree ~/nf-build-ee1721, branch `ee1721-fgame120`, HEAD `a3457289e092ec2af9f1935e0d7ea0e0c58fe026` (matches expected exo head, EE 1717 stamp head).
- `git status --porcelain`: only `?? builds/demo165/` (uncommitted, no push).
- demo165/index.html sha256: `29f16144ae970a6403504a336080c529a60534785a991e8887d60d6101c46cc2`, size 6,620,842 B (both match expected). Also: lite.html `70d8c5026672abba291b682a040887526c59fba2fffd95402ba57ae595cb841a`, _built_module3.mjs `befca572fb5f90c1de84002493d905cf115ac58b404530017bef028fa69dd304`, world.js `a92e1c6eed89cd00ea1831fe65167258317dd2db10a0090a21a2a7e27de72ebf`, game3.js `f6e4ee10f5d17a17cb9c6dd6a7930f43a5a768b7b365a4fcb69d9cb88e4f4e23`, test3.mjs `42e5dcfdffab4fe117ce9b7b54d324ea06702a993b778afe21e18797552b9275` — all match build-ee1721-fgame120/RESULT.md.
- NF_SHIP_EE:1717 count: exactly 1 in index.html, exactly 1 in lite.html, exactly 1 in game3.js (only NF_SHIP_EE token present in each; never stamped by producer).
- REBASE-NEEDED: count 0 in top-level *.md of ~/nf-repo, ~/nf-ship-ee1717, ~/nf-consumer-ee1715, and ~/nf-build-ee1721 — no files matched in any clone.
- exo refs: origin/exo == ls-remote origin exo == `a3457289e092ec2af9f1935e0d7ea0e0c58fe026`.
- Delta footprint vs demo164 (~/nf-ship-ee1717/builds/demo164, diff -rq excluding assets/1717 snapshot): exactly game3.js, world.js, test3.mjs changed plus regenerated built outputs index.html, _built_module3.mjs, lite.html differ; build3.py and page3.html byte-identical (cmp-verified). Inside assets/1717, the 3 regenerated snapshot files differ (manifest.json, nova-fox.phext, nova-fox.phext.gz) — the tree's own build output, as briefed. Matches expected footprint.
- Note (pre-existing, not this item): ~/nf-repo checked-out HEAD is `b3de164924ffb2a2ffdb7d52ae04f4f491a8bb38` (demo130 era), not the exo head; its tracked status was clean with 5 pre-existing untracked entries (builds/demo28/, demo74/, demo75/, demo76/, hub-verify-ee1080-readonly.sh). demo165 was absent there before materialize, as expected.

## 2. UNIT (unit.out) — independently re-run
- Command: `cd ~/nf-build-ee1721/builds/demo165 && node test3.mjs` (hub-side, detached nohup with exit captured)
- Exit code: 0
- Result: **2457 passed, 0 failed** — exactly matches builder's own check (2457/0).
- F-GAME-120: pins present: 16 `ok F-GAME-120:` checks counted in output (fgame120_ok_count: 16), covering fixture ground numbers, edited-ground read, standFeetY planting from groundHeightAt, inverted branch first, Hall override ordering, 2.4 entry gate untouched, diagonal-approach completion, bore-frame-alone abort at 4.5 blocks, bore-axis counterpoint cross, back-out abort, sideways-out-of-both-frames abort, axis-aligned frame/verdict identity, axis-aligned cross at TUNNEL_LEN − 3, transitStep two-frame composition, and beginTransit approach capture.

## 3. JENKINS E2E (materialize.out, trigger.out, poll.out)
- Materialize: `cp -a ~/nf-build-ee1721/builds/demo165 ~/nf-repo/builds/demo165` (did not pre-exist; no abort). Copy index.html sha256 matches source: `29f16144ae970a6403504a336080c529a60534785a991e8887d60d6101c46cc2` (SHA_MATCH). In ~/nf-repo, demo165 showed only as untracked `?? builds/demo165/` (status total 6 lines during materialize).
- Trigger: REST POST to http://100.88.154.1:8080/job/nova-fox-e2e/buildWithParameters, token read hub-side from builders_api_token in /root/ldap-credentials.txt (length 34, value never recorded), following the test-ee1712 pattern. Triggered immediately, no quiet-window wait.
  - HTTP: 201
  - Queue URL: http://100.88.154.1:8080/queue/item/827/
  - Queue ID: 827
  - Port: 9596 (first free in 9596..9615)
  - Job lastBuild before trigger: 144 — verified baseline: #144 SUCCESS, duration 351,777 ms, console `E2E-SUMMARY: 265 passed, 0 failed`, failure set empty. Matches the briefed expectation exactly.
- Build: **nova-fox-e2e #145**
  - Parameters: TREE=builds/demo165, HARNESS=cdp_test3.mjs, PORT=9596
  - Result: **SUCCESS**
  - Duration: 366759 ms
  - Console E2E-SUMMARY: `E2E-SUMMARY: 265 passed, 0 failed`
  - FAIL lines in consoleText: none — **failure set empty**
  - Baseline comparison: Jenkins #144 was 265 passed / 0 failed, failure set empty — identical counts, **no new failure names**.

## 4. CLEANUP (cleanup.out)
- `rm -rf ~/nf-repo/builds/demo165` after build #145 completed: confirmed removed.
- ~/nf-repo status after cleanup: 5 lines, exactly the pre-existing untracked entries (demo28/, demo74/, demo75/, demo76/, hub-verify-ee1080-readonly.sh); tracked changes: 0; no demo165 residue.
- Hub head state after cleanup: nf-repo HEAD `b3de164924ffb2a2ffdb7d52ae04f4f491a8bb38` (pre-existing, unchanged), origin/exo == ls-remote exo == `a3457289e092ec2af9f1935e0d7ea0e0c58fe026` (unmoved).
- Build worktree ~/nf-build-ee1721 untouched: HEAD a3457289..., branch ee1721-fgame120, status only `?? builds/demo165/`, index.html sha unchanged.

## TEST VERDICT: GREEN
Unit green (2457 passed / 0 failed, exit 0, including 16 F-GAME-120: pins) AND Jenkins nova-fox-e2e #145 SUCCESS (265 passed / 0 failed) with no new failure names vs baseline #144 (failure set empty in both). No mismatches in verification. Item is ready for the MERGE-READY stage (producer's next tick).
