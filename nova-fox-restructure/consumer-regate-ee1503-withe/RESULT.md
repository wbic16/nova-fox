# Consumer RE-GATE for THE WITHE (run EE 1503–1504) — RESULT: PASS — SHIPPED EE 1504

## Verdict
**PASS — THE WITHE SHIPPED at EE 1504.** The EE 1502 diagnosis verdict (harness/environment timing flake — unpinned Keeper-engagement premise raced by the 650 ms subspace tick; deterministic regression excluded; THE WITHE not on the code path) is confirmed by this re-gate: the same feature tree whose byte-identical copy failed Jenkins #99 on the fox-vision name passed Jenkins #100 with a fully empty failure set. No producer BUILD was needed; no re-landing (feature was already the exo tip).

- Unit: **1736 passed / 0 failed** (gate copy demo97, hub-side `node test3.mjs`, exit 0; stamped tree also 1736/0)
- Jenkins: **nova-fox-e2e #100 — SUCCESS**, queue item **721**, triggered exactly once via builders-token REST hub-side (token read hub-side from /root/ldap-credentials.txt, never printed/logged/recorded), params TREE=builds/demo97, HARNESS=cdp_test3.mjs, PORT=9597 (verified free), duration **321,730 ms**
- E2E: **265 passed / 0 failed** (E2E-SUMMARY). Failure names: **none** — no new failure names vs lineage baseline 265/0 (empty set). The #99 name `fox vision: out of phase, the Keeper is not seen the ordinary way` did NOT recur — so it is not a second failure; the flake disposition stands.
- **SHIP_EE: 1504** (computed hub-side at stamp time). Stamp commit: **8d9d5c83f01fc7a1cba50145daabe3e933083058** ("demo96: stamp NF_SHIP_EE:1504"). Push range: 2534bfef98af0fa06649786043af8390b479f1fe → 8d9d5c83f01fc7a1cba50145daabe3e933083058 on exo, never forced; ls-remote read-back matches; ~/nf-repo fast-forwarded.

## 1. Recon (recon.out) — PASS
- ~/nf-repo HEAD == origin/exo == ls-remote == 2534bfef98af0fa06649786043af8390b479f1fe, branch exo, tracked-dirty 0 (pre-existing untracked only: demo28/74/75/76, hub-verify script).
- REBASE-NEEDED total across top-level *.md: **0**.
- demo96/index.html sha256 == 09fd4595155197a08b4731da5a198eed8b2a5af1ed904a8447085f387c908e46, 6,266,989 bytes, exactly 1× NF_SHIP_EE:1494, title "Nova Fox (EE1494)".
- demo97 absent in ~/nf-repo and all ~/nf-* worktrees → used as fresh gate copy. Jenkins idle (busy 0, queue 0), lastBuild #99 FAILURE 321,718 ms, next 100. Port 9597 free (all 959x free).
- Awsbox BEFORE: staging index 8299d68674963acf7389e8221ff8253d8663e5a2728c9bb5941507cd99e7f4ed, full 4e5a596c6ca51efc95f2cc78a38ace967e4263882216de310575a137d085a168, cover 4509036b850d4d94970b4838e9b61b0a8cef2417e2bc83426f5c6584ce82faeb (assets top 1494). Webroot BEFORE: index bccecf3ebd14eeabe1ba46c6b810f86056dfea80486e10293d3f5495d8e2bde4, full 10bb5078493db367a87332b7456c2f287b51ffe0df519333defb71a67ba0f735 (assets top 1440).

## 2. Landing
None — verified only: THE WITHE (feature commit 2534bfe, delta base 22f0e0ac, EE 1494 stamp) already the exo tip.

## 3. Gates (build.out, gates.out, poll.out) — PASS
- Fresh `cp -a builds/demo96 builds/demo97`; `diff -rq` identical; demo97 hash = demo96 hash.
- Unit 1736/0. Jenkins #100 SUCCESS 265/0, failure set empty → Consumer Gate Standard (EE 1088) met.

## 4. Stamp (stamp.out, commit.out)
- Fresh ship worktree ~/nf-ship-ee1504 at 2534bfe; NF_SHIP_EE:1494→1504 and title EE1494→EE1504 in game3.js + page3.html of builds/demo96 in the ship worktree (demo96 in ~/nf-repo never edited directly); `python3 build3.py --lite` showed **"narration: 35 beats embedded"** (not degraded); index.html and lite.html each exactly 1× NF_SHIP_EE:1504; stamped unit 1736/0.
- Committed and pushed (see Verdict); ~/nf-repo ff'd to 8d9d5c8; ship worktree clean (status 0).

## 5. Stage + verify (stage.out, verify.out)
Staged via hub route to awsbox ~/fox-phext-launch/site/: lite→index.html, full→nova-fox-full.html, assets/1504/ (53 files), cover.jpg. Slot-only patch applied: exactly 1× `"fullUrl": "index.html"` → `"fullUrl": "nova-fox-full.html"` in slot index only. All staged relative URLs resolve in slot.

sha256 both ends AFTER stamping:
- full: hub b31309356c57a4366b4fc6b2ffba49bd3e6d35d284066bac2e321983536ae6ba == slot b31309356c57a4366b4fc6b2ffba49bd3e6d35d284066bac2e321983536ae6ba
- index (lite): hub 2b87f57b99df2f1da1e2254cb8a2c649985762a2f1b8f00662d431014ebab31d → slot 0de273337976b951e552e67c334095e59cbdf505109b5d72032fc6174f704015 (difference is exactly the recorded fullUrl patch)
- phext: 8cc0705d3ffd638f76d288d680b454e3f27ce862aa6e8863e4e125f1ea8ac91e (both ends)
- phext.gz: a37c314ad64f4f60eb1e920ae38140d0a9d87092a9e0818a9954a3731ef29f22 (both ends)
- manifest: dbe802d1e9d4f8cb3c513bdeffb24f1741b352d915882e3fab5c93b3f8bcd773 (both ends)
- cover: 4509036b850d4d94970b4838e9b61b0a8cef2417e2bc83426f5c6584ce82faeb (both ends)

**Webroot NOT written**: before/after identical (index bccecf3e…bde4, full 10bb5078…f735), no assets/1504 in webroot. Gate copy demo97 removed; ~/nf-repo HEAD == origin/exo == ls-remote == 8d9d5c8, tracked-dirty 0.

**Will's install step (his sudo step):** run the fixed install.sh on awsbox to install the staged EE 1504 build from ~/fox-phext-launch/site/ into the webroot.

## Evidence files (this directory)
RESULT.md, recon.out, build.out, gates.out, poll.out, stamp.out, commit.out, stage.out, verify.out, hub-*.sh, run-*.sh. (No cleanup.out — PASS path; gate-copy removal is in verify.out.) Hub-side: /tmp/e2e100-console.txt, /tmp/unit-regatewithe.log, /tmp/ship-regatewithe-ee.txt (=1504).
