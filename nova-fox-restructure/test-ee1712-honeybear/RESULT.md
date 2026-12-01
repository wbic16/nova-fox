# Nova Fox TEST — The Honeybear (glimmer redesign, F-GAME-90 slice 3, monster stream) — demo163

EE at start: ~1712 (per brief)
EE at end: 1714
Item: The Honeybear, tree demo163, built in ~/nf-build-ee1710 (branch ee1710-honeybear).
All execution hub-side on aletheia-core via fleet-ssh.sh + scp'd hub-*.sh scripts (this directory: verify.out, unit.out, materialize.out, trigger.out, poll.out, cleanup.out, check.out, runner.sh, hub-*.sh), following the test-ee1691-captain pattern. No game code edited, no commit/push, no staging/stamping, no awsbox/Gumroad/wiki, no direct e2e.

## 1. VERIFY (verify.out) — all checks held, no mismatches
- Worktree ~/nf-build-ee1710, branch `ee1710-honeybear`, HEAD `9df44ecd720a8c34889b5d2a40f099b89de9aa13` (matches expected exo head, EE 1705 stamp head).
- `git status --porcelain`: only `?? builds/demo163/` (uncommitted, no push).
- demo163/index.html sha256: `02961bcd33c23438f9db88f67295c5cd4eeffc6aa41116e0daf344896c713ffd`, size 6,618,076 B (both match expected). Also: lite.html `329af0fe91ce82fecfbf2dad899777a13d5c55ac3d632e10d8240cbd25ceef41`, _built_module3.mjs `3d49f30540cee25b2496bc9ccd296a717f4ac217d2090980f0b041533e556975`, world.js `6449875c37a8cb0dc549e8b8b6e02812fc9880e5dbab983e80479583629f274d`, game3.js `765642e64b58f2d77c149e3dbea45cef75492d21c8c987f713ca803bdc38f5f0`, test3.mjs `5c4010c731c99d2f895aca2b9deb0e414895f5ae2648a08f70c858971d43e39b` — all match build-ee1710/RESULT.md.
- NF_SHIP_EE:1705 count: exactly 1 in index.html, exactly 1 in lite.html, exactly 1 in game3.js (only NF_SHIP_EE token present in each; never stamped by producer).
- REBASE-NEEDED: grep of top-level *.md in ~/nf-repo — count 0, no files matched (expected 0).
- exo refs: origin/exo == ls-remote origin exo == `9df44ecd720a8c34889b5d2a40f099b89de9aa13`.
- Delta footprint vs demo162 (~/nf-ship-ee1705/builds/demo162, diff -rq excluding assets/1705 snapshot): exactly world.js, game3.js, test3.mjs changed plus regenerated built outputs index.html, _built_module3.mjs, lite.html differ; build3.py and page3.html byte-identical (cmp-verified). Matches expected footprint.
- Note (pre-existing, not this item, same as EE 1691): ~/nf-repo checked-out HEAD is `b3de164924ffb2a2ffdb7d52ae04f4f491a8bb38`, not the exo head; its tracked status was clean with 5 pre-existing untracked entries (builds/demo28/, demo74/, demo75/, demo76/, hub-verify-ee1080-readonly.sh). demo163 was absent there before materialize, as expected.
- Execution note: the first unit SSH session dropped (broken pipe) after the hub-side run had in fact completed; the unit re-run was therefore executed detached on the hub (nohup, exit code captured to a file) so the evidence carries a recorded exit code — see §2. Hub host-key was re-accepted once after the disconnect (known-hosts repair, per TOOLS.md).

## 2. UNIT (unit.out) — independently re-run
- Command: `cd ~/nf-build-ee1710/builds/demo163 && node test3.mjs` (hub-side, detached nohup with exit captured)
- Exit code: 0
- Result: **2441 passed, 0 failed** — exactly matches builder's own check (2441/0).
- honeybear: pins present: 28 `ok honeybear:` checks counted in output (honeybear_ok_count: 28), covering head scale, tilt, hitch, step ledger, honey accel/decel, hunt-not-honeyed, solid head, gaze, hum rest, breath, fight tables, mesh, stitch-vs-dot eyes, belly seam, paw pads, unclothed, syncHoneybear and sfx.

## 3. JENKINS E2E (materialize.out, trigger.out, poll.out)
- Materialize: `cp -a ~/nf-build-ee1710/builds/demo163 ~/nf-repo/builds/demo163` (did not pre-exist; no abort). Copy index.html sha256 matches source: `02961bcd33c23438f9db88f67295c5cd4eeffc6aa41116e0daf344896c713ffd` (SHA_MATCH). In ~/nf-repo, demo163 showed only as untracked `?? builds/demo163/` (status total 6 lines during materialize).
- Trigger: REST POST to http://100.88.154.1:8080/job/nova-fox-e2e/buildWithParameters, token read hub-side from builders_api_token in /root/ldap-credentials.txt (length 34, value never recorded), following test-ee1691 pattern.
  - HTTP: 201
  - Queue URL: http://100.88.154.1:8080/queue/item/823/
  - Queue ID: 823
  - Port: 9596 (first free in 9596..9615)
  - Job lastBuild before trigger: 142 — verified baseline: #142 SUCCESS, duration 366,791 ms, console `E2E-SUMMARY: 265 passed, 0 failed`, failure set empty.
- Build: **nova-fox-e2e #143**
  - Parameters: TREE=builds/demo163, HARNESS=cdp_test3.mjs, PORT=9596
  - Result: **SUCCESS**
  - Duration: 351750 ms
  - Console E2E-SUMMARY: `E2E-SUMMARY: 265 passed, 0 failed`
  - FAIL lines in consoleText: none — **failure set empty**
  - Baseline comparison: Jenkins #142 was 265 passed / 0 failed, failure set empty — identical counts, **no new failure names**.

## 4. CLEANUP (cleanup.out)
- `rm -rf ~/nf-repo/builds/demo163` after build #143 completed: confirmed removed.
- ~/nf-repo status after cleanup: 5 lines, exactly the pre-existing untracked entries (demo28/, demo74/, demo75/, demo76/, hub-verify-ee1080-readonly.sh); tracked changes: 0; no demo163 residue.
- Hub head state after cleanup: nf-repo HEAD `b3de164924ffb2a2ffdb7d52ae04f4f491a8bb38` (pre-existing, unchanged), origin/exo == ls-remote exo == `9df44ecd720a8c34889b5d2a40f099b89de9aa13` (unmoved).
- Build worktree ~/nf-build-ee1710 untouched: HEAD 9df44ec..., branch ee1710-honeybear, status only `?? builds/demo163/`, index.html sha unchanged.

## TEST VERDICT: GREEN
Unit green (2441 passed / 0 failed, exit 0, including 28 honeybear: pins) AND Jenkins nova-fox-e2e #143 SUCCESS (265 passed / 0 failed) with no new failure names vs baseline #142 (failure set empty in both). No mismatches in verification.
