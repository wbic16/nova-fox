# BUILD EE 1418 — `crossHomeToNova` per-attempt logging instrumentation (engine stream) — demo82

Builder tick, hub-side only (aletheia-core, ~/nf-repo). LOGGING ONLY per the
EE 1416–1417 design (~/workspace/nova-fox-restructure/DEV-LOOP-LOG.md tail;
grounding ~/workspace/nova-fox-restructure/design-ee1417-crosshome/RESULT.md).
No e2e run, no Jenkins trigger, no stamp, no staging, no merge.
Evidence in this dir: pre.out, build.out, test.out, commit.out
(hub-pre1418.sh / hub-build1418.sh / hub-test1418.sh / hub-commit1418.sh on the hub /tmp).

## Hub pre-state — verified exactly as required (EE 1418, 2026-11-28T21:20:15-06:00)

- branch: `exo`
- HEAD: `500eb1da36b48722630f509918dc7f1a8032369f` — matches the required EE 1414 stamp commit exactly
- tracked dirty: **0**
- builds/demo81: present; builds/demo82: absent (highest tree demo81)
- demo81 cdp_test3.mjs crossHomeToNova at L163–218, L215 failure line as designed against

## Build

- `cp -a builds/demo81 builds/demo82` hub-side; demo81 never edited.
- Edited ONLY `builds/demo82/cdp_test3.mjs`. `diff -rq demo81 demo82`: exactly one file differs — cdp_test3.mjs.
- Delta vs demo81's cdp_test3.mjs: **+15 / −2 lines** (the two replaced lines are the dead-abort and folded-rift break lines, re-shaped to record the reason before the identical break).

### Implemented, verbatim shape

New top-level helper immediately before the A2-HARNESS comment block / `crossHomeToNova` (demo82 L158–166):

```js
async function crossHomeSnap(tag) {
  const s = await evalJs(`(() => { const st = NOVA_FOX3.state; return {
    realm: st.realm,
    pos: { x: +st.pos.x.toFixed(2), y: +st.pos.y.toFixed(2), z: +st.pos.z.toFixed(2) },
    yaw: +st.yaw.toFixed(3), pitch: +st.pitch.toFixed(3), rift: !!st.rift, transit: !!st.transit,
    dead: !!st.dead, gravDir: st.gravDir }; })()`);
  console.log(`  .. crossHomeToNova ${tag}: ${JSON.stringify(s)}`);
  return s;
}
```

ONE evalJs IIFE on `NOVA_FOX3.state`; field set = touchSnap set plus `pitch` (3dp);
pos 2dp, yaw 3dp, rift/transit/dead coerced `!!`, gravDir raw. Log line carries the
`  .. ` prefix and never begins `FAIL` or `  ok`.

Snapshot call sites (inside crossHomeToNova only; all 4 call sites untouched):

1. Attempt start — after `teleportTo(8, 8)` + `sleep(300)`, before the 1-4-9 tune:
   `await crossHomeSnap(`attempt ${attempt} start`);`
2. Attempt exit — after `keyUp("w", "KeyW")`, before `if (crossed) return true;` and before the L215 failure line on failure paths (so it fires on EVERY exit path, success included):
   `await crossHomeSnap(`attempt ${attempt} exit crossed=${crossed} reason=${reason}`);`

Exit-reason bookkeeping (local variable only; no condition, threshold, timing, or behavior altered — the 30,000 ms poll, 250 ms cadence, 4–10 s folded window, and all break conditions are byte-for-byte the same predicates):

- `let reason = "timeout";` declared beside `let crossed = false;`
- success break: `crossed = true; reason = "crossed"; break;`
- dead break: `if (await evalJs("!!NOVA_FOX3.state.dead")) { reason = "dead"; break; }`
- folded-rift break: same condition, `{ reason = "folded"; break; }`

The existing failure line stays byte-identical:
`console.log(`  .. crossHomeToNova attempt ${attempt} failed; retrying`);`
Return value and caller disregard unchanged. No heading write, no patience change, no riftArmed latch — no behavioral fix bundled, per design.

## Checks

- `node --check builds/demo82/cdp_test3.mjs`: **OK** (exit 0).
- Unit suite hub-side in demo82 (`node test3.mjs`): exit 0, verbatim summary:
  **1410 passed, 0 failed** — exactly the expected count, unchanged (harness carries no unit pins).
- index.html: demo82 sha256 `6987b08b5def6b653918c2003f98df9229d49994edf5ee8b0d70a3f98e414990`, byte-identical to demo81's (`cmp` clean), carrying exactly **1 × NF_SHIP_EE:1414** (inherited, NOT re-stamped; no rebuild performed or needed — harness-only change).

## Commit + push

- Commit (hub-side, whole demo82 tree, following the demo81 a8e152a pattern; 697 files, all under builds/demo82/, 0 outside):
  **`c8e7068c7b5fbba15d84920d6d798ad897564395`** — "demo82: crossHomeToNova per-attempt logging instrumentation (engine stream, EE 1418)", parent 500eb1d.
- Push to exo: **exit 0**, `500eb1d..c8e7068  exo -> exo`, never forced.
- ls-remote read-back: `c8e7068c7b5fbba15d84920d6d798ad897564395 refs/heads/exo` — matches local HEAD. Tracked dirty after push: 0.

## Deviations

None. Pre-state matched exactly; diff touches only cdp_test3.mjs; unit count unchanged at 1410/0; no stamp, no staging, no e2e, no Jenkins, no merge. Next stage is TEST (Jenkins e2e only, per the loop).
