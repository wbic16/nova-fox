# Consumer EE1388 (run EE 1388–1390) — RESULT: GATE PASS → SHIPPED TO STAGING

## 1. Recon (hub-side, aletheia-core) — PASS (recon.out)
- ~/nf-repo local HEAD == 847444224dfc9792b8819eac5c2c950ea29e826e (bbe9034 touch-harness landing + 8474442 demo77 consumer tree), tracked-clean.
- Remote exo (ls-remote + origin/exo) == b6550d4b5654bd8238f2515023a47e3f33a00c7d (tuning v2) — local ≠ remote as expected; the two unpushed landings were NOT reset/rebased.
- ~/nf-ladderfix HEAD == 354a90140f6bb832adb13ef65cabbc6fd917750f, parent 8474442, delta = builds/demo77/cdp_test3.mjs only (+9/−3), file sha256 ab5eaea3874c00c423de505a8a4b5b0f89af74c16747d54857e30d9fc1964507. Verified.
- ~/nf-repo demo77/cdp_test3.mjs pre-landing sha256 == 16e9af77ac8e3f0da9ec7f75729e355d299ec5e9156b32f0b5e85276ed311786 (touch-fixed, pre-ladder-fix). Verified.
- Jenkins idle (busyExecutors 0, queue 0, last build #68, next 69); port 9551 free. Awsbox staging at recon: EE 1361 (site/index.html a5a884ee…, the EE 1363 fullUrl-patched lite).

## 2. Landing the ladder fix (land.out)
- git apply --check OK; applied ONLY the 354a901 diff to builds/demo77/cdp_test3.mjs in ~/nf-repo; resulting sha256 == ab5eaea3… (byte-identical to the ladderfix file).
- Landing commit: **d3fd6ad076eb4085456f48ef1aafb4901153be0d** "demo77 harness: consumer landing of ladder delta fix 354a901 (EE 1386)", 1 file, +9/−3.

## 3. Gates (Consumer Gate Standard EE 1088) — PASS (gates.out, poll.out)
- (a) Unit hub-side, builds/demo77: `node test3.mjs` exit 0 — **1350 passed, 0 failed**.
- (b) E2E via Jenkins ONLY (cdp_test3.mjs never run directly): job **nova-fox-e2e**, build **#69**, queue item **657**, triggered ONCE via REST as builders (token read hub-side from /root/ldap-credentials.txt, never printed/logged; HTTP 201), params TREE=builds/demo77, HARNESS=cdp_test3.mjs, PORT=9551. Duration **411,702 ms**, result **SUCCESS**. E2E-SUMMARY: **265 passed, 0 failed**. Failed check names: **NONE** (all five ladder checks ok, incl. the three that failed in #65/#66).
- (c) Verdict: **PASS** — unit green and the e2e failed-name set is empty, introducing no new failure names vs the lineage 265/0 baseline (#57/#59/#64/#68). No re-run was needed or made.

## 4. Ship (stamp.out, commit.out, stage.out)
- SHIP_EE = **1390** (computed at stamp time in fresh worktree ~/nf-ship-ee1388 at d3fd6ad; the tick began EE 1388).
- builds/demo77: NF_SHIP_EE:1361 → NF_SHIP_EE:1390 and title "Nova Fox (EE1361)" → "Nova Fox (EE1390)" in game3.js + page3.html; `python3 build3.py --lite` exit 0; index.html and lite.html each contain exactly 1 × NF_SHIP_EE:1390; unit on the stamped tree **1350 passed, 0 failed**.
- Stamp commit: **a2534458aba858d91873594c7a94fb23b1ae6de2** "demo77: stamp NF_SHIP_EE:1390" (58 files: 5 modified + assets/1390/, mirroring the EE 1360 stamp shape).
- Push: b6550d4..a253445 to exo, never forced; **ls-remote read-back == a2534458aba858d91873594c7a94fb23b1ae6de2**; ~/nf-repo fast-forwarded to a253445.
- Staged to awsbox ~/fox-phext-launch/site/ via the hub route (never installed to webroot): lite.html → site/index.html, index.html → site/nova-fox-full.html, assets/1390/ (53 files) → site/assets/1390/, assets/cover.jpg → site/assets/cover.jpg.
- Slot URL verification (EE 1363 lesson): every relative URL the staged index.html references RESOLVES inside the slot — assets/cover.jpg, packageUrl assets/1390/nova-fox.phext.gz, full-version link, assets/1390/manifest.json, assets/1390/nova-fox.phext. **Patch recorded:** the built lite index carried `"fullUrl": "index.html"` (exactly 1 occurrence); patched in the slot only to `"fullUrl": "nova-fox-full.html"` (hub/repo untouched), exactly as at EE 1363.
- sha256 verified at BOTH ends AFTER stamping:
  - site/nova-fox-full.html = hub index.html = **38eebf39618291f09853dd09b8232868293125e567eab525d312224985720b3f** (match)
  - site/index.html = **80ffbbf3a4e60704e79ea31c649f06d46ec078035afa8ca4d9cbf9c616500811** = hub lite.html (a993a6b992b89e962f0149b1a1a0cb833a8ea091b8080f864346d8e2212011d8) plus exactly the recorded fullUrl patch — the EE 1363 pattern.
  - assets/1390/nova-fox.phext **e86a59d5f733c6b38d4e3742ef5ee5cf41bdd9e858d5872f06b079a5e6780c9a**, .gz **b651c58ad6fe9d9eefcb41e71c77e0047635799854053062edf44d8f212158ea**, manifest.json **21ad76ccd9521d1b81a916e1aae23ce44151f6a6d6857717429cb76e7df172a2**, assets/cover.jpg **4509036b850d4d94970b4838e9b61b0a8cef2417e2bc83426f5c6584ce82faeb** — all identical hub ↔ awsbox.
  - Staged index.html and nova-fox-full.html each carry exactly 1 × NF_SHIP_EE:1390; full title "Nova Fox (EE1390)".
  - Note on stage.out: the scp_*_exit=1 values are the exit codes of the trailing `grep -v` filters in the pipeline (scp produced no output), not scp failures — transfer success is proven by the hash equality above.
- Webroot NOT written: read-only before/after evidence identical — /sites/web/fox.phext.io/index.html a5a884ee7776b65cf632af4b5a99d5515c7c3cbeaa78ceee181c4f48f1cf4150 and nova-fox-full.html 1bafbd8b2fba09dfbd88d196980bfb33426e571895e94702384eea92d56b276a at both reads; webroot assets/ still has no 1390 directory. Install remains Will's step: **Will runs the fixed install.sh on awsbox (his sudo step)**.

## 5. Ship status of the three features — ALL SHIPPED at EE 1390 (staged, not installed)
- Touch-harness fix (b6a9719, landed locally as bbe9034): **SHIPPED** — carried by the EE 1390 staged build and now pushed to exo in the merged head.
- THE FLICKER (e648ae6, embodied in demo77 tree commit 8474442): **SHIPPED** — carried by the EE 1390 staged build.
- Ladder harness delta fix (354a901, landed this tick as d3fd6ad): **SHIPPED** — carried by the EE 1390 staged build; its checks pass in Jenkins #69 (265/0).

## Evidence files (this directory)
recon.out, land.out, gates.out, poll.out, stamp.out, commit.out, stage.out, hub-*.sh, run-*.sh. Hub-side: /tmp/e2e69-console.txt, /tmp/unit-ee1388.log, /tmp/unit-stamped-1388.log on aletheia-core.
