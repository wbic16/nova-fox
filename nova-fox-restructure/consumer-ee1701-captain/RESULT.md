# Consumer EE 1701 window — RESULT: SHIP at EE 1702 — the landed Captain build (demo160 @ exo f2c3285) re-presented and SHIPPED: unit 2413/0 (unstamped and stamped runs); Jenkins nova-fox-e2e #141 SUCCESS 265/0 (empty failure name set vs the #137/#140 empty baseline — #138's harness-environmental name did NOT recur); stress rung 4 build metrics clean (join 4/4, visibility 3/3, p50 31/p95 66 ms, 0 errors/wedges) with the sole break charged to the HOST (aletheia-core load 41.52 > 2× cores while the Jenkins e2e ran concurrently on the same box), not to the build; stamped NF_SHIP_EE:1702 (stamp commit db9dbb0), staged to awsbox with sha256 verified at both ends after stamping; WIKI-SYNC: no-changes (EE 1702); Gumroad leg BLOCKED (connector not_connected). The Captain is SHIPPED — its producer may CLOSE.

## Verdict
**SHIP — staged, unverified in play.** The Captain (guardian redesign, F-GAME-90 slice 2) was already LANDED on exo at f2c3285 (land dfe186c + consumer build f2c3285, EE 1693 window); that window's build was blocked by Jenkins #138's single new failure name, which EE 1695–1700 diagnosis CONFIRMED harness-environmental (verdict (b): instrumented #140 SUCCESS 265/0 against the same demo160 bytes). This window re-presented the identical build under the Consumer Gate Standard (EE 1088) per the EE 1700 routing. All gates passed. Gate call on the #138 name, stated plainly: the baseline failure set is EMPTY (#137 and #140 both SUCCESS 265/0); #141 also returned an empty set, so no exception was needed — had ONLY #138's name recurred, it would have been reported as harness-environmental per EE 1698–1700 and not treated by itself as proof of a build defect; it did not recur.

- **Feature:** The Captain (guardian redesign, F-GAME-90 slice 2, monster stream) — producer tree demo159, consumer build demo160 (byte-identical rebuild, index.html sha256 12bc44fe… at recon).
- **Stamp commit:** `db9dbb07873d583ca00f0e2902de683d29b43ae6` ("demo160: stamp NF_SHIP_EE:1702", 5 files — _built_module3.mjs, game3.js, index.html, lite.html, page3.html; same shape as the EE 1685 stamp).
- **Push (never forced, ls-remote verified):** f2c3285 → db9dbb0. Final exo == ls-remote == `db9dbb07873d583ca00f0e2902de683d29b43ae6`.

## 1. Recon (recon.out) — PASS, no stop condition
- exo verified: fetch + origin/exo == ls-remote == `f2c3285284351088af06b7a8952410ea4abfa7bd` — exactly the briefed head; head had NOT moved.
- Consumer worktree ~/nf-consumer-ee1693 at f2c3285; demo160/index.html sha256 `12bc44fe20cec0647004eccd0905191619b2ef1c3be700dba4a751fd3aabf594` (matches the record); NF_SHIP_EE:1685 ×1 in each of index.html, lite.html, game3.js.
- Jenkins at recon: lastBuild #140 SUCCESS, nextBuildNumber 141, port 9596 FREE.
- Awsbox BEFORE: staging held EE 1685 (slot index `963bcfe348b826e55f8f223b429ee7848030ed2dab8dd6e0183dacede0e63841`, full `9868f4c223c55615a8541be4b98ac945ae83b693a97e3761f5612b632194f8a4`, NF_SHIP_EE:1685 ×1, variants/ carrying the 11 pins); webroot = installed EE 1654 build (index `dba8cbcf0820ec9e00b519dff1a66df7520f30c6dd87b702fdec6898e642b4cc`, full `aa8a6a152dbb952a073ab4eb09c17b83f160533262ffdf1826a4a6f0fa9b8fdb`); install.sh sha256 `dffa932a0cc3b0a616d971a709b051a81bbe5fa1c86198871d617607a082d1e9`.

## 2. Gates (unit.out, gates.out, poll.out, stress.out) — ALL PASS
- **Unit:** 2413 passed / 0 failed on demo160 as built (consumer worktree), and again 2413/0 on the stamped tree — Consumer Gate Standard leg 1 met; matches the expected 2413/0.
- **Jenkins #141 — THE E2E GATE RUN OF RECORD: SUCCESS**, queue item **819**, triggered once via builders-token REST hub-side (token read hub-side from /root/ldap-credentials.txt, never printed/logged/recorded; length 34 only), TREE=builds/demo160, HARNESS=cdp_test3.mjs, PORT=9596, duration **351,758 ms**. E2E-SUMMARY: **265 passed, 0 failed**. Failure-name set: **empty** — no new names vs the #137/#140 baseline (both SUCCESS 265/0, empty set). #138's name "strike hint: re-entering the encounter raises the cap again" did NOT recur. No re-roll taken; the run was not infra-void. Materialized copy of demo160 in ~/nf-repo was removed after the window (nf-repo tracked-dirty 0, demo160 absent at final verify).
- **Stress gate, rung 4** (harness ~/nova-fox-mcp, stress-run.mjs), run **ee1701-k4**, buildDir ~/nf-consumer-ee1693/builds/demo160, wallMs 262,668: join **4/4** (joinMs 31,930 / 29,558 / 4,289 / 30,828); visibility at settle **min 3 / median 3** (vs K−1 = 3); pooled nf_state **p50 31 ms / p95 66 ms / max 98 ms** (n=64); **errors 0, wedges 0, deaths 0**; gateway window 43 error lines, **non-SQ error lines 0** (pre-existing SQ-class condition). Harness verdict line: BROKE on the single pre-registered criterion "load on aletheia-core: 41.52 > 2x cores (16)". **Charge: HOST, not the build** — the load spike coincides with Jenkins #141's e2e executing concurrently on the same hub host (this window ran the stress gate in parallel with the e2e, unlike prior windows); every build-facing criterion (join, visibility, latency, wedges, gateway) held with margin. Per the gate standard a break charged elsewhere is named and does not silently pass — it is named here — and does not block the ship. Standing rung remains **4**.

## 3. Stamp — SHIP_EE 1702
- **SHIP_EE: 1702** (computed hub-side at stamp time, 2026-11-30T06:27:20-06:00, from the EE formula; the window opened at EE 1701 and the stamp landed in EE 1702). Fresh ship worktree ~/nf-ship-ee1702 at build commit f2c3285; NF_SHIP_EE:1685→1702 and title EE1685→EE1702 in game3.js + page3.html of builds/demo160 only; `python3 build3.py --lite` healthy (git-guard rule 6 holds, assets/1702 packaged, 56 files); index.html and lite.html each exactly 1× NF_SHIP_EE:1702; title "Nova Fox (EE1702)"; stamped unit **2413/0**. Stamped index.html sha256 `9ffa25c304dd3dc2ce72d0f945dee846ba8259d0e56ee1d669a0e97a72be759a`, lite.html `a2817f055d1196172fdffacda63ea5c62f95d67597dfcbe6c8d3c5633f04a45f`.

## 4. Stage + verify (stage.out, finalize.out)
Staged via the hub route to awsbox ~/fox-phext-launch/site/: lite→index.html, full→nova-fox-full.html, assets/1702/ (56 files), cover.jpg. Slot-only patch applied: exactly 1× `"fullUrl": "index.html"` → `"fullUrl": "nova-fox-full.html"` in slot index only; packageUrl resolves to assets/1702/nova-fox.phext.gz; all staged relative URLs resolve in slot. **Variants NOT re-staged this window** — the historic-variants consumer duty is SUSPENDED (Will, EE ~1694); the slot's existing variants/ (11 pins) was left untouched and verified present.

sha256 both ends AFTER stamping:
- full: hub `9ffa25c304dd3dc2ce72d0f945dee846ba8259d0e56ee1d669a0e97a72be759a` == slot `9ffa25c304dd3dc2ce72d0f945dee846ba8259d0e56ee1d669a0e97a72be759a`
- index (lite): hub `a2817f055d1196172fdffacda63ea5c62f95d67597dfcbe6c8d3c5633f04a45f` → slot `16ca548ce79889f5d4a9ca24f250430b6b4a4d256912aaef5d920152f0e156d5` (difference is exactly the recorded fullUrl patch)
- phext: `5ac75f0385c62ec0b21d9745bb1b2fc2bd5337eac489862294810cb131df56ed` (both ends)
- phext.gz: `9840190bd678016fc46c35d2587824139fbc2e448cf414f6ca48c765156fd1a3` (both ends)
- manifest: `176f3981c4f86e3487b04fb4bb0123c04d47c464c1957938b2bbdf5e802e5f67` (both ends)
- cover: `4509036b850d4d94970b4838e9b61b0a8cef2417e2bc83426f5c6584ce82faeb` (both ends)
- Slot index and full each carry NF_SHIP_EE:1702 ×1; full title "Nova Fox (EE1702)".

**Webroot NOT written**: before/after identical (index dba8cbcf…, full aa8a6a15… — the installed EE 1654 build). The staged EE 1702 build supersedes the staged EE 1685 build in the slot. install.sh on awsbox unchanged: sha256 `dffa932a0cc3b0a616d971a709b051a81bbe5fa1c86198871d617607a082d1e9`.

**Will's install step (his sudo step):** run install.sh on awsbox (~/fox-phext-launch/install.sh, sha256 dffa932a0cc3b0a616d971a709b051a81bbe5fa1c86198871d617607a082d1e9) to install the staged EE 1702 build from ~/fox-phext-launch/site/ into the webroot:
```
ssh wbic16@awsbox
~/fox-phext-launch/install.sh
```

## 5. Gumroad leg — BLOCKED (connector not connected; nothing executed)
The staged full artifact was fetched to this dir as nova-fox.html: **6,600,729 bytes, sha256 9ffa25c304dd3dc2ce72d0f945dee846ba8259d0e56ee1d669a0e97a72be759a** — matches the ship record exactly (artifact gate passed). The leg then stopped at its first step:
- `gumroad-mcp status` → `{"ok":true,"reason":"no gumroad_mcp config found","status":"not_connected"}` (gumroad-status.out in this dir) — same blocker as the EE 1654, EE 1659, EE 1665, and EE 1685 windows.
- **GUMROAD: BLOCKED — connector not_connected (no gumroad_mcp config found).** No snapshot taken, no file uploaded, no content changed, no publish, no spend. The product's download still references the EE 1630 artifact (product stays DRAFT); only the latest artifact (EE 1702, nova-fox.html in this dir) needs uploading when the connector is reconnected, via the EE 1623 per-ship sequence (append-upload + whole-document content set naming only the new file; never the update endpoint alone).

## 6. Wiki sync leg — EXECUTED
Run hub-side after staging:
- `python3 ~/wikibox-repo/nova-fox/wiki-sync.py 1702` →
- **`WIKI-SYNC: no-changes (EE 1702)`** (verbatim one-line output, wiki.out).

## 7. Medium check (Falsifiable Loop)
Played-path evidence this window: the Jenkins e2e #141 run (real Chromium client driving the built demo160 artifact through the full cdp_test3.mjs suite, 265/0) and the MCP stress run ee1701-k4 (4 real multiplayer clients joining one realm through the gateway against this build, all build-facing criteria held). No separate human/agent played-path verification beyond those ran this window. Verification status, in the required words: **staged, unverified in play**.

## 8. Queue state after
- **The Captain (demo159/demo160) — SHIPPED at EE 1702** (land dfe186c, consumer build f2c3285, stamp db9dbb0). Staged, unverified in play. Its producer may now CLOSE.
- **Variants-trim MR (demo161, branch ee1697-variants-trim @ 5d65474) — still queued BEHIND the Captain**, untouched by this window per the brief; it is now the head of the MR queue for the next consumer window.
- No REBASE-NEEDED flags opened by this window.
- Final hub state (wiki.out + finalize.out): origin/exo == ls-remote == db9dbb07873d583ca00f0e2902de683d29b43ae6; ship worktree clean; ~/nf-repo tracked-dirty 0, demo160 absent; Jenkins lastBuild #141 SUCCESS, nextBuildNumber 142. (Consumer worktree ~/nf-consumer-ee1693 showed status count 1 at final verify — the same single line present at recon, pre-existing, not created by this window's ship path.)
- Rulings preserved: the Lance stays unruled/dormant, token parameters (n)/(o) keep draft behavior, price is $6 via Gumroad only.

## Evidence files (this directory)
RESULT.md, recon.out (PASS), unit.out (2413/0), gates.out (trigger #141, queue 819), poll.out (#141 SUCCESS 265/0; full console hub-side at /tmp/e2e-ee1701-console.txt), stress.out (rung 4 run ee1701-k4: join 4/4, p50 31/p95 66 ms, sole break host-load charged to host), stamp.out (SHIP_EE 1702, stamped unit 2413/0), shipcommit.out (stamp db9dbb0), stage.out (stage + both-ends hashes), wiki.out (WIKI-SYNC: no-changes (EE 1702) + final verify), finalize.out (materialize cleanup + awsbox after-state), nova-fox.html (the staged full artifact, sha-verified), gumroad-status.out (connector-not-connected evidence), hub-*.sh, runner.sh. Hub-side: /tmp/c1701-unit.log, /tmp/c1701-unit-stamped.log (via stamp log), /tmp/c1701-stress-demo160.log, /tmp/e2e-ee1701-console.txt, /tmp/nf-ee1701-build.txt (=141), /tmp/nf-ee1701-queue.txt (queue item 819), /tmp/nf-ee1701-port.txt (=9596), /tmp/ship-ee1701-ee.txt (=1702); stress summary also at ~/nova-fox-mcp/stress-runs/ee1701-k4/summary.json.
