# Consumer EE 1555 (PILLAR + audio cues + attack anim) — RESULT: FAIL — gates failed, nothing staged

## Verdict
**FAIL — consumer build demo105 did NOT ship.** Unit gate passed fully, but Jenkins nova-fox-e2e #113 returned FAILURE with **3 new failure names** vs the lineage baseline (#107/#112: 265 passed / 0 failed, empty failure set). Per the Consumer Gate Standard (EE 1088) the build is blocked; the failures are charged to the consumer build, not to the merged features. **Nothing was stamped, nothing was staged, Jenkins was triggered exactly once and not re-triggered, and no retry/tweak was attempted.**

- Unit: **1915 passed / 0 failed** (combined demo105, hub-side `node test3.mjs`, exit 0 — exactly the expected 1896 PILLAR baseline + 16 audio + 3 attack; re-confirmed 1915/0 on the rebuilt tree)
- Jenkins: **nova-fox-e2e #113 — FAILURE**, queue item **755**, triggered exactly once via builders-token REST hub-side (token read hub-side from /root/ldap-credentials.txt, never printed/logged/recorded; length 34 only), params TREE=builds/demo105, HARNESS=cdp_test3.mjs, PORT=9605 (verified free), duration **412,141 ms**
- E2E: **262 passed / 3 failed** (E2E-SUMMARY). New failure names vs baseline (all 3 are new — baseline set is empty):
  1. `narration is embedded: all 25 Joy beats ready (demo22 — N-03 in both schemes, none for the silent beats)`
  2. `fox vision: a familiar beyond subspace range stays dark`
  3. `console: slope probe crosses on a standable rise (the carve)` (sub-line: "the fox went down mid-probe — no crossing measured.")
- **Already-pushed note (plain):** the consumer merge commit was committed and pushed to exo BEFORE the Jenkins gate ran, per this window's prescribed order. Merge commit **6e951a050e5b9fbe7647d7ca6b957c141596c9f4**, push range 2bb1abd5dc7d884f5f117f6d5cc306b073bcd68b → 6e951a050e5b9fbe7647d7ca6b957c141596c9f4 on exo, never forced; ls-remote read-back matches; ~/nf-repo fast-forwarded. The features are therefore landed on exo but **NOT shipped** — demo105 on exo still carries the pre-ship token NF_SHIP_EE:1532 (exactly 1×), no stamp commit exists, and the awsbox slot still holds the EE 1532 build. No REBASE-NEEDED flags: both feature deltas applied cleanly (see Landing).
- Diagnostic note (not a verdict change): failure 1 sits next to this window's own change — the combined build embeds 37 narration beats (27 in manifest) after the audio delta added BEAT-wash / BEAT-sandmelt to EXPECTED_BEATS, while the e2e narration check inherited from demo103 still asserts the 25-beat shape; failures 2–3 are in fox-vision / slope-probe areas neither feature touched. Root-causing is the next tick's work, not this consumer's — no re-trigger was made.

## 1. Recon (recon.out) — PASS
- ~/nf-repo HEAD == origin/exo == ls-remote == 2bb1abd5dc7d884f5f117f6d5cc306b073bcd68b, branch exo, tracked-dirty 0 (pre-existing untracked only). Exo had NOT moved since EE 1554.
- PILLAR chain containment: 0cc9027, 615cbf1, f3aaf6d, 2bb1abd all ancestors of HEAD; HEAD IS 2bb1abd — MR #1 needed no landing, verified only.
- Feature branches verified: origin/ee1551-audio-cues == 17256c9be6a85ff90c3555e73a642e07ef8d30ac, origin/ee1551-attack-anim == 6465f79f0099f0b86e782dd47724a0fe27614acd, both parented on 2bb1abd.
- REBASE-NEEDED total across top-level *.md in ~/nf-repo: **0**.
- Tree-number verification: demo105 absent on exo, on both feature branches, and in every hub worktree (demo104 taken in both producer worktrees ~/nf-ee1551-audio and ~/nf-ee1551-attack) → combined tree = **builds/demo105**. demo106–108 also free.
- Jenkins idle at recon (busy 0, queue 0), lastBuild #112 SUCCESS 472,485 ms, next 113. Port 9605 free (9605–9610 all free; 9605 chosen, saved hub-side).
- demo103 index sha256 8941428b72735f8a70f60e0b1bb8883dd82da827eed3dc50f9fb48fa7cac7fe5, NF_SHIP_EE:1532 ×1, title "Nova Fox (EE1532)".
- Awsbox BEFORE: staging index b40a1b7a7b38f07794041480381b97fd7e88793053329c2cb33c51982c39739c, full b21f58f51f1e7133c52acfebb29341280b750cca23b0f091e3a931f5c9cd60bd, cover 4509036b850d4d94970b4838e9b61b0a8cef2417e2bc83426f5c6584ce82faeb, NF_SHIP_EE:1532 ×1, assets top 1532. Webroot BEFORE: identical hashes (index b40a1b7a…, full b21f58f5…), assets top 1532.

## 2. Landing (build.out, build2.out, build3.out, probe.out, commit.out)
- MR 1 — THE PILLAR: no landing; chain already the exo head (verified above).
- MR 2 + MR 3 — combined tree: fresh consumer worktree ~/nf-consumer-ee1555 at 2bb1abd; `cp -a builds/demo103 builds/demo105`. First attempt (build.out) used branch diffs — they are whole-tree creation patches (demo104 does not exist at the base), `git apply` refused them ("already exists in working directory"), nothing applied, unit stayed 1896/0; that attempt changed nothing and was discarded.
- Correct landing (build2.out): three-way `git merge-file` per hand-edited file, base = demo103 version. Audio delta first (game3.js, world.js, test3.mjs, build3.py — all exit 0, **0 conflicts**), then attack delta (game3.js, test3.mjs — exit 0, **0 conflicts**; disjoint regions confirmed in practice). Markers verified: ATTACK_ANIM_SCALE = 0.5 present (5 refs), "wash your hands" and "you made sand melt" cues present in game3.js + test3.mjs; `node --check` clean.
- Audio source assets (probe.out found them): narration sources live at repo root `audio/narration-audio-joy/` (build3.py reads HERE.parent.parent/audio), not inside the tree. Landed from the audio worktree (build3.out): beat-wash.mp3, beat-sandmelt.mp3, MANIFEST.md (+2 rows). First rebuild without them failed build3.py's EXPECTED_BEATS assertion (named, not smoothed over); after landing them the build is healthy: **"narration: 37 beats embedded, 27 in manifest"**, no NOT FOUND warnings (the "intro film: NOT EMBEDDED" line is the standing Play 1 / EE 1232 drop, present in healthy lineage builds).
- Combined demo105: index.html sha256 9d75ed75b244ef63c39cee12096d2675cedebf6bf59f9a15f93c33952d59a8af, NF_SHIP_EE:1532 ×1 (unstamped), BEAT-wash / BEAT-sandmelt embedded ×5 each.
- Merge commit: **6e951a050e5b9fbe7647d7ca6b957c141596c9f4** — 1,286 files (new builds/demo105 tree + 3 audio source files), pushed 2bb1abd → 6e951a0 to exo, never forced; both feature branches left as-is (ls-remote re-verified at the end: audio 17256c9…, attack 6465f79…).

## 3. Gates (gates.out, poll.out) — FAIL
- Unit on the combined tree: **1915/0** (build2.out pre-rebuild and build3.out post-rebuild, both exit 0).
- Jenkins nova-fox-e2e #113: **FAILURE, 262 passed / 3 failed**, duration 412,141 ms, queue item 755. Failure-name set = the 3 names in the Verdict; baseline (#107/#112) set is empty → **3 new failure names → Consumer Gate Standard NOT met.** Triggered exactly once; not re-triggered.

## 4. Stamp + stage — NOT DONE (gate failure)
- No NF_SHIP_EE stamp was computed or applied; no stamp commit; no staging. demo105 remains at NF_SHIP_EE:1532.
- Awsbox AFTER (verify.out) == BEFORE, byte for byte: staging index b40a1b7a7b38f07794041480381b97fd7e88793053329c2cb33c51982c39739c, full b21f58f51f1e7133c52acfebb29341280b750cca23b0f091e3a931f5c9cd60bd, cover 4509036b850d4d94970b4838e9b61b0a8cef2417e2bc83426f5c6584ce82faeb, NF_SHIP_EE:1532 ×1, assets top 1532 (no new assets dir). **Webroot NOT written**: before/after identical (index b40a1b7a…, full b21f58f5…, assets top 1532).
- Final hub state: ~/nf-repo HEAD == origin/exo == ls-remote == 6e951a050e5b9fbe7647d7ca6b957c141596c9f4, tracked-dirty 0; consumer worktree clean at the merge commit.
- No install command is offered — nothing shipped this window.

## Evidence files (this directory)
RESULT.md, recon.out, build.out (failed first landing attempt, kept), build2.out, build3.out, probe.out, commit.out, gates.out, poll.out, verify.out, hub-*.sh, run-*.sh. Hub-side: /tmp/e2e113-console.txt, /tmp/unit-ee1555c.log, /tmp/audio-ee1555.patch + /tmp/attack-ee1555.patch (the refused creation patches from attempt 1).
