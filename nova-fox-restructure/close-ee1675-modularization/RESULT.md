# CLOSE EE 1675 — Modularization Step 1: music.js extraction (MUSIC-CORE out of game3.js) (shipped EE 1630, demo141) — RESULT

## Verdict: ALL-MATCH

No mismatches. All verification groups match the EE 1630 ship record, with expected supersessions / lineage notes (hub exo and awsbox staging now carry EE 1665; webroot still EE 1654; stamp/land not ancestors of origin/exo due to the EE 1634 ION CANNON fresh-repo import — none are mismatches).

- **Verification EE (hub-side): EE 1675** — computed on aletheia-core at 2026-11-30 03:20:04 CST (unix 1796030404; EE = floor((1796030404−1795327200)/420)+1 = 1675).
- Evidence class: **read-back**. Evidence: `verify.out`, `verify2.out`, `hub-verify.sh`, `hub-verify2.sh`, `run-verify.sh` in this directory. Read-only throughout: no edits to any repo, no commits, no pushes, no Jenkins triggers, no staging, no stamping, no awsbox writes.

## 1. Hub exo — MATCH
- `git fetch origin` exit 0 in ~/nf-repo on aletheia-core.
- origin/exo == ls-remote exo == **e28448347aebe8a37f5e6b790ada04bc7ffe8dc4** ("demo156: stamp NF_SHIP_EE:1665") — expected current head (EE 1665 stamp supersession of EE 1630, expected).
- ~/nf-repo tracked-dirty: **0** (only untracked entries: builds/demo28/, demo74/, demo75/, demo76/, and a stray hub-verify script).

## 2. REBASE-NEEDED — MATCH
- Per-file `grep -c 'REBASE-NEEDED'` across top-level *.md in ~/nf-repo (BUILD-QUEUE.md, JOY-BANTER-DRAFT-EMISE.md, JOY-BANTER.md, MR-ENTRY.md, README.md — all 0): **REBASE_TOTAL: 0**.

## 3. EE 1630 ship anchors — MATCH (lineage note)
- Stamp **a55d61ded7c84684d0b7b9b61b50f88fdd43c9b4**: `git cat-file -t` = commit in ~/nf-repo; subject "demo141: stamp NF_SHIP_EE:1630"; **parent is exactly land commit 305a03746832548448a74232aa25ab5dd927b4a9** (stamp_parent_equals_land: YES).
- Land **305a03746832548448a74232aa25ab5dd927b4a9**: `git cat-file -t` = commit; subject names the EE 1628 consumer land stacking F-GAME-93 + F-GAME-94 + F-GAME-96 + F-GAME-97 + **Modularization Step 1 music.js extraction from ee1624-mod-music-core d29ac63 (delta vs demo135@4cb8b3a: music.js NEW, game3.js, build3.py, test3.mjs)**.
- **~/nf-ship-ee1630 HEAD is exactly a55d61ded7c84684d0b7b9b61b50f88fdd43c9b4** (verified YES).
- **Lineage note (not a mismatch):** neither stamp nor land is an ancestor of origin/exo (`merge-base --is-ancestor` exit 1 for both) — the fresh exo lineage runs through the EE 1634 ION CANNON import (eb4345e → c443d5c → …). The pre-import objects are present in the shared object store of ~/nf-repo and were read via `git show` from the stamp commit.

## 4. demo141 at stamp commit a55d61d (via git show) — MATCH
- index.html sha256: **39a3e32d8744eb8853d24d9d68722ac72cae08cfcd79078f9ada0595501e726b** — exact match (6,525,186 B).
- lite.html sha256: **5ac9be44ba0d60c2767309c8827d91848250d03431b4e04ac3425551949fe892** — exact match (10,870 B).
- NF_SHIP_EE:1630 exactly **1×** in each of index.html, lite.html, game3.js; no other NF_SHIP_EE value in those three files.

## 5. Modularization Step 1 markers in demo141 at the stamp — MATCH
- **music.js EXISTS at the stamp** (3,404 B, sha256 8351390cc3185af7ecca049d9d02e4aa72e05829a818f90286a9671696455b7f): **64 lines**; exactly **17 `export ` declarations** for exactly the expected 17 symbols, each declared exactly once: MUSIC_BUS_GAIN, MUSIC_DUCK_DB, MUSIC_DUCK_ATTACK_S, MUSIC_DUCK_RELEASE_S, MUSIC_XFADE_S, MUSIC_TRANSIT_XFADE_S, MUSIC_SUSTAIN_DB, MUSIC_TRACK_BY_REALM, MUSIC_FIGHT_FILE, MUSIC_TRANSIT_FILE, musicTrackForRealm, musicResolveState, musicDuckDbFor, musicBusGainFor, musicDbToGain, musicBarPhase, musicStem (exported-names set equality: True). **MUSIC-CORE-BEGIN / MUSIC-CORE-END markers present inside music.js**: the marker lines are at line 19 (`// MUSIC-CORE-BEGIN — pure helpers; test3.mjs extracts this block`) and line 64 (`// MUSIC-CORE-END`); each string also occurs once in the line-14 header prose, for 2 raw occurrences each.
- **game3.js at the stamp: 0 declarations of the 17 moved symbols** (per-symbol declaration count 0 for all 17; total 0; `const MUSIC_` count 0). The one `function music…` line is line 953 `function musicState() { return music.state(); }` — engine glue, not one of the 17 moved symbols. The seam comment "The pure music core lives in music.js (Modularization Step 1" is present exactly **1×**. MUSIC-CORE-BEGIN count **0**, MUSIC-CORE-END count **0** in game3.js.
- **build3.py at the stamp:** line 64 `musiccore = re.sub(r"^export ", "", read("music.js"), flags=re.M)` — the `musiccore` export-stripped read of music.js is present. Parts ordering read directly from the `parts` list (verify2.out, lines 376–381): the mp part (banner "multiplayer presence … (source: mp.js)" + the mp.js export-stripped read) is followed immediately by the music part (banner "// ===== music core: bus, duck, state order, track map (source: music.js) =====" + `musiccore`), followed immediately by the game part (banner "// ===== game (source: game3.js) =====" + `music_js + read("game3.js")`) — **"music" sits immediately before "game", after "mp"**. Lite `PART_NAMES` contains the sequence `"shiplog", "mp", "music", "game"` (PART_NAMES tail: `"feedback", "shiplog", "mp", "music", "game"`).
- **test3.mjs at the stamp:** direct import of the music symbols from `"./music.js"` present (import block ending line 175 `} from "./music.js";`); the imported names are exactly the expected 17 (set equality: True). The updated adjacency pin asserting `'"shiplog", "mp", "music", "game"'` is present (line 5694, inside the "mp: build3 carries the mp part in the parts and the package names" check).
- **_built_module3.mjs present at the stamp** (6,457,099 B): each of the 17 moved symbols declared **exactly once** (all 17 counts = 1).
- **Ship arithmetic: 2279 = 2205 + 13 (F93) + 18 (F94) + 17 (F96) + 26 (F97) + 0 (modularization — extraction added no checks, count preserved)** — stated; unit NOT re-run.

## 6. Persistence in current head demo156 (origin/exo) — MATCH
- demo156 **music.js present**: 64 lines, exactly the same 17 exports (set equality: True), MUSIC-CORE-BEGIN/END markers present (marker lines as in demo141; 2 raw occurrences each including header prose).
- demo156 game3.js: seam comment present exactly **1×**; **0** moved-symbol declarations; MUSIC-CORE-BEGIN/END counts 0.
- demo156 build3.py: `musiccore` read present; parts ordering identical (mp part lines 377–378 → music core banner + `musiccore` lines 379–380 → game part lines 381–382; a telemetry part was appended after game by later work); Lite PART_NAMES contains `"shiplog", "mp", "music", "game"` (followed by `"telemetry"` from later work).
- demo156 test3.mjs: direct import from `"./music.js"` present with exactly the same 17 imported names; adjacency pin present.
- demo156 files carry NF_SHIP_EE:1665 ×1 (index.html, lite.html, game3.js), no other NF_SHIP_EE value in those files.

## 7. Awsbox via hub route, read-only — MATCH (EE 1665 supersession expected)
Staging slot ~/fox-phext-launch/site/ carries EE 1665:
- Full (nova-fox-full.html) sha256: **f6286104d31f35d9dee29f78aa5e4526144d7b96f8f83fa625e774a5903a1d2a** — exact expected match; slot index sha256 9af3c06b7b24dc44e78cca3452610a69ef49cfb8f97bb09483e617785c90e5b9; index and full each NF_SHIP_EE:1665 ×1.
- assets/1665 present with **56 files**.
- install.sh sha256: **dffa932a0cc3b0a616d971a709b051a81bbe5fa1c86198871d617607a082d1e9** — exact expected match.

Webroot /sites/web/fox.phext.io — still installed EE 1654:
- Full sha256 **aa8a6a152dbb952a073ab4eb09c17b83f160533262ffdf1826a4a6f0fa9b8fdb** — exact expected match; index sha256 dba8cbcf0820ec9e00b519dff1a66df7520f30c6dd87b702fdec6898e642b4cc; index and full each NF_SHIP_EE:1654 ×1; **no variants/ in webroot**.

## 8. Jenkins nova-fox-e2e, read-only via hub builders token — MATCH
- Token read hub-side from /root/ldap-credentials.txt via sudo -n; length **34** only reported, token never printed.
- lastBuild **#134, result SUCCESS, building false**; lastCompletedBuild #134; lastSuccessfulBuild #134; **nextBuildNumber 135**; **queue count 0**.

## 9. Carried gate counts (from the EE 1630 ship record, NOT re-run)
- Unit: **2279 passed / 0 failed**.
- Jenkins nova-fox-e2e **#127 SUCCESS, 265 passed / 0 failed**.
