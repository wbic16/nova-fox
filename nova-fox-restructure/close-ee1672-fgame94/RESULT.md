# CLOSE EE 1672 — F-GAME-94 HP bars on monsters and the boss (shipped EE 1630, demo141) — RESULT

## Verdict: ALL-MATCH

No mismatches. All verification groups match the EE 1630 ship record, with expected supersessions noted (hub exo and awsbox staging now carry EE 1665; webroot still EE 1654 — none are mismatches).

- **Verification EE (hub-side): EE 1672** — computed on aletheia-core at 2026-11-30 02:58:26 CST (unix 1796029106; EE = floor((1796029106−1795327200)/420)+1 = 1672).
- Evidence class: **read-back**. Evidence: `verify.out`, `hub-verify.sh`, `run-verify.sh` in this directory. Read-only throughout: no edits to any repo, no commits, no pushes, no Jenkins triggers, no staging, no stamping, no awsbox writes.

## 1. Hub exo — MATCH
- `git fetch origin` exit 0 in ~/nf-repo on aletheia-core.
- origin/exo == ls-remote exo == **e28448347aebe8a37f5e6b790ada04bc7ffe8dc4** ("demo156: stamp NF_SHIP_EE:1665") — expected current head (EE 1665 supersession, expected).
- ~/nf-repo tracked-dirty: **0** (only untracked entries: builds/demo28/, demo74/, demo75/, demo76/, and a stray hub-verify script).

## 2. EE 1630 ship record anchors — MATCH (stamp reachable; lineage note)
- Stamp **a55d61ded7c84684d0b7b9b61b50f88fdd43c9b4**: `git cat-file -t` = commit in ~/nf-repo; subject "demo141: stamp NF_SHIP_EE:1630"; **parent is exactly land commit 305a03746832548448a74232aa25ab5dd927b4a9**.
- Land **305a03746832548448a74232aa25ab5dd927b4a9**: `git cat-file -t` = commit; subject names the EE 1628 consumer land of F-GAME-94 HP bars from ee1624-fgame94-rebase 8ce1551 (delta vs demo136: world.js, game3.js, page3.html, test3.mjs) stacked with F-GAME-93 / F-GAME-96 / F-GAME-97 / modularization.
- **Lineage note (not a mismatch):** neither stamp nor land is an ancestor of origin/exo in the fresh repo (`merge-base --is-ancestor` exit 1 for both) — the fresh exo lineage runs through the EE 1634 ION CANNON import (eb4345e → c443d5c → …). The pre-import objects are nevertheless present in the shared object store of ~/nf-repo, and **~/nf-ship-ee1630 HEAD is exactly a55d61ded7c84684d0b7b9b61b50f88fdd43c9b4** (verified YES).

### demo141 at stamp commit a55d61d (via git show) — MATCH
- index.html sha256: **39a3e32d8744eb8853d24d9d68722ac72cae08cfcd79078f9ada0595501e726b** — exact match (6,525,186 B).
- lite.html sha256: **5ac9be44ba0d60c2767309c8827d91848250d03431b4e04ac3425551949fe892** — exact match (10,870 B).
- NF_SHIP_EE:1630 exactly **1×** in each of index.html, lite.html, game3.js; no other NF_SHIP_EE value in those three files.

### F-GAME-94 markers in demo141 — MATCH
- Occurrence counts (`grep -o 'F-GAME-94'`): **game3.js ×5, page3.html ×1, test3.mjs ×19, world.js ×2, index.html ×8** (lite.html ×0).
- game3.js lines: 4886 "one HP bar sprite per fighting monster, world-anchored"; 5629 `barSeen` Set; 5634 `syncHpBarSprite(m)` call; 5811 bar-clears-with-fight; 9813 boss HUD-anchored bar comment.
- page3.html line 118: boss HP bar comment (HUD-anchored in #topcenter); `#bossbar` CSS line 121, `<div id="bossbar">` with boss-name / boss-track / boss-fill / boss-hpnum "HP 30 / 30" line 833.
- world.js lines: 690 header "F-GAME-94: monster HP bars"; 2874 `spawnHp` ternary (guardian 30, husk 4, etc.) with F-GAME-94 scale comment; 2914 `hp: spawnHp, maxHp: spawnHp`.
- test3.mjs: pin block header line 13522. **Exactly 18 check names** beginning/containing `F-GAME-94` — spawn-records-maxHp, show-rule no-bar-before-fight, show-rule bar-stands-once-engaged, one-paw-strike fill 2/3, two-paw-strikes 1-segment, hits-remaining reads weapon, damage-2 reads 2 hits on husk, damage-2 blow halves husk, clear-rule death, clear-rule disengage, clear-rule fight-over, training wisp, guardian hp 30/maxHp 30, prominence-rule boss bar 2×, ten paw strikes guardian fill 20/30, plus 3 source pins (world-anchored sprite per monster, boss HUD-anchored mirrored in syncHud, fox HP idiom hearts cyan/deep-blue). **+18 pins — exact expected count.**
- HP-bar specific markers (demo141):
  - game3.js: `syncHpBarSprite` ×2, `hpBarSprites` ×5, `bossbar` ×1, `monsterMaxHp` ×0, `spawnHp` ×0
  - page3.html: `syncHpBarSprite` ×0, `hpBarSprites` ×0, `bossbar` ×2, `monsterMaxHp` ×0, `spawnHp` ×0
  - test3.mjs: `syncHpBarSprite` ×1, `hpBarSprites` ×1, `bossbar` ×1, `monsterMaxHp` ×5, `spawnHp` ×0
  - world.js: `syncHpBarSprite` ×0, `hpBarSprites` ×0, `bossbar` ×1, `monsterMaxHp` ×2, `spawnHp` ×3 — includes `export function monsterMaxHp(kind)` line 720 and `monsterHpBar` logic lines 713–725
  - index.html (assembled): `syncHpBarSprite` ×2, `hpBarSprites` ×5, `bossbar` ×4, `monsterMaxHp` ×2, `spawnHp` ×3
- Ship arithmetic confirmed: **2279 = 2205 + 13 (F93) + 18 (F94) + 17 (F96) + 26 (F97) + 0 (modularization)**.

### Feature persistence in current head demo156 (origin/exo) — MATCH
- Same F-GAME-94 counts as demo141: game3.js ×5, page3.html ×1, test3.mjs ×19, world.js ×2, index.html ×8, lite.html ×0 — and **all 18 F-GAME-94 check names** present unchanged in demo156 test3.mjs. HP markers in demo156 match demo141 per-file (game3: syncHpBarSprite 2 / hpBarSprites 5 / bossbar 1; world: monsterMaxHp 2 / spawnHp 3 / bossbar 1; test3: monsterMaxHp 5). demo156 files carry NF_SHIP_EE:1665 ×1 (index/lite/game3).

## 3. REBASE-NEEDED — MATCH
- Per-file `grep -c 'REBASE-NEEDED'` across top-level *.md in ~/nf-repo (BUILD-QUEUE.md, JOY-BANTER-DRAFT-EMISE.md, JOY-BANTER.md, MR-ENTRY.md, README.md — all 0): **REBASE_TOTAL: 0**.

## 4. Awsbox via hub route, read-only + Jenkins — MATCH (EE 1665 supersession expected)
Staging slot ~/fox-phext-launch/site/ carries EE 1665:
- Full (nova-fox-full.html) sha256: **f6286104d31f35d9dee29f78aa5e4526144d7b96f8f83fa625e774a5903a1d2a** — exact expected match; slot index sha256 9af3c06b7b24dc44e78cca3452610a69ef49cfb8f97bb09483e617785c90e5b9; index and full each NF_SHIP_EE:1665 ×1.
- assets/1665 present with **56 files**.
- install.sh sha256: **dffa932a0cc3b0a616d971a709b051a81bbe5fa1c86198871d617607a082d1e9** — exact expected match.

Webroot /sites/web/fox.phext.io — still installed EE 1654:
- Full sha256 **aa8a6a152dbb952a073ab4eb09c17b83f160533262ffdf1826a4a6f0fa9b8fdb** — exact expected match; index sha256 dba8cbcf0820ec9e00b519dff1a66df7520f30c6dd87b702fdec6898e642b4cc; index and full each NF_SHIP_EE:1654 ×1; **no variants/ in webroot**.

Jenkins nova-fox-e2e, read-only via hub builders token:
- Token read hub-side from /root/ldap-credentials.txt via sudo -n; length **34** only reported, token never printed.
- lastBuild **#134, result SUCCESS, building false**; lastCompletedBuild #134; lastSuccessfulBuild #134; **nextBuildNumber 135**; **queue count 0**.

## 5. Carried gate counts (from the EE 1630 ship record, NOT re-run)
- Unit: **2279 passed / 0 failed**.
- Jenkins nova-fox-e2e **#127 SUCCESS, 265 passed / 0 failed**.
