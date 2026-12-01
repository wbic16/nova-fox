# Nova Fox MERGE-READY (producer verification) — The Small One (F-GAME-90 §4 item 4, monster stream) — demo179

EE: 1804 (computed at run start: unix 1796084648, EE = floor((1796084648−1795327200)/420)+1 = 1804)
Item: The Small One, tree demo179, hub worktree ~/nf-build-ee1797 on aletheia-core, branch ee1797-smallone, feature commit 827077b65a0c818acaa66e141f5642e12c0f0752, base e3e9c39227dff607d647d8ead59eddb3ef031f08.
Method: hub-side only via fleet-ssh.sh + scp'd script (this directory: hub-verify.sh, runner.sh, verify.out). Verification only — no merge, no push to exo, no staging, no stamping, no awsbox touch, no hub file edits except the /tmp scratch script.
Prior stage evidence (from brief / test-ee1803-smallone/RESULT.md): TEST GREEN — unit 2621 passed / 0 failed; Jenkins nova-fox-e2e #158 SUCCESS, E2E-SUMMARY 265 passed / 0 failed, failure set empty, no new failure names vs baseline #157.

## exo head (before/after fetch)
- ~/nf-repo: HEAD (checked-out, pre-existing) b3de164924ffb2a2ffdb7d52ae04f4f491a8bb38 — unchanged by this tick.
- origin/exo before fetch: e3e9c39227dff607d647d8ead59eddb3ef031f08
- origin/exo after `git fetch origin` (both ~/nf-repo and ~/nf-build-ee1797): e3e9c39227dff607d647d8ead59eddb3ef031f08
- `git ls-remote origin exo` (from both repos): e3e9c39227dff607d647d8ead59eddb3ef031f08 — **still equals the feature base e3e9c39; exo has NOT moved.**

## REBASE-NEEDED count
- **0** occurrences across all top-level *.md in ~/nf-repo (BUILD-QUEUE.md, JOY-BANTER-DRAFT-EMISE.md, JOY-BANTER.md, MR-ENTRY.md, README.md). No file contains REBASE-NEEDED. No flags open.

## Branch state
- Branch: ee1797-smallone (as expected).
- HEAD: 827077b65a0c818acaa66e141f5642e12c0f0752 — matches the feature commit.
- Parent: e3e9c39227dff607d647d8ead59eddb3ef031f08 — exactly the base / current exo head.
- Worktree clean: `git status --porcelain` = 0 lines.
- `git ls-remote origin ee1797-smallone` = 827077b65a0c818acaa66e141f5642e12c0f0752 — matches HEAD.

## Rebase verdict
- **NO-OP.** origin/exo == feature base (e3e9c39) after fetch, and the MR queue is empty (no earlier-queued merge requests to stack on, per the TEST tick record). The stack the producer must rebase onto is therefore exactly the branch's existing parent.
- No byte of the feature moves; no rebase was performed or needed.
- **No test re-run required** — tests re-run only if a rebase moves any byte; none moved. The EE 1802–1804 TEST evidence (unit 2621/0, Jenkins #158 265/0, empty failure set) stands as the item's test evidence.

## Hashes (demo179, hub sha256sum, verify.out)
- index.html `884006232af3195ce90bd1cc7050a31098704f7b27918bc7e9471646a34b2c63` — MATCHES build record.
- world.js `64dc3b77581966a822a121c24a0e468ddd464195a482de0330bdb0ac00829f56` — MATCHES build record.
- game3.js `58bdf83c5513e6f3004154a3a0015fbbd1d7569e5a30b642a6c266af185099c5` — MATCHES build record.
- test3.mjs `dabfc0832c645767a0cd0a0a0ec600f12740844b15711bcc157ba83c8f2dd325` — prefix dabfc083 matches the brief, and this full 64-char hash is byte-identical to the hub sha256 recorded in the BUILD stage's own outputs (build-ee1797-smallone/final2.out, fix1.out) and the TEST stage's verify.out/cleanup.out. **Record typo flagged:** the prose hash string in build-ee1797-smallone/RESULT.md (and copied into test-ee1803-smallone/RESULT.md and this tick's hub-verify.sh "expected" line) is only 62 hex chars — `dabfc083…cd0a0ec600f…` with "a0" dropped after `cd0a` — a transcription error in the prose record, NOT a file change. The file itself is unchanged since BUILD.
- Also verified unchanged: lite.html `e98a48b282522376c0f6cbc8aecb07fb22b3c869c048c80ba8d797bc58a3cb77`, _built_module3.mjs `e2feb57f64081ff1bda5a2ed09b2eb90fdcdf80ca57e26fe13a9cf8276b4a69b`, build3.py `821e5fba367b539a2a24ece69df2b7ca42651ac8e1510154f78f0451abf1c537`, page3.html `6573f3833eab15dbfb8d6277a60a6ee5f33bdb13dc82c43e16b54fbea28d177e` (build3.py/page3.html byte-identical to demo178, per the footprint).

## NF_SHIP_EE count
- `NF_SHIP_EE:1792` in demo179/index.html: **exactly 1** — the inherited EE 1792 stamp; it is the only NF_SHIP_EE:<number> token in the file. Producer did NOT stamp. (For precision: the bare string "NF_SHIP_EE" occurs 4× in index.html — the one stamped token plus code/text references without a number; the stamped-token count is 1.)

## Recommendation
READY: record the MERGE REQUEST for The Small One (demo179, commit 827077b on base e3e9c39, footprint world.js/game3.js/test3.mjs + regenerated index.html/lite.html/_built_module3.mjs, test evidence unit 2621/0 + Jenkins #158 265/0) — rebase is a no-op, item waits for the consumer merge window.
