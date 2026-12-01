# Nova Fox → GitHub Canonical Home — Report

**Status: LANDED** (recovery pass; the first attempt pushed nothing).
Executed 2026-11-26, EE 965–966 CST, via aletheia-core as wbic16 over SSH.
Will's direction (2026-11-26 16:17 CST): "keep all game design, materials,
engines, and documentation here: https://github.com/wbic16/nova-fox".

## Result

- Repo: `wbic16/nova-fox`, branch of record **exo** (already the default).
- HEAD before: `8fb127a4c3df930d34a2f5c9ae7f6d65b7c814be` (repo held only a LICENSE).
- HEAD after: **`f32f6f7010fadb62602373e486f6be4385cd7f6e`**
- Commit: `Nova Fox canonical home: design, engine, builds, audio, reports, art (EE 966)`
- Push: fast-forward `8fb127a..f32f6f7 exo -> exo`, no force. Fetch + rebase on
  origin/exo ran before the commit (no-op; nothing new upstream).
- Total pushed: **1,485 files, ~312 MB** (assembled tree 311,870,178 B).

## Layout as pushed (verified on origin/exo by ls-tree)

| Path | Files | Contents |
|---|---|---|
| `README.md` | 1 | Index of the layout; states the repo is the canonical home as of EE 966 |
| `BUILD-QUEUE.md`, `JOY-BANTER.md`, `JOY-BANTER-DRAFT-EMISE.md` | 3 | Standing protocol + canon banter, at root for findability |
| `docs/` | 29 | All 13 restructure design docs (AUDIT, DESIGN-PROGRAM, DEV-LOOP, DEV-LOOP-LOG, ECONOMY, GRAVITY-DIAL, INTRO-VIDEO, LAUNCH, PLAN, PLAYTEST, SCALE, SOLVER, STORYBOARD), playtest-evidence/, win-state-sealer.py (see inclusion note), + 11 design/material docs from the build tree (DESIGN, DIALOG-V5, PALETTE-V4, PALETTES-10, PHYSICS, TEXTURES, PLAYTEST-1, REVIEW-1, UPDATE-CHECK-1, FEEDBACK-2026-11-22, white-rabbit-spec.txt) |
| `engine/` | 94 | integration/ (49), backend/ (7), testclient/ (8), bench/ (32) — minus __pycache__ |
| `builds/` | 856 | demo, demo2–demo19 (19 trees) |
| `audio/` | 63 | narration-audio/ (28) + narration-audio-joy/ (35) |
| `reports/` | 22 | All 21 *-REPORT.md from the build tree + PORTAL-DIAGNOSIS.md |
| `media/` | 397 | video/ (369, incl. intro-prepass frames tar, 32.5 MB) + playtest-data/ (28) |
| `art/` | 6 | cover.png/.jpg, thumbnail.png/.jpg, cover-original.webp, thumbnail-original.webp |
| `work-logs/` | 13 | CDP/e2e logs and probe scripts |
| `LICENSE` | 1 | Pre-existing in the repo; preserved untouched |

Sources: `~/workspace/nova-fox/` + `~/workspace/nova-fox-restructure/`
(1,497 files, 303,836,690 B) + 6 art files from `~/workspace/imagine_media/`.
Transfer VM → hub by tar stream over SSH; spot-check SHA-256 after transfer
matched the VM originals exactly (demo5/index.html 98207789…, integration/
NARRATION.md 4892580f…, PLAN.md 2e5e5305…, JOY-BANTER.md 36341fcb…,
cover.png 9b69102e…).

## Exclusions (nothing silently dropped)

1. **Secrets build** (`~/nova-fox-secrets` on the hub): never copied, never
   read for this task. Not in the repo.
2. **PLAN.md §2.12 payload** — see redaction below.
3. **`__pycache__/` directories** (19 files across demo trees, backend,
   restructure): Python bytecode caches, regenerable build artifacts —
   excluded as non-materials.
4. **Generation-metadata JSONs** for the cover/thumbnail in imagine_media
   (2 files, ~630 B each): not game materials; the WebP originals themselves
   were included in art/.

## §2.12 redaction — CONFIRMED

- Read §2.12 in full before redacting. The payload is prose: the exact
  trigger phrase ("I preserve the light"), the befriend-the-dragon
  condition, the 165-parallel-universe morph, and the taunt design.
  **No seed, pad, or ciphertext values are recorded in §2.12** (verified by
  hex/base64 scan of lines 1574–2040) — nothing of that class exists in the
  doc to leak.
- In `docs/PLAN.md` as pushed: the heading `### 2.12 The hidden win —
  INTERNAL, NEVER PUBLISH (RULED)` stands at line 1574; lines 1575–2040
  (the entire body) are replaced by the single pointer line:
  "Section held off-repo by design — see the keeper of the secrets build."
- **Push gate, run on the assembled tree AND re-run on origin/exo itself
  via `git grep`:**
  - "preserve the light" → **0 hits**
  - "befriend the dragon" → **0 hits**
  - "165 parallel" → **0 hits**
- Notes for Will (judgment calls, flagged not hidden):
  - PLAN.md's decisions appendix (D35–D39) retains one-line INTERNAL
    references to §2.12 topics (e.g. "Saying it (INTERNAL, §2.12)").
    None carries the phrase or any payload string; the task's redaction
    scope was §2.12's body, so they stand. One word from Will extends
    the redaction to them.
  - DESIGN-PROGRAM.md mentions "the hidden win" twice, both times as
    discipline pointers ("touching the hidden win stays out of the
    public text") — no payload. Included as-is.
  - Build trees contain a code comment naming the ultra sword
    ("The ultra sword is not a rung and appears nowhere on this ladder
    (PLAN §2.14)") in economy.js / index.html from demo5 onward. It is a
    negative mention in shipped-build source — no mechanic, no phrase —
    and the builds are the materials ordered pushed. Included; flagged
    here in case Will wants the comment scrubbed in a follow-up.

## win-state-sealer.py — INCLUDED, with the test stated

Read in full (11,097 B). It embeds **no** seed, phrase, coordinate, or
encoded state: the seed is drawn from OS entropy at runtime and printed
only to the operator's own console; the file contains the pad-derivation
algorithm and its chain salt (`nova-fox-win-state-chain-v1`), which is a
public parameter, not key material — the pad cannot be derived without
the seed. It therefore passes the task's inclusion test and sits at
`docs/win-state-sealer.py`. If Will prefers the sealer itself held
off-repo with the rest of the secrets apparatus, removing it is one
commit.

## Credential scan — CLEAN

- Pattern scan over the whole assembled tree (GitHub PAT shapes, `sk-`
  keys, PRIVATE KEY blocks, AKIA ids): **0 hits**.
- Assignment scan (`api_key|secret|password|bearer` := long values,
  HTML excluded): **0 hits**.
- Targeted review of the risk area: `engine/backend/gateway.py` reads
  the SQ key from a file named by the `NP_SQ_KEY_FILE` env var
  (`read_secret`) — no key value in the tree. Testclient token
  references are protocol prose only.

## Mid-flight trees at snapshot time (~16:40 CST)

Pushed as they stood; their builders were still running and their final
reports had not landed: **demo7, demo13, demo16, demo17, demo19,
testclient**. (demo19's tree exists in the push; its SCHEME-PREF build
was in progress.) These land in a follow-up push when their reports
arrive. demo14 (the dev loop's forms+ideas integration tree) was also
copied as-is.

## Read-back verification evidence

- `git ls-remote git@github.com:wbic16/nova-fox.git refs/heads/exo` →
  `f32f6f7010fadb62602373e486f6be4385cd7f6e` (independent route, after push).
- `git ls-tree --name-only origin/exo` → BUILD-QUEUE.md,
  JOY-BANTER-DRAFT-EMISE.md, JOY-BANTER.md, LICENSE, README.md, art,
  audio, builds, docs, engine, media, reports, work-logs.
- Per-dir counts on origin/exo: docs 29, reports 22, builds 856,
  engine 94, audio 63, media 397, art 6, work-logs 13 — total 1,485.
- `git show origin/exo:docs/PLAN.md` lines 1574–1576 show the §2.12
  heading followed by the pointer line.
- Remote secret gate (git grep on origin/exo): 0 / 0 / 0 (above).

## Staging residue

Hub staging (`~/nf-stage`) and the clone (`~/nf-repo`) remain on
aletheia-core; the clone is a clean checkout of exo @ f32f6f70 and can
serve as the base for the follow-up push of the mid-flight trees.
