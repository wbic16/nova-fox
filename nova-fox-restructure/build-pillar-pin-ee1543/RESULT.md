# BUILD EE 1543 — THE PILLAR menu-gate harness pin/instrumentation (BUILD return stage) — RESULT

## Verdict
**BUILD DONE.** Harness-only pin/instrumentation build landed in the fresh tree **builds/demo101** on the hub clone of wbic16/nova-fox@exo, unit green, committed and pushed. No game-code change, no change to THE PILLAR's feature delta, no e2e run this tick (full TEST is the next tick, per EE 1542 §7), nothing stamped, staged, or installed.

Evidence class: **read-back** (hub files, hashes, git state, and unit output read back hub-side; scripts/outputs in this directory: hub-verify.sh/run-verify.sh/verify.out, hub-build.sh/run-build.sh/build.out + edit-harness.py, hub-unit.sh/run-unit.sh/unit.out, hub-commit.sh/run-commit.sh/commit.out). Hub clock: EE_NOW 1542 at verify (2026-11-29T11:53:59-06:00), EE_NOW 1543 at build and commit.

## 1. Verification (verify.out) — ALL MATCH, no stop condition
- Fetch exit 0; branch `exo`; hub HEAD == origin/exo == ls-remote == `0cc9027b9e1162e278384f63aa605745214ad86e` — exo had not moved.
- Tracked dirty: **0** (untracked only the pre-existing set: builds/demo28/, demo74/, demo75/, demo76/, hub-verify-ee1080-readonly.sh).
- REBASE-NEEDED grep across top-level *.md: **0 total** (BUILD-QUEUE.md, JOY-BANTER-DRAFT-EMISE.md, JOY-BANTER.md, MR-ENTRY.md, README.md — each 0).
- builds/demo100/index.html: 6,280,784 bytes, sha256 `8941428b72735f8a70f60e0b1bb8883dd82da827eed3dc50f9fb48fa7cac7fe5` — MATCH; valued token `NF_SHIP_EE:1532` exactly once.
- builds/demo101 did **not** exist hub-side → used as the fresh tree (demo102–105 also free).

## 2. The build (build.out)
- `cp -a builds/demo100 builds/demo101` (exit 0); demo100 never edited. Edit applied by edit-harness.py (each replacement asserted exactly 1 occurrence; EDIT_OK), `node --check builds/demo101/cdp_test3.mjs` exit 0.
- **Only cdp_test3.mjs differs** between demo100 and demo101 (see §3).

### Exact diff summary — builds/demo101/cdp_test3.mjs vs demo100 (menu-gate leg only)
1. A2-HARNESS comment: "later tick re-writes 4242" → "later tick re-writes the pin".
2. Premise (was L2263–2264): added an EE1543 comment naming the mechanism (fixed 4242 pin is reachable; recordStandings() is monotonic-up; Jenkins #106/#109), then
   - `const menuPin = (await evalJs("NOVA_FOX3.scoreNow()")) + 100000;`
   - premise write now interpolates the pin through the same A2-HARNESS path: `NOVA_FOX3.standings.best = ${menuPin}` and the localStorage mirror `nova-phox-standings` = `{ ...NOVA_FOX3.standings, best: ${menuPin}, score: ${menuPin} }`. The `nova-phox-name = 'e2e-old-name'` premise line is unchanged.
3. Check 1 "menu: a new game asks first — nothing is wiped yet": now reads one snapshot `menuDiag1 = { armed: menuState().newGameArmed, lsBest: JSON.parse(localStorage 'nova-phox-standings').best, memBest: NOVA_FOX3.standings.best, score: NOVA_FOX3.scoreNow() }` and asserts `menuDiag1.armed === true && menuDiag1.lsBest === menuPin`, with detail string `` `armed=${…} lsBest=${…} memBest=${…} score=${…} pin=${menuPin}` ``.
4. Check 2 "menu: keeping playing disarms the gate, record intact": same snapshot pattern (`menuDiag2`), asserts `armed === false && lsBest === menuPin`, same detail-string fields.
5. Follow-on "menu: confirming starts over" wipe check: `best !== 4242` → `best !== menuPin`.

### Other literal-4242 uses (task item 3d)
Whole-file grep of demo100's cdp_test3.mjs found 4242 **only** inside this menu leg (premise L2263–2264, checks L2270/L2274, wipe check L2285, and the A2-HARNESS comment L2259/L2262). **No unrelated 4242 uses exist elsewhere in the file** — nothing was left untouched on that account. In demo101, the only remaining 4242 occurrences are two comment lines, both inside the leg: L2259 (the historical Jenkins #38 note) and L2263 (the new EE1543 comment explaining why the fixed pin was reachable). No functional 4242 remains.

## 3. Game-bytes-identical proof (build.out)
- `diff -rq builds/demo100 builds/demo101`: the **only** differing file is cdp_test3.mjs.
- Per-file sha256 over all files **excluding** cdp_test3.mjs: **1,280 files compared, sha lists identical** (diff exit 0). This covers world.js, game3.js, page*.html, economy.js, test3.mjs, build3.py, index.html, and all assets.
- cdp_test3.mjs sha256: demo100 `e372cfc479ed21ca1b74d88e166ac8737ad0c40b0a39969ee395f579f6561736` → demo101 `9b09181815da97aca21cc5bf9c83e5e2e989d4b13d046738bfaa000c0d99ed3e`.

## 4. Unit (unit.out)
- `node test3.mjs` in builds/demo101 hub-side: **1896 passed, 0 failed**, exit code **0** (43 `pillar:` checks among them). Same count as demo100's build unit (1896/0) — expected, since test3.mjs is byte-identical and the harness change is e2e-only.
- No e2e run this tick: no Jenkins trigger, no direct cdp run — by instruction.

## 5. Commit + push (commit.out)
- Commit **`615cbf1b1b7c3a53a1b8b448841a82e0a9c01d37`** on exo: "demo101: THE PILLAR — menu-gate harness pin/instrumentation build (harness-only, game bytes identical to demo100)". Parent 0cc9027.
- Files changed: **1,281 files, all under builds/demo101/** (the new tree; 0 files outside it).
- Push: exit 0, `0cc9027..615cbf1 exo -> exo`, no force. ls-remote and origin/exo after push both `615cbf1b1b7c3a53a1b8b448841a82e0a9c01d37`; tracked dirty after: 0.
- demo101 index.html: 6,280,784 bytes, sha256 `8941428b72735f8a70f60e0b1bb8883dd82da827eed3dc50f9fb48fa7cac7fe5` (identical to demo100, as required); valued token `NF_SHIP_EE:1532` exactly **once** — inherited, **not stamped** (producer tree).

## 6. Next step
THE PILLAR returns to TEST in demo101: unit (already green at build) + ONE Jenkins e2e trigger per loop rules. The menu-gate pair is now self-diagnosing: any future failure prints armed/lsBest/memBest/score/pin on its FAIL line, and the pin sits 100000 above the session score at premise time, so the monotonic recordStandings() race diagnosed in EE 1542 cannot re-raise best past it within the leg. No MERGE-READY until a full TEST completes green. Rulings preserved: the Lance stays unruled/dormant, token parameters (n)/(o) keep draft behavior, price is $6 via Gumroad only.
