# Consumer THE WITHE (run EE 1500–1501) — RESULT: GATE FAIL — NOTHING STAGED, STAMPED, OR PUSHED

## Verdict
**GATE FAIL.** The single pending MR — THE WITHE (monster stream), tree builds/demo96, feature commit 2534bfef98af0fa06649786043af8390b479f1fe, delta base 22f0e0ac5a1eb22bbf8cf9b61c479067d8c43461 (EE 1494 stamp) — was verified already landed as the exo head, so landing was a verification, not a copy/merge. Gate copy builds/demo97: unit **1736/0** (fully green), but Jenkins nova-fox-e2e **#99 FAILURE — 264 passed / 1 failed**, introducing **one NEW failure name** vs the empty lineage baseline (265/0). Under the Consumer Gate Standard (EE 1088) the build is blocked. The failure is **charged to the demo97 consumer build, NOT to THE WITHE feature**. Nothing was stamped, pushed, or staged; the demo97 gate copy was removed; exo, staging, and webroot are byte-identical to their pre-run state (verified in cleanup/verify.out). Evidence class: read-back / verified hashes.

## The new failure (named, not absorbed)
- `fox vision: out of phase, the Keeper is not seen the ordinary way`
- This exact check PASSED in the EE 1499 producer TEST run (Jenkins #98, 265/0, same feature tree demo96) and in every prior lineage run at the 265/0 baseline. The gate run was on a byte-identical copy of demo96 (diff -rq identical, index sha256 identical). Whether this is flake or a real intermittency in the vision/phase check is NOT determined by this run — it is recorded as a new named failure against the demo97 consumer build for the next tick to disposition (re-run gate vs investigate), never silently absorbed.

## 1. Recon (hub-side, aletheia-core) — PASS (recon.out)
- ~/nf-repo HEAD == origin/exo == ls-remote == `2534bfef98af0fa06649786043af8390b479f1fe` (expected), branch exo, tracked-dirty 0. Pre-existing untracked only: builds/demo28/, demo74/, demo75/, demo76/, hub-verify-ee1080-readonly.sh.
- REBASE-NEEDED grep: **0** total across top-level *.md.
- builds/demo96/index.html sha256 == `09fd4595155197a08b4731da5a198eed8b2a5af1ed904a8447085f387c908e46` (expected), size 6,266,989, exactly 1 × NF_SHIP_EE:1494; title "Nova Fox (EE1494)".
- Jenkins nova-fox-e2e idle (busyExecutors 0, queue 0, last build #98 SUCCESS, next 99). Port **9597 verified FREE** (checked first, per brief; all 959x checked were free) and chosen. builds/demo97 absent in ~/nf-repo and in every ~/nf-* worktree checked.
- Awsbox staging BEFORE: site/index.html `8299d68674963acf7389e8221ff8253d8663e5a2728c9bb5941507cd99e7f4ed`, site/nova-fox-full.html `4e5a596c6ca51efc95f2cc78a38ace967e4263882216de310575a137d085a168`, cover `4509036b850d4d94970b4838e9b61b0a8cef2417e2bc83426f5c6584ce82faeb` (EE 1494 build; assets top out at 1494). Webroot BEFORE: index.html `bccecf3ebd14eeabe1ba46c6b810f86056dfea80486e10293d3f5495d8e2bde4`, nova-fox-full.html `10bb5078493db367a87332b7456c2f287b51ffe0df519333defb71a67ba0f735` (assets top out at 1440).

## 2. Gate copy — demo97 (build.out)
- Fresh `cp -a builds/demo96 builds/demo97` in ~/nf-repo at head 2534bfe, exit 0; `diff -rq` demo96 vs demo97: **identical** (exit 0, no output); demo97/index.html sha256 `09fd4595…8e46`, exactly 1 × NF_SHIP_EE:1494 (inherited, pre-stamp).
- Operational note: the local service restarted while the unit leg's output was streaming back; the hub-side unit process survived and completed — its summary was recovered from the hub log (/tmp/unit-withe.log) via hub-waitunit.sh and appended to build.out. No step was re-run or duplicated because of the restart (the Jenkins trigger happened exactly once, after unit completion was confirmed).

## 3. Gates (Consumer Gate Standard EE 1088) — FAIL (build.out, gates.out, poll.out)
- (a) Unit hub-side, builds/demo97: **1736 passed, 0 failed** (matches expected / MR evidence) — fully green.
- (b) E2E via Jenkins ONLY (cdp_test3.mjs never run directly): job **nova-fox-e2e**, build **#99**, queue item **719**, triggered EXACTLY ONCE via REST as builders (token read hub-side from /root/ldap-credentials.txt, never printed/logged, length 34; HTTP 201), params TREE=builds/demo97, HARNESS=cdp_test3.mjs, PORT=9597 (verified free; queue empty pre-trigger). Duration **321,718 ms**, result **FAILURE**. E2E-SUMMARY: **264 passed, 1 failed**.
- Failed check name set: **`fox vision: out of phase, the Keeper is not seen the ordinary way`** — a NEW failure name vs the lineage baseline (265/0, empty set) → gate FAILS.

## 4. Post-fail state (cleanup.out, verify.out — identical content)
- builds/demo97 gate copy **removed** from ~/nf-repo (rm exit 0; confirmed absent). Tracked-dirty 0; only the pre-existing untracked entries remain.
- exo unchanged: HEAD == origin/exo == ls-remote == `2534bfef98af0fa06649786043af8390b479f1fe`. No stamp commit exists; no ~/nf-ship-ee150x worktree was created (only ee1477/ee1487/ee1494 ship worktrees exist hub-side). demo96 untouched: index sha256 `09fd4595…8e46`, exactly 1 × NF_SHIP_EE:1494.
- Awsbox staging AFTER == BEFORE (site/index.html `8299d686…`, site/nova-fox-full.html `4e5a596c…`, cover `4509036b…`; staged assets still top out at 1494 — nothing staged).
- Webroot NOT written: before/after identical — /sites/web/fox.phext.io/index.html `bccecf3ebd14eeabe1ba46c6b810f86056dfea80486e10293d3f5495d8e2bde4`, nova-fox-full.html `10bb5078493db367a87332b7456c2f287b51ffe0df519333defb71a67ba0f735`; no new assets directory in webroot. Install remains Will's step in any future ship: **Will runs the fixed install.sh on awsbox (his sudo step)** — not applicable this run, nothing was staged.

## 5. Ship status
- THE WITHE (monster stream; demo96 feature 2534bfe, delta base 22f0e0a): **NOT SHIPPED** — its merge request remains pending. The EE 1501 consumer build (demo97 gate copy) failed its e2e gate with the one new named failure above and was discarded. The producer does NOT close.

## Evidence files (this directory)
recon.out, build.out, gates.out, poll.out, cleanup.out, verify.out (= cleanup.out content), hub-*.sh, run-*.sh. stamp.out / commit.out / stage.out do not exist — those legs never ran, by design on a gate fail. Hub-side: /tmp/e2e99-console.txt, /tmp/unit-withe.log on aletheia-core.
