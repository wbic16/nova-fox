# CLOSE EE1479 — Read-only verifier: demo93 (shipped EE 1477)

Verdict: **ALL CHECKS PASS** — staged-not-installed confirmed. Evidence class: read-back / verified hashes, hub-side on aletheia-core (~/nf-repo), awsbox via hub route only. No edits, merges, stamps, staging, pushes, or Jenkins triggers were performed by this verifier (git fetch only).
Raw output: `recon.out` in this directory; script: `hub-verify.sh`, runner: `run-verify.sh`.

- Hub time at verify: 2026-11-29T04:24:02-06:00, unix 1795947842, **EE_NOW=1478** (computed at verify time; close tick labelled EE ~1479).

## 1. Git exo state (~/nf-repo) — PASS
- branch=exo, fetch_exit=0
- HEAD = `bbd9f323ef4240afae909982fa662651f3235e8e` — matches expected
- origin/exo = `bbd9f323ef4240afae909982fa662651f3235e8e` — matches expected
- ls-remote origin exo = `bbd9f323ef4240afae909982fa662651f3235e8e refs/heads/exo` — matches expected
- HEAD subject: `demo93: stamp NF_SHIP_EE:1477`
- tracked-dirty = **0**; untracked only (pre-existing): builds/demo28/, demo74/, demo75/, demo76/, hub-verify-ee1080-readonly.sh

## 2. REBASE-NEEDED — PASS
- Top-level *.md: BUILD-QUEUE.md 0, JOY-BANTER-DRAFT-EMISE.md 0, JOY-BANTER.md 0, MR-ENTRY.md 0, README.md 0
- **REBASE_NEEDED_TOTAL=0**

## 3. builds/demo93/index.html (hub) — PASS
- sha256 = `bfaf6c0126859a1cb54ffa76ab6968b74b0cf65a4952a3e9732b362255658603` — matches expected
- NF_SHIP_EE:1477 count = **1** (only NF token present)
- Title: `<title>Nova Fox (EE1477)</title>` — contains EE1477

## 4. Awsbox staging (via hub, ~/fox-phext-launch/site/) — PASS
- site/nova-fox-full.html sha256 = `bfaf6c0126859a1cb54ffa76ab6968b74b0cf65a4952a3e9732b362255658603` — matches expected; exactly **1 × NF_SHIP_EE:1477**; title text `Nova Fox (EE1477)`
- site/index.html sha256 = `04c1281a64e7d7989ad0f4e1d098ee5aaa3554e5dbaf07f99065eb057ada73b6` — matches expected; exactly **1 × NF_SHIP_EE:1477**
- assets/1477 **present** in staging (ls exit 0; 41 top-level entries by `ls | wc -l`); assets listing tail: 1405, 1414, 1427, 1440, 1458, 1467, 1477, cover.jpg

## 5. Webroot (awsbox /sites/web/fox.phext.io/) — PASS (staged, NOT installed, as expected)
- index.html sha256 = `bccecf3ebd14eeabe1ba46c6b810f86056dfea80486e10293d3f5495d8e2bde4`; sole NF token: **1 × NF_SHIP_EE:1440**
- nova-fox-full.html sha256 = `10bb5078493db367a87332b7456c2f287b51ffe0df519333defb71a67ba0f735`; sole NF token: **1 × NF_SHIP_EE:1440**
- assets/1477 **absent** in webroot (ls exit 2, No such file or directory); assets tail: 1333, 1361, 1390, 1405, 1414, 1427, 1440, cover.jpg
- Conclusion: webroot still serves the EE 1440 build; EE1477 build is staged only, not installed.

Note: awsbox ssh emitted a benign `.bashrc: /home/wbic16/.cargo/env: No such file or directory` warning; all awsbox commands completed (aws_exit=0).
