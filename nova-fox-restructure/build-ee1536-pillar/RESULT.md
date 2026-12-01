# BUILD EE 1536 — THE PILLAR (monster stream) — demo100 — RESULT

Builder ran hub-side preconditions only, on aletheia-core (`~/nf-repo`,
wbic16/nova-fox@exo), via fleet-ssh.sh + scp'd scripts invoked by bare path.
Item designed at EE 1535
(~/workspace/nova-fox-restructure/design-ee1535-monster/RESULT.md).

**Verdict: STOPPED AT PRECONDITIONS — NO BUILD. A binding precondition
failed, so per the brief no edit was made: demo100 was not created, no
file was changed, nothing was built, tested, committed, or pushed.
Producer discipline held trivially: no stamp, no staging, no awsbox
contact, no Jenkins trigger.**

## Preconditions (hub-side, before any edit — precheck.out)

- Branch `exo` ✔, tracked-dirty **0** ✔, fetch exit 0.
- demo100 **absent** ✔. REBASE-NEEDED total **0** across all 5 top-level
  `*.md` in ~/nf-repo ✔.
- demo99 `index.html` sha256 =
  `b21f58f51f1e7133c52acfebb29341280b750cca23b0f091e3a931f5c9cd60bd`,
  exactly **1× NF_SHIP_EE:1532** ✔ (matches the brief's current value).
- Hub EE formula at precheck: **1536**, agreeing with the tick label.
- **FAILED:** the brief requires
  HEAD == origin/exo == ls-remote ==
  `ffa651fbcdaa98fec6abb36f869513a3a2e6fb33`.
  Observed (precheck.out):
  - HEAD = `ffa651fbcdaa98fec6abb36f869513a3a2e6fb33` ✔
  - origin/exo = `0e48400902ca24066a3734a2876c165d091dbf56` ✘
  - ls-remote exo = `0e48400902ca24066a3734a2876c165d091dbf56` ✘
  - The precheck `git fetch` itself advanced origin/exo
    `ffa651f..0e48400` — exo moved between the EE 1535 design snapshot
    and this build tick.

## What moved on exo (read-only follow-up — recon-stop.out)

Four commits sit on origin/exo ahead of the local HEAD, all landed
2026-11-29 ~11:03 CST, i.e. after the EE 1535 design snapshot:

- `0e48400` Merge pull request #10 from wbic16/g15-console-div
  (Will Bickford via GitHub) — tip; touches `builds/demo69/` only
  (page3.html #nfconsole div fix, F-GAME-10, + regenerated demo69 outputs).
- `9dc2d84` Merge pull request #9 from wbic16/g12-harness.
- `af47254` F-GAME-10: close #nfconsole div in page3.html.
- `d8a81dd` F-GROK-12 harness: portrait on screen by default.

Read-only checks: at origin/exo tip, `builds/demo100` does not exist
and the highest tree is still demo99; the local worktree remains at
ffa651f with tracked-dirty 0 and demo99 untouched (sha above).
None of the four commits was inspected beyond the tip's stat —
in particular whether the PR #9 merge touches demo99 sources was
NOT established, which is exactly why the build does not proceed
on assumption: the design and the brief are grounded on exo ==
ffa651f (demo99 stamp EE 1532), and that ground no longer holds.

## Files changed / build / unit / commit

- Files changed: **none** (hub-side and locally; this evidence
  directory is the only thing written).
- Build log result: **not run** (stopped before copy/edit).
- Unit counts: **not run** (baseline stands at 1853/0 from EE 1532/1535
  records; no new pillar checks were added).
- index.html (demo100): **does not exist** — no size, sha256, or
  NF_SHIP_EE token count to record. demo99's index.html stands at
  1× valued NF_SHIP_EE:1532, sha256 b21f58f… (above).
- Commit hash / push result: **none** — no commit made, nothing pushed,
  no force anything.
- Final HEAD verification: local HEAD still
  `ffa651fbcdaa98fec6abb36f869513a3a2e6fb33`, tracked-dirty 0;
  origin/exo / ls-remote at `0e48400902ca24066a3734a2876c165d091dbf56`
  (recon-stop.out). The mismatch is the recorded stop reason, left
  exactly as found — the builder did not fast-forward, rebase, or
  otherwise move the hub clone.

## Deviations

- **One, and it is the stop itself:** the build did not proceed
  because the brief's precondition "HEAD == origin/exo == ls-remote
  == ffa651f…" failed — exo advanced by two GitHub PR merges
  (#9 g12-harness, #10 g15-console-div) after the design snapshot.
  No design deviation was taken; THE PILLAR was not implemented
  in any tree.

## What is needed to proceed (for the parent/coordinator)

- A ruling/re-grounding on the new exo head `0e48400`: confirm
  demo99's sources (world.js / game3.js / test3.mjs) are unchanged
  by the #9/#10 merges (the tip merge touches demo69 only), or
  re-run the design recon against the new head; then re-dispatch
  BUILD with the precondition updated to the new head (or with
  instruction to fast-forward the hub clone to origin/exo first).
  demo100 remains the next free tree on both heads.

## Files in this directory

RESULT.md (this file); hub-precheck.sh / precheck.out (preconditions,
showing the fetch advancing origin/exo ffa651f..0e48400);
hub-recon-stop.sh / recon-stop.out (read-only identification of the
four new exo commits); run-one.sh (runner).
