# Nova Fox TEST — Historic-variants registry regeneration for pin 1659 "Every Realm Its Sun" (demo157)

EE at start: 1680
EE at end: 1681
Item: Historic-variants registry regeneration for pin 1659 (engine stream, F-GAME-113 follow-on), tree demo157.
All execution hub-side on aletheia-core via fleet-ssh.sh + scp'd hub-*.sh scripts (this directory: verify.out, unit.out, materialize.out, trigger.out, poll.out, cleanup.out, runner.sh, hub-*.sh). No game code edited, no commit/push, no staging/stamping, no direct e2e.

## 1. VERIFY (verify.out) — all checks held
- Worktree ~/nf-build-ee1679, branch `ee1679-variants-regen`, HEAD `e28448347aebe8a37f5e6b790ada04bc7ffe8dc4` (matches expected).
- `git status --porcelain`: only `?? builds/demo157/`.
- demo157/index.html sha256: `a95ff942a9cfa9aa66127e15247d5ea4c38a3741c5aa1c91ceab12623d6a4de5` (matches build-ee1679/RESULT.md expected).
- NF_SHIP_EE:1665 count in index.html: exactly 1 (only NF_SHIP_EE token present).
- ~/nf-variants/fragments.json: 11 pins, last pin ee 1659 "Every Realm Its Sun"; keys [pins, unpinnable]; manifest pins == fragments pins: True. sha256 `d725407a73ef6d20fc39191629c3b7f8586bd17c127fff5831200afa06b01660` (post-regen expected).
- ~/nf-variants/manifest.json unchanged: sha256 `751918157675731b5c2654d5f4ea340b784f3fe263829f6733f7219058fc9648`; 11 pins ending 1659.
- Tree variants-registry.json sha256 `bc94d111aba090d7ebd7b8b5133ceba5e206f21e32cec9664111f59406fd37e4`, 11 pins newest-first 1659..1405; page3.html sha256 `f2c54df05479c917868c72070e8331e1ff55d8e446c85e3a5d1f26d9b0b41452` (both match builder's run-1/run-2 hashes — idempotency held).
- Regen script idempotency/fragments state: HELD. `python3 builds/demo157/regen-variants.py --verify-only` exit 0: "regen-variants: verify OK — 11 pins on all three surfaces, stamp NF_SHIP_EE:1665 is not a pin". Fragments/manifest/registry/page hashes all identical to builder's recorded post-regen hashes at verify and again at cleanup.
- Note (pre-existing, not this item): ~/nf-repo HEAD is `b3de164924ffb2a2ffdb7d52ae04f4f491a8bb38`, not e284483 — nf-repo's checked-out HEAD differs from exo head; its tracked status was clean with 5 pre-existing untracked entries (builds/demo28/, demo74/, demo75/, demo76/, hub-verify-ee1080-readonly.sh). demo157 was absent there before materialize, as expected.

## 2. UNIT (unit.out) — independently re-run
- Command: `cd ~/nf-build-ee1679/builds/demo157 && node test3.mjs`
- Exit code: 0
- Result: **2387 passed, 0 failed** — exactly matches builder's own check (2387/0).

## 3. JENKINS E2E (materialize.out, trigger.out, poll.out)
- Materialize: `cp -a ~/nf-build-ee1679/builds/demo157 ~/nf-repo/builds/demo157` (did not pre-exist). Copy index.html sha256 matches source: `a95ff942a9cfa9aa66127e15247d5ea4c38a3741c5aa1c91ceab12623d6a4de5` (SHA_MATCH). In ~/nf-repo, demo157 showed only as untracked `?? builds/demo157/`; nf-repo HEAD unchanged at b3de1649... (see verify note above — it was not e284483 before or after).
- Trigger: REST POST to http://100.88.154.1:8080/job/nova-fox-e2e/buildWithParameters, token read hub-side from builders_api_token in /root/ldap-credentials.txt (length 34, value never recorded), following test-ee1611-moss/hub-trigger.sh pattern.
  - HTTP: 201
  - Queue URL: http://100.88.154.1:8080/queue/item/807/
  - Queue ID: 807
  - Port: 9596 (first free in 9596..9615)
  - Job lastBuild before trigger: 134
- Build: **nova-fox-e2e #135**
  - Parameters: TREE=builds/demo157, HARNESS=cdp_test3.mjs, PORT=9596
  - Result: **SUCCESS**
  - Duration: 336739 ms
  - Console E2E-SUMMARY: `E2E-SUMMARY: 265 passed, 0 failed`
  - FAIL lines in consoleText: none — **failure set empty**
  - Baseline comparison: last consumer run #134 SUCCESS 265 passed / 0 failed, failure set empty — identical counts, no new failure names.

## 4. CLEANUP (cleanup.out)
- `rm -rf ~/nf-repo/builds/demo157` after build #135 completed: confirmed removed.
- ~/nf-repo status after cleanup: 5 lines, exactly the pre-existing untracked entries (demo28/, demo74/, demo75/, demo76/, hub-verify-ee1080-readonly.sh); no tracked changes, no demo157 residue.
- Build worktree ~/nf-build-ee1679 untouched: HEAD e284483..., status only `?? builds/demo157/`, index/manifest/fragments hashes unchanged.

## TEST VERDICT: GREEN
Unit green (2387 passed / 0 failed, exit 0) AND Jenkins nova-fox-e2e #135 SUCCESS (265 passed / 0 failed) with no new failure names vs baseline #134 (failure set empty in both).
