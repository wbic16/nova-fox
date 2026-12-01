# BUILD EE 1547 — THE PILLAR fox-vision engagement pin + strike instrumentation (BUILD return stage) — RESULT

## Verdict
**BUILD DONE.** Harness-only pin/instrumentation build landed in the fresh tree **builds/demo102** on the hub clone of wbic16/nova-fox@exo, unit green, committed and pushed. No game-code change, no change to THE PILLAR's feature delta, no change to the strike loop's budget (90) or cadence (sleep 220), no e2e run this tick (full TEST is the next tick, per EE 1546 diagnosis §7), nothing stamped, staged, or installed.

This build answers the EE 1546 diagnosis of Jenkins #110 (262/3): the fox-vision out-of-phase leg was an ESTABLISHED engagement-premise flake (EE 1502 mechanism, second failure — #99 → #110), and the strike kill leg was UNDETERMINED because it logged no detail at loop exit.

Evidence class: **read-back** (hub files, hashes, git state, and unit output read back hub-side; scripts/outputs in this directory: hub-verify.sh/run-verify.sh/verify.out, hub-inspect.sh/run-inspect.sh/inspect.out, hub-build.sh/run-build.sh/build.out + edit-harness.py, hub-unit.sh/run-unit.sh/unit.out, hub-commit.sh/run-commit.sh/commit.out). Hub clock: EE_NOW 1546 at verify (2026-11-29T12:21:30-06:00), EE_NOW 1547 at build and commit.

## 1. Verification (verify.out) — ALL MATCH, no stop condition
- Fetch exit 0; branch `exo`; hub HEAD == origin/exo == ls-remote == `615cbf1b1b7c3a53a1b8b448841a82e0a9c01d37` ("demo101: THE PILLAR — menu-gate harness pin/instrumentation build") — exo had not moved; no silent rebase.
- Tracked dirty: **0** (untracked only the pre-existing set: builds/demo28/, demo74/, demo75/, demo76/, hub-verify-ee1080-readonly.sh).
- REBASE-NEEDED grep across top-level *.md: **0 total** (BUILD-QUEUE.md, JOY-BANTER-DRAFT-EMISE.md, JOY-BANTER.md, MR-ENTRY.md, README.md — each 0).
- builds/demo101/index.html: 6,280,784 bytes, sha256 `8941428b72735f8a70f60e0b1bb8883dd82da827eed3dc50f9fb48fa7cac7fe5` — MATCH; valued token `NF_SHIP_EE:1532` exactly once.
- builds/demo102 did **not** exist hub-side → used as the fresh tree (demo103–105 also free).
- Field anatomy confirmed hub-side before editing (inspect.out): guardian record carries `hp` (30), `boss` (null until `_guardianTick` creates `{ state: "guard", … }`, world.js L2378/L2616), `hurtSeq` (L2360), `engaged`/`aggro`; fox state is `NOVA_FOX3.state.hp` / `NOVA_FOX3.state.dead`. No `boss` references existed in demo101's cdp_test3.mjs.

## 2. The build (build.out)
- `cp -a builds/demo101 builds/demo102` (exit 0); demo101 never edited. Edit applied by edit-harness.py (each of the 4 replacements asserted exactly 1 occurrence; EDIT_OK), `node --check builds/demo102/cdp_test3.mjs` exit 0.
- **Only cdp_test3.mjs differs** between demo101 and demo102 (see §3).

### Exact diff summary — builds/demo102/cdp_test3.mjs vs demo101 (harness only)
1. **Fox-vision out-of-phase leg (was L1782–1783) — premise pin + detail.** Immediately before the check, a setup evaluate in the glimpses-leg idiom (the A2-HARNESS pin the "putting the sense down" leg already carries): `m.engaged = false; m.aggro = false; m.phase = 1; if (m.boss) m.boss.state = "guard";`. The check now reads one diagnostic evaluate (phase pinned to 1 inside it, as before) returning `{ engaged, bossState: m.boss?.state, vis: monsterVisible(m), fam: familiarSeen(id), pass: !vis && !fam }`, asserts `pass === true` — the identical assertion condition — and carries the detail string `` `engaged=${…} bossState=${…} monsterVisible=${…} familiarSeen=${…}` ``. An EE1547 comment names the mechanism (Chebyshev distance 2 from the Keeper's post, inside the ≤6 wake radius; one 650 ms tick in the placement→check gap sets engaged and `monsterVisible` returns true regardless of phase).
2. **Strike kill loop (L1121ff) — iteration counter only.** `let shadowIters = 0;` added beside `shadowDown`, set to `i + 1` at the top of each iteration. The 90-attempt budget, the 220 ms cadence, the reposition/aim/`tryStrike()` body, and every assertion condition are byte-unchanged.
3. **Strike check 1 "the Shadow falls to the fox's own strike" — detail at loop exit.** A post-loop snapshot evaluate reads the guardian's `hp`/`alive`/`boss.state`/`hurtSeq` and the fox's `state.hp`/`state.dead`; the check asserts `shadowDown` as before and carries the detail string `` `gHp=${…} gAlive=${…} bossState=${…} hurtSeq=${…} foxHp=${…} foxDead=${…} iters=${shadowIters}` ``.
4. **Strike check 2 "the vanquish ends the encounter, and the cap fades" (chained on check 1) — same fields as detail.** The two waitFor conjuncts are unchanged; a third argument evaluates the same guardian/fox fields plus `iters` after the waits complete, per EE 1546 §7 scope item 2.

## 3. Game-bytes-identical proof (build.out)
- `diff -rq builds/demo101 builds/demo102`: the **only** differing file is cdp_test3.mjs.
- Per-file sha256 over all files **excluding** cdp_test3.mjs: **1,280 files compared, sha lists identical** (diff exit 0). This covers world.js, game3.js, page*.html, economy.js, test3.mjs, build3.py, index.html, and all assets.
- cdp_test3.mjs sha256: demo101 `9b09181815da97aca21cc5bf9c83e5e2e989d4b13d046738bfaa000c0d99ed3e` → demo102 `cf05b16a4e770d78db4657a9a5441cfee85aea5dde7812e4192be852c4406df1`.

## 4. Unit (unit.out)
- `node test3.mjs` in builds/demo102 hub-side: **1896 passed, 0 failed**, exit code **0** (43 `pillar:` checks among them). Same count as demo101's build unit (1896/0) — expected, since test3.mjs is byte-identical and the harness change is e2e-only.
- No e2e run this tick: no Jenkins trigger, no direct cdp run — by instruction.

## 5. Commit + push (commit.out)
- Commit **`f3aaf6dd530ab4ba20d0cbd69ab45a40de526813`** on exo: "demo102: THE PILLAR — harness pin/instrumentation build (fox-vision engagement pin + strike detail; harness-only, game bytes identical to demo101)". Parent 615cbf1.
- Files changed: **1,281 files, all under builds/demo102/** (the new tree; 0 files outside it).
- Push: exit 0, `615cbf1..f3aaf6d exo -> exo`, no force. ls-remote and origin/exo after push both `f3aaf6dd530ab4ba20d0cbd69ab45a40de526813`; tracked dirty after: 0.
- demo102 index.html: 6,280,784 bytes, sha256 `8941428b72735f8a70f60e0b1bb8883dd82da827eed3dc50f9fb48fa7cac7fe5` (identical to demo101, as required); valued token `NF_SHIP_EE:1532` exactly **once** — inherited, **not stamped** (producer tree).

## 6. Next step
THE PILLAR returns to TEST in demo102: unit (already green at build) + ONE Jenkins e2e trigger per loop rules — a fresh full TEST. Both previously un-diagnosable legs are now self-diagnosing: a fox-vision failure prints engaged/bossState/monsterVisible/familiarSeen at the measured instant with the engagement premise pinned, and a strike failure prints guardian hp/boss state/hurtSeq, fox hp/dead, and iterations used at loop exit — so the next run, pass or fail, produces evidence instead of a bare boolean. No MERGE-READY until a full TEST completes green vs the #107 baseline (265/0). Rulings preserved: the Lance stays unruled/dormant, token parameters (n)/(o) keep draft behavior, price is $6 via Gumroad only.
