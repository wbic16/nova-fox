# PRODUCER REBASE — THE FLICKER answers REBASE-NEEDED — EE 1373–1375 (2026-11-28 16:05–16:20 CST)

Producer tick, hub-side only on aletheia-core. No push to exo, no staging, no NF_SHIP_EE stamp, no awsbox touch, no direct e2e. ~/nf-identity and demo75 untouched in every worktree.

## Verdict

**REBASE COMPLETE — REBASE-NEEDED flag CLEARED.** The Flicker tree at builds/demo74 is now genuinely built on the tuned demo73 (exo b6550d4): logical sources = tuned demo73 + Flicker delta, all 3 world.js hunks hand-composed preserving both features' semantics, plus one non-textual composition the textual merge could not see (tx/ty, below). **Unit: 1350 passed / 0 failed** — exactly the predicted 1314 (tuned) + 36 (Flicker). New feature commit **e648ae6** on branch flicker-build in ~/nf-flicker, parent c109c03, worktree clean, NOT pushed (producer never pushes game-tree merges).

**E2E (reported separately, honestly): Jenkins nova-fox-e2e #62 — FAILURE, 257 passed / 8 failed.** The 8 failed names are byte-for-byte the consumer build #61 set on the TUNED-ONLY demo75 tree (257/8): the 5 touch/flip names plus the known ladder trio. The rebased Flicker tree introduces **zero new failure names** versus the tuned tree alone, and no Flicker check fails. This is the pre-existing demo75 touch/flip failure set (charged to the consumer build demo75 at EE 1369, root cause still producer-owed), NOT a Flicker regression and NOT absorbed/hidden here. No re-trigger was attempted.

## Hub state verification (recon, EE 1373)

- ~/nf-repo after fetch: HEAD == origin/exo == ls-remote == `b6550d4b5654bd8238f2515023a47e3f33a00c7d`, tracked-clean.
- ~/nf-flicker: branch flicker-build, HEAD `c109c03dbdff26d90578442aca2c60af2599e726`, parent b6550d4, status clean (0 dirty) — exactly as briefed. No discrepancy; work proceeded.
- Markers confirmed: nf-flicker builds/demo73 is the TUNED tree (FAMILIAR_RANGE_CELLS = 24, PURSUIT_CAP_CELLS present); builds/demo74 was the UNTUNED base (FAMILIAR_RANGE_CELLS = 48, no PURSUIT_CAP_CELLS, flickerRises present).
- Pre-rebase demo74 vs untuned demo73 (ebd9b62) differed in exactly the 5 known files (world.js, game3.js, test3.mjs, _built_module3.mjs, index.html) — the EE 1365 footprint, re-verified.

## How the rebase was built

3-way merge per logical file (`git merge-file`, current = tuned demo73 @ b6550d4, base = untuned demo73 @ ebd9b62, other = Flicker demo74 @ c109c03), then demo74 replaced by a copy of the tuned demo73 with the merged sources installed, artifacts regenerated with the tree's own `python3 build3.py` (plain, no --lite — the EE 1365 original build method; hub-side). Build health: index.html 6,173,106 bytes, narration 35 beats embedded / 70 narration mentions (same as the pre-rebase demo74), NF_SHIP_EE:1361 exactly once (inherited, unstamped), zero conflict markers. NOT degraded (no EE 969-style loss).

- game3.js: merged CLEANLY (0 conflicts) — consumer's claim verified, not assumed.
- test3.mjs: merged CLEANLY (0 conflicts) — verified.
- world.js: exactly the 3 expected conflicts, resolved as follows.

### Hunk 1 — rise kind + spawn guard (~line 1127)

Flicker's rise ternary kept verbatim; tuning's `placeOk` guard applied to the spawn call:

```js
      const riseKind = realmId === "ashfall" && huskRises(r.seed, sx, sy)
        ? "husk"
        : realmId === "nova" && flickerRises(r.seed, sx, sy)
          ? "flicker" : "surface"; // THE FLICKER: a Nova Prime scroll that would rise a surface thing rises a flicker instead when its hash says so (one in five — see flickerRises)
      if (placeOk) this.spawnMonster(realmId, gx, gy, riseKind);
```

### Hunk 2 — engage condition (~line 1530)

Tuning's F-GAME-33 comment and rewritten condition kept; Flicker's kind added to the engage kind list:

```js
      // surface thing of the dark — its phase pins to visible,
      // the strike can always find it, and the reaper below will
      // never sink it back WHILE it stays engaged. F-GAME-33:
      // what has found you stays — until you leave it behind
      // (the disengage block immediately below).
      if ((m.kind === "surface" || m.kind === "husk" || m.kind === "flicker") && !m.engaged && !heldOff && !guardOn &&
```

### Hunk 3 — pursuit steps (~line 1585) + the tx/ty composition

Flicker's transit block kept verbatim, with tuning's cap applied immediately after it:

```js
        steps = Math.min(steps, PURSUIT_CAP_CELLS); // F-GAME-33: every modifier composes UNDER the cap — the total a thing may pursue in one tick, so escape at a run is always a real choice (the husk/snare splits below only ever take steps away)
```

**Non-textual composition (found by the unit suite, not by the merge):** tuning changed the hunt block's `let tx = pcx, ty = pcy` to `const tx` (F-GAME-33 no-intercept), while the Flicker transit block reassigns `tx = m._flickerTarget.x` — the first unit run died with `TypeError: Assignment to constant variable` at the burst line (1005 ok lines in, all Flicker rise/beat checks green up to that point). There is a second, deeper difference: in the untuned lineage the step loop steps directly at tx/ty (`_monsterStep(m, tx, ty)`), but tuning steps along the heading-bent `aim` cell (`_monsterStep(m, aim.x, aim.y)`, breaking on `m.gx === tx && m.gy === ty`). Composed faithfully, preserving both semantics:

- `let tx = pcx, ty = pcy;` (restored mutability; value discipline unchanged).
- The Flicker transit block now sits BEFORE `this._turnMonster(m, tx, ty)` and the `aim` computation (both moved to just after the PURSUIT_CAP line, with an in-code "REBASE EE 1373" comment saying why). A bursting flicker's heading therefore bends toward its CAPTURED target cell — the burst is never re-aimed mid-burst (Flicker design) — under tuning's turn-rate cap and aim discipline (F-GAME-41). For every other kind tx/ty are never reassigned, so turn/aim/step behavior is byte-for-byte the tuned behavior; steps computation does not read heading, so the reorder is behavior-identical for non-flickers.
- The step loop's stop condition (`m.gx === tx && m.gy === ty`) now stops a bursting flicker ON its captured target, as its design intends ("bursts run at the captured target and stop on it").

## Files changed vs c109c03 (commit e648ae6, 9 files, +1538/−174)

builds/demo74/: world.js, game3.js, test3.mjs (merged sources), _built_module3.mjs + index.html (regenerated by build3.py), lite.html + assets/1361/{manifest.json, nova-fox.phext, nova-fox.phext.gz} (now the tuned demo73 copies — the tuning delta's regenerated lite/assets, carried with the tuned base; plain build3.py does not regenerate them, matching the EE 1365 build posture).

Rebased demo74 vs TUNED demo73 differs in exactly the 5 logical files — the pure Flicker delta on the tuned base:
- world.js +92/−19 (line-diff vs tuned demo73 working tree; the delta is unchanged in size from the original footprint)
- game3.js +36/−8
- test3.mjs +201/−1
- _built_module3.mjs +137/−30 (regenerated; was +128/−27 vs the untuned base)
- index.html +137/−30 (regenerated)
- lite.html +0/−0 vs tuned demo73 (identical — the tuned lite build, no Flicker in lite, same posture as the original demo74 whose lite was the base's)

## Test evidence

- **Unit (hub-side, rebased demo74, `node test3.mjs`): 1350 passed, 0 failed**, exit 0. (= 1314 tuned + 36 Flicker, exactly as predicted. First run after the textual merge failed on the tx/ty TypeError above; the composition fix above is what the 1350/0 run verifies.)
- **Jenkins e2e (only, via builders-token REST hub-side): job nova-fox-e2e, build #62** (queue item 643, HTTP 201, TREE=builds/demo74, PORT=9542 — precheck: queue 0, executors free, lastBuild #61, port 9542 free). Result **FAILURE**, duration 456,780 ms — **E2E-SUMMARY: 257 passed, 8 failed**. Failed names verbatim:
  - `ladder: ten conversions through the panel mint ten credits`
  - `ladder: buying the pip through its button charges 5, once, and records the rung`
  - `ladder: a Beat 2 rung is refused through the shop's own path, purse untouched`
  - `the touch tests cross to Ashfall (a fresh realm for the flip button) nova`
  - `touch: the flip button turns down upside down`
  - `touch: the fox lands on the new ceiling 17.0001`
  - `touch: the correction window stands open over the fox's own fresh shift {"dir":1,"known":4,"allowed":false,"correction":false}`
  - `touch: a second flip is refused — the realm's shift is spent for today (demo10) {"dir":1,"known":4,"allowed":false,"correction":false}`
  
  Comparison: this is EXACTLY the consumer build #61 failure set (257/8) on the tuned-only demo75 tree — the 5 touch/flip names match the demo75 set name-for-name (the EE 1369 gate failure charged to consumer build demo75), and the ladder trio is the known flake that rode along in #61. Versus the #57/#59 lineage baseline (265/0) these names are "new", but they are new **from the tuning delta / demo75**, already recorded at EE 1369 — the Flicker delta adds none of them. Exactly ONE build was triggered; no re-trigger.

## Byte-identity of the Jenkins placement

The rebased demo74 was placed into ~/nf-repo/builds/demo74 (untracked placement only, replacing the previous untracked copy, EE 1367 posture) BEFORE the trigger and verified byte-identical to the committed ~/nf-flicker tree:
- `diff -r` — empty (exit 0).
- Recursive sha256 aggregate over all 538 files identical at both ends: `fcdd726d55c2ef98605b3d2ec9980ef474ef83b821ae4261ad50166a45cbfc07`.
- Spot hashes: world.js `c81cb0f2773f651d752dc7a096ca5e5ae0c745c78661d0768df200bcca6a131e`, index.html `154fb71df018e2c9685b78bce2de1fbbd308a550eeda05e9e4df1b85be27cd04` — same in both trees.
- ~/nf-repo tracked state untouched (tracked-dirty 0 before and after); HEAD still b6550d4.

## New feature commit

- **Commit: `e648ae6c41e7d969045ca5c8f06cd310e884ece8`** on branch `flicker-build` in ~/nf-flicker, **parent `c109c03dbdff26d90578442aca2c60af2599e726`** (c109c03 not rewritten). Worktree left clean. Not pushed anywhere.

## MERGE REQUEST (updated — for DEV-LOOP-LOG.md)

- Item: THE FLICKER (monster stream)
- Tree: builds/demo74, worktree ~/nf-flicker (hub), branch `flicker-build`
- Feature commit (rebased, REBASE-NEEDED answered EE 1373): `e648ae6c41e7d969045ca5c8f06cd310e884ece8`
- Supersedes: `c109c03dbdff26d90578442aca2c60af2599e726` (its parent; the untuned-base build)
- Delta base: exo head `b6550d4b5654bd8238f2515023a47e3f33a00c7d` DIRECTLY (tuning v2 is landed on exo; the stack ahead is empty — no earlier-queued MR remains in front of this one)
- Delta footprint (logical, vs tuned demo73 @ b6550d4): world.js +92/−19, game3.js +36/−8, test3.mjs +201/−1, regenerated _built_module3.mjs +137/−30, index.html +137/−30; lite.html and assets/1361/* are the tuned base's own, unchanged by the Flicker delta. Git-level vs c109c03: 9 files in builds/demo74, +1538/−174 (the tuning delta arriving inside demo74 + the composed merge).
- Composition notes for the consumer: world.js carries the 3 composed hunks + the tx/ty composition (Flicker transit block before _turnMonster/aim; PURSUIT_CAP applied after the transit block; engage list includes flicker under !heldOff && !guardOn; rise ternary under the placeOk guard). The tree is a single-tree build already — no consumer-side combination remains for this item.
- Test evidence: unit **1350 passed / 0 failed** (hub-side, rebased tree); Jenkins **nova-fox-e2e #62: 257 passed / 8 failed** — failure set identical to consumer #61 on the tuned-only tree (5 touch/flip names from the demo75 gate failure + known ladder trio); **no new failure names attributable to the Flicker delta**.
- REBASE-NEEDED flag: **CLEARED** (rebase complete + unit fully green; e2e outcome reported above, separately and honestly).
- Not pushed, not staged, not stamped (NF_SHIP_EE:1361 inherited only). Awaiting consumer merge window.

## Evidence (this directory)

recon.out (hub state), merge.out (3-way merge + resolutions + first build), unitcheck.out (first unit run's TypeError), txinspect.out / huntinspect.out (tx/ty diagnosis), fix.out (composition fix + unit 1350/0), commit.out (e648ae6), place.out (byte-identity + Jenkins precheck), trigger.out (#62, queue 643), poll.out (#62 result + FAIL names); hub-*.sh / run-*.sh for every leg. Hub-side scratch under /tmp/nf1373/ on aletheia-core (base/tuned/flick/merged sources, unit/build logs, Jenkins console /tmp/nf1373-console.txt).
