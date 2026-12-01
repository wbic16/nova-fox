# BUILD EE 1551 — THE PILLAR fox-vision single-evaluate pin (harness-only) — RESULT

## Verdict
**BUILD DONE.** Harness-only pin build landed in the fresh tree **builds/demo103** on the hub clone of wbic16/nova-fox@exo, unit green, committed and pushed. This build implements the EE 1550 diagnosis §6 fix for the Jenkins #111 sole failure (`fox vision: out of phase, the Keeper is not seen the ordinary way`, detail `engaged=true bossState=stalk monsterVisible=true familiarSeen=true`): the out-of-phase pin and check were two separate CDP evaluates, and the pin's `boss.state="guard"` reset re-armed the guard→stalk transition on the 650 ms tick in the pin→check gap. No game-code change, no PILLAR delta change, no e2e run this tick (no Jenkins trigger — by instruction), nothing stamped, staged, or installed, no awsbox contact.

Evidence class: **read-back** (hub files, hashes, git state, and unit output read back hub-side; scripts/outputs in this directory: hub-verify.sh/run-verify.sh/verify.out, hub-build.sh/run-build.sh/build.out + edit-harness.py, hub-unit.sh/run-unit.sh/unit.out, hub-commit.sh/run-commit.sh/commit.out). Hub EE samples: **EE_NOW 1550** at verify (2026-11-29T12:46:35-06:00), build (12:48:02), and unit start (12:48:17); **EE_NOW 1551** at commit (12:52:45). No token values recorded anywhere in this directory.

## 1. Verification (verify.out) — ALL MATCH, no stop condition
- Fetch exit 0; branch `exo`; hub HEAD == origin/exo == ls-remote == `f3aaf6dd530ab4ba20d0cbd69ab45a40de526813` ("demo102: THE PILLAR — harness pin/instrumentation build") — expected base, exo had not moved.
- Tracked dirty: **0** (untracked only the pre-existing set: builds/demo28/, demo74/, demo75/, demo76/, hub-verify-ee1080-readonly.sh).
- REBASE-NEEDED grep across top-level *.md: **0 total** (BUILD-QUEUE.md, JOY-BANTER-DRAFT-EMISE.md, JOY-BANTER.md, MR-ENTRY.md, README.md — each 0).
- builds/demo102/index.html: **6,280,784 bytes**, sha256 `8941428b72735f8a70f60e0b1bb8883dd82da827eed3dc50f9fb48fa7cac7fe5` — MATCH; valued token `NF_SHIP_EE:1532` exactly once. demo102 cdp_test3.mjs sha256 `cf05b16a4e770d78db4657a9a5441cfee85aea5dde7812e4192be852c4406df1` — MATCH.
- builds/demo103 did **not** exist hub-side → used as the fresh tree.
- Source lines confirmed hub-side before editing (verify.out): out-of-phase pin at demo102 L1797, check evaluate at L1798; glimpses pin at L1825, its check at L1826–1828 (first check evaluate L1827 in the diagnosis's numbering).

## 2. The build (build.out)
- `cp -a builds/demo102 builds/demo103` (exit 0); demo102 never edited. Edits applied by edit-harness.py — 2 replacements, each asserted exactly 1 occurrence; EDIT_OK. `node --check builds/demo103/cdp_test3.mjs` exit **0**. Post-edit grep: `boss.state = "guard"` count **0** in demo103 cdp_test3.mjs.
- **Only cdp_test3.mjs differs** between demo102 and demo103 (see §3).

### Exact edits — builds/demo103/cdp_test3.mjs (harness only)
1. **Out-of-phase leg (demo102 L1797–1798 → demo103 L1803 single evaluate).** Deleted the separate pin evaluate (demo102 L1797) and folded the full pin into the check evaluate: one synchronous IIFE that finds the monster by `guardianId`, returns `{ missing: true, pass: false }` if absent (unchanged), then sets `m.engaged = false; m.aggro = false; m.phase = 1;` and reads `monsterVisible` / `familiarSeen` in the same evaluate. The `m.boss.state = "guard"` reset is **dropped entirely**. Detail string unchanged (`` `engaged=${…} bossState=${…} monsterVisible=${…} familiarSeen=${…}` ``); assertion condition unchanged (`oopDiag.pass === true`). The stale tail of the EE1547 comment (which described the "guard" reset) was replaced with an EE1551 note naming the #111 mechanism; the rest of the comment block is untouched.
2. **Glimpses leg (demo102 L1825 pin + L1826–1828 check → demo103 L1831–1834).** Opportunistic same-pattern hardening: deleted the separate pin evaluate and folded the pin into the first check evaluate the same way — the evaluate now sets `m.engaged = false; m.aggro = false; m.phase = 1;` before returning `!NOVA_FOX3.familiarSeen(guardianId)`. Assertion condition unchanged; the second conjunct (`monsterLit` waitFor, 30000 ms "keeper unlit") is byte-unchanged. An EE1551 comment marks the fold.

## 3. Game-bytes-identical proof (build.out)
- `diff -rq builds/demo102 builds/demo103`: the **only** differing file is cdp_test3.mjs.
- Per-file sha256 over all files **excluding** cdp_test3.mjs: **1,280 files compared, sha lists identical** (diff exit 0). This covers world.js, game3.js, page*.html, economy.js, test3.mjs, build3.py, index.html, and all assets.
- cdp_test3.mjs sha256: demo102 `cf05b16a4e770d78db4657a9a5441cfee85aea5dde7812e4192be852c4406df1` → demo103 **`9b2462eea6606b265ac43e9b8620dbdf59c51d39453bdc17db9472cd62591d3c`**.
- demo103 index.html byte-identical to demo102: 6,280,784 bytes, sha256 `8941428b72735f8a70f60e0b1bb8883dd82da827eed3dc50f9fb48fa7cac7fe5`; valued token `NF_SHIP_EE:1532` exactly **once** — inherited, **not stamped** (producer tree).

## 4. Unit (unit.out)
- `node test3.mjs` in builds/demo103 hub-side: **1896 passed, 0 failed**, exit code **0** (43 `pillar:` checks among them). Matches the expected count exactly — test3.mjs is byte-identical to demo102's and the harness change is e2e-only.
- No e2e run this tick: no Jenkins trigger, no direct cdp run — by instruction.

## 5. Commit + push (commit.out)
- Commit **`2bb1abd5dc7d884f5f117f6d5cc306b073bcd68b`** on exo: "demo103: THE PILLAR — harness pin build (fox-vision single-evaluate pin, drop guard reset, glimpses fold; harness-only, game bytes identical to demo102)". Parent **`f3aaf6dd530ab4ba20d0cbd69ab45a40de526813`**.
- Files changed: **1,281 files, all under builds/demo103/** (the new tree; 0 files outside it).
- Push: exit 0, `f3aaf6d..2bb1abd exo -> exo`, no force. ls-remote and origin/exo after push both `2bb1abd5dc7d884f5f117f6d5cc306b073bcd68b`; tracked dirty after: 0.
- demo103 cdp_test3.mjs final sha256: `9b2462eea6606b265ac43e9b8620dbdf59c51d39453bdc17db9472cd62591d3c`.

## 6. Next step
THE PILLAR returns to TEST in demo103 in the next tick: unit (already green at build) + ONE Jenkins e2e trigger per loop rules — a fresh full TEST against the #107 baseline (265/0). The out-of-phase premise now holds by construction (pin and read share one synchronous evaluate, and nothing re-arms guard→stalk), so a repeat failure of that name in demo103 would be a new mechanism, not this race. No MERGE-READY until a full TEST completes green vs the baseline. Rulings preserved: the Lance stays unruled/dormant, token parameters (n)/(o) keep draft behavior, price is $6 via Gumroad only — nothing in this build touches them.
