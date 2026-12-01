# DESIGN GROUNDING EE 1417 — `crossHomeToNova` per-attempt logging instrumentation (engine stream)

Read-only grounding ONLY. No code edited, nothing committed/pushed/merged/stamped/staged,
no Jenkins trigger, no e2e run. All inspection hub-side on aletheia-core (~/nf-repo)
via the fleet-ssh.sh scp-a-script pattern (hub-ground.sh / hub-ground2.sh in this dir;
captured outputs ground.out, ground2.out). Hub clock at inspection:
2026-11-28T21:13:16-06:00, EE 1417. Diagnosis read first:
~/workspace/nova-fox-restructure/diag-ee1403-e2e72/RESULT.md §2 (the precursor:
crossHomeToNova logs only `attempt N failed`, no per-attempt state, so why
individual attempts fail is undetermined; failed attempts occur in every Jenkins
run #57–#75; in #72 all three call sites exhausted 3/3 and cascaded into 8 failures).

## 1. Hub state — verified, matches expectation exactly

- branch: `exo`
- HEAD: `500eb1da36b48722630f509918dc7f1a8032369f` — matches the expected EE 1414 stamp commit
- log -3: `500eb1d demo81: stamp NF_SHIP_EE:1414` / `a8e152a demo81: THE BRACEHOLD — new monster kind (monster stream, EE 1409 design)` / `f753cdc demo80: stamp NF_SHIP_EE:1405`
- `builds/demo81` exists and is the highest/current tree (demo77…demo81)
- tracked-dirty: **0** (untracked_count=5, untracked only)

## 2. `crossHomeToNova` in builds/demo81/cdp_test3.mjs

Definition: **lines 163–218** (preceded by its A2-HARNESS comment block at 158–162).
Note: the file's sha256 (§7) equals demo80's cdp_test3.mjs hash recorded in the
EE 1403 diagnosis — the harness file is byte-identical carried into demo81.

Full current logic (line-cited):

- L164 early-out: `if ((await evalJs("NOVA_FOX3.state.realm")) === "nova") return true;`
- L185 attempt loop: `for (let attempt = 1; attempt <= 3; attempt++) {`
- Per attempt, in order:
  - L186–188 gravDir precondition: if `NOVA_FOX3.state.gravDir` === -1, write `NOVA_FOX3.state.gravDir = 1;` (kept as a teleport precondition per the L165–184 fix-batch-#4 comment — one-frame collision-box effect, not a gravity fix).
  - L189 teleport: `await evalJs("NOVA_FOX3.teleportTo(8, 8)"); // this realm's Arrival meadow` — teleports within the *current* realm; teleportTo does not change realm.
  - L190 `await sleep(300);`
  - L191–193 bridge tune 1-4-9: `key("1","Digit1")`, `key("4","Digit4")`, `key("9","Digit9")`.
  - L199 `keyDown("w","KeyW")`, then poll loop L201–212: `while (Date.now() - t0 < 30000)` (~30 s per-attempt patience), polling every 250 ms (L211 `sleep(250)`):
    - L203–206 success: `state.realm === "nova"` → `crossed = true; break;`
    - L207 early-abort 1 (dead fox): `if (await evalJs("!!NOVA_FOX3.state.dead")) break;`
    - L208–210 early-abort 2 (folded rift): only in the 4–10 s window — `Date.now() - t0 > 4000 && Date.now() - t0 < 10000 && !(!!state.rift) && !(!!state.transit)` → break. NOTE: unlike the touch loop (§3), there is **no riftArmed latch** — a rift that armed then folded inside the window still aborts the attempt.
  - L213 `keyUp("w","KeyW")`; L214 `if (crossed) return true;`
  - L215 the ONLY log line in the function, verbatim:
    `console.log(\`  .. crossHomeToNova attempt ${attempt} failed; retrying\`);`
- L217 after 3 failed attempts: `return false;`

There is no start snapshot, no exit snapshot, no state in the failure line —
the exit reason (timeout vs dead vs folded-rift) is not even recorded; all
three break paths converge on the same L215 line.

### Call sites — 4 real calls, ALL ignore the return value

| Line | Section served | Guard / context | Return used? |
|---|---|---|---|
| 1704 | FOX VISION section entry (comment L1698–1703: touch section left fox in Ashfall; Hall legs need Nova) | unconditional `await crossHomeToNova();`, then L1705 teleports to (8,8) | No — bare await |
| 1862 | Console section, veer leg normalization (comment L1853–1860) | inside `if (terrain.flat)`, guarded by L1861 `state.realm !== "nova"`; re-runs terrain search in Nova after | No |
| 1931 | Console section, straight leg normalization (comment L1920–1929: veer leg crossed fox to Ashfall) | inside `if (terrain.flat)`, guarded by L1930 realm check; re-runs terrain search after | No |
| 1983 | Console section, slope leg normalization (comment L1977–1981) | inside `if (terrain.steep)`, guarded by L1982 realm check; re-runs terrain search after | No |

Other textual mentions are comments only: L148 (walkThroughRift comment),
L1400 (touch-crossing comment, "Mirror crossHomeToNova's established robust pattern"),
L1702 (fox-vision comment). These are exactly the three call sites the EE 1403
diagnosis saw exhaust in #72 (fox-vision entry, veer normalization, slope
normalization) plus the straight-leg normalization at 1931.

## 3. The #24 precedent: `touchSnap` instrumentation (touch crossing, Nova→Ashfall)

Provenance comment block L1408–1423 ("EE 1398 harness fix (diagnosis EE 1397
section 5; Jenkins #70 exhausted all 3 attempts and the flip legs cascaded)"),
item (1) verbatim:

> `// (1) Instrument every attempt: log realm/pos/yaw/rift/transit/`
> `// dead/gravDir at attempt start and at abort/exit, so the`
> `// micro-mechanism of a failed attempt is decidable from one run.`

(The same fix also (2) set yaw=0/pitch=0 after teleport to control heading,
and (3) raised per-attempt patience to 60 s and made the folded-rift early
abort fire only when no rift ever armed — context for the design, §8.)

The helper, **lines 1424–1432, verbatim**:

```js
  const touchSnap = async (tag) => {
    const s = await evalJs(`(() => { const st = NOVA_FOX3.state; return {
      realm: st.realm,
      pos: { x: +st.pos.x.toFixed(2), y: +st.pos.y.toFixed(2), z: +st.pos.z.toFixed(2) },
      yaw: +st.yaw.toFixed(3), rift: !!st.rift, transit: !!st.transit,
      dead: !!st.dead, gravDir: st.gravDir }; })()`);
    console.log(`  .. touch crossing ${tag}: ${JSON.stringify(s)}`);
    return s;
  };
```

Exact shape:
- It is a **locally-scoped** arrow helper inside the touch section's try block (not a top-level function) — it exists only where its loop lives.
- **One** `evalJs` call with a single in-page IIFE reading `NOVA_FOX3.state` once — atomic snapshot, no per-field round-trips.
- Field list (exact): `realm`, `pos: {x, y, z}` (each `+toFixed(2)`), `yaw` (`+toFixed(3)`), `rift` (`!!`), `transit` (`!!`), `dead` (`!!`), `gravDir` (raw). No pitch.
- Log-line format/prefix: two spaces + `.. touch crossing ${tag}: ${JSON.stringify(s)}` — e.g. `  .. touch crossing attempt 1 start: {"realm":"nova","pos":{...},...}`.
- Returns the snapshot object `s` (callers currently ignore the return).

Where snapshots are taken — exactly two per attempt:
- L1438 start, AFTER teleport + settle + heading set, BEFORE the tune:
  `await touchSnap(\`attempt ${touchAttempt} start\`);` (sequence: L1435 teleportTo(8,8), L1436 sleep 300, L1437 yaw=0/pitch=0 write, L1438 snap, L1439–1441 keys 1-4-9, L1442 keyDown W)
- L1461 exit, AFTER keyUp W, BEFORE the crossed check / failure line:
  `await touchSnap(\`attempt ${touchAttempt} exit crossed=${touchCrossed} riftArmed=${touchRiftArmed}\`);`
  then L1462 `if (touchCrossed) break;` and L1463 the failure line
  `console.log(\`  .. touch crossing attempt ${touchAttempt} failed; retrying\`);` — the direct analogue of crossHome's L215.

The touch loop itself (L1433–1464) mirrors crossHome's structure with the
EE 1398 deltas: 60 s poll (L1446), a `touchRiftArmed` latch set whenever
rift||transit is seen (L1451–1452), and the folded-rift early abort gated on
`!touchRiftArmed` (L1454).

## 4. State readable at a crossHome attempt boundary

The harness reads game state exclusively through **`evalJs(expression)`**
(L111–126): one CDP `Runtime.evaluate` with `returnByValue: true, awaitPromise: true`,
returning `r.result.value`, throwing on page exception. There is no other
state-snapshot helper in the harness — touchSnap is the only snapshot idiom,
and it is built on evalJs. A crossHome snapshot can therefore be a single
evalJs IIFE exactly like touchSnap's.

Fields, each with line evidence in cdp_test3.mjs (all on `NOVA_FOX3.state` unless noted):

| Field | Evidence |
|---|---|
| `realm` | L164, L203 (`NOVA_FOX3.state.realm`); touchSnap L1426 |
| `pos.x / pos.y / pos.z` | touchSnap L1427; also L1866/L1935/L1987 (`st.pos.x/z`), L638 (`state.pos.y`); `pos` is a vector — `.set(...)` used L1003 etc. |
| `yaw` | touchSnap L1428; written L1437/L1472, read L1525 |
| `pitch` | exists on state but NOT in touchSnap: written L549, L601, L840 (`NOVA_FOX3.state.pitch = 0` etc.); game3.js state literal has `pitch: -0.05` (game3.js:96) |
| `rift` (armed/standing; null when folded) | L209, touchSnap L1428 (`!!st.rift`); the rift object itself carries x/z — L830–832 reads `state.rift` as `r` and uses `r.x`, `r.z` to face the ring, so rift position is also readable if wanted |
| `transit` | L210, touchSnap L1428 (`!!st.transit`) |
| `dead` | L207, touchSnap L1429 (`!!st.dead`) |
| `gravDir` | L186–187, touchSnap L1429 (raw value) |
| `onGround` | readable, not in touchSnap: L841, L1473, L1542 (`NOVA_FOX3.state.onGround`) |
| `vel` | readable, not in touchSnap: a vector with `.set(0,0,0)` at L1003/L1020/L1050 (`NOVA_FOX3.state.vel`) |
| `surfaceY(x,z)` | not a state field — a `NOVA_FOX3` surface function (the harness's heightAt equivalent; comment L1817 "measured off the live heightAt (surfaceY)"): L870–871, and `S.surfaceY(x, z) - 1` terrain probes L1825/L1865/L1934/L1986. No `heightAt` name appears in the harness. |

So the full touchSnap field set is readable at a crossHome boundary with
zero new plumbing — crossHome already evalJs-reads realm/gravDir/dead/rift/transit
individually inside its own loop (L186, L203, L207, L209–210).

## 5. Logging conventions & collision risk

Conventions in cdp_test3.mjs:
- `check(name, cond, extra)` (L29–32) is the only counted machinery: pass →
  `  ok  ${name}`, fail → `FAIL  ${name} ${extra}`; counters `pass`/`fail` (L28);
  final summary L2495 `\n${pass} passed, ${fail} failed`; exit code L2496.
- Diagnostic (non-check) lines all use the **two-space `.. ` prefix** via raw
  `console.log`: L215 crossHome failure, L241 waitFor `  .. timeout waiting for: ${label}`,
  L1430 touchSnap, L1463 touch failure, L976–977 fight-#24 diagnostics,
  L1184 `  .. fresh-context error: ...`.
- Section-level catches log `FAIL  <section> section error:` (L901, L1689) and
  the outer catch L2489 `FAIL  harness error:` — these increment nothing themselves
  (the outer catch does `fail++` at L2488).

Collision analysis — extra `.. ` lines are safe:
- Nothing in the harness counts or parses its own stdout lines. pass/fail come
  only from `check()` calls and the outer catch. A new `  .. crossHome...` line
  cannot change counts, names, or the exit code.
- Page-console capture is a separate channel: `consoleErrors` (L77) is fed only
  by CDP events for **page** `Runtime.consoleAPICalled` with type "error" and
  `Runtime.exceptionThrown` (L268–274), and is asserted once at L2485
  (`no page console errors`). Harness-side `console.log` in Node never enters
  that array — touchSnap's lines already prove this in production runs.
- The one pattern-sensitive consumer is downstream, not in-file: Jenkins
  failure-name comparison operates on check names (`FAIL  <name>` lines /
  the passed/failed summary). A `.. `-prefixed line matches neither the
  `  ok  ` nor `FAIL  ` shape — the same reason touchSnap's lines have been
  safe since #24. A new line must keep the `  .. ` prefix and must NOT start
  with `FAIL` or `  ok`.

## 6. Unit test file (test3.mjs) — no pins on cdp_test3.mjs

- builds/demo81/test3.mjs: 8588 lines, sha256 `5d69eac0528000c713d8f5852a42ce37a93600b26f99dffb546770298e93e449`.
- `grep -c "cdp_test3"` on test3.mjs = **0** (grep exit 1, no matches); `grep -n "cdp"` also returns nothing. No occurrence of `crossHomeToNova` or `touchSnap` in test3.mjs either.
- test3.mjs does use source-shape pins extensively — but only against other
  files: its `readFileSync` reads (60+ sites) target game3.js, page3.html,
  index.html, world.js, lite.html, feedback.js, NARRATION.md, SHIPLOG.md,
  the wasm and phext assets — never cdp_test3.mjs.
- **Conclusion: a BUILD that edits only cdp_test3.mjs needs NO unit-pin
  updates.** (Caveat of scope: this checks test3.mjs only, per the task;
  other demo81 test files were not grepped.)

## 7. File identity — builds/demo81/cdp_test3.mjs

- Total lines: **2496**
- Bytes: 138,382
- sha256: `674bfa2fadebd7b5f440e3475e3735a0c88e10d0dc2d57fdae24b6abdfdb2878`
  (identical to demo80's cdp_test3.mjs hash in the EE 1403 diagnosis — the
  Bracehold/demo81 delta did not touch the harness)

## 8. Design inputs (summary)

**(a) Exact per-attempt field set available** — one evalJs IIFE on
`NOVA_FOX3.state`, no new plumbing: `realm`, `pos{x,y,z}`, `yaw`, `rift` (!!),
`transit` (!!), `dead` (!!), `gravDir` — the touchSnap set verbatim. Optionally
available beyond it: `pitch` (state field, written at L840 etc.), `onGround`,
`vel`, rift position (`state.rift.x/z`, L830–832), and `NOVA_FOX3.surfaceY(x,z)`
for ground height. The design named in the EE 1403 follow-up is exactly
realm/pos/yaw/rift/transit/dead/gravDir at attempt start and exit.

**(b) touchSnap pattern to mirror** — a locally-scoped async helper beside the
loop it instruments; ONE evalJs IIFE snapshot (`st = NOVA_FOX3.state`, pos
rounded to 2dp, yaw to 3dp, booleans coerced with `!!`); log line
`  .. <crossing> ${tag}: ${JSON.stringify(s)}`; called at attempt start
(after teleport/settle — for crossHome the natural point is after the L189
teleport + L190 settle, before the L191 tune; note touchSnap's start point is
after its heading write, which crossHome does not currently have) and at
attempt exit (after keyUp W, before the failure line — crossHome's analogue
point is L213–215), with the exit tag carrying outcome locals (touch uses
`crossed=`/`riftArmed=`; crossHome currently tracks only `crossed`, and its
three exit reasons — crossed / dead / folded-rift / 30 s timeout — are not
distinguished in code today, so an exit tag may need the loop to record which
break fired if the design wants the reason in the tag).

**(c) Call-site list** — 1704 fox-vision entry (unconditional), 1862 console
veer normalization, 1931 console straight normalization, 1983 console slope
normalization (1862/1931/1983 each realm-guarded by the caller). All four
ignore the boolean return; instrumentation inside the function covers all
four with no call-site edits.

**(d) Risks / constraints for the design**
- Keep the `  .. ` prefix and JSON-stringified single-line shape; never emit
  a line beginning `FAIL` or `  ok` (§5) — downstream failure-name comparison
  keys on check names.
- No unit pins block the edit (§6); the change is harness-only, matching the
  #24 precedent's stated scope ("harness only, no game code, no check name
  or assertion changes", L1409–1410).
- crossHomeToNova is a top-level function (L163), unlike touchSnap which is
  section-local — a `crossHomeSnap` helper can be top-level beside it
  (near L163) or local inside it; either is consistent with the file (all
  other helpers are top-level).
- Scope discipline: this item is logging instrumentation per the EE 1403
  follow-up. The touch fix bundled two further changes (heading control,
  60 s patience + riftArmed latch, L1414–1423); crossHome currently lacks
  both (30 s, no latch, no yaw set). Whether to bundle them is a design
  decision to state explicitly — the grounding shows the deltas precisely:
  patience L202 `30000` vs touch L1446 `60000`; abort L208–210 has no
  riftArmed latch vs touch L1454; no yaw/pitch write after L189 teleport
  vs touch L1437.
- Snapshot cost: one extra evalJs per snapshot (2 per attempt, ≤6 per call,
  ≤24 per run worst case) — negligible against the harness's existing
  250 ms poll cadence, and touchSnap already pays it.
- Evidence files: ground.out (§§1–7 first pass), ground2.out (§§A–L second
  pass) in this directory.
