# Consumer RE-GATE for THE PALE (EE 1528 MR, re-gate tick EE 1531, ship EE 1532) — RESULT: SHIPPED + STAGED

## Verdict
**SHIPPED + STAGED at EE 1532.** The re-gate PASSED under the Consumer Gate Standard (EE 1088): unit fully green **1853/0**, and Jenkins nova-fox-e2e **#107 SUCCESS 265 passed / 0 failed** — the e2e failure-name set is **empty**, introducing NO new failure names vs the lineage baseline 265/0 (empty set). Neither of the two #106 menu failure names recurred (no second failure; no producer instrumentation BUILD is triggered). THE PALE (monster stream, demo99, feature commit e334234) is carried by this build; its EE 1528 merge request is no longer pending — producer may CLOSE.

- **Ship EE: 1532** (computed hub-side at stamp time: 2026-11-29T10:39:56-06:00, unix 1795970396, EE_NOW=1532)
- **Stamp commit: `ffa651fbcdaa98fec6abb36f869513a3a2e6fb33`** ("demo99: stamp NF_SHIP_EE:1532"), pushed `e334234..ffa651f exo -> exo`, never forced; ls-remote read-back matches; ~/nf-repo fast-forwarded to ffa651f.
- **Jenkins: nova-fox-e2e #107 — SUCCESS**, queue item **741**, triggered exactly once via builders-token REST hub-side (token read hub-side from /root/ldap-credentials.txt, value never recorded; TOKEN_LEN:34), params TREE=builds/demo100, HARNESS=cdp_test3.mjs, PORT=9595 (first free in 9595–9615, verified free hub-side), trigger HTTP 201, duration **321,711 ms**, E2E-SUMMARY **265 passed / 0 failed**, FAIL list: **(empty)**.
- **Staged hashes (awsbox ~/fox-phext-launch/site/, verified both ends AFTER stamping):** full (site/nova-fox-full.html) `b21f58f51f1e7133c52acfebb29341280b750cca23b0f091e3a931f5c9cd60bd` identical hub ↔ awsbox; site/index.html `b40a1b7a7b38f07794041480381b97fd7e88793053329c2cb33c51982c39739c` = hub lite.html `146336e293d68758f2f9bddda5f04966e48d4223fd28a906acb88c0e19508e3d` plus exactly the recorded slot-only fullUrl patch (1 occurrence of `"fullUrl": "index.html"` → `"fullUrl": "nova-fox-full.html"`, slot only); assets/1532/nova-fox.phext `3168c0a36da7eccfd9bfb58a4663279475076fa2e4fdd673161447058a5c1b17`, nova-fox.phext.gz `24c197d5dcf3aa84ddc2506be6b72bd19004a88bec457e3521a77b48941c811e`, manifest.json `7c274fb386a3bc67ed43e248ecb713f8072d306284cc30ce4a977c5fe4bb7bc9`, assets/cover.jpg `4509036b850d4d94970b4838e9b61b0a8cef2417e2bc83426f5c6584ce82faeb` — all identical hub ↔ awsbox; assets/1532 = 53 files; every relative URL the staged index references resolves inside the slot; slot index and full each exactly 1× NF_SHIP_EE:1532, title "Nova Fox (EE1532)".
- **Webroot NOT written** — before/after identical (see §5). Install remains Will's sudo step.
- **Will's install step:** run the fixed install.sh on awsbox to install the staged EE 1532 build from ~/fox-phext-launch/site/ into the webroot. (No exact install command text exists in the consumer records — checked the EE 1522 ship entry and prior ship RESULTs; the recorded form is the sentence above, so no command is invented.)

## 1. Recon (recon.out) — PASS, all expected values MATCH
- Hub EE at recon: 1531 (2026-11-29T10:32:33-06:00, unix 1795969953). Fetch exit 0.
- ~/nf-repo HEAD == origin/exo == ls-remote == `e334234c2761bbe49d136b9f175b6b78e14b6fc5` (THE PALE feature commit; parent/delta base bd6e447, EE 1522 stamp), branch exo, tracked-dirty 0.
- REBASE-NEEDED total across top-level *.md in ~/nf-repo: **0** — no stop.
- builds/demo99/index.html sha256 `866058b34e892f8b17316612aeae51d07567ca5b2f6c10b6310f3b83a60957e3`, exactly 1× valued NF_SHIP_EE:1522 — MATCH.
- builds/demo100 **ABSENT** verified. Jenkins read-only: lastBuild #106, nextBuildNumber 107, queue items 0. Ports 9595–9615 all FREE; chosen 9595.
- Awsbox BEFORE (via hub route, read-only):
  - Staging slot ~/fox-phext-launch/site/: index `5b17d00ae07eac518a218cbfbb1229896dca843fc08d17879ad82e0602845c8d`, full `54981ed8e79da75bb2836e5d789a3693d67cf9562e65227120289660fff916d9`, cover `4509036b850d4d94970b4838e9b61b0a8cef2417e2bc83426f5c6584ce82faeb`; assets/1522 phext `5e68557812b5fe70ef07c710a4ad2cad53181e59b1c29d384f5bc45da7742bf6`, phext.gz `ed7bd9daf8bdba33fd42993e5292808bde2f19f6aec89821ed1528bf0d0d6965`, manifest `c6adcd20d9ba831cab11d706a75e5e6d05ff726475ca46c4f2f6ecdae7e2a31c`; NF_SHIP_EE:1522 ×1 in both slot files; assets top 1522 (EE 1522 staged build still in the slot).
  - Webroot BEFORE: index `5b17d00ae07eac518a218cbfbb1229896dca843fc08d17879ad82e0602845c8d`, full `54981ed8e79da75bb2836e5d789a3693d67cf9562e65227120289660fff916d9` — the EE 1522 build is now INSTALLED/live in the webroot (Will's install ran during the EE 1528–1529 window, per the first gate's cleanup read-back); webroot assets include up to 1522.

## 2. Landing
None needed — THE PALE feature commit e334234 was already the exo tip at recon and remained so until the stamp commit landed on top of it.

## 3. Gates (build.out, gates.out, poll.out) — PASS
- Fresh gate copy `cp -a builds/demo99 builds/demo100` (cp exit 0); `diff -rq` exit 0, no output — byte-identical; demo100 index sha256 = demo99's `866058b3…57e3`, NF_SHIP_EE:1522 ×1.
- Unit hub-side in demo100: **1853 passed / 0 failed**, exit 0 — PASS.
- E2E VIA JENKINS ONLY (cdp_test3.mjs never run directly): nova-fox-e2e **#107 SUCCESS**, queue item **741**, duration **321,711 ms**, E2E-SUMMARY **265 passed / 0 failed** (315 console lines). Full FAIL failure-name list: **(empty)**.
- **Baseline comparison:** lineage baseline 265/0, failure-name set empty. #107's set is empty → **NO new failure names → Consumer Gate Standard MET → build ships.** The two #106 menu names (`menu: a new game asks first — nothing is wiped yet`; `menu: keeping playing disarms the gate, record intact`) did NOT recur — consistent with the EE 1530 diagnosis (harness-premise timing/history flake); this is not a second failure of either name.

## 4. Stamp + ship (stamp.out, commit.out)
- Fresh ship worktree ~/nf-ship-ee1532 at e334234 (branch consumer-ee1532); builds/demo99 only: NF_SHIP_EE:1522→**1532** and title EE1522→EE1532 in game3.js + page3.html; `python3 build3.py --lite` — narration **35 beats embedded** (not degraded); index.html and lite.html each exactly 1× valued NF_SHIP_EE:1532; title "Nova Fox (EE1532)"; assets/1532/ = 53 files; stamped unit **1853 passed / 0 failed**.
- Stamped hub hashes: index.html `b21f58f51f1e7133c52acfebb29341280b750cca23b0f091e3a931f5c9cd60bd`, lite.html `146336e293d68758f2f9bddda5f04966e48d4223fd28a906acb88c0e19508e3d`.
- Stamp commit **`ffa651fbcdaa98fec6abb36f869513a3a2e6fb33`** (58 files staged under builds/demo99), pushed to exo (never forced), ls-remote read-back `ffa651f…` matches; ~/nf-repo fast-forwarded to ffa651f (ff_exit=0); ship worktree clean (status_count=0 at final verify).

## 5. Stage + verify (stage.out, verify.out)
- Staged via the hub route to awsbox ~/fox-phext-launch/site/: lite→index.html, full→nova-fox-full.html, assets/1532/ (53 files), cover.jpg. Slot-only fullUrl patch recorded (exactly 1 occurrence → "nova-fox-full.html"; hub/repo untouched). sha256 verified at BOTH ends AFTER stamping — all hashes in the Verdict; all staged relative URLs resolve in the slot.
- **Webroot NOT written by this consumer:** final read-back index `5b17d00ae07eac518a218cbfbb1229896dca843fc08d17879ad82e0602845c8d` / full `54981ed8e79da75bb2836e5d789a3693d67cf9562e65227120289660fff916d9` — identical to BEFORE (the installed EE 1522 build), no assets/1532 in webroot. The EE 1532 build is staged, NOT installed; it supersedes the older uninstalled staged build (none pending older — EE 1522 was installed; EE 1532 is now the staged build awaiting Will's install).
- Final state (verify.out): gate copy demo100 removed (rm exit 0, confirmed absent); HEAD == origin/exo == ls-remote == `ffa651fbcdaa98fec6abb36f869513a3a2e6fb33`, tracked-dirty 0; ~/nf-repo builds/demo99 index.html is now the stamped tree (`b21f58f5…`, 1× NF_SHIP_EE:1532) because nf-repo fast-forwarded to the stamp commit — the producer's unstamped feature bytes remain at e334234 in history, untouched.
- **Ship status: THE PALE (monster stream) — SHIPPED at EE 1532 (staged, not installed); its producer may CLOSE.**

## Evidence files (this directory)
RESULT.md, recon.out, build.out, gates.out, poll.out, stamp.out, commit.out, stage.out, verify.out, hub-*.sh, run-*.sh. (hub-cleanup.sh / run-cleanup.sh present but unused — the PASS path used hub-verify.sh for cleanup/final read-back.) Hub-side: /tmp/e2e107-console.txt (= /tmp/e2e-pale-console.txt), /tmp/unit-pale.log, /tmp/unit-stamped-pale.log.
