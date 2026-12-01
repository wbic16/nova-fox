# Consumer THICKET ship attempt (run EE 1484–1485) — RESULT: GATE FAIL

## Verdict
**GATE FAIL — charged to the demo95 consumer build, NOT to THE THICKET feature.** Nothing was stamped, nothing was pushed, nothing was staged. The THE THICKET merge request remains **pending**. Ship status: **NOT SHIPPED** (no SHIP_EE was minted; the "THE THICKET SHIPPED" line does not apply to this run).

The gate copy builds/demo95 passed unit fully green, but Jenkins nova-fox-e2e **#94 FAILURE — E2E-SUMMARY: 264 passed, 1 failed** — introducing a NEW failure name versus the lineage baseline #93 (265/0, empty failure set). Under the Consumer Gate Standard (EE 1088), a new failure name blocks the build.

New failure name (exactly as in the #94 console):
- `console: slope probe crosses on a standable rise (the carve) > rift-slope`
  - sub-line: `the fox went down mid-probe — no crossing measured.`

## 1. Recon (hub-side, aletheia-core) — PASS (recon.out)
- ~/nf-repo HEAD == origin/exo == ls-remote == `07965ff7449bb439004b035b0ac3e3a350223a30` (expected; THE THICKET cleanup commit, parent 1593c00 build, delta base bbd9f32), branch exo, tracked-dirty 0. Pre-existing untracked only: builds/demo28/, demo74/, demo75/, demo76/, hub-verify-ee1080-readonly.sh.
- Feature verified already the exo tip, so landing = verification, not a tree copy — confirmed: log shows 07965ff (cleanup) on 1593c00 (THE THICKET build) on bbd9f32 (demo93 stamp EE1477).
- REBASE-NEEDED total across top-level *.md: **0** (BUILD-QUEUE.md, JOY-BANTER-DRAFT-EMISE.md, JOY-BANTER.md, MR-ENTRY.md, README.md all 0).
- builds/demo94/index.html sha256 == `324794289c36a462419a33c636822197b9b2681e341b29cf50dfb057346a7846` (expected, exact); exactly 1 × NF_SHIP_EE:1477; title "Nova Fox (EE1477)".
- demo95 absent in ~/nf-repo and in every ~/nf-* worktree checked.
- Jenkins nova-fox-e2e idle pre-trigger (busyExecutors 0, queue 0, last build #93, next 94); build #93 read back SUCCESS, duration 306,727 ms (baseline 265/0, empty failure set, per task brief).
- Port **9588 verified FREE** (9588–9595 all free) and chosen.
- Awsbox staging BEFORE: site/index.html `04c1281a64e7d7989ad0f4e1d098ee5aaa3554e5dbaf07f99065eb057ada73b6`, site/nova-fox-full.html `bfaf6c0126859a1cb54ffa76ab6968b74b0cf65a4952a3e9732b362255658603`, site/assets/cover.jpg `4509036b850d4d94970b4838e9b61b0a8cef2417e2bc83426f5c6584ce82faeb` (EE 1477 build; assets top out at 1477). Webroot BEFORE: index.html `bccecf3ebd14eeabe1ba46c6b810f86056dfea80486e10293d3f5495d8e2bde4`, nova-fox-full.html `10bb5078493db367a87332b7456c2f287b51ffe0df519333defb71a67ba0f735` (assets top out at 1440).

## 2. Gate copy — demo95 (build.out)
- Fresh `cp -a builds/demo94 builds/demo95` in ~/nf-repo at head 07965ff, exit 0; `diff -rq` demo94 vs demo95: **identical** (exit 0, no output); demo95/index.html sha256 `324794289c36a462419a33c636822197b9b2681e341b29cf50dfb057346a7846`, exactly 1 × NF_SHIP_EE:1477 (inherited, pre-stamp).

## 3. Gates (Consumer Gate Standard EE 1088) — FAIL (build.out, gates.out, poll.out)
- (a) Unit hub-side, builds/demo95: `node test3.mjs` exit 0 — **1683 passed, 0 failed** (matches expected). PASS.
- (b) E2E via Jenkins ONLY (cdp_test3.mjs never run directly): job **nova-fox-e2e**, build **#94**, queue item **709**, triggered EXACTLY ONCE via REST as builders (token read hub-side from /root/ldap-credentials.txt, never printed/logged/recorded, length 34; HTTP 201), params TREE=builds/demo95, HARNESS=cdp_test3.mjs, PORT=9588 (verified free; queue empty pre-trigger). Duration **306,718 ms**, result **FAILURE**. E2E-SUMMARY: **264 passed, 1 failed**.
- Failed check name set: **`console: slope probe crosses on a standable rise (the carve) > rift-slope`** (sub: "the fox went down mid-probe — no crossing measured.") — a NEW failure name vs baseline #93 (265/0, empty set) → gate FAILS.

## 4. Disposition (cleanup.out)
- Stage nothing, stamp nothing, push nothing — none performed. hub-stamp.sh / hub-commit.sh / hub-stage.sh / hub-verify.sh were prepared (adapted from the EE1477 template) but **never executed**.
- Gate copy builds/demo95 **removed** hub-side (rm exit 0; verified absent after).
- ~/nf-repo after cleanup: HEAD == origin/exo == ls-remote == `07965ff7449bb439004b035b0ac3e3a350223a30`, tracked-dirty **0**, untracked set back to the recon set; builds/demo94/index.html unchanged (`32479428…a7846`, 1 × NF_SHIP_EE:1477). No new ~/nf-ship-ee* worktree was created (latest remains nf-ship-ee1477).
- Awsbox untouched: staging AFTER hashes identical to BEFORE (index `04c1281a…73b6`, full `bfaf6c01…8603`, cover `4509036b…faeb`; assets still top out at 1477). Webroot AFTER identical to BEFORE (index `bccecf3e…bde4`, full `10bb5078…f735`; no new assets directory). Nothing installed to webroot.
- Failure is charged to the **demo95 consumer build**; THE THICKET feature / MR remains pending for the coordinator's next step (e.g. producer re-check of the rift-slope probe failure — note the same tree passed as Jenkins #93 baseline per the task brief, so flakiness vs regression is for the coordinator/producer to determine; this consumer run makes no ruling).

## 5. Ship status
- **NOT SHIPPED.** No SHIP_EE, no stamp commit, no push range, no staged hashes — all not applicable because the gate failed. THE THICKET MR remains pending.

## Evidence files (this directory)
recon.out, build.out, gates.out, poll.out, cleanup.out, hub-*.sh (including hub-cleanup.sh), run-*.sh (including run-cleanup.sh). Hub-side: /tmp/e2e94-console.txt (322 lines), /tmp/unit-thicket.log on aletheia-core.
