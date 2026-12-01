# MERGE-READY verification EE 1476 — `crossHomeToNova` second-call-site timeout follow-up (engine stream) — demo93 — RESULT

READ-ONLY verification only, hub-side on aletheia-core in ~/nf-repo (wbic16/nova-fox@exo).
No edit, commit, push, stamp, stage, or Jenkins trigger performed by this tick.
Evidence class: read-back (hub verify.out + breakdown.out in this dir; hub-verify.sh / hub-breakdown.sh / run.sh are the exact scripts; route = direct SSH to wbic16@100.88.154.1 via hatch-egress-proxy, same as EE 1475 tick).
Evidence dir: ~/workspace/nova-fox-restructure/merge-ready-ee1476-crosshome/

## 1. Fetch / HEAD / exo (verify.out, hub 2026-11-29T04:05:21-06:00)

```
===FETCH===
From github.com:wbic16/nova-fox
 * branch            exo        -> FETCH_HEAD
fetch_exit=0
branch=exo
head=039e1b995a7ad11b436679f67ffdaca5c56eaaf1
origin_exo=039e1b995a7ad11b436679f67ffdaca5c56eaaf1
039e1b995a7ad11b436679f67ffdaca5c56eaaf1	refs/heads/exo   (git ls-remote origin exo, exit 0)
```

- HEAD == origin/exo == ls-remote exo == `039e1b995a7ad11b436679f67ffdaca5c56eaaf1` — **ALL THREE MATCH**, equal to the expected fix commit. HEAD has **not** advanced beyond 039e1b9 (so the advanced-head follow-ups are moot; for the record, `git log 039e1b9..HEAD` is empty and `git diff 039e1b9..HEAD -- builds/demo93/cdp_test3.mjs` is empty).
- Log head:
```
039e1b9 demo93: crossHomeToNova console-close fix (EE 1471) — probe-confirmed by Jenkins #90, unit 1644/0
2783839 demo93: crossHomeToNova decisive probe (EE 1471) — consoleOpen/linkId/scheme/ring snapshots + posttune + midpoll, unit 1644/0
8b14131 demo92: stamp NF_SHIP_EE:1467
```

## 2. Working tree status

```
tracked_dirty=0
```
- Tracked dirty count: **0**. Untracked only (pre-existing, unchanged from EE 1475): `builds/demo28/`, `builds/demo74/`, `builds/demo75/`, `builds/demo76/`, `hub-verify-ee1080-readonly.sh`.

## 3. Ancestors + delta footprint (delta base 8b141318e70ed36cd82b3763e3b708e862e7df91)

```
ancestor 278383929f4fef6212b76ccd2705651708d53009 YES
ancestor 039e1b995a7ad11b436679f67ffdaca5c56eaaf1 YES
head_equals_039e1b9: YES
```
Both feature commits are ancestors of HEAD; HEAD is exactly 039e1b9.

Combined diff `8b14131..039e1b9` (breakdown.out) — **exactly reported, important nuance vs the expected footprint**:
```
910 files changed, 1483754 insertions(+)
combined_total_files=910
combined_non_demo93_files=0
combined_cdp_status: A	builds/demo93/cdp_test3.mjs
```
Per-commit breakdown (breakdown.out):
- Probe commit `8b14131..2783839`: **910 files changed, 1,483,732 insertions — all 910 are `A` (adds) under `builds/demo93/`, 0 files outside demo93.** I.e. the demo93 tree-add itself was committed inside the probe commit 2783839 (the tree did not exist at delta base 8b14131, which is the demo92 stamp commit). `builds/demo93/cdp_test3.mjs` enters as `A` in this commit.
- Fix commit `2783839..039e1b9`: **1 file changed, 22 insertions — `M builds/demo93/cdp_test3.mjs` only.** This matches the expected delta footprint exactly at the fix-commit level.

So: the only *modification* delta is `builds/demo93/cdp_test3.mjs`; the combined base..head footprint is the full demo93 tree-add (910 files, all under builds/demo93/, nothing outside it) carried by the probe commit, plus the cdp_test3.mjs fix. No file outside `builds/demo93/` is touched by either commit.

## 4. REBASE-NEEDED in ~/nf-repo top-level *.md

Files checked: BUILD-QUEUE.md, JOY-BANTER-DRAFT-EMISE.md, JOY-BANTER.md, MR-ENTRY.md, README.md
```
BUILD-QUEUE.md:0
JOY-BANTER-DRAFT-EMISE.md:0
JOY-BANTER.md:0
MR-ENTRY.md:0
README.md:0
total_REBASE_NEEDED=0
```
- REBASE-NEEDED count: **0** (grep exit 1 = no matches; no lines).

## 5. demo93 hashes + NF_SHIP_EE token

```
index_sha256=4c72a82de74d3efe4dfa55b335048089698e0242dde4363cbe8c427d68b8c4fa  (short 4c72a82de74d3efe)
cdp_sha256=dda24d3ef12d0c3ad768fbe95be52126a6cc6b412e808d562aece6793968aa4a    (short dda24d3ef12d0c3a)
NF_SHIP_EE_token_count=1
NF_SHIP_EE:1467
```
- demo93 index.html sha256 `4c72a82de74d3efe…` — matches EE 1475 TEST read-back.
- `NF_SHIP_EE:1467` exactly **once** (inherited demo92 stamp carried in the tree copy; not re-stamped — correct for a producer feature).
- demo93 cdp_test3.mjs sha256 `dda24d3ef12d0c3a…` — matches EE 1475 TEST read-back.

## 6. Current EE on hub

```
date -Is = 2026-11-29T04:05:21-06:00, unix=1795946721, shell EE_NOW=1476
python3: now_unix=1795946721.728, EE=1476   (EE = floor((now-1795327200)/420)+1)
```
- Hub EE at verification: **1476** — matches the tick's EE ~1476.

## Verdict

**MERGE-READY VERIFIED (read-back).** HEAD/origin/exo/ls-remote all `039e1b995a7ad11b436679f67ffdaca5c56eaaf1`; tracked dirty 0; both feature commits ancestors (HEAD == fix commit); REBASE-NEEDED 0; hashes and NF_SHIP_EE:1467 token match EE 1475. Delta footprint as expected at fix-commit level (cdp_test3.mjs only, +22); combined base..head footprint is the demo93 tree-add (910 files, all under builds/demo93/) in the probe commit — recorded exactly above for the merge-request entry. Prior TEST evidence stands (EE 1475: unit 1644/0, Jenkins nova-fox-e2e #91 SUCCESS 265/0) — not re-run in this read-only tick.
