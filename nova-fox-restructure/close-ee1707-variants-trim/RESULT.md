# CLOSE EE 1707 — Variants trim (F-GAME-113) — RESULT: ALL-MATCH

Read-only verification, hub-side on aletheia-core via fleet-ssh.sh, at **EE 1707** (hub: now_unix=1796043956, 2026-11-30T07:05:56-06:00, EE = floor((1796043956−1795327200)/420)+1 = 1707). Evidence: `verify.out`, `verify2.out` in this directory; scripts `hub-verify.sh`, `hub-verify2.sh`, `runner.sh`. No edits, commits, pushes, staging, or Jenkins triggers were performed. Gate counts were carried from the consumer record, NOT re-run: unit 2413/0, Jenkins nova-fox-e2e #142 SUCCESS 265/0, stress ee1705-k4 rung 4.

## Verdict: ALL-MATCH — no mismatches

## 1. Commit chain (hub ~/nf-repo, after fetch)
- origin/exo == ls-remote == `9df44ecd720a8c34889b5d2a40f099b89de9aa13` — exo has NOT moved past the stamp; no supersession yet.
- Land `bb565bcfd74e44b56abc8a5209ae3beca3f9be65` exists; its parent = `db9dbb07873d583ca00f0e2902de683d29b43ae6` (EE 1702 stamp) — MATCH.
- Stamp `9df44ecd720a8c34889b5d2a40f099b89de9aa13` exists; its parent = land bb565bc — MATCH.
- Both land and stamp are ancestors of origin/exo (merge-base --is-ancestor exit 0 for both).
- (Local ~/nf-repo HEAD is b3de1649… — the repo's local checkout branch, not exo; origin/exo is the head of record and matches ls-remote.)

## 2. demo162 at stamp commit
- index.html sha256 `89a8b67a67213c2acaf45362b72cecab4a56885fd432fecf5376b803ec42eec9` — MATCH.
- lite.html sha256 `ced9aee67f8ff718257d37ae2b0472d3910e6aa49e68c381c30765c0da29e533` — MATCH.
- NF_SHIP_EE:1705 exactly 1× in each of index.html, lite.html, game3.js; no other NF_SHIP_EE value in any of those three files — MATCH.
  - Note: a whole-tree grep of builds/demo162 also surfaces NF_SHIP_EE references in build/test/probe sources (e.g. build3.py, test3.mjs, regen-variants.py, historical 1081/0 mentions) — those are source/test references, not stamped surfaces, and are outside the expected per-file check. page3.html carries title "Nova Fox (EE1705)" and no literal NF_SHIP_EE token (its stamp rides via _built_module3.mjs, which carries exactly 1× NF_SHIP_EE:1705).

## 3. Variants trim markers at stamp
- variants-registry.json lists exactly 2 pins, in order: 1659 "Every Realm Its Sun" first, then 1405 "The Workshop Opens" — MATCH.
- regen-variants.py: `LISTED_EES = ["1405", "1659"]` (line 43) — MATCH.
- regen-variants.py --verify-only on a /tmp extract of demo162 at stamp (hub /tmp/close-ee1707-extract), exit 0:
  `regen-variants: verify OK — 2 listed pins on the registry and page surfaces, 11 pins on the archive surfaces, stamp NF_SHIP_EE:1705 is not a pin` — MATCH.

## 4. Jenkins (read-only)
- lastBuild = #142, result SUCCESS, building = False — MATCH.
- nextBuildNumber = 143 — MATCH. No newer build exists; nothing to explain.

## 5. REBASE-NEEDED
- Grep across top-level *.md in ~/nf-repo on hub (BUILD-QUEUE.md, JOY-BANTER-DRAFT-EMISE.md, JOY-BANTER.md, MR-ENTRY.md, README.md): **total 0 occurrences** — MATCH (no flags).

## 6. Awsbox staging + webroot (via hub route, read-only)
Staging ~/fox-phext-launch/site/ still carries EE 1705 — all MATCH:
- full (nova-fox-full.html) `89a8b67a67213c2acaf45362b72cecab4a56885fd432fecf5376b803ec42eec9`
- slot index.html `cbd0132cd366934827f3e52bc362ceba939de634054833e1dab275cfeb08f695`
- assets/1705 = 56 files; phext `3971604ef07f8f7884f16da9a5e1d4a1e48973bdfc24efa3f43ebace08d00faf`; phext.gz `c9a60056d282a0e0e76bd2edc9580643b3d94dd9687f340685cb1a43e1611611`; manifest `20b24c1f50cde99a27e9ace0c88d8ae67246e8e2ad9b30006084fd3f6d95fbaf`
- cover (assets/cover.jpg) `4509036b850d4d94970b4838e9b61b0a8cef2417e2bc83426f5c6584ce82faeb`
- install.sh `dffa932a0cc3b0a616d971a709b051a81bbe5fa1c86198871d617607a082d1e9`
- Slot index and full each carry NF_SHIP_EE:1705 ×1.
- Slot variants/ = exactly {1405, 1659}: 1405 = 56 files, index `3e58ed8d275c042f06f3afa5d7b4f9f17387e4d191e4e439c6ba00d60dad9dce`; 1659 = 59 files, index `a4ff2a8cff01077c2c2d4028042226488d0e03b605059c69b8a19e0c14e51196` — MATCH.

Webroot still installed EE 1654 — MATCH:
- index `dba8cbcf0820ec9e00b519dff1a66df7520f30c6dd87b702fdec6898e642b4cc`, full `aa8a6a152dbb952a073ab4eb09c17b83f160533262ffdf1826a4a6f0fa9b8fdb`, NF_SHIP_EE:1654 ×1 in webroot index.

## 7. Carried gate evidence (not re-run, per brief)
- Unit 2413/0; Jenkins nova-fox-e2e #142 SUCCESS 265/0; stress ee1705-k4 rung 4 — as recorded in ~/workspace/nova-fox-restructure/consumer-ee1703-variants-trim/RESULT.md.

**Conclusion: the EE 1705 Variants trim ship record verifies end-to-end at EE 1707. The feature is cleared to CLOSE.**
