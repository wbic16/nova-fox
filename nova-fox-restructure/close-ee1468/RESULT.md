# CLOSE EE1468 — Read-only verifier: THE STRATUM (shipped EE 1467)

Verdict: **ALL CHECKS PASS** — staged-not-installed confirmed. Evidence class: read-back / verified hashes, hub-side on aletheia-core (~/nf-repo), awsbox via hub route only. No edits, commits, pushes, staging, stamping, or Jenkins triggers were performed by this verifier (git fetch only).
Raw output: `recon.out` in this directory; script: `hub-verify.sh`, runner: `run-verify.sh`.

- Hub time at verify: 2026-11-29T03:14:33-06:00, unix 1795943673, **EE_NOW=1468**.

## 1. Git exo state (~/nf-repo)
- branch=exo, fetch_exit=0
- HEAD = `8b141318e70ed36cd82b3763e3b708e862e7df91` — matches expected stamp commit
- origin/exo = `8b141318e70ed36cd82b3763e3b708e862e7df91`
- ls-remote origin exo = `8b141318e70ed36cd82b3763e3b708e862e7df91 refs/heads/exo`
- HEAD subject: `demo92: stamp NF_SHIP_EE:1467` (prior: 6131851 stratum cleanup, 6773936 THE STRATUM build)
- tracked-dirty = **0**; untracked only (pre-existing): builds/demo28/, demo74/, demo75/, demo76/, hub-verify-ee1080-readonly.sh

## 2. REBASE-NEEDED
- Top-level *.md: BUILD-QUEUE.md 0, JOY-BANTER-DRAFT-EMISE.md 0, JOY-BANTER.md 0, MR-ENTRY.md 0, README.md 0
- **REBASE_NEEDED_TOTAL=0** (expected 0)

## 3. builds/demo92/index.html (hub)
- sha256 = `4c72a82de74d3efe4dfa55b335048089698e0242dde4363cbe8c427d68b8c4fa` — matches expected stamped full build
- NF_SHIP_EE:1467 count = **1** (only NF token present); title `<title>Nova Fox (EE1467)</title>`; page3.html also `Nova Fox (EE1467)`

## 4. Awsbox staging (via hub, ~/fox-phext-launch/site/)
- site/index.html sha256 = `3933e21e8430659458db164005252b64ae6f0620b3a09ecb88b3bd071a74db75` — matches expected; exactly **1 × NF_SHIP_EE:1467**
- site/nova-fox-full.html sha256 = `4c72a82de74d3efe4dfa55b335048089698e0242dde4363cbe8c427d68b8c4fa` — matches expected (= hub demo92 index); exactly **1 × NF_SHIP_EE:1467**; title text `Nova Fox (EE1467)`
- assets/1467 **exists** in staging (ls exit 0; 41 top-level entries by `ls | wc -l`); assets listing tail: 1414, 1427, 1440, 1458, 1467, cover.jpg

## 5. Webroot (awsbox /sites/web/fox.phext.io/) — staged, NOT installed
- index.html sha256 = `bccecf3ebd14eeabe1ba46c6b810f86056dfea80486e10293d3f5495d8e2bde4` — matches expected EE1440 build
- NF token: exactly 1 × **NF_SHIP_EE:1440**
- assets/1467 **absent** in webroot (ls exit 2, No such file or directory); assets tail: 1390, 1405, 1414, 1427, 1440, cover.jpg

## 6. Current EE
- Hub-side: EE = floor((1795943673 − 1795327200)/420)+1 = **1468**

Note: awsbox ssh emitted a benign `.bashrc: /home/wbic16/.cargo/env: No such file or directory` warning; all awsbox commands completed (aws_exit=0).
