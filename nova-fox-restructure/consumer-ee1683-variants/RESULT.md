# Consumer EE 1683 window — RESULT: SHIP at EE 1685 — historic-variants registry regeneration for pin 1659 "Every Realm Its Sun" landed (demo157) and shipped in consumer build demo158; unit 2387/0 (landed, consumer, and stamped runs); Jenkins nova-fox-e2e #136 SUCCESS 265/0 (empty failure set, no new names vs baseline #135); stress rung 4 HELD, breaks [] (join 4/4, visibility 3/3, p50 29/p95 60 ms, 0 errors/wedges); staged to awsbox with sha256 verified at both ends after stamping, all 11 variant pins staged hub↔slot identical; WIKI-SYNC: no-changes (EE 1685); Gumroad leg BLOCKED (connector not connected)

## Verdict
**SHIP — staged, unverified in play.** The single pending MR (log order first and only) landed clean and shipped in one consumer build. No REBASE-NEEDED. No separate played-path verification ran this window.

- **Feature:** historic-variants registry regeneration for pin 1659 "Every Realm Its Sun" (engine, F-GAME-113 follow-on) — producer tree demo157 in worktree ~/nf-build-ee1679 (branch ee1679-variants-regen), uncommitted at recon, delta base exo e284483.
- **Land commit:** `31d359a78e34a50f335fe5fb54fbfa3b42904d11` — 107 files, all under builds/demo157/, 0 outside scope, 0 snapshot paths (assets/1665 git-ignored, excluded as briefed). Feature delta vs demo156 = the briefed 6 paths (NEW regen-variants.py; CHANGED variants-registry.json, page3.html, test3.mjs, index.html, lite.html — the lite.html regeneration deviation from BUILD carried knowingly).
- **Consumer build commit:** `143fcdf1defe2452e7abdce1a3af076f5780a6e4` — demo158 (verified FREE hub-wide at recon) copied from demo157 via copy-tree.sh, built with the standard pattern `python3 build3.py` (full, exit 0) then `python3 build3.py --lite` (exit 0). Rebuilt demo158/index.html sha256 `a95ff942a9cfa9aa66127e15247d5ea4c38a3741c5aa1c91ceab12623d6a4de5` — byte-identical to demo157's verified build. regen-variants.py --verify-only on demo158: "11 pins on all three surfaces, stamp NF_SHIP_EE:1665 is not a pin".
- **Stamp commit:** `7a64ec35f50cedcd3a82d8d19df133babc748cfa` ("demo158: stamp NF_SHIP_EE:1685", 5 files — _built_module3.mjs, game3.js, index.html, lite.html, page3.html; same shape as the EE 1665 stamp).
- **Pushes (never forced, ls-remote verified each time):** e284483 → 143fcdf (land + consumer build), then 143fcdf → 7a64ec3 (stamp). Final exo == ls-remote == `7a64ec35f50cedcd3a82d8d19df133babc748cfa`.

## 1. Recon (recon.out) — PASS, no stop condition
- exo verified before landing: fetch + ls-remote == `e28448347aebe8a37f5e6b790ada04bc7ffe8dc4` (demo156 stamp EE 1665) — exactly the briefed head; head had NOT moved, so no rebase check was needed.
- Producer worktree ~/nf-build-ee1679: branch ee1679-variants-regen, HEAD e284483, status exactly `?? builds/demo157/`; demo157/index.html sha256 a95ff942… (matches BUILD/TEST records), NF_SHIP_EE:1665 ×1.
- demo158 FREE (no worktree, no nf-repo builds entry, no exo tree entry).
- Variants archive ~/nf-variants: 11 pins (1405…1630, 1659); manifest pins == fragments pins == 11, ending 1659.
- Jenkins at recon: lastBuild #135 SUCCESS, nextBuildNumber 136, port 9596 free, Chromium 158.0.8127.18 resolves.
- Awsbox BEFORE: staging held EE 1665 (slot index 9af3c06b…, full f6286104…), variants/ in slot carried only the 10 old pins (1659 not yet staged); webroot = installed EE 1654 build (index dba8cbcf…, full aa8a6a15…), no variants/ in webroot; install.sh sha256 dffa932a0cc3b0a616d971a709b051a81bbe5fa1c86198871d617607a082d1e9.

## 2. Gates (landbuild.out, gates.out, poll.out, stress.out) — ALL PASS
- **Unit:** 2387 passed / 0 failed on demo158 as built (consumer worktree), and again 2387/0 on the stamped tree — Consumer Gate Standard leg 1 met; matches the MR's EE 1680–1681 TEST evidence exactly.
- **Jenkins #136 — THE E2E GATE RUN OF RECORD: SUCCESS**, queue item **809**, triggered once via builders-token REST hub-side (token read hub-side from /root/ldap-credentials.txt, never printed/logged/recorded; length 34 only), TREE=builds/demo158, HARNESS=cdp_test3.mjs, PORT=9596, duration **336,764 ms**. E2E-SUMMARY: **265 passed, 0 failed**. Failure-name set: **empty** — no new names vs the baseline #135 (SUCCESS 265/0, empty set). Materialized copy of demo158 in ~/nf-repo was removed after the run (nf-repo tracked-dirty 0, demo158 absent at final verify).
- **Stress gate, rung 4** (harness ~/nova-fox-mcp, stress-run.mjs), run **ee1684-k4**, buildDir ~/nf-consumer-ee1683/builds/demo158, wallMs 267,009: **verdict HELD, breaks []** — join **4/4** (joinMs 30,644 / 29,763 / 4,407 / 31,654); visibility at settle **min 3 / median 3** (vs K−1 = 3); pooled nf_state **p50 29 ms / p95 60 ms / max 76 ms** (n=78); **errors 0, wedges 0, deaths 0**; gateway window 43 error lines, **non-SQ error lines 0** (pre-existing SQ-class condition); pairwise freshness disagreement median 0.05 cells. No break of any class; nothing charged to the build. Standing rung remains **4**.

## 3. Stamp — SHIP_EE 1685
- **SHIP_EE: 1685** (computed hub-side at stamp time, 2026-11-30T04:30:14-06:00, from the EE formula). Fresh ship worktree ~/nf-ship-ee1685 at build commit 143fcdf; NF_SHIP_EE:1665→1685 and title EE1665→EE1685 in game3.js + page3.html of builds/demo158 only; `python3 build3.py --lite` healthy (git-guard rule 6 holds, assets/1685 packaged, 56 files); index.html and lite.html each exactly 1× NF_SHIP_EE:1685; title "Nova Fox (EE1685)"; stamped unit **2387/0**. Stamped index.html sha256 `9868f4c223c55615a8541be4b98ac945ae83b693a97e3761f5612b632194f8a4`, lite.html `089329192761964842e02180e76e1914f5b7796d20125244f837a6044988a706`.

## 4. Stage + verify (stage.out)
Staged via the hub route to awsbox ~/fox-phext-launch/site/: lite→index.html, full→nova-fox-full.html, assets/1685/ (56 files), cover.jpg, **and variants/ (all 11 pins from hub ~/nf-variants/, re-staged — pin 1659 staged for the first time)**. Slot-only patch applied: exactly 1× `"fullUrl": "index.html"` → `"fullUrl": "nova-fox-full.html"` in slot index only; packageUrl resolves to assets/1685/nova-fox.phext.gz; all staged relative URLs resolve in slot.

sha256 both ends AFTER stamping:
- full: hub `9868f4c223c55615a8541be4b98ac945ae83b693a97e3761f5612b632194f8a4` == slot `9868f4c223c55615a8541be4b98ac945ae83b693a97e3761f5612b632194f8a4`
- index (lite): hub `089329192761964842e02180e76e1914f5b7796d20125244f837a6044988a706` → slot `963bcfe348b826e55f8f223b429ee7848030ed2dab8dd6e0183dacede0e63841` (difference is exactly the recorded fullUrl patch)
- phext: `7d9173cd9a9159c263f7a6ca6870cb67bd54d21c7b54017d7f24d90024c2a2c5` (both ends)
- phext.gz: `de87b0ef9072f6244f832d46dcef397a6a514c4384eb94688011f8ad821558fc` (both ends)
- manifest: `89af117cc191d5911ea4472919ace3cd3cd19d0f53f72a2557417ba471c00a92` (both ends)
- cover: `4509036b850d4d94970b4838e9b61b0a8cef2417e2bc83426f5c6584ce82faeb` (both ends)
- variants (every pin, hub == slot): 1405 index 3e58ed8d…d9dce / full 3ce14550…1871 (56 files); 1458 index 70187244…6b33 / full 0589816f…710e (56); 1562 index f371a82f…890fb / full 248e3d16…75a (58); 1578 index 4ff38125…1002 / full abda5638…18 (59); 1581 index 9b1944ce…824f / full 3113f6d4…056e (59); 1598 index b6e63d98…57e / full 463a39b7…57e (59); 1603 index b235406f…82db0 / full fb663f85…04ca (59); 1616 index 81683ce3…6a2f / full 45eb0077…66b (59); 1621 index 1ba25b61…9814 / full 4bbd621c…8fa3 (59); 1630 index 6347db02…5872 / full 39a3e32d…26b (59); **1659 index a4ff2a8c…1196 / full 060ae645…d2a (59)** — the 1659 slot index matches the EE 1659 ship record's staged slot hash (a4ff2a8c…) exactly. (Full hashes in stage.out.)
- Slot index and full each carry NF_SHIP_EE:1685 ×1; full title "Nova Fox (EE1685)".

**Webroot NOT written**: before/after identical (index dba8cbcf…, full aa8a6a15… — the installed EE 1654 build; webroot assets top remains 1654, no variants/ in webroot). The staged EE 1685 build supersedes the staged EE 1665 build in the slot. install.sh on awsbox unchanged: sha256 `dffa932a0cc3b0a616d971a709b051a81bbe5fa1c86198871d617607a082d1e9` (carries the EE 1663 variants block — installing EE 1685 will carry all 11 pins, including 1659, into the webroot).

**Will's install step (his sudo step):** run install.sh on awsbox (~/fox-phext-launch/install.sh, sha256 dffa932a0cc3b0a616d971a709b051a81bbe5fa1c86198871d617607a082d1e9) to install the staged EE 1685 build from ~/fox-phext-launch/site/ into the webroot:
```
ssh wbic16@awsbox
~/fox-phext-launch/install.sh
```

## 5. Gumroad leg — BLOCKED (connector not connected; nothing executed)
The staged full artifact was fetched to this dir as nova-fox.html: **6,577,559 bytes, sha256 9868f4c223c55615a8541be4b98ac945ae83b693a97e3761f5612b632194f8a4** — matches the ship record exactly (artifact gate passed). The leg then stopped at its first step:
- `gumroad-mcp status` → `{"ok":true,"reason":"no gumroad_mcp config found","status":"not_connected"}` (gumroad-view.err in this dir) — same blocker as the EE 1654, EE 1659, and EE 1665 windows.
- **GUMROAD: BLOCKED — connector not_connected (no gumroad_mcp config found).** No snapshot taken, no file uploaded, no content changed, no publish, no spend. The product's download still references the EE 1630 artifact (product stays DRAFT); only the latest artifact (EE 1685, nova-fox.html in this dir) needs uploading when the connector is reconnected, via the EE 1623/1630 per-ship sequence.

## 6. Wiki sync leg — EXECUTED
Run hub-side after staging:
- `python3 ~/wikibox-repo/nova-fox/wiki-sync.py 1685` →
- **`WIKI-SYNC: no-changes (EE 1685)`** (verbatim one-line output, wiki.out).

## 7. Queue state after
- **Historic-variants registry regeneration for pin 1659 (demo157) — SHIPPED at EE 1685** in consumer build demo158 (land 31d359a, build 143fcdf, stamp 7a64ec3). Staged, unverified in play. Its producer may now CLOSE. The shipped drop-down registry now lists all 11 pins with 1659 first, and the staged slot carries the 1659 variant route for the first time.
- **MR queue is now EMPTY.** No REBASE-NEEDED flags open.
- Final hub state (wiki.out): origin/exo == ls-remote == 7a64ec35f50cedcd3a82d8d19df133babc748cfa; producer, consumer, and ship worktrees clean; ~/nf-repo tracked-dirty 0; Jenkins lastBuild #136 SUCCESS, nextBuildNumber 137.
- Rulings preserved: the Lance stays unruled/dormant, token parameters (n)/(o) keep draft behavior, price is $6 via Gumroad only.

## Evidence files (this directory)
RESULT.md, recon.out, landbuild.out (land 31d359a + demo158 build + unit 2387/0 + build commit 143fcdf), gates.out (trigger #136, queue 809), poll.out (#136 SUCCESS 265/0; full console hub-side at /tmp/e2e-ee1683-console.txt), stress.out (rung 4 run ee1684-k4: HELD, breaks []), pushland.out, stamp.out (SHIP_EE 1685, stamped unit 2387/0), shipcommit.out (stamp 7a64ec3), stage.out (stage + 11 variants + both-ends hashes), wiki.out (WIKI-SYNC: no-changes (EE 1685) + final verify), nova-fox.html (the staged full artifact, sha-verified), gumroad-view.err (connector-not-connected evidence), hub-*.sh, runner.sh. Hub-side: /tmp/c1683-unit.log, /tmp/c1683-unit-stamped.log, /tmp/c1683-build-*.log, /tmp/c1683-stamp-build.log, /tmp/c1683-stress-demo158.log, /tmp/e2e-ee1683-console.txt, /tmp/nf-ee1683-build.txt (=136), /tmp/nf-ee1683-queue.txt (queue item 809), /tmp/nf-ee1683-port.txt (=9596), /tmp/nf-ee1683-land.txt, /tmp/nf-ee1683-buildcommit.txt, /tmp/ship-ee1683-ee.txt (=1685); stress summary also at ~/nova-fox-mcp/stress-runs/ee1684-k4/summary.json.
