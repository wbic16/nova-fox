# Consumer EE1404 (re-gate, run EE 1404–1406) — RESULT: GATE PASS → SHIPPED TO STAGING

## Verdict
**GATE PASS → SHIPPED.** Unit 1373/0 and Jenkins nova-fox-e2e #73 SUCCESS 265/0 — no new failure names vs the 265/0 lineage baseline. Stamped NF_SHIP_EE:1405, pushed to exo, staged to awsbox. Both pending features ship on this build. Evidence class: read-back / verified hashes.

## 1. Recon (hub-side, aletheia-core) — PASS (recon.out)
- ~/nf-repo HEAD == `05bce49c33895edc72bf42ab0d49fe25b89c9870` (demo80 build, atop landing db210fb), tracked-dirty 0.
- origin/exo == ls-remote == `9b41c256db8159f1dd8ba7be5f439fcadcf98a4c` — remote had NOT moved. No discrepancy; proceeded.
- builds/demo80 exists; cdp_test3.mjs sha256 == `674bfa2fadebd7b5f440e3475e3735a0c88e10d0dc2d57fdae24b6abdfdb2878`; index.html exactly 1 × NF_SHIP_EE:1390 (unstamped).
- Jenkins nova-fox-e2e idle (busyExecutors 0, queue 0, last build #72, next 73). Port 9553 FREE (9552 also free; 9553 used per brief).
- Awsbox staging BEFORE: site/index.html 80ffbbf3a4e60704e79ea31c649f06d46ec078035afa8ca4d9cbf9c616500811 (EE 1390), site/nova-fox-full.html 38eebf39618291f09853dd09b8232868293125e567eab525d312224985720b3f, assets top out at 1390. Webroot BEFORE: index a5a884ee7776b65cf632af4b5a99d5515c7c3cbeaa78ceee181c4f48f1cf4150, full 1bafbd8b2fba09dfbd88d196980bfb33426e571895e94702384eea92d56b276a.

## 2. Gates (Consumer Gate Standard EE 1088) — PASS (gates.out, poll.out)
- (a) Unit hub-side, builds/demo80: `node test3.mjs` exit 0 — **1373 passed, 0 failed**.
- (b) E2E via Jenkins ONLY (cdp_test3.mjs never run directly): job **nova-fox-e2e**, build **#73**, queue item **665**, triggered EXACTLY ONCE via REST as builders (token read hub-side from /root/ldap-credentials.txt, never printed/logged, length 34; HTTP 201), params TREE=builds/demo80, HARNESS=cdp_test3.mjs, PORT=9553. Duration **366,695 ms**, result **SUCCESS**. E2E-SUMMARY: **265 passed, 0 failed**. Failed check names: **NONE**.
- Note: 4 crossHomeToNova failed attempts appear in #73's console (the known flake background) but no call exhausted and no check failed — consistent with the EE 1403 diagnosis.
- (c) Verdict: **PASS**.

## 3. Ship (stamp.out, commit.out, stage.out)
- SHIP_EE = **1405** (computed at stamp time in fresh worktree ~/nf-ship-ee1404 at 05bce49, branch consumer-ee1404).
- builds/demo80: NF_SHIP_EE:1390 → NF_SHIP_EE:1405 and title "Nova Fox (EE1390)" → "Nova Fox (EE1405)" in game3.js + page3.html; `python3 build3.py --lite` exit 0 (no PART_NAMES defect; assets/1405 = 53 files); index.html and lite.html each contain exactly 1 × NF_SHIP_EE:1405; unit on the stamped tree **1373 passed, 0 failed**.
- Stamp commit: **f753cdc1b33c8cbaaf8dc324b685b5ccf8285e4a** "demo80: stamp NF_SHIP_EE:1405" (58 files: 5 modified + assets/1405/, mirroring the EE 1388 stamp shape).
- Push: 9b41c25..f753cdc to exo, never forced (carries landing db210fb + build 05bce49 + stamp); **ls-remote read-back == f753cdc1b33c8cbaaf8dc324b685b5ccf8285e4a**; ~/nf-repo fast-forwarded to f753cdc.
- Staged to awsbox ~/fox-phext-launch/site/ via the hub route (never installed to webroot): lite.html → site/index.html, index.html → site/nova-fox-full.html, assets/1405/ (53 files) → site/assets/1405/, assets/cover.jpg → site/assets/cover.jpg.
- Slot URL verification: every relative URL the staged index.html references RESOLVES inside the slot — assets/cover.jpg, packageUrl assets/1405/nova-fox.phext.gz, full-version link, assets/1405/manifest.json, assets/1405/nova-fox.phext. **Patch recorded:** the built lite index carried `"fullUrl": "index.html"` (exactly 1 occurrence); patched in the slot only to `"fullUrl": "nova-fox-full.html"` (hub/repo untouched), exactly as at EE 1388/1390.
- sha256 verified at BOTH ends AFTER stamping:
  - site/nova-fox-full.html = hub index.html = **3ce145506502c7797a4af1e26e624f83eddb7ca89eea1551e17aa52f82911871** (match)
  - site/index.html = **3e58ed8d275c042f06f3afa5d7b4f9f17387e4d191e4e439c6ba00d60dad9dce** = hub lite.html (d9a4e23a22dbb0c2635838786676cc6c043714bf7e2762084a5b8bce394eb7ae) plus exactly the recorded fullUrl patch.
  - assets/1405/nova-fox.phext **8a36c1c665da81a9f21398edafa7a7ad0792e75993bf6fae8cc5a660463f7300**, .gz **5cdd6cde0647e00a046659e6e04191c32b4f3d34d8e0151f48d0cdbed0893466**, manifest.json **666c423f71691b5d9a156b3c9190c16375d4b3d486e9bbcb7ebc666c942e4756**, assets/cover.jpg **4509036b850d4d94970b4838e9b61b0a8cef2417e2bc83426f5c6584ce82faeb** — all identical hub ↔ awsbox.
  - Staged index.html and nova-fox-full.html each carry exactly 1 × NF_SHIP_EE:1405; full title "Nova Fox (EE1405)".
  - Note on stage.out: the mkdir_exit=1 / scp pipeline values are exit codes of trailing `grep -v` filters, not transfer failures — transfer success is proven by the hash equality above (same artifact as EE 1388).
- Webroot NOT written: read-only before/after identical — /sites/web/fox.phext.io/index.html a5a884ee7776b65cf632af4b5a99d5515c7c3cbeaa78ceee181c4f48f1cf4150 and nova-fox-full.html 1bafbd8b2fba09dfbd88d196980bfb33426e571895e94702384eea92d56b276a; webroot assets/ still has no 1405 directory. Install remains Will's step: **Will runs the fixed install.sh on awsbox (his sudo step)**.

## 4. Ship status of the two features — BOTH SHIPPED at EE 1405 (staged, not installed)
- Portal code 168: The Workshop (EE 1395 MR, landed db210fb): **SHIPPED** — carried by the EE 1405 staged build, now pushed to exo in the merged head.
- #24 harness hardening (EE 1400–1401 MR, cdp 674bfa2f… carried by demo80 build 05bce49): **SHIPPED** — same build; Jenkins #73 265/0 on the exact tree.

## Evidence files (this directory)
recon.out, gates.out, poll.out, stamp.out, commit.out, stage.out, hub-*.sh, run-*.sh. Hub-side: /tmp/e2e73-console.txt, /tmp/unit-ee1404.log, /tmp/unit-stamped-1404.log on aletheia-core.
