# Consumer EE 1661 window — RESULT: SHIP at EE 1665 — telemetry client emitter + F-GAME-119 mobile presentation BOTH landed clean and shipped in demo156; unit 2387/0; Jenkins nova-fox-e2e #134 SUCCESS 265/0 (empty failure set); stress rung 4 HELD with zero breaks (join 4/4, visibility 3/3, p50 33/p95 56 ms, 0 errors/wedges); staged to awsbox with sha256 verified at both ends after stamping; wiki-sync: WIKI-SYNC: no-changes (EE 1665); Gumroad leg BLOCKED (connector not connected)

## Verdict
**SHIP — staged, unverified in play.** Consumer tree **demo156** (verified FREE at recon across all hub worktrees, ~/nf-repo/builds, origin/exo, and remote branches; demo153/154 occupied, demo155 = F-GAME-119's producer tree). Both pending MRs landed in log order and shipped in one build:

- **Telemetry producer MR (EE 1660) — LANDED CLEAN, SHIPPED.** Branch `ee1652-telemetry` @ 2cd4568 (3 commits on 50a1987). True content delta, measured against the shipped demo153 @ 23ff4ba: `telemetry.js` NEW (320 lines), `build3.py` (assembly change — telemetry.js assembled after game3.js; game3.js and page3.html are byte-identical to their demo148 base, so the emitter rides entirely through build3.py + the new file), `test3.mjs` pins. Three-way base = demo148 @ 50a1987. game3.js/page3.html/build3.py merged rc=0; test3.mjs hit exactly one conflict hunk — the known EOF-append anchor artifact — resolved **by construction** under the strict resolver (only base-empty append hunks, both pin blocks byte-verbatim, or one-side-unchanged hunks accepted; anything else would have failed the feature to REBASE-NEEDED). **No REBASE-NEEDED.**
- **F-GAME-119 mobile presentation — LANDED CLEAN, SHIPPED.** Branch `ee1656-mobile-presentation` @ 199063f, base 2bbf88d (demo154, stamp EE 1659) — the current head itself, so its delta applied directly: page3.html (+60/−3) merged rc=0; test3.mjs (+47, 12 pins) hit the same single EOF-append anchor hunk against the just-landed telemetry pins, resolved by construction (both blocks byte-verbatim, stack order). game3.js byte-identical to demo154, as the MR stated. **No REBASE-NEEDED.**
- Unit gate: **2387 passed / 0 failed** — exactly the expected arithmetic (demo154 baseline 2363 + 12 telemetry pins + 12 F-GAME-119 pins). Run on the landed tree and again on the stamped tree: both 2387/0 — the verification that no pin block was lost or duplicated by the anchor resolutions.
- Jenkins gate: **nova-fox-e2e #134 — SUCCESS, 265 passed / 0 failed**, failure-name set **empty** — no new names vs the #133 baseline (SUCCESS 265/0, empty set). Consumer Gate Standard (EE 1088) met.
- Stress gate (EE 1650 standard), rung 4, run ee1664-k4 against demo156: **HELD, breaks []** — join 4/4, visibility at settle min/median 3/3 vs K−1=3, pooled nf_state p50 33 ms / p95 56 ms / max 64 ms (n=68; bound 5000 ms), errors 0, wedges 0 (deaths 0), gateway non-SQ error lines 0 (43 SQ-class lines, the pre-existing chart-store condition). No break of any class this window — not even the host-load break that EE 1659 charged to host contention. Standing rung remains **4**.
- Land commit **901b02958dda57432e23972d9733f49768bd71f1** (106 files, builds/demo156 only, 0 snapshot paths, 0 outside scope) pushed to exo after gates (2bbf88d → 901b029, never forced, ls-remote verified). Stamp commit **e28448347aebe8a37f5e6b790ada04bc7ffe8dc4** ("demo156: stamp NF_SHIP_EE:1665", 5 files) pushed (901b029 → e284483, never forced, ls-remote verified; final exo == e284483).
- **SHIP_EE: 1665** (computed hub-side at stamp time, 2026-11-30T02:09:39-06:00). Staged to awsbox with sha256 verified at both ends after stamping (§5), including all 10 historic variant pins re-staged at site/variants/<ee>/ with hub↔slot hashes identical for every pin. Webroot NOT written.
- **install.sh gap from EE 1659 is CLOSED:** the install.sh now on awsbox (sha256 dffa932a0cc3b0a616d971a709b051a81bbe5fa1c86198871d617607a082d1e9 — changed since the EE 1657 window's 6ea8dbd9…) carries the EE 1663 variants block: it copies site/variants/ → webroot/variants/ when staged and smoke-checks a variant route after install. Will's install of EE 1665 will carry the pins into the webroot.
- **Gumroad leg: BLOCKED — not executed** (connector not_connected in this environment; §6). **Wiki-sync leg: EXECUTED** — `WIKI-SYNC: no-changes (EE 1665)` (§7).

## 1. Recon (recon.out, inspect.out) — PASS, no deviation
- **exo verified before landing:** fetch + ls-remote == **2bbf88d1423f593cc36a27bcb2af17cf9e0e43e2** (demo154 stamp EE 1659, parent land c21f7aa) — exactly the briefed head. No stop condition triggered.
- **Producer branches exact (ls-remote):** ee1652-telemetry == 2cd456820b3a7a08e6c57d74934e3faa3eaaf8e2 (3 commits: 3e414c2 emitter + gateway lane client, 42a7e48 alphabet/parts-order, 2cd4568 probe + envelope fixes; parent 50a1987); ee1656-mobile-presentation == 199063fed86f7370bd44726ebdfa336f0651a2e5 (parent 2bbf88d, the head itself).
- **Telemetry delta identification (inspect.out):** vs shipped demo153 @ 23ff4ba the branch differs only in _built_module3.mjs / index.html / lite.html (built — regenerated, never merged), build3.py, game3.js, page3.html, test3.mjs, and new telemetry.js. Measured against its true base (demo148 @ 50a1987): game3.js 0 diff lines, page3.html 0 diff lines, build3.py 9 diff lines, test3.mjs 50 diff lines, telemetry.js 320 lines new. The client emitter therefore lands as: new file + build3.py assembly + test pins — no game-source delta to conflict with the atmosphere/dance content in demo154.
- **Tree number:** demo153/154 occupied (consumer/ship/mobile/telemetry worktrees + exo tree), demo155 = mobile producer tree (nf-mobile-wt); **demo156 FREE everywhere** — consumer tree demo156, copied from demo154 @ 2bbf88d.
- **Jenkins at recon:** idle (queue 0; lastBuild #133 SUCCESS; nextBuildNumber 134). Ports 9596–9615 all free; 9596 selected at trigger. Chromium runner resolves (Chrome for Testing 158.0.8127.18).
- **Awsbox BEFORE:** staging slot held the EE 1659 build (slot index a4ff2a8c…, full 060ae645…; NF_SHIP_EE:1659 ×1; variants/ present in slot; assets through 1659). Webroot BEFORE: the installed EE 1654 build (index dba8cbcf…, full aa8a6a15…, assets top 1654, NO variants in webroot — Will has not yet installed EE 1659; the staged EE 1665 build supersedes it in the slot, and one install of the latest staged build is all that is needed).

## 2. Landing (land.out) — ALL CLEAN, no REBASE-NEEDED
Fresh consumer worktree ~/nf-consumer-ee1661 (branch consumer-ee1661) at exo 2bbf88d. demo156 created with `copy-tree.sh builds/demo154 builds/demo156` (0 generated snapshot dirs, 18 MB, 105 files). Per-file three-way `git merge-file --diff3` with per-feature whole rollback and a strict resolver (accepts only: one side unchanged from base, both sides identical, or base-empty append hunks resolved as current-block + other-block byte-verbatim; anything else fails the feature to REBASE-NEEDED).

- **Telemetry (first, log order):** game3.js rc=0, page3.html rc=0, build3.py rc=0; test3.mjs 1 marker — the EOF-append anchor hunk — resolved 1 hunk by construction → CLEAN. telemetry.js copied as a new file. Post-land game3.js diff vs demo154 = 0 lines, exactly as the delta analysis predicted (the emitter assembles via build3.py).
- **Mobile F-GAME-119 (second):** page3.html rc=0; test3.mjs 1 marker — the same anchor shape, its pin block against the landed telemetry block — resolved 1 hunk by construction, stack order → CLEAN.
- **Post-land verification:** 0 conflict markers in game3.js/page3.html/test3.mjs/build3.py; `node --check` clean on game3.js, test3.mjs, telemetry.js; telemetry.js present (14,492 B); telemetry references present in game3.js assembly path (build3.py).
- Build hub-side: `python3 build3.py` full exit 0 ("38 beats embedded, 28 in manifest"), then `--lite` exit 0 (git-guard rule 6 holds, assets/1659 package 54 files + manifest — pre-stamp EE). Unstamped index.html sha256 103aa6d268a6636cc1924072b569a2c67cc127cad9765260fe8c0ff7006ddffc, NF_SHIP_EE:1659 ×1 inherited, telemetry present in the built page (30 matches).
- Land commit 901b029 created locally (106 files, all under builds/demo156/, 0 snapshot paths, 0 outside scope), consumer worktree clean; pushed only after all gates passed (§4, pushland.out).

## 3. Gates (build.out, gates.out, poll.out, stress.out) — PASS, no breaks charged anywhere
- Unit on demo156 as landed: **2387 passed / 0 failed**, exit 0 — exactly 2363 + 12 + 12. Consumer Gate Standard leg 1 met.
- **Jenkins #134 — THE E2E GATE RUN OF RECORD: SUCCESS**, queue item **805**, triggered once via builders-token REST hub-side (token read hub-side from /root/ldap-credentials.txt, never printed/logged/recorded; length 34 only), TREE=builds/demo156, HARNESS=cdp_test3.mjs, PORT=9596, duration **336,785 ms**. E2E-SUMMARY: **265 passed, 0 failed**. Failure-name set: **empty** — no new names vs the #133 baseline (SUCCESS 265/0, empty set). Exactly one trigger; no void run (Chromium path pre-checked, §1).
- Jenkins materialization note: an untracked `cp -a` copy of demo156 was materialized into ~/nf-repo/builds/demo156 for the gate run (index sha re-verified 103aa6d2…) and **removed after the run** (pushland.out/wiki.out: copy absent, ~/nf-repo tracked-dirty 0). Test materialization only — NOT a merge, NOT a push, NOT staging.
- **Stress gate, rung 4 (harness ~/nova-fox-mcp, stress-run.mjs; pre-registered EE 1642 break criteria), run ee1664-k4, buildDir ~/nf-consumer-ee1661/builds/demo156, wallMs 261,581:**
  - **verdict HELD, breaks []** — join **4/4** (joinMs 30,552 / 29,576 / 4,326 / 31,476); visibility at settle **min 3 / median 3** (vs K−1 = 3); pooled nf_state **p50 33 ms / p95 56 ms / max 64 ms** (n=68); **errors 0, wedges 0, deaths 0**; gateway window 43 error lines, **non-SQ error lines 0**; pairwise freshness disagreement median 0.32 cells.
  - No host-load break this window (contrast EE 1659, where the sole break was hub load charged to host contention). Standing rung remains **4**.

## 4. Stamp (stamp.out, shipcommit.out) — SHIP_EE 1665
- Land pushed first (pushland.out): 2bbf88d → 901b029, ls-remote verified.
- Fresh ship worktree ~/nf-ship-ee1665 (branch ship-ee1665) at land commit 901b029; NF_SHIP_EE:1659→1665 and title EE1659→EE1665 in game3.js + page3.html of builds/demo156 in the ship worktree only; `python3 build3.py --lite` healthy (git-guard rule 6 holds, assets/1665 packaged, 56 files); index.html and lite.html each exactly 1× NF_SHIP_EE:1665; title "Nova Fox (EE1665)"; stamped unit **2387/0**. Stamped index.html sha256 f6286104d31f35d9dee29f78aa5e4526144d7b96f8f83fa625e774a5903a1d2a (6,577,063 B), lite.html c8bcafa2f7bbfe55f44b3fc9a37c58876cff3478b03ee3e709bc16e47d868046.
- Stamp commit e284483 (5 files, builds/demo156 only, 0 snapshot paths) committed and pushed (901b029 → e284483, never forced; ls-remote verified; ship worktree clean).

## 5. Stage + verify (stage.out, wiki.out)
Staged via the hub route to awsbox ~/fox-phext-launch/site/: lite→index.html, full→nova-fox-full.html, assets/1665/ (56 files), cover.jpg, **and variants/ (all 10 pins from hub ~/nf-variants/, re-staged)**. Slot-only patch applied: exactly 1× `"fullUrl": "index.html"` → `"fullUrl": "nova-fox-full.html"` in slot index only; packageUrl resolves to assets/1665/nova-fox.phext.gz; all staged relative URLs resolve in slot.

sha256 both ends AFTER stamping:
- full: hub f6286104d31f35d9dee29f78aa5e4526144d7b96f8f83fa625e774a5903a1d2a == slot f6286104d31f35d9dee29f78aa5e4526144d7b96f8f83fa625e774a5903a1d2a
- index (lite): hub c8bcafa2f7bbfe55f44b3fc9a37c58876cff3478b03ee3e709bc16e47d868046 → slot 9af3c06b7b24dc44e78cca3452610a69ef49cfb8f97bb09483e617785c90e5b9 (difference is exactly the recorded fullUrl patch)
- phext: 768a6d6540b9836fb46c8b258d3d663ed33c385ec9f731f811676ceef8899f04 (both ends)
- phext.gz: 333a67a3841709bd1b9de1e6e00370b8977271c12c5b6a739152aa58fa5156e9 (both ends)
- manifest: 71be45d1c750f9d79f158f550862e2e074a0c4dfa83bbddf9d59576a6171e5e3 (both ends)
- cover: 4509036b850d4d94970b4838e9b61b0a8cef2417e2bc83426f5c6584ce82faeb (both ends)
- variants (every pin, hub == slot): 1405 index 3e58ed8d…d9dce / full 3ce14550…1871 (56 files); 1458 index 70187244…6b33 / full 0589816f…710e (56); 1562 index f371a82f…890fb / full 248e3d16…75a (58); 1578 index 4ff38125…1002 / full abda5638…18 (59); 1581 index 9b1944ce…824f / full 3113f6d4…056e (59); 1598 index b6e63d98…57e / full 463a39b7…57e (59); 1603 index b235406f…82db0 / full fb663f85…04ca (59); 1616 index 81683ce3…6a2f / full 45eb0077…66b (59); 1621 index 1ba25b61…9814 / full 4bbd621c…8fa3 (59); 1630 index 6347db02…5872 / full 39a3e32d…26b (59). (Full hashes in stage.out; unchanged from the EE 1659 window's pin record, as expected — the pins are immutable.)
- Slot index and full each carry NF_SHIP_EE:1665 ×1; full title "Nova Fox (EE1665)".

**Webroot NOT written**: before/after identical (index dba8cbcf…, full aa8a6a15… — the installed EE 1654 build; webroot assets top remains 1654, no assets/1665, no variants/ in webroot). The staged EE 1665 build supersedes the staged EE 1659 build in the slot (which was never installed). Final hub state (wiki.out): origin/exo == ls-remote == e28448347aebe8a37f5e6b790ada04bc7ffe8dc4, consumer + ship worktrees clean, ~/nf-repo tracked-dirty 0, Jenkins lastBuild #134 SUCCESS, nextBuildNumber 135.

**install.sh status (updated this window):** sha256 dffa932a0cc3b0a616d971a709b051a81bbe5fa1c86198871d617607a082d1e9 — the EE 1663 fix is in: install.sh now copies site/variants/ → webroot/variants/ (guarded, idempotent) and smoke-checks the first variant route. The EE 1659 staging-gap flag is therefore closed; no caveat rides with this install.

**Will's install step (his sudo step):** run the fixed install.sh on awsbox (~/fox-phext-launch/install.sh, sha256 dffa932a0cc3b0a616d971a709b051a81bbe5fa1c86198871d617607a082d1e9 — re-verified this window) to install the staged EE 1665 build from ~/fox-phext-launch/site/ into the webroot:
```
ssh wbic16@awsbox
~/fox-phext-launch/install.sh
```
(Exact invocation per the fixed install.sh on awsbox, as in prior windows; the staged slot now holds EE 1665 + variants/. Installing the latest staged build is sufficient — the uninstalled EE 1659 build is superseded.)

## 6. Gumroad leg — BLOCKED (connector not connected; nothing executed)
The staged full artifact was fetched to this dir as nova-fox.html: **6,577,063 bytes, sha256 f6286104d31f35d9dee29f78aa5e4526144d7b96f8f83fa625e774a5903a1d2a** — matches the ship record exactly (artifact gate passed). The leg then stopped at its first step:
- `gumroad-mcp status` → `{"ok":true,"reason":"no gumroad_mcp config found","status":"not_connected"}` (gumroad-view.err) — same blocker as the EE 1654 and EE 1659 windows.
- **No snapshot was taken, no file uploaded, no content changed, no publish, no spend.** The product's download still references the EE 1630 artifact (the EE 1648, EE 1654, EE 1659, and EE 1665 updates are all owed to this leg — only the latest, EE 1665, needs uploading when the leg resumes).
- **To complete:** reconnect the Gumroad connector (https://agent.meta.ai/connectors/connect/gumroad_mcp), then run the EE 1623/1630 per-ship sequence against nova-fox.html in this dir (snapshot → append-upload → fileEmbed swap with dry-run → signed-URL sha verify == f6286104…d2a → confirm DRAFT + price/texts byte-identical).

## 7. Wiki sync leg — EXECUTED
Run hub-side after staging, per Will's EE ~1663 standing rule:
- `python3 ~/wikibox-repo/nova-fox/wiki-sync.py 1665` →
- **`WIKI-SYNC: no-changes (EE 1665)`** (verbatim one-line output, wiki.out).
No wiki content changed by this run; the leg is executed and reported, not skipped — the first consumer window in which the mechanism was available and run (the EE 1657 window found no executable mechanism; the script has since landed at ~/wikibox-repo/nova-fox/wiki-sync.py, verified present at recon).

## 8. Queue state after
- **Telemetry (ee1652-telemetry @ 2cd4568) — SHIPPED at EE 1665** in consumer build demo156 (land 901b029, stamp e284483). Staged, unverified in play. Its producer may now CLOSE. (The gateway lane + telemetry store were already deployed producer-side at EE 1660; this ship carries the client emitter into the game build.)
- **F-GAME-119 mobile presentation (ee1656-mobile-presentation @ 199063f, demo155) — SHIPPED at EE 1665** in the same build. Staged, unverified in play. Its producer may now CLOSE; the fixture's final verdict remains Will's played verdict on an installed build.
- **MR queue is now EMPTY.** No REBASE-NEEDED flags open.
- **Pinning note:** EE 1659 (atmosphere + historic variants + sand grains) was judged a key-feature-delta build by its consumer, to be pinned by the succeeding consumer. This window did not extract a pin for EE 1659 (equally, EE 1665 — telemetry + mobile presentation — is a feature-delta build). Pin extraction remains producer/consumer follow-up work, recorded here plainly rather than absorbed.
- **Open follow-ups (not ship blockers):** Gumroad leg for EE 1665 (and the superseded EE 1648/1654/1659 updates) needs a reconnected connector (§6).
- Rulings preserved: the Lance stays unruled/dormant, token parameters (n)/(o) keep draft behavior, price is $6 via Gumroad only (wiki content mentioning other pricing as designed was not touched).

## 9. Next-tick recommendation
1. **Producer CLOSE ticks** for the two shipped MRs (telemetry; F-GAME-119), now that the carrying build has staged at EE 1665.
2. **Historic-variant pinning:** extract the EE 1659 pin (judged key-feature-delta at its ship) — and consider EE 1665 — into ~/nf-variants/ + the registry, per the HISTORIC-VARIANTS-DESIGN cadence.
3. **Gumroad leg re-run** once the connector is reconnected (§6) — the artifact nova-fox.html is staged in this window dir, sha-verified; only the EE 1665 file needs uploading.
4. Will's install step for EE 1665 is one line (§5) whenever he chooses; the staged build waits in the slot.

## Evidence files (this directory)
RESULT.md, recon.out (exo/branches/treenum/Jenkins/awsbox BEFORE/wiki script), inspect.out (telemetry + mobile delta identification), land.out (stack-order landing, both features CLEAN, anchor hunks resolved by construction), build.out (build + unit 2387/0), commit.out (land 901b029), gates.out (trigger #134, queue 805), poll.out (#134 SUCCESS 265/0; full console hub-side at /tmp/e2e134-console.txt), stress.out (rung 4 run ee1664-k4: HELD, breaks []), pushland.out, stamp.out (SHIP_EE 1665, stamped unit 2387/0), shipcommit.out (stamp e284483), stage.out (stage + variants + both-ends hashes + install.sh full text), wiki.out (WIKI-SYNC: no-changes (EE 1665) + final verify), nova-fox.html (the staged full artifact, sha-verified), gumroad-view.err (connector-not-connected evidence), hub-*.sh, runner.sh. Hub-side: /tmp/c1661/ (delta sources, merged/resolved outputs, backups), /tmp/c1661-unit.log, /tmp/c1661-unit-stamped.log, /tmp/c1661-build-*.log, /tmp/c1661-stamp-build.log, /tmp/c1661-stress-demo156.log, /tmp/e2e134-console.txt, /tmp/nf-ee1661-build.txt (=134), /tmp/nf-ee1661-queue.txt (queue item 805), /tmp/nf-ee1661-port.txt (=9596), /tmp/ship-ee1661-ee.txt (=1665); stress summary also at ~/nova-fox-mcp/stress-runs/ee1664-k4/summary.json.
