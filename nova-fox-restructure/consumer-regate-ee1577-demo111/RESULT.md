# Consumer re-gate EE 1577 (demo111) — RESULT: PASS — SHIPPED EE 1578

## Verdict
**PASS — F-GAME-87 (humming cue "dance. music.") SHIPPED at EE 1578.** demo111 (harness-only fix for the Jenkins #117 console-close resume flake) passed both gates fully, was stamped in a fresh ship worktree on builds/demo111 only, pushed to exo without force, and staged to awsbox with sha256 verified at both ends. Webroot untouched. The #117 failure name is cleared: in #118 the console-close resume leg passed (`ok console: play resumes unbroken after it closes`, console line 248).

- Unit: **1938 passed / 0 failed** (demo111, hub-side `node test3.mjs`, exit 0; stamped tree also 1938/0)
- Jenkins: **nova-fox-e2e #118 — SUCCESS**, queue item **765**, triggered exactly once via builders-token REST hub-side (token read hub-side from /root/ldap-credentials.txt, never printed/logged/recorded; length 34 only), params TREE=builds/demo111, HARNESS=cdp_test3.mjs, PORT=9605 (verified free), duration **457,149 ms**
- E2E: **265 passed / 0 failed** (E2E-SUMMARY). Failure names: **none** — no new failure names vs lineage baseline #107/#112/#114 = 265/0, empty set.
- **SHIP_EE: 1578** (computed hub-side at stamp time, 2026-11-29T16:01:17-06:00). Stamp commit: **33aeda0163a5137d60683a2bbd55649aef4dad14** ("demo111: stamp NF_SHIP_EE:1578", 61 files: demo111 changes + assets/1578). Push range: 3aee7e45fc354952e9fa63da630b344d7b568533 → 33aeda0163a5137d60683a2bbd55649aef4dad14 on exo, never forced; ls-remote read-back matches; ~/nf-repo fast-forwarded.
- EE note: tick assigned EE ~1577; recon ran at hub EE 1576, gates triggered EE 1576, stamp landed EE 1578, post-ship verify EE 1579 — ship EE is the stamp-time EE per standing rule.

## 1. Recon (recon.out) — PASS
- ~/nf-repo HEAD == origin/exo == ls-remote == 3aee7e45fc354952e9fa63da630b344d7b568533, branch exo, tracked-dirty 0 (pre-existing untracked only: demo28/74/75/76, hub-verify script).
- REBASE-NEEDED total across top-level *.md: **0**.
- demo111/index.html sha256 == 4bcd3c323545c9654a18f13a04a636f125dfb0100f00e4c34e249e97bceb4213, **byte-identical to demo110** (cmp YES), exactly 1× NF_SHIP_EE:1562, title "Nova Fox (EE1562)".
- Jenkins idle (busy 0, queue 0), lastBuild #117, next 118. Port 9605 free (9605–9612 all free; 9605 chosen).
- Awsbox BEFORE: staging index f371a82f2e34036dcfb031f3e2f11490b5eb5ae7e7db5a01a4afd169ce7890fb, full 248e3d16eb1236b82b1002d5682122a081bd95cfd218a7d997341634d992f75a, cover 4509036b850d4d94970b4838e9b61b0a8cef2417e2bc83426f5c6584ce82faeb (EE1562 ship; assets top 1562, NF_SHIP_EE:1562 ×1). Webroot BEFORE: **identical to staging** (index f371a82f…, full 248e3d16…, assets top 1562) — i.e. the EE1562 build had been installed since the EE1573 tick, when webroot still showed EE1532 hashes.

## 2. Gates (gates.out, poll.out, console118.out) — PASS
- Unit on demo111 as-is: **1938/0**, exit 0.
- Jenkins #118 SUCCESS, **265/0**, failure set empty → Consumer Gate Standard (EE 1088) met. Triggered exactly once; not re-triggered.
- Console-close resume leg: `ok console: play resumes unbroken after it closes` (line 248) — PASSED. Slope-probe lines all ok.

## 3. Stamp (stamp.out, commit.out)
- Fresh ship worktree ~/nf-ship-ee1578 at 3aee7e4; NF_SHIP_EE:1562→1578 and title EE1562→EE1578 in game3.js + page3.html of builds/demo111 in the ship worktree only; `python3 build3.py --lite` showed **"narration: 38 beats embedded, 28 in manifest"** (healthy, as expected for F-GAME-87 lineage; "intro film: NOT EMBEDDED" present as expected); index.html and lite.html each exactly 1× NF_SHIP_EE:1578; stamped unit 1938/0. Stamped index.html sha256 abda56384ab09b251bb5d57e5cf209a9c98a2584b3f78c37d968907b1c456f18, lite.html 5c7b34e67bd9811907093423db65e3e849c873ec0686d2ea9b66eacebe0af43e.
- Committed and pushed (see Verdict); ~/nf-repo ff'd to 33aeda0; ship worktree clean (status 0).

## 4. Stage + verify (stage.out, verify.out)
Staged via hub route to awsbox ~/fox-phext-launch/site/: lite→index.html, full→nova-fox-full.html, assets/1578/ (56 files), cover.jpg. Slot-only patch applied: exactly 1× `"fullUrl": "index.html"` → `"fullUrl": "nova-fox-full.html"` in slot index only. All staged relative URLs resolve in slot.

sha256 both ends AFTER stamping:
- full: hub abda56384ab09b251bb5d57e5cf209a9c98a2584b3f78c37d968907b1c456f18 == slot abda56384ab09b251bb5d57e5cf209a9c98a2584b3f78c37d968907b1c456f18
- index (lite): hub 5c7b34e67bd9811907093423db65e3e849c873ec0686d2ea9b66eacebe0af43e → slot 4ff38125996349cbf4fb49ae168f94101b4ea474903a269162c125c4a2e1c002 (difference is exactly the recorded fullUrl patch)
- phext: 28fd8e5dbb20f619e11e34d4a4a34de154ad2968772dc5183be862547778a4db (both ends)
- phext.gz: f9abaea43dc9b40f6361a836e7f95052779d4f8de91a88fa4d550fbd17a4135f (both ends)
- manifest: 443d314163487f604d5aac59890f32e3911949e6c88092b93b6be99a914f902e (both ends)
- cover: 4509036b850d4d94970b4838e9b61b0a8cef2417e2bc83426f5c6584ce82faeb (both ends)

**Webroot NOT written**: before/after identical (index f371a82f…90fb, full 248e3d16…75a), no assets/1578 in webroot (webroot assets top remains 1562). Final hub state: ~/nf-repo HEAD == origin/exo == ls-remote == 33aeda0163a5137d60683a2bbd55649aef4dad14, tracked-dirty 0.

**Will's install step (his sudo step):** run the fixed install.sh on awsbox to install the staged EE 1578 build from ~/fox-phext-launch/site/ into the webroot.

## Evidence files (this directory)
RESULT.md, recon.out, gates.out, poll.out, console118.out (also console117.out, same content), stamp.out, commit.out, stage.out, verify.out, hub-*.sh, run-*.sh. Hub-side: /tmp/e2e118-console.txt, /tmp/unit-ee1577.log, /tmp/unit-stamped-ee1577.log, /tmp/ship-ee1577-ee.txt (=1578).
