# CLOSE verification EE 1655 (verified EE 1656) — F-GAME-105 dance emote — ALL-MATCH on ship record, with one post-ship change: webroot now INSTALLED EE 1654

Read-only hub-side verification on aletheia-core via fleet-ssh.sh (script: hub-verify.sh, runner: run-verify.sh, raw output: verify.out). No repo, log, staging, or webroot state was modified; nothing pushed. Hub clock at verify: 2026-11-30 07:09:43 UTC / 01:09:43 CST, EE_NOW=1656.

## Verdict
**ALL-MATCH** for items 1–4 and 6 against the consumer EE 1651 window ship record (demo153, SHIP_EE 1654). Item 5: staging still carries EE 1654 exactly as shipped; **webroot has changed since ship time — it now carries EE 1654 (installed), no longer EE 1648.** That is a post-ship install, not a ship-record deviation.

## 1. exo head — MATCH, exo has NOT moved
- origin/exo == ls-remote exo == **23ff4babad9d328b436ce1285331a20bd5a185da** ("demo153: stamp NF_SHIP_EE:1654")
- stamp parent == **60b1f6009eeece1ee4ff7decd652a23c5d4a56bf** (land commit) — exact
- commits on origin/exo after stamp: **0**; stamp is ancestor of origin/exo (rc 0)
- ~/nf-repo tracked-dirty: 0 (checked-out HEAD is unrelated branch ee1613-recoil-aggression @ b3de164 — all checks done via origin/exo / git show at the stamp commit, HEAD-independent)
- Note: fetch surfaced a new remote branch `ee1652-fgame114-guardian-wall` — exo itself unchanged.

## 2. demo153 at stamp commit 23ff4ba — MATCH
- index.html sha256 **aa8a6a152dbb952a073ab4eb09c17b83f160533262ffdf1826a4a6f0fa9b8fdb** (6,533,945 B) — exact
- lite.html sha256 **81762fb481082963c102a1bfa575092d7d63c841e52eabe46c0e5ca4ac1d1343** — exact
- NF_SHIP_EE:1654 count: index.html **1**, lite.html **1**, game3.js **1** — exactly 1× each; no other NF_SHIP_EE value present in any of the three
- On-disk ship worktree ~/nf-ship-ee1654/builds/demo153 matches the stamp hashes; consumer worktree ~/nf-consumer-ee1651 holds the pre-stamp build (index 8af73262…, NF1654 ×0) as expected; ~/nf-repo/builds/demo153 absent (gate materialization removed, as recorded)

## 3. F-GAME-105 dance markers in demo153 at stamp — PRESENT
Counts are `grep -o` occurrences.
- game3.js: DANCE_MS **4** (definition line 11572: `const DANCE_MS = 2400;` — value 2400 confirmed), tryDance **3** (def 11574; BIND.dance dispatch 12407; mpDance probe 14371), BIND.dance **1**, Numpad0 **1** (line 2264: dance binding def `"Numpad0"`, F-GAME-105 comment), mpDance **1**, case-insensitive "dance" 41
- index.html (built): DANCE_MS 4, tryDance 3, BIND.dance 1, Numpad0 1, mpDance 1
- test3.mjs: DANCE_MS 3, tryDance 2, BIND.dance 2, Numpad0 3, mpDance 1

## 4. REBASE-NEEDED — 0
Grep across ~/nf-repo top-level *.md (prior verifier method): BUILD-QUEUE.md 0, JOY-BANTER-DRAFT-EMISE.md 0, JOY-BANTER.md 0, MR-ENTRY.md 0, README.md 0 — **REBASE_TOTAL: 0**. No flag stands for F-GAME-105 or any other item by this method.

## 5. Awsbox (via hub route) — staging MATCH; webroot NOW EE 1654 (installed post-ship)
Staging slot ~/fox-phext-launch/site/ — still EE 1654, exactly as shipped:
- full (nova-fox-full.html) sha256 **aa8a6a152dbb952a073ab4eb09c17b83f160533262ffdf1826a4a6f0fa9b8fdb** — exact both-ends hash from the ship record
- slot index (lite + fullUrl patch) sha256 **dba8cbcf0820ec9e00b519dff1a66df7520f30c6dd87b702fdec6898e642b4cc** — exact; `"fullUrl": "nova-fox-full.html"` confirmed
- index and full each NF_SHIP_EE:1654 ×1; assets/1654 present, **56 files**; assets/1654 hashes match ship record: phext 6e8a25af…, phext.gz 970b2595…, manifest 59fabcc5…
- Minor note: `cover.jpg` is not at the staging site root (sha256sum: No such file) — it lives under assets/ (assets/ listing ends with cover.jpg); the ship record's cover hash was for the assets copy. Not a ship deviation.
- install.sh sha256 6ea8dbd93bc2556ee6be01e47d86143c6302b4fa9adffac6359a9825dd83deec — unchanged

Webroot /sites/web/fox.phext.io — **CHANGED since ship time: now EE 1654, installed.**
- At ship time (EE 1654 window) webroot was still EE 1648. At this verify (07:09 UTC) webroot index == dba8cbcf… (the staged slot index, byte-identical), full == aa8a6a15…, both NF_SHIP_EE:1654 ×1, assets/1654 present (assets/1648 also still present). File mtimes 07:08 UTC — install ran ~1 minute before this verification, i.e. Will's install step has been executed. The staged build is now also the live build.

## 6. Jenkins nova-fox-e2e — MATCH
Read via builders-token REST hub-side (token read from /root/ldap-credentials.txt hub-side, length 34 only, never printed/logged).
- lastBuild **#132, SUCCESS, building=false**; lastCompletedBuild #132; lastSuccessfulBuild #132
- nextBuildNumber **133**; inQueue false; **queue items: 0**

## Evidence files (this directory)
RESULT.md, hub-verify.sh, run-verify.sh, verify.out (full raw hub output).
