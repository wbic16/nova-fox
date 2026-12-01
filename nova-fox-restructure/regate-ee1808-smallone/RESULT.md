# Consumer EE 1808 re-gate window — RESULT: SHIP at EE 1809 — The Small One (F-GAME-90 §4 item 4, monster stream, kind `smallone`) consumer build demo180 re-gated GREEN and shipped: unit 2621/0 (pre-gate and stamped runs); Jenkins nova-fox-e2e #160 SUCCESS 265/0 (empty failure-name set — NO new names vs the #158 baseline, empty set; the EE 1805 #159 failure name did NOT recur, confirming the EE 1806–1807 RUN-CONDITION FLAKE diagnosis); stress rung 4 run ee1809-k4 build metrics HELD (join 4/4, visibility 3/3, pooled p50 47 / p95 89 ms, 0 errors/wedges/deaths) with both breaks charged to the HOST (aletheia-core load 40.18 and ashfall-haven load 55.69, each > 2× cores), not to the build; stamped NF_SHIP_EE:1809 (stamp commit 24dca11, final exo head), staged to awsbox with sha256 verified at both ends after stamping, slot variants/ (1405 + 1659) preserved untouched and hash-identical; WIKI-SYNC: synced (EE 1809) — 1 scrolls changed, 0 added; Gumroad leg BLOCKED (connector not_connected). The Small One is SHIPPED — its producer may CLOSE the pipeline item next tick.

## Verdict
**SHIP — staged, unverified in play.**

- **Feature:** The Small One — new monster kind `smallone`. Producer tree demo179 (hub worktree ~/nf-build-ee1797, commit 827077b). Consumer build demo180, land commit `482861d2995d2115c9d1b1755922049b24b0e065` (EE 1805 window), byte-identical to demo179.
- **Stamp commit:** `24dca1131a9d5bd3e2c20f4f1baca209def8ec7a` ("demo180: stamp NF_SHIP_EE:1809", 5 files — _built_module3.mjs, game3.js, index.html, lite.html, page3.html; same shape as prior stamps).
- **Pushes (never forced, ls-remote verified):** 482861d → 24dca11 (stamp). Final exo == ls-remote == `24dca1131a9d5bd3e2c20f4f1baca209def8ec7a`.
- **EE range:** tick EE 1808 (recon/unit/trigger), Jenkins #160 ran EE 1808–1809, stress run ee1809-k4, stamp computed EE 1809. Output dir keeps the ee1808 name per brief.

## 1. Recon (recon.out) — PASS, no stop condition
- exo verified: origin/exo == ls-remote == `482861d2995d2115c9d1b1755922049b24b0e065` — exactly the EE 1805 land commit; head had NOT moved. REBASE-NEEDED scan across top-level *.md in ~/nf-repo: 0.
- Consumer worktree ~/nf-consumer-ee1805: branch ee1805-consumer, HEAD 482861d, worktree clean; demo180 index.html sha256 `884006232af3195ce90bd1cc7050a31098704f7b27918bc7e9471646a34b2c63` (matches expected), NF_SHIP_EE:1792 exactly 1×.
- Hub load at trigger time: 27.92 / 28.67 / 31.01 (16 cores) at recon; 28.17 / 28.70 / 30.99 at unit.
- Jenkins at recon: lastBuild #159 FAILURE, nextBuildNumber 160; baseline #158 SUCCESS re-verified. Port 9596 FREE (selected for #160).
- Awsbox BEFORE: staging held EE 1792 (slot index `6ace267a510b296180b01521081152423b27a8b8079e4bb9ecf92bf3f33a4562`, full `d2cf01a860e392398567655b5490a092e1e4f1d53b853989f5e8f44aa0aa3905`, NF_SHIP_EE:1792 ×1, slot variants/ = 1405 + 1659); webroot = the installed EE 1779 build (index `f952bd27b9edc3c0b1eeb2b22bc69321e71fdd02d83e0f76649c380be5792ab5`, full `2f38f85d9bf23cb53d88fd4b6dcf7ecaa7677bd4b63620071f8f65e9f74e85fd`); install.sh sha256 `dffa932a0cc3b0a616d971a709b051a81bbe5fa1c86198871d617607a082d1e9`.

## 2. Re-gate (unit.out, gates.out, poll.out) — ALL PASS
- **Unit:** 2621 passed, 0 failed on demo180 pre-gate, and again 2621/0 on the stamped tree — Consumer Gate Standard leg 1 met.
- **Jenkins #160 — THE RE-GATE RUN OF RECORD: SUCCESS**, queue item **857**, triggered once via builders-token REST hub-side (token read hub-side from /root/ldap-credentials.txt, never printed/logged/recorded; length 34 only), TREE=builds/demo180, HARNESS=cdp_test3.mjs, PORT=9596, duration **366,757 ms**. E2E-SUMMARY: **265 passed, 0 failed**. Failure-name set: **empty** — no new names vs the #158 baseline (SUCCESS 265/0, empty set). The #159 failure name (`the landed hit sounds the contact noise, not a voice (feedback #24)`) did NOT recur — the flake diagnosis is confirmed operationally. Exactly ONE re-gate run was triggered this tick, per the hard limit. Materialized copy of demo180 in ~/nf-repo was removed after the window (nf-repo tracked-dirty 0, demo180 absent at final verify).

## 3. Stress gate, rung 4 (stress.out) — BUILD HELD, breaks charged to HOST
Harness ~/nova-fox-mcp stress-run.mjs, run **ee1809-k4**, buildDir ~/nf-consumer-ee1805/builds/demo180, wallMs 276,384: join **4/4** (joinMs 31,307 / 32,403 / 4,363 / 30,894); visibility at settle **min 3 / median 3** (vs K−1 = 3); pooled nf_state **p50 47 ms / p95 89 ms / max 131 ms** (n=110); **errors 0, wedges 0, deaths 0**; gateway window 43 error lines, **non-SQ error lines 0** (pre-existing SQ-class condition). Harness verdict line: BROKE on two pre-registered host-load criteria — "load on aletheia-core: 40.18 > 2x cores (16)" and "load on ashfall-haven: 55.69 > 2x cores (16)". **Charge: HOST, not the build** — every build-facing criterion held. Per the gate standard a break charged elsewhere does not block the ship. Standing rung remains **4**.

## 4. Stamp — SHIP_EE 1809
- **SHIP_EE: 1809** (computed hub-side at stamp time, 2026-11-30T18:59:55-06:00, from the EE formula). Ship worktree ~/nf-ship-ee1809 at land commit 482861d; NF_SHIP_EE:1792→1809 and title EE1792→EE1809 in game3.js + page3.html of builds/demo180 only; `python3 build3.py --lite` healthy (git-guard rule 6 holds, assets/1809 packaged, 56 files); index.html and lite.html each exactly 1× NF_SHIP_EE:1809; title "Nova Fox (EE1809)"; stamped unit **2621/0**. Stamped index.html sha256 `9d452bcb6ee7a8c57f78b0179717c38b36fa9e321f4b0b7486f529e2c145f8df`, lite.html `26004e3b4b7ab1c056af1602ccfbc638981198275203705925dbefbb4bee0d06`.

## 5. Stage + verify (stage.out, wiki.out)
Staged via the hub route to awsbox ~/fox-phext-launch/site/: lite→index.html, full→nova-fox-full.html, assets/1809/ (56 files), cover.jpg. Slot-only patch applied: exactly 1× `"fullUrl": "index.html"` → `"fullUrl": "nova-fox-full.html"` in slot index only; packageUrl resolves to assets/1809/nova-fox.phext.gz; all staged relative URLs resolve in slot.

**Historic-variants duty SUSPENDED (Will EE ~1694) — honored:** no pin/regenerate work ran; the slot's existing variants/ was preserved untouched and verified at stage time and again at final verify to still contain exactly **1405 + 1659**, hash-identical to the EE 1792 ship record:
- 1405: index `3e58ed8d275c042f06f3afa5d7b4f9f17387e4d191e4e439c6ba00d60dad9dce`, full `3ce145506502c7797a4af1e26e624f83eddb7ca89eea1551e17aa52f82911871` (56 files)
- 1659: index `a4ff2a8cff01077c2c2d4028042226488d0e03b605059c69b8a19e0c14e51196`, full `060ae6457a9946373716922d67fc4a188ca0c9918d9db20a0ca86c57bda2f1d1` (59 files)

sha256 both ends AFTER stamping:
- full: hub `9d452bcb6ee7a8c57f78b0179717c38b36fa9e321f4b0b7486f529e2c145f8df` == slot `9d452bcb6ee7a8c57f78b0179717c38b36fa9e321f4b0b7486f529e2c145f8df`
- index (lite): hub `26004e3b4b7ab1c056af1602ccfbc638981198275203705925dbefbb4bee0d06` → slot `3d4bb82ad187f2df4bc0786e7d84ecfdbefe072295f1489eb79f3d674512cd8d` (difference is exactly the recorded fullUrl patch)
- phext: `4945fc78d173a3f56a61d447c383c96f61ad0b9b67897ce5a9f833b513da0f02` (both ends)
- phext.gz: `a58c83f1f938baf9d5c9d79f748d0167fe04955803276e4a5e4f7c0bc28c392e` (both ends)
- manifest: `97b2562a6da082a86c0cdd3cc5c8d54577a286259dc6b750474cce054b24374c` (both ends)
- cover: `4509036b850d4d94970b4838e9b61b0a8cef2417e2bc83426f5c6584ce82faeb` (both ends)
- Slot index and full each carry NF_SHIP_EE:1809 ×1; full title "Nova Fox (EE1809)".

**Webroot NOT written by this window**: stage-time before/after identical (index `f952bd27b9edc3c0b1eeb2b22bc69321e71fdd02d83e0f76649c380be5792ab5`, full `2f38f85d9bf23cb53d88fd4b6dcf7ecaa7677bd4b63620071f8f65e9f74e85fd` — the installed EE 1779 build). The staged EE 1809 build supersedes the staged EE 1792 build in the slot. install.sh on awsbox unchanged: sha256 `dffa932a0cc3b0a616d971a709b051a81bbe5fa1c86198871d617607a082d1e9`.

**Will's install step (his sudo step):** run install.sh on awsbox (~/fox-phext-launch/install.sh, sha256 dffa932a0cc3b0a616d971a709b051a81bbe5fa1c86198871d617607a082d1e9) to install the staged EE 1809 build from ~/fox-phext-launch/site/ into the webroot:
```
ssh wbic16@awsbox
~/fox-phext-launch/install.sh
```

## 6. Gumroad leg — BLOCKED (connector not connected; nothing executed)
The staged full artifact was fetched to this dir as nova-fox.html: **6,686,340 bytes, sha256 9d452bcb6ee7a8c57f78b0179717c38b36fa9e321f4b0b7486f529e2c145f8df** — matches the ship record exactly (artifact gate passed). The leg then stopped at its first step:
- `gumroad-mcp status` → `{"ok":true,"reason":"no gumroad_mcp config found","status":"not_connected"}` (gumroad-status.out in this dir) — same blocker as the EE 1654 through EE 1792 windows; verified fresh this window, not assumed.
- **GUMROAD: BLOCKED — connector not_connected (no gumroad_mcp config found).** No snapshot taken, no file uploaded, no content changed, no publish, no spend. Only the latest artifact (EE 1809, nova-fox.html in this dir) needs uploading when the connector is reconnected, via the EE 1623 per-ship sequence (append-upload + whole-document content set naming only the new file; never the update endpoint alone); product stays DRAFT.

## 7. Wiki sync leg — EXECUTED
Run hub-side after staging:
- `python3 ~/wikibox-repo/nova-fox/wiki-sync.py 1809` →
- **`WIKI-SYNC: synced (EE 1809) — 1 scrolls changed, 0 added`** (verbatim one-line output, wiki.out).

## 8. Medium check (Falsifiable Loop)
Played-path evidence this window: the Jenkins e2e #160 run (real Chromium client driving the built demo180 artifact through the full cdp_test3.mjs suite, 265/0) and the MCP stress run ee1809-k4 (4 real multiplayer clients joining one realm through the gateway against this build, all build-facing criteria held). No separate played-path verifier ran beyond Jenkins e2e + stress. Verification status, in the required words: **staged, unverified in play**.

## 9. Queue state after
- **The Small One (demo179/demo180) — SHIPPED at EE 1809** (land 482861d, stamp 24dca11). Staged, unverified in play. Its producer may now CLOSE the pipeline item next tick.
- Final hub state (wiki.out): origin/exo == ls-remote == 24dca1131a9d5bd3e2c20f4f1baca209def8ec7a; consumer and ship worktrees clean; ~/nf-repo tracked-dirty 0, demo180 materialization removed; Jenkins lastBuild #160 SUCCESS, nextBuildNumber 161.
- Deviations/failures: none in re-gate, stamp, or staging. Named non-blocking items: stress host-load breaks charged to host (above); Gumroad leg BLOCKED on the standing connector outage (above). Ship EE is 1809, one epoch after the ee1808 tick naming, because the stamp is computed at stamp time per the standing rule.
- Rulings preserved: the Lance stays unruled/dormant, token parameters (n)/(o) keep draft behavior, price is $6 via Gumroad only.

## Evidence files (this directory)
RESULT.md, recon.out (PASS), unit.out (2621/0 pre-gate), gates.out (trigger #160, queue 857), poll.out (#160 SUCCESS 265/0; full console hub-side at /tmp/e2e-ee1808-console.txt), stress.out (rung 4 run ee1809-k4: join 4/4, p50 47/p95 89 ms, breaks host-load only, charged to host), stamp.out (SHIP_EE 1809, stamped unit 2621/0), shipcommit.out (stamp 24dca11), stage.out (stage + both-ends hashes + slot variants preserved), wiki.out (WIKI-SYNC: synced (EE 1809) — 1 scrolls changed, 0 added + final verify), fetch.out, nova-fox.html (the staged full artifact, sha-verified), gumroad-status.out (connector-not-connected evidence), hub-*.sh, runner.sh. Hub-side: /tmp/c1808-unit.log, /tmp/e2e-ee1808-console.txt, /tmp/nf-ee1808-build.txt (=160), /tmp/nf-ee1808-queue.txt (queue item 857), /tmp/nf-ee1808-port.txt (=9596), /tmp/ship-ee1808-ee.txt (=1809); stress summary also at ~/nova-fox-mcp/stress-runs/ee1809-k4/summary.json.
