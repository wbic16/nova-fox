# CLOSE EE 1687 — read-back verification of EE 1685 ship (historic-variants registry regeneration, pin 1659)

**Verdict: ALL-MATCH.** Evidence class: read-back (hub-side on aletheia-core via fleet-ssh, awsbox via hub route; read-only — no tree edited, nothing staged/stamped/pushed, no Jenkins trigger). Verified at EE 1687 (hub clock Mon 2026-11-30 04:48 CST).

Ship record verified: ~/workspace/nova-fox-restructure/consumer-ee1683-variants/RESULT.md
Raw evidence: verify.out (hub-verify.sh), verify2.out (hub-verify2.sh, corrected regen extract).

## Git / exo (~/nf-repo on hub)
- origin/exo == ls-remote exo == **7a64ec35f50cedcd3a82d8d19df133babc748cfa** (stamp) — YES, not superseded; 0 commits after stamp; stamp is ancestor of origin/exo.
- Parentage in order — YES: stamp 7a64ec3^ == build **143fcdf1defe2452e7abdce1a3af076f5780a6e4**; build 143fcdf^ == land **31d359a78e34a50f335fe5fb54fbfa3b42904d11**; land^ == e284483 (demo156 stamp EE 1665). Land and build are ancestors of stamp. nf-repo tracked-dirty 0.

## demo158 at stamp commit (git show)
- index.html sha256 **9868f4c223c55615a8541be4b98ac945ae83b693a97e3761f5612b632194f8a4** — match (6,577,559 B).
- lite.html sha256 **089329192761964842e02180e76e1914f5b7796d20125244f837a6044988a706** — match.
- NF_SHIP_EE:1685 exactly **1×** in each of index.html, lite.html, game3.js; no other NF_SHIP_EE value in any of those files.

## Variants registry in demo158
- Registry (variants-registry.json, sha256 bc94d111…): **11 pins**, order newest-first: 1659, 1630, 1621, 1616, 1603, 1598, 1581, 1578, 1562, 1458, 1405 — span 1405..1659 as recorded.
- First pin: ee 1659 "Every Realm Its Sun" (shipCommit 2bbf88d, tree demo154, slotIndexSha256 a4ff2a8c…). Last pin: ee 1405 "The Workshop Opens".
- regen-variants.py present in demo158; `--verify-only` run on a /tmp extract of the stamp tree: **"regen-variants: verify OK — 11 pins on all three surfaces, stamp NF_SHIP_EE:1685 is not a pin"**, exit 0 (verify2.out; the first attempt in verify.out missed the script only because of the verifier's own tar strip-components path, corrected in hub-verify2.sh — not a tree defect).

## Gate counts (carried from ship record, NOT re-run, per brief)
- Unit 2387/0; Jenkins nova-fox-e2e #136 SUCCESS 265/0; stress rung 4 HELD.

## Jenkins (read-only API)
- nova-fox-e2e lastBuild = **#136, SUCCESS**, building=false, duration 336,764 ms — matches gate run of record; lastCompleted/lastSuccessful also #136; nextBuildNumber 137; not in queue.

## Awsbox via hub route (read-only)
- **Staging slot still EE 1685** (not superseded): full nova-fox-full.html sha256 9868f4c2… (full value 9868f4c223c55615a8541be4b98ac945ae83b693a97e3761f5612b632194f8a4) == hub stamped index; slot index.html sha256 **963bcfe348b826e55f8f223b429ee7848030ed2dab8dd6e0183dacede0e63841** (lite + recorded fullUrl patch) — match. Slot index and full each NF_SHIP_EE:1685 ×1. assets/1685 present, 56 files; phext 7d9173cd…, phext.gz de87b0ef…, manifest 89af117c… — all match ship record.
- Staging variants/: **11 pins** (1405, 1458, 1562, 1578, 1581, 1598, 1603, 1616, 1621, 1630, 1659); variants/1659/index.html sha256 **a4ff2a8cff01077c2c2d4028042226488d0e03b605059c69b8a19e0c14e51196** (a4ff2a8c…) — match.
- install.sh sha256 **dffa932a0cc3b0a616d971a709b051a81bbe5fa1c86198871d617607a082d1e9** — match expected.
- **Webroot still installed EE 1654** (Will has not installed EE 1685): index dba8cbcf0820ec9e00b519dff1a66df7520f30c6dd87b702fdec6898e642b4cc, full aa8a6a152dbb952a073ab4eb09c17b83f160533262ffdf1826a4a6f0fa9b8fdb; index/full each NF_SHIP_EE:1654 ×1; no variants/ in webroot — all as recorded.

## REBASE-NEEDED
- Grep of top-level *.md in ~/nf-repo on hub (BUILD-QUEUE.md, JOY-BANTER-DRAFT-EMISE.md, JOY-BANTER.md, MR-ENTRY.md, README.md): **total 0**.

## Mismatches
None.
