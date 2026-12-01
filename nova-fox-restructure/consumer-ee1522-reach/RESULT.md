# Consumer for THE REACH (run EE 1522 tick, executed EE 1521–1522) — RESULT: PASS — SHIPPED EE 1522

## Verdict
**PASS — THE REACH SHIPPED at EE 1522.** No re-landing needed: the feature commit was already the exo tip at recon and remained so. Consumer gates on a fresh byte-identical gate copy (demo99) passed fully, the stamp was built in a fresh ship worktree on builds/demo98 only (demo97, the previously staged tree, never edited; demo98 in ~/nf-repo never edited directly), pushed to exo without force, and staged to awsbox with sha256 verified at both ends. Webroot untouched.

- Unit: **1814 passed / 0 failed** (gate copy demo99, hub-side `node test3.mjs`, exit 0; stamped tree also 1814/0)
- Jenkins: **nova-fox-e2e #104 — SUCCESS**, queue item **731**, triggered exactly once via builders-token REST hub-side (token read hub-side from /root/ldap-credentials.txt, never printed/logged/recorded), params TREE=builds/demo99, HARNESS=cdp_test3.mjs, PORT=9599 (verified free), duration **321,706 ms**
- E2E: **265 passed / 0 failed** (E2E-SUMMARY). Failure names: **none** — no new failure names vs lineage baseline 265/0 (empty set).
- **SHIP_EE: 1522** (computed hub-side at stamp time, 2026-11-29T09:30:02-06:00). Stamp commit: **bd6e4471250c2527cd42304d9e3e3e07a67adad1** ("demo98: stamp NF_SHIP_EE:1522"). Push range: 8226b6ff3ae8f955850fbed9aacb0e010e362751 → bd6e4471250c2527cd42304d9e3e3e07a67adad1 on exo, never forced; ls-remote read-back matches; ~/nf-repo fast-forwarded.
- EE note: the tick was assigned EE 1522; recon ran at hub EE 1521 and the stamp landed at EE 1522 — the ship EE is the stamp-time EE per the standing rule, recorded plainly here.

## 1. Recon (recon.out) — PASS
- ~/nf-repo HEAD == origin/exo == ls-remote == 8226b6ff3ae8f955850fbed9aacb0e010e362751, branch exo, tracked-dirty 0 (pre-existing untracked only: demo28/74/75/76, hub-verify script).
- REBASE-NEEDED total across top-level *.md: **0**.
- demo98/index.html sha256 == 4ec8fe01eb9947e27e71af16423d3e83eb72fb8b9e5eef1a18edbc6deb2f009d, 6,273,493 bytes, exactly 1× NF_SHIP_EE:1513, title "Nova Fox (EE1513)".
- demo99 absent in ~/nf-repo and all ~/nf-* worktrees → used as fresh gate copy. Jenkins idle (busy 0, queue 0), lastBuild #103 SUCCESS 321,704 ms, next 104. Port 9599 free (all 959x free; chosen 9599).
- Awsbox BEFORE: staging index 00f2d73947d6b4e808c7b0ac0d8f48aa0111e21ee2ea3f839598b24b540c710b, full 662f7fa0e98c8a11c4d6ed60f006e749fc939fd46dffc9b54eb1507627f13d8e, cover 4509036b850d4d94970b4838e9b61b0a8cef2417e2bc83426f5c6584ce82faeb (assets top 1513, NF_SHIP_EE:1513 ×1 in both slot files). Webroot BEFORE: index bccecf3ebd14eeabe1ba46c6b810f86056dfea80486e10293d3f5495d8e2bde4, full 10bb5078493db367a87332b7456c2f287b51ffe0df519333defb71a67ba0f735 (assets top 1440).

## 2. Landing
None — verified only: THE REACH (feature commit 8226b6f, delta base 97d43ad9e7f92dd8f9e55dd5b453d48e41289b9a, EE 1513 stamp) already the exo tip.

## 3. Gates (build.out, gates.out, poll.out) — PASS
- Fresh `cp -a builds/demo98 builds/demo99`; `diff -rq` identical; demo99 hash = demo98 hash (4ec8fe01…09d).
- Unit 1814/0. Jenkins #104 SUCCESS 265/0, failure set empty → Consumer Gate Standard (EE 1088) met.

## 4. Stamp (stamp.out, commit.out)
- Fresh ship worktree ~/nf-ship-ee1522 at 8226b6f; NF_SHIP_EE:1513→1522 and title EE1513→EE1522 in game3.js + page3.html of builds/demo98 in the ship worktree only; `python3 build3.py --lite` showed **"narration: 35 beats embedded"** (not degraded); index.html and lite.html each exactly 1× NF_SHIP_EE:1522; stamped unit 1814/0. Stamped index.html sha256 54981ed8e79da75bb2836e5d789a3693d67cf9562e65227120289660fff916d9, lite.html 3e38339652344edd5606203c28c863679f92e43e222c535b3413264a0c2ce101.
- Committed and pushed (see Verdict); ~/nf-repo ff'd to bd6e447; ship worktree clean (status 0).

## 5. Stage + verify (stage.out, verify.out)
Staged via hub route to awsbox ~/fox-phext-launch/site/: lite→index.html, full→nova-fox-full.html, assets/1522/ (53 files), cover.jpg. Slot-only patch applied: exactly 1× `"fullUrl": "index.html"` → `"fullUrl": "nova-fox-full.html"` in slot index only. All staged relative URLs resolve in slot.

sha256 both ends AFTER stamping:
- full: hub 54981ed8e79da75bb2836e5d789a3693d67cf9562e65227120289660fff916d9 == slot 54981ed8e79da75bb2836e5d789a3693d67cf9562e65227120289660fff916d9
- index (lite): hub 3e38339652344edd5606203c28c863679f92e43e222c535b3413264a0c2ce101 → slot 5b17d00ae07eac518a218cbfbb1229896dca843fc08d17879ad82e0602845c8d (difference is exactly the recorded fullUrl patch)
- phext: 5e68557812b5fe70ef07c710a4ad2cad53181e59b1c29d384f5bc45da7742bf6 (both ends)
- phext.gz: ed7bd9daf8bdba33fd42993e5292808bde2f19f6aec89821ed1528bf0d0d6965 (both ends)
- manifest: c6adcd20d9ba831cab11d706a75e5e6d05ff726475ca46c4f2f6ecdae7e2a31c (both ends)
- cover: 4509036b850d4d94970b4838e9b61b0a8cef2417e2bc83426f5c6584ce82faeb (both ends)

**Webroot NOT written**: before/after identical (index bccecf3e…bde4, full 10bb5078…f735), no assets/1522 in webroot (webroot assets top remains 1440). Gate copy demo99 removed; ~/nf-repo HEAD == origin/exo == ls-remote == bd6e447, tracked-dirty 0.

**Will's install step (his sudo step):** run the fixed install.sh on awsbox to install the staged EE 1522 build from ~/fox-phext-launch/site/ into the webroot.

## Evidence files (this directory)
RESULT.md, recon.out, build.out, gates.out, poll.out, stamp.out, commit.out, stage.out, verify.out, hub-*.sh, run-*.sh. (No cleanup.out — PASS path; gate-copy removal is in verify.out.) Hub-side: /tmp/e2e104-console.txt, /tmp/unit-reach1522.log, /tmp/ship-reach1522-ee.txt (=1522).
