# Consumer RE-GATE for THE THICKET (run EE 1486–1487) — RESULT: PASS — SHIPPED EE 1487

## Verdict
**PASS — THE THICKET SHIPPED at EE 1487.** The EE1486 diagnosis verdict (harness/environment timing flake, deterministic regression excluded) is confirmed by this re-gate: the same tree that failed Jenkins #94 on the rift-slope name passed Jenkins #95 with a fully empty failure set. No producer BUILD was needed; no re-landing (feature was already the exo tip).

- Unit: **1683 passed / 0 failed** (gate copy demo95, hub-side `node test3.mjs`, exit 0; stamped tree also 1683/0)
- Jenkins: **nova-fox-e2e #95 — SUCCESS**, queue item **711**, triggered exactly once via builders-token REST hub-side (token never recorded), params TREE=builds/demo95, HARNESS=cdp_test3.mjs, PORT=9588 (verified free), duration **321,752 ms**
- E2E: **265 passed / 0 failed** (E2E-SUMMARY). Failure names: **none** — no new failure names vs lineage baseline 265/0 (empty set). The #94 rift-slope name did NOT recur.
- **SHIP_EE: 1487** (computed hub-side at stamp time). Stamp commit: **b658c761656a4a56e5546e9dc10b6938c31a7686** ("demo94: stamp NF_SHIP_EE:1487"). Push range: 07965ff7449bb439004b035b0ac3e3a350223a30 → b658c761656a4a56e5546e9dc10b6938c31a7686 on exo, never forced; ls-remote read-back matches; ~/nf-repo fast-forwarded.

## 1. Recon (recon.out) — PASS
- ~/nf-repo HEAD == origin/exo == ls-remote == 07965ff7449bb439004b035b0ac3e3a350223a30, branch exo, tracked-dirty 0 (pre-existing untracked only: demo28/74/75/76, hub-verify script).
- REBASE-NEEDED total across top-level *.md: **0**.
- demo94/index.html sha256 == 324794289c36a462419a33c636822197b9b2681e341b29cf50dfb057346a7846, exactly 1× NF_SHIP_EE:1477, title "Nova Fox (EE1477)".
- demo95 absent everywhere → used as gate copy again. Jenkins idle (busy 0, queue 0), lastBuild #94, next 95; #94 read back FAILURE 306,718 ms. Port 9588 free.
- Awsbox BEFORE: staging index 04c1281a64e7d7989ad0f4e1d098ee5aaa3554e5dbaf07f99065eb057ada73b6, full bfaf6c0126859a1cb54ffa76ab6968b74b0cf65a4952a3e9732b362255658603, cover 4509036b850d4d94970b4838e9b61b0a8cef2417e2bc83426f5c6584ce82faeb (assets top 1477). Webroot BEFORE: index bccecf3ebd14eeabe1ba46c6b810f86056dfea80486e10293d3f5495d8e2bde4, full 10bb5078493db367a87332b7456c2f287b51ffe0df519333defb71a67ba0f735 (assets top 1440).

## 2. Landing
None — verified only: THE THICKET already the exo tip at 07965ff (cleanup on 1593c00 build on bbd9f32).

## 3. Gates (build.out, gates.out, poll.out) — PASS
- Fresh `cp -a builds/demo94 builds/demo95`; `diff -rq` identical; demo95 hash = demo94 hash.
- Unit 1683/0. Jenkins #95 SUCCESS 265/0, failure set empty → Consumer Gate Standard (EE 1088) met.

## 4. Stamp (stamp.out, commit.out)
- Fresh ship worktree ~/nf-ship-ee1487 at 07965ff; NF_SHIP_EE:1477→1487 and title EE1477→EE1487 in game3.js + page3.html; `python3 build3.py --lite` showed **"narration: 35 beats embedded"** (not degraded); index.html and lite.html each exactly 1× NF_SHIP_EE:1487; stamped unit 1683/0.
- Committed and pushed (see Verdict); ~/nf-repo ff'd to b658c76; ship worktree clean.

## 5. Stage + verify (stage.out, verify.out)
Staged via hub route to awsbox ~/fox-phext-launch/site/: lite→index.html, full→nova-fox-full.html, assets/1487/ (53 files), cover.jpg. Slot-only patch applied: exactly 1× `"fullUrl": "index.html"` → `"fullUrl": "nova-fox-full.html"` in slot index only. All staged relative URLs resolve in slot.

sha256 both ends AFTER stamping:
- full: hub bc62c63f8b46d439ad236004e1afb58e30051faf44dafa50dc5b46baa4eb688b == slot bc62c63f8b46d439ad236004e1afb58e30051faf44dafa50dc5b46baa4eb688b
- index (lite): hub cdaa08af1f41e9df23543a51f9499bd5b12b3739b5bbb8a583dd92fbf5154b62 → slot 364f0e8b82b5c67de172cc3fd0469ba37c15dafa9788c4a2a3b4ef7853a39de9 (difference is exactly the recorded fullUrl patch)
- phext: 686b8e2931c2d7a70ff168e060f161072b7faa40670eb09d293a1609d87a6b9d (both ends)
- phext.gz: 7ddba120f67ef95f902d1022e16f5dfccd8110f4921404f08ee07b50a8ac0204 (both ends)
- manifest: ed1c54a4a18343b6e7eba221abd0fc98ef81c32bfa1f1bc6e7fe1c5882f5815e (both ends)
- cover: 4509036b850d4d94970b4838e9b61b0a8cef2417e2bc83426f5c6584ce82faeb (both ends)

**Webroot NOT written**: before/after identical (index bccecf3e…bde4, full 10bb5078…f735), no assets/1487 in webroot. Gate copy demo95 removed; ~/nf-repo HEAD == origin/exo == ls-remote == b658c76, tracked-dirty 0.

## Evidence files (this directory)
RESULT.md, recon.out, build.out, gates.out, poll.out, stamp.out, commit.out, stage.out, verify.out, hub-*.sh, run-*.sh. (No cleanup.out — PASS path; gate-copy removal is in verify.out.) Hub-side: /tmp/e2e95 console via poll (E2E-SUMMARY 265/0), /tmp/unit-regate.log, /tmp/ship-regate-ee.txt (=1487).
