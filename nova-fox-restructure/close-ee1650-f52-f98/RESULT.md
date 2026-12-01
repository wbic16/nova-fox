# CLOSE verification EE 1650 — F-GAME-52 + F-GAME-98 (shipped EE 1648, demo148) — READ-ONLY

**Verdict: ALL-MATCH** (ship record intact; one literal-string naming note below, not a mismatch).
Verified hub-side on aletheia-core at **EE 1650** (hub clock 2026-11-30 00:26:40 CST, unix 1796020000; EE = floor((1796020000−1795327200)/420)+1 = 1650). Evidence: `verify.out` (main pass), `verify2.out` (supplemental license markers); scripts `hub-verify.sh`, `hub-verify2.sh`, `run-verify.sh` in this directory. No edits, commits, pushes, stamps, staging, Jenkins triggers (GET only), webroot writes, spends, or publishes were performed.

Checked against: `~/workspace/nova-fox-restructure/consumer-ee1645-window/RESULT.md` and the EE 1645–1648 entry in `~/workspace/nova-fox-restructure/DEV-LOOP-LOG.md`.

## 1. Git / exo — MATCH
- `origin/exo` == `git ls-remote origin refs/heads/exo` == **50a198764a5ce7dd7d912435d7532966b8c742ec**, subject `demo148: stamp NF_SHIP_EE:1648` — exactly the expected stamp commit. **0 commits on origin/exo after the stamp** (stamp is an ancestor of origin/exo; rev-list count after it = 0), so HEAD has NOT moved beyond the ship.
- Stamp commit's parent == **faadba3b082fc412a86d0933e02c489469676654** (the expected land commit; subject records the stacked F52→F98 landing + demo147 door-harness fix).
- Note on local checkout: `~/nf-repo`'s working checkout sits on producer branch `ee1613-recoil-aggression` @ b3de164 with tracked-dirty 0 — this is the ship record's own recorded state ("~/nf-repo main checkout untouched throughout"), not the exo head; exo itself is verified via origin/ls-remote above.
- **REBASE-NEEDED total across top-level `*.md` in ~/nf-repo == 0** (BUILD-QUEUE.md, JOY-BANTER-DRAFT-EMISE.md, JOY-BANTER.md, MR-ENTRY.md, README.md all 0).

## 2. demo148 at the stamp commit — MATCH (HEAD-independent, via `git show 50a1987:…`)
- `index.html` sha256 **fd4f10ac95f2c370618f416ae53d2b973b7c2f32511bd984a01b1ac1db608967** ✓, exactly **1× NF_SHIP_EE:1648** (and no other NF_SHIP_EE token) ✓
- `lite.html` sha256 **bcb37c6fd2f055c215c39ff2d1b0050a93d25659897a4d6d478dbaf54c24f03a** ✓, exactly **1× NF_SHIP_EE:1648** ✓
- On-disk ship worktree `~/nf-ship-ee1648/builds/demo148` matches both hashes exactly. (The consumer worktree `~/nf-consumer-ee1645` holds the pre-stamp landed tree, index 671ebc18…, as recorded in the ship RESULT §2 — expected, not a discrepancy.)

## 3. Features present at the stamp commit — MATCH
Counts are `grep -o` occurrences in the stamp-commit tree:
- **F-GAME-52 Portal Slice 1:** `F-GAME-52` — index 18, game3.js 7, world.js 11, test3.mjs 36; `yawFacing` — index 2, game3.js 1, world.js 1, test3.mjs 4; `portal-arrival` — test3.mjs 17 (0 in the built index/sources; the arrival marker lives in the test source). Nonzero overall ✓
- **F-GAME-98 license-key dialog:** `F-GAME-98` — index 10, game3.js 8, test3.mjs 24, page3.html 2; `authprompt` — index 9, game3.js 5, test3.mjs 20, page3.html 4; supplemental (verify2.out): `eco-key` — index 4, game3.js 2, page3.html 2; `license` — index 50, game3.js 28, test3.mjs 16; `isTypingTarget` (the EE 1626 fix helper) — index 2, game3.js 2, test3.mjs 8. Nonzero ✓
  - Naming note: the literal string `licenseKey` occurs 0× in the game tree (also `ecoKey`/`verifyKey` 0×). That name belongs to the Gumroad rich-content block (per ship RESULT §6), not the in-game code, which uses `eco-key`/`authprompt`. Feature presence is established by the markers above; this is not a mismatch.
- **Door-harness fix:** `cdp_test3.mjs` at the stamp commit contains `doorSnap` ×3 (definition line 854 + two call sites, lines 866/873) ✓

## 4. Awsbox staging (via hub route) — MATCH, not superseded
Slot `~/fox-phext-launch/site/` still holds the EE 1648 build:
- full `nova-fox-full.html` sha256 **fd4f10ac95f2c370618f416ae53d2b973b7c2f32511bd984a01b1ac1db608967** ✓
- slot `index.html` sha256 **2342a1640f2efd7d72069ef000cceb4e4a2554138386fd6270a8694d4c86b459** ✓ (lite + recorded fullUrl slot patch)
- slot index and full each carry exactly 1× NF_SHIP_EE:1648 ✓
- `assets/1648/nova-fox.phext` **d22682be1fc40dd06a1f11ec24d299d4c474ffaaa1bfdf5b5449d8f72f89cdc7** ✓
- `assets/1648/nova-fox.phext.gz` **a25dda48ed4de9f3370a560129d122c825dd2d54672b20e5af5dafa852be5556** ✓
- `assets/1648/manifest.json` **d86bcc7037589e4757621c044d9ae394dc71a4e518b714fe1b0af273dd579536** ✓
- cover **4509036b850d4d94970b4838e9b61b0a8cef2417e2bc83426f5c6584ce82faeb** ✓ (found at `assets/cover.jpg` in the slot; there is no top-level `cover.jpg` in the slot — path note only, hash matches)
- `assets/1648/` present with **56 files** ✓ (expected 56)

## 5. Webroot (read-only) — EE 1630, EE 1648 NOT installed
`/sites/web/fox.phext.io`: index sha256 6347db02…5872, full 39a3e32d…26b, both exactly 1× **NF_SHIP_EE:1630**; `assets/1630` present, no `assets/1648`. Identical to the ship-time state — Will has not run his install step yet. Reported as actual state, not a failure.

## 6. Jenkins nova-fox-e2e (read-only GET) — MATCH
Builders token read hub-side from `/root/ldap-credentials.txt` (value never printed/recorded; length 34 only).
- lastBuild **#131, result SUCCESS**, building=false (timestamp 1796018776269)
- lastCompletedBuild #131, lastSuccessfulBuild #131, **nextBuildNumber 132**, inQueue false
- No newer builds since the ship-time gate run of record (#131 SUCCESS 265/0 per the ship record; this GET confirms number/result, the 265/0 counts are from the ship record's console evidence).

## Summary
Every expected hash, commit, token count, marker set, staging file, and Jenkins value matches the EE 1648 ship record. Webroot still serves EE 1630 (install pending, Will's step). demo148 itself is unchanged at the stamp commit and exo has not advanced past it.
