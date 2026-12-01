# Consumer re-gate EE 1560 (demo107) — RESULT: PASS — SHIPPED EE 1562

## Verdict
**PASS — THE PILLAR + F-GAME-85/86 (audio cues) + F-GAME-83 (attack anim) SHIPPED at EE 1562.** The EE 1555 consumer gates failure (Jenkins #113, 262/3) is cleared: demo107 (copy of demo105, harness-only changes per the EE 1558 diagnosis) passed both gates fully, was stamped in a fresh ship worktree on builds/demo107 only (demo105 never edited), pushed to exo without force, and staged to awsbox with sha256 verified at both ends. Webroot untouched.

- Unit: **1915 passed / 0 failed** (demo107, hub-side `node test3.mjs`, exit 0; stamped tree also 1915/0)
- Jenkins: **nova-fox-e2e #114 — SUCCESS**, queue item **757**, triggered exactly once via builders-token REST hub-side (token read hub-side from /root/ldap-credentials.txt, never printed/logged/recorded; length 34 only), params TREE=builds/demo107, HARNESS=cdp_test3.mjs, PORT=9605 (verified free), duration **457,227 ms**
- E2E: **265 passed / 0 failed** (E2E-SUMMARY). Failure names: **none** — no new failure names vs lineage baseline #107/#112 (265/0, empty set). The three #113 names (narration 25-beats, fox-vision beyond-range, slope-probe carve) are all absent.
- **SHIP_EE: 1562** (computed hub-side at stamp time, 2026-11-29T14:12:42-06:00). Stamp commit: **5636c505d12d21b0c5cba785d692f0c14529dbb4** ("demo107: stamp NF_SHIP_EE:1562", 60 files: demo107 changes + assets/1562). Push range: a113631e1fac5da16d81fc7a3fce65d764c21bdb → 5636c505d12d21b0c5cba785d692f0c14529dbb4 on exo, never forced; ls-remote read-back matches; ~/nf-repo fast-forwarded.
- EE note: the tick was assigned EE ~1560; recon ran at hub EE 1561 and the stamp landed at EE 1562 — the ship EE is the stamp-time EE per the standing rule, recorded plainly here.

## 1. Recon (recon.out) — PASS
- ~/nf-repo HEAD == origin/exo == ls-remote == a113631e1fac5da16d81fc7a3fce65d764c21bdb, branch exo, tracked-dirty 0 (pre-existing untracked only: demo28/74/75/76, hub-verify script).
- REBASE-NEEDED total across top-level *.md: **0**.
- demo107/index.html sha256 == 9d75ed75b244ef63c39cee12096d2675cedebf6bf59f9a15f93c33952d59a8af, exactly 1× NF_SHIP_EE:1532, title "Nova Fox (EE1532)".
- Jenkins idle (busy 0, queue 0), lastBuild #113, next 114. Port 9605 free (9605–9612 all free; 9605 chosen).
- Awsbox BEFORE: staging index b40a1b7a7b38f07794041480381b97fd7e88793053329c2cb33c51982c39739c, full b21f58f51f1e7133c52acfebb29341280b750cca23b0f091e3a931f5c9cd60bd, cover 4509036b850d4d94970b4838e9b61b0a8cef2417e2bc83426f5c6584ce82faeb (assets top 1532, NF_SHIP_EE:1532 ×1). Webroot BEFORE: identical hashes, assets top 1532.

## 2. Gates (gates.out, poll.out) — PASS
- Unit on demo107 as-is (no gate copy needed — tree already on exo): **1915/0**, exit 0.
- Jenkins #114 SUCCESS, **265/0**, failure set empty → Consumer Gate Standard (EE 1088) met. Triggered exactly once; not re-triggered.

## 3. Stamp (stamp.out, commit.out)
- Fresh ship worktree ~/nf-ship-ee1562 at a113631; NF_SHIP_EE:1532→1562 and title EE1532→EE1562 in game3.js + page3.html of builds/demo107 in the ship worktree only; `python3 build3.py --lite` showed **"narration: 37 beats embedded, 27 in manifest"** (healthy; the standing "intro film: NOT EMBEDDED" line present as expected); index.html and lite.html each exactly 1× NF_SHIP_EE:1562; stamped unit 1915/0. Stamped index.html sha256 248e3d16eb1236b82b1002d5682122a081bd95cfd218a7d997341634d992f75a, lite.html 82cf933f9814212c8af94ff06a1aa7ea37eb0763969c2c717f3f81da2bd0e05e.
- Committed and pushed (see Verdict); ~/nf-repo ff'd to 5636c50; ship worktree clean (status 0).

## 4. Stage + verify (stage.out, verify.out)
Staged via hub route to awsbox ~/fox-phext-launch/site/: lite→index.html, full→nova-fox-full.html, assets/1562/ (55 files), cover.jpg. Slot-only patch applied: exactly 1× `"fullUrl": "index.html"` → `"fullUrl": "nova-fox-full.html"` in slot index only. All staged relative URLs resolve in slot.

sha256 both ends AFTER stamping:
- full: hub 248e3d16eb1236b82b1002d5682122a081bd95cfd218a7d997341634d992f75a == slot 248e3d16eb1236b82b1002d5682122a081bd95cfd218a7d997341634d992f75a
- index (lite): hub 82cf933f9814212c8af94ff06a1aa7ea37eb0763969c2c717f3f81da2bd0e05e → slot f371a82f2e34036dcfb031f3e2f11490b5eb5ae7e7db5a01a4afd169ce7890fb (difference is exactly the recorded fullUrl patch)
- phext: 6010a9b8945b249ec5eb56b0d75b84990dacbfa7094ac4f6b78acb44c42e877f (both ends)
- phext.gz: 68b392387b5e2c2cec4086f9254ecd6179218cb6fb54811bcfcd9008a2ce68d1 (both ends)
- manifest: 45139b03eac7570d0d6bfabce35edb0a5105c7c7745a3c0eba55d0123c9cf838 (both ends)
- cover: 4509036b850d4d94970b4838e9b61b0a8cef2417e2bc83426f5c6584ce82faeb (both ends)

**Webroot NOT written**: before/after identical (index b40a1b7a…39c, full b21f58f5…0bd), no assets/1562 in webroot (webroot assets top remains 1532). Final hub state: ~/nf-repo HEAD == origin/exo == ls-remote == 5636c505d12d21b0c5cba785d692f0c14529dbb4, tracked-dirty 0.

**Will's install step (his sudo step):** run the fixed install.sh on awsbox to install the staged EE 1562 build from ~/fox-phext-launch/site/ into the webroot.

## Evidence files (this directory)
RESULT.md, recon.out, gates.out, poll.out, stamp.out, commit.out, stage.out, verify.out, hub-*.sh, run-*.sh. Hub-side: /tmp/e2e114-console.txt, /tmp/unit-ee1560.log, /tmp/unit-stamped-ee1560.log, /tmp/ship-ee1560-ee.txt (=1562).
