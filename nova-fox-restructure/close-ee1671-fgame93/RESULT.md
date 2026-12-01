# CLOSE EE 1671 — F-GAME-93 F1 aggro diagnostic (shipped EE 1630, demo141) — RESULT

## Verdict: ALL-MATCH

No mismatches. All verification groups match the EE 1630 ship record, with expected supersessions noted (hub exo and awsbox staging now carry EE 1665; webroot still EE 1654 — none are mismatches).

- **Verification EE (hub-side): EE 1671** — computed on aletheia-core at 2026-11-30 02:52:04 CST (unix 1796028724; EE = floor((1796028724−1795327200)/420)+1 = 1671).
- Evidence class: **read-back**. Evidence: `verify.out`, `hub-verify.sh`, `run-verify.sh` in this directory. Read-only throughout: no edits to any repo, no commits, no pushes, no Jenkins triggers, no staging, no stamping, no awsbox writes.

## 1. Hub exo — MATCH
- `git fetch origin` exit 0 in ~/nf-repo on aletheia-core.
- origin/exo == ls-remote exo == **e28448347aebe8a37f5e6b790ada04bc7ffe8dc4** ("demo156: stamp NF_SHIP_EE:1665") — expected current head (EE 1665 supersession, expected).
- ~/nf-repo tracked-dirty: **0** (only untracked entries: builds/demo28/, demo74/, demo75/, demo76/, and a stray hub-verify script).

## 2. EE 1630 ship record anchors — MATCH (stamp reachable; lineage note)
- Stamp **a55d61ded7c84684d0b7b9b61b50f88fdd43c9b4**: `git cat-file -t` = commit in ~/nf-repo; subject "demo141: stamp NF_SHIP_EE:1630"; **parent is exactly land commit 305a03746832548448a74232aa25ab5dd927b4a9**.
- Land **305a03746832548448a74232aa25ab5dd927b4a9**: `git cat-file -t` = commit; subject names the EE 1628 consumer land of F-GAME-93 (from ee1622-fgame93-rebase 553786b, delta vs demo135@4cb8b3a: game3.js, page3.html, test3.mjs) stacked with F94/F96/F97/modularization.
- **Lineage note (not a mismatch):** neither stamp nor land is an ancestor of origin/exo in the fresh repo (`merge-base --is-ancestor` exit 1 for both) — the fresh exo lineage runs through the EE 1634 ION CANNON import (eb4345e → c443d5c → …). The pre-import objects are nevertheless present in the shared object store of ~/nf-repo (all hub worktrees share it), and the archive-lineage clone **~/nf-ship-ee1630 has HEAD exactly a55d61d** [ship-ee1630]. ~/nf-import and ~/nf-verify / ~/nf-verify-cannon do NOT hold the objects. Because the stamp object IS reachable in ~/nf-repo, the full `git show` verification below was performed — not just the fallback persistence check — and the fallback check was also run and passes (see demo156 persistence).

### demo141 at stamp commit a55d61d (via git show) — MATCH
- index.html sha256: **39a3e32d8744eb8853d24d9d68722ac72cae08cfcd79078f9ada0595501e726b** — exact match (6,525,186 B).
- lite.html sha256: **5ac9be44ba0d60c2767309c8827d91848250d03431b4e04ac3425551949fe892** — exact match (10,870 B).
- NF_SHIP_EE:1630 exactly **1×** in each of index.html, lite.html, game3.js; no other NF_SHIP_EE value in those three files.

### F-GAME-93 markers in demo141 — MATCH
- game3.js: `F-GAME-93` ×7. Diagnostic block at line 6913 ("F1 aggro diagnostic (F-GAME-93, EE 1610)"): `aggroDiagOn`, `aggroDiagRowsFor(monsters, realmId, foxPos, posOf)` (predicate: alive, this realm, engaged||aggro), `aggroDiagRows()`, `aggroDiagText(rows)` ("distances in blocks", "no monsters aggro"), `renderAggroDiag()`, `toggleAggroDiag(force)`. F1 handler line 12240: `if (e.code === "F1") { e.preventDefault(); toggleAggroDiag(); return; }`; console pass-through line 13139; `r.F1 = "is the aggro diagnostic key"` line 2292; frame refresh `renderAggroDiag(); // F-GAME-93` line 12835; `NOVA_FOX3` exposes `aggroDiag` / `toggleAggroDiag` lines 13904–13905. Counts: aggro ×34, F1 ×7, diagnostic ×7, distance ×35.
- page3.html: `F-GAME-93` ×1 (line 670 comment); `#aggrodiag` / `#aggrodiag-body` CSS, overlay `<div class="overlay hudpanel" id="aggrodiag" style="display:none">` with "Aggro diagnostic" / "no monsters aggro" (lines 1059–1061), help line names "F1 the aggro diagnostic (distance to each aggro monster, in blocks)".
- test3.mjs: `F-GAME-93` ×17; pin block header line 13452. **Exactly 13 check names** beginning `F-GAME-93:` — listed-set-equals-aggro-set, distances-match-positions, sorted-nearest-first/boss-state, live-distance-change, empty-text, readout-names/id/distance, plus 7 source pins (F1 toggle+preventDefault, F1 reserved, F1 occurrence sites, frame refresh, console never swallows F1, overlay in page3.html, NOVA_FOX3 exposure). **+13 pins — exact expected count.**
- Ship arithmetic confirmed: **2279 = 2205 + 13 (F93) + 18 (F94) + 17 (F96) + 26 (F97) + 0 (modularization)**.

### Feature persistence in current head demo156 (origin/exo) — MATCH
- game3.js `F-GAME-93` ×7, page3.html ×1, test3.mjs ×17, index.html ×8 — same marker counts as demo141; the full diagnostic block, F1 handler, overlay, and **all 13 F-GAME-93 check names** are present unchanged in demo156. demo156 files carry NF_SHIP_EE:1665 ×1 (index/lite/game3).

## 3. REBASE-NEEDED — MATCH
- Per-file `grep -c 'REBASE-NEEDED'` across top-level *.md in ~/nf-repo (BUILD-QUEUE.md, JOY-BANTER-DRAFT-EMISE.md, JOY-BANTER.md, MR-ENTRY.md, README.md — all 0): **REBASE_TOTAL: 0**.

## 4. Awsbox via hub route, read-only + Jenkins — MATCH (EE 1665 supersession expected)
Staging slot ~/fox-phext-launch/site/ carries EE 1665:
- Full (nova-fox-full.html) sha256: **f6286104d31f35d9dee29f78aa5e4526144d7b96f8f83fa625e774a5903a1d2a** — exact expected match; slot index sha256 9af3c06b7b24dc44e78cca3452610a69ef49cfb8f97bb09483e617785c90e5b9; index and full each NF_SHIP_EE:1665 ×1.
- assets/1665 present with **56 files**.
- install.sh sha256: **dffa932a0cc3b0a616d971a709b051a81bbe5fa1c86198871d617607a082d1e9** — exact expected match.

Webroot /sites/web/fox.phext.io — still installed EE 1654:
- Full sha256 **aa8a6a152dbb952a073ab4eb09c17b83f160533262ffdf1826a4a6f0fa9b8fdb** — exact expected match; index sha256 dba8cbcf0820ec9e00b519dff1a66df7520f30c6dd87b702fdec6898e642b4cc; index and full each NF_SHIP_EE:1654 ×1; **no variants/ in webroot**.

Jenkins nova-fox-e2e, read-only via hub builders token:
- Token read hub-side from /root/ldap-credentials.txt via sudo -n; length **34** only reported, token never printed.
- lastBuild **#134, result SUCCESS, building false**; lastCompletedBuild #134; lastSuccessfulBuild #134; **nextBuildNumber 135**; **queue count 0**.

## 5. Carried gate counts (from the EE 1630 ship record, NOT re-run)
- Unit: **2279 passed / 0 failed**.
- Jenkins nova-fox-e2e **#127 SUCCESS, 265 passed / 0 failed**.
