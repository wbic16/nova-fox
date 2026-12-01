# CLOSE EE 1793 — The Bouncer (monster stream) — RESULT: ALL-MATCH

Read-only verification, hub-side on aletheia-core via fleet-ssh.sh, at **EE 1793** (hub: now_unix=1796080065, 2026-11-30T17:07:45-06:00 CST, EE = floor((1796080065−1795327200)/420)+1 = 1793). Evidence: `verify.out` and `bouncer-count.out` in this directory; scripts `hub-verify.sh`, `runner.sh`, `check-bouncer.sh`. No edits to any repo, tree, staging slot, or webroot were performed (git fetch only; Jenkins queried read-only via builders token, token never printed — length 34 only; awsbox read-only via hub route). No unit/e2e re-run — this is a read-only CLOSE verification.

Ship record under verification: The Bouncer shipped at EE 1792 in consumer build demo178, land `46bb6f6a6407481b70801bd783d0fd24a5797ab9`, stamp `e3e9c39227dff607d647d8ead59eddb3ef031f08` (source: ~/workspace/nova-fox-restructure/consumer-ee1791-bouncer/RESULT.md).

## Verdict: ALL-MATCH — no mismatches

## 1. REBASE-NEEDED
- Grep across top-level *.md in ~/nf-repo (BUILD-QUEUE.md, JOY-BANTER-DRAFT-EMISE.md, JOY-BANTER.md, MR-ENTRY.md, README.md): **total 0 occurrences** — MATCH (expect 0).

## 2. Hub ~/nf-repo commit chain (after git fetch origin)
- origin/exo == ls-remote exo == stamp `e3e9c39227dff607d647d8ead59eddb3ef031f08` — MATCH. Exo has NOT moved past the EE 1792 stamp.
- Stamp parent (stamp^) = land `46bb6f6a6407481b70801bd783d0fd24a5797ab9` — MATCH.
- Land parent (land^) = prev `4d88d85d16e22a22ae87b9dd7cbbe72f46ff7f6c` (EE 1779 stamp) — MATCH.
- Land, stamp, and prev (4d88d85) are all ancestors of origin/exo (merge-base --is-ancestor exit 0 for each) — MATCH.
- Tracked-dirty count = **0** — MATCH. demo178 materialization in ~/nf-repo = **absent** — MATCH.

## 3. demo178 at stamp commit (via git show, no checkout)
- index.html sha256 `d2cf01a860e392398567655b5490a092e1e4f1d53b853989f5e8f44aa0aa3905` — MATCH to expected.
- lite.html sha256 `310bf73f45af8cfe1c1f6e8ae40653916a4f707b8dcb75e208e23dca55949da4` — MATCH to expected.
- game3.js sha256 `a7ded5cdba0331261210a3cf9ee67148bd2badffa1f56f98c803124351fde82e`; test3.mjs sha256 `f9ba00b7891b9268c9e71417c39e3c05e13530057bb1cfd8626e4936d77945f3`; world.js sha256 `744ce1ce1242ec7ec06e79f21557cd814e18cbe7d6367641a512f4c8172ad8b8` (test3/world match the producer record in the consumer RESULT) — observed.
- NF_SHIP_EE:1792 exactly **1×** in each of index.html, lite.html, game3.js; distinct NF_SHIP_EE values in each file = only `NF_SHIP_EE:1792`, no other value — MATCH.
- Bouncer pins — method: literal `grep -o` / `grep -n` on `git show <stamp>:builds/demo178/test3.mjs` (verify.out), plus a follow-up count in `bouncer-count.out`:
  - Literal `bouncer:` occurrences total = **48**.
  - `check("bouncer:` occurrences = **47** — MATCH to the expected 47 new bouncer checks.
  - The 48th literal is not a check: line 9776, `gameSrc.includes('bouncer: { name: "THE BOUNCER"')`, the source-string argument inside the intro-card pin at line 9775. Reconciled fully; no discrepancy.
  - Total case-insensitive `bouncer` occurrences in test3.mjs = 221 (observed).
- BOUNCER constants in world.js at stamp (git show, grep -n): **30× `BOUNCER`** — including the designed constants at lines 4881–4891: `BOUNCER_APEX_HANG_MS = 350`, `BOUNCER_BOUNCE_FRAMES = 47`, `BOUNCER_FRAME_MS = 1000/60`, `BOUNCER_STRIPE_COUNT = 9`, `BOUNCER_STRIPE_BASE_SPACING = 0.11`, `BOUNCER_STRIPE_DRIFT = 1.02`, `BOUNCER_SPRING_LEAD_MS = 180`, `BOUNCER_SPRING_HZ = 2400`, `BOUNCER_SPRING_GAIN = 0.12`, `BOUNCER_BOUNCE_HEIGHT = 0.85`, `BOUNCER_LANDING_COMPRESSION = 0`, plus the `bouncerCycleMs`/`bouncerArcAt`/`bouncerStripe*`/`bouncerSpring*` helpers (lines 4892–4926) — MATCH to design values in the consumer record. Lowercase `bouncer` in world.js = 57 occurrences (observed).

## 4. Jenkins (read-only, hub-side; NO job triggered)
- lastBuild = **#157, SUCCESS, building=False** — MATCH.
- Build #157 specifically: SUCCESS, building False — MATCH.
- nextBuildNumber = **158**; queue = **0 items** — MATCH.

## 5. Awsbox staging + webroot (via hub route, read-only)
Staging ~/fox-phext-launch/site/ carries EE 1792 — all MATCH:
- Full (nova-fox-full.html) sha256 `d2cf01a860e392398567655b5490a092e1e4f1d53b853989f5e8f44aa0aa3905` — MATCH to expected full hash.
- Slot index.html sha256 `6ace267a510b296180b01521081152423b27a8b8079e4bb9ecf92bf3f33a4562` — MATCH (differs from hub lite by exactly the recorded fullUrl patch, per ship record).
- Slot index and full each carry NF_SHIP_EE:1792 ×1 — MATCH. Full title "Nova Fox (EE1792)".
- assets/1792 = **56 files** — MATCH. Asset hashes: phext `4c00c3721686f07038c458b645fe567a660ad038ea37c7e0c01ea9cf79b67297`, phext.gz `8a49436901bb18e3e3ff86e321da66b333fd720b15b67538f42645b972805347`, manifest `5482df45ecb8d41505eaedeb8292406ca6f93f87538da07246d877acec96e441`, cover (assets/cover.jpg) `4509036b850d4d94970b4838e9b61b0a8cef2417e2bc83426f5c6584ce82faeb` — all MATCH.
- install.sh sha256 `dffa932a0cc3b0a616d971a709b051a81bbe5fa1c86198871d617607a082d1e9` — unchanged, MATCH.
- Slot variants/ = exactly {1405, 1659} — MATCH: 1405 = 56 files, index `3e58ed8d275c042f06f3afa5d7b4f9f17387e4d191e4e439c6ba00d60dad9dce`, full `3ce145506502c7797a4af1e26e624f83eddb7ca89eea1551e17aa52f82911871`; 1659 = 59 files, index `a4ff2a8cff01077c2c2d4028042226488d0e03b605059c69b8a19e0c14e51196`, full `060ae6457a9946373716922d67fc4a188ca0c9918d9db20a0ca86c57bda2f1d1` — all MATCH to the consumer RESULT / EE 1779 record.

Webroot currently carries installed EE 1779 — EE 1792 is staged, NOT installed:
- webroot index `f952bd27b9edc3c0b1eeb2b22bc69321e71fdd02d83e0f76649c380be5792ab5`, full `2f38f85d9bf23cb53d88fd4b6dcf7ecaa7677bd4b63620071f8f65e9f74e85fd`; NF_SHIP_EE:1779 ×1 in webroot index and full; full title "Nova Fox (EE1779)". This matches the ship record (webroot was the installed EE 1779 build at stage time and the consumer window did not write it). Installing EE 1792 remains Will's sudo step.

## 6. Hub measured time
- now_unix=1796080065, date 2026-11-30T17:07:45-06:00 (CST), EE computed = **1793** — matches this CLOSE tick's EE.

**Conclusion: the EE 1792 Bouncer / demo178 ship record verifies end-to-end at EE 1793. The pipeline item is cleared to CLOSE.**
