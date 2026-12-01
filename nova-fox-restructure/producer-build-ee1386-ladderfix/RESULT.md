# PRODUCER BUILD EE 1386 — ladder harness fix (the EE 1287 fix) — RESULT

Producer BUILD tick, hub-side only on aletheia-core. Harness file only — no game
code edited. Nothing pushed, stamped, or staged; awsbox/webroot untouched.
Exactly ONE Jenkins run triggered. EE at tick start: 1387 (recon timestamp
2026-11-28T17:42:47-06:00).

## VERDICT — FIX VERIFIED, FULLY GREEN

**Jenkins nova-fox-e2e #68: SUCCESS — 265 passed / 0 failed.** All six ladder
checks pass, including the three converted delta assertions. Unit: **1350
passed / 0 failed**. The EE 1287 delta fix is landed as a local producer
commit and is merge-ready (MERGE REQUEST block, §6).

## 1. Recon (hub ~/nf-repo, read-only, before any edit)

- `git fetch origin` done. **Local HEAD = `847444224dfc9792b8819eac5c2c950ea29e826e`**
  (short `8474442`) — the unpushed consumer head (bbe9034 harness landing +
  demo77 commit `8474442`), exactly as expected. Local was NOT mistaken for remote.
- **Remote exo head of record = `b6550d4b5654bd8238f2515023a47e3f33a00c7d`**
  (`git ls-remote origin exo`; `origin/exo` agrees after fetch).
- ~/nf-repo status: only pre-existing untracked trees (demo28/demo74/demo75/demo76)
  — untouched by this tick. ~/nf-repo HEAD verified still `8474442…` after all work.
- `builds/demo77/cdp_test3.mjs` before edit:
  - **sha256 = `16e9af77ac8e3f0da9ec7f75729e355d299ec5e9156b32f0b5e85276ed311786`** — matches
    the expected pre-edit hash, which also confirms the EE 1379 touch-crossing fix
    is present in this file (it is the bbe9034-carried harness).
  - `ladderBase`: **absent** (grep exit 1).
  - The three absolute ladder assertions present, ladder section lines 1199–1216:
    - line 1203: `await evalJs("NOVA_FOX3.ecoState().credits") === 10`
    - line 1207: `return e.credits === 5 && !!e.ladder['keepsake-tune-pip'] && …`
    - line 1213: `… NOVA_FOX3.ecoState().credits === 5;` (Beat-2 refusal)
  - The only other credit assertion in the file (line 1165, `e.credits === 0`) is in
    the fresh-fox economy check **outside** the ladder section — not touched, and not
    a stop condition. No other absolute credit assertion exists inside the ladder section.

## 2. The fix (exactly the EE 1385 diagnosis §6 spec, nothing more)

File: `builds/demo77/cdp_test3.mjs` only. No game code (`world.js` / `game3.js` /
`economy.js` / `test3.mjs`) edited.

- At ladder-section entry, before the `NOVA_FOX3.ecoAccrue(90000)` / conversion loop:
  `const ladderBase = await evalJs("NOVA_FOX3.ecoState().credits");` (plus a 5-line
  comment citing the EE 1287 fix and the A2-LOAD delta precedent directly above).
- Assertions converted: `=== 10` → `=== ladderBase + 10`;
  pip-buy `e.credits === 5` → `ladderBase + 5`; Beat-2 refusal `credits === 5` →
  `ladderBase + 5`. Amounts unchanged, check names unchanged, no assertion weakened
  or removed, no other check touched.
- **Implementation note (required for correctness):** the pip-buy and Beat-2
  comparisons live *inside* page-eval strings, where the Node-side `ladderBase`
  const is not in scope. They are therefore interpolated Node-side —
  `"return e.credits === " + (ladderBase + 5) + " && …"` — so the page receives
  exactly `e.credits === <ladderBase+5>` with the same semantics. A literal
  `ladderBase + 5` inside the string would have thrown in the page context.
  The ten-conversions assertion is a Node-side comparison and uses
  `=== ladderBase + 10` directly.
- `node --check cdp_test3.mjs`: SYNTAX_OK.

Hashes:
- Before: `16e9af77ac8e3f0da9ec7f75729e355d299ec5e9156b32f0b5e85276ed311786`
- After:  `ab5eaea3874c00c423de505a8a4b5b0f89af74c16747d54857e30d9fc1964507`

Exact diff:

```diff
diff --git a/builds/demo77/cdp_test3.mjs b/builds/demo77/cdp_test3.mjs
index 97af26f..c2821d1 100644
--- a/builds/demo77/cdp_test3.mjs
+++ b/builds/demo77/cdp_test3.mjs
@@ -1197,20 +1197,26 @@ try {
     (await evalJs("document.getElementById('board-shop').textContent")).includes("Keepsake Tune Pip") &&
     (await evalJs("document.getElementById('board-shop').textContent")).includes("Dragonward") &&
     (await evalJs("document.getElementById('board-shop').textContent")).includes("Christmas"));
+  // EE 1287 fix: assert ladder balances as DELTAS from the purse at
+  // section entry — a fox may legitimately hold credits earned in
+  // play before this section (e.g. the daily prize), which must not
+  // skew the ladder reads (the A2-LOAD accrual delta above is the
+  // in-file precedent).
+  const ladderBase = await evalJs("NOVA_FOX3.ecoState().credits");
   await evalJs("NOVA_FOX3.ecoAccrue(90000)"); // 25 more hours of drip: 500 flux
   for (let i = 0; i < 10; i++) await evalJs("document.getElementById('btn-convert').click()");
   check("ladder: ten conversions through the panel mint ten credits",
-    await evalJs("NOVA_FOX3.ecoState().credits") === 10);
+    await evalJs("NOVA_FOX3.ecoState().credits") === ladderBase + 10);
   await evalJs("document.querySelector('button[data-rung=\"keepsake-tune-pip\"]').click()");
   check("ladder: buying the pip through its button charges 5, once, and records the rung",
     await evalJs("(() => { const e = NOVA_FOX3.ecoState(); " +
-      "return e.credits === 5 && !!e.ladder['keepsake-tune-pip'] && " +
+      "return e.credits === " + (ladderBase + 5) + " && !!e.ladder['keepsake-tune-pip'] && " +
       "e.ladder['keepsake-tune-pip'].via === 'bought'; })()") === true);
   check("ladder: an owned rung offers no second buy button",
     await evalJs("document.querySelector('button[data-rung=\"keepsake-tune-pip\"]')") === null);
   check("ladder: a Beat 2 rung is refused through the shop's own path, purse untouched",
     await evalJs("(() => { const r = NOVA_FOX3.ecoBuyRung('dragonward-helm'); " +
-      "return r.ok === false && r.reason === 'beat' && NOVA_FOX3.ecoState().credits === 5; })()") === true);
+      "return r.ok === false && r.reason === 'beat' && NOVA_FOX3.ecoState().credits === " + (ladderBase + 5) + "; })()") === true);
   check("ladder: the save copy carries the ladder",
     await evalJs("(() => { const s = JSON.parse(NOVA_FOX3.saveJson()); " +
       "return !!s.economy.ladder['keepsake-tune-pip']; })()") === true);
```

## 3. Commit (producer, local only, NOT pushed)

- **Commit: `354a90140f6bb832adb13ef65cabbc6fd917750f`**
- **Parent: `847444224dfc9792b8819eac5c2c950ea29e826e`** (the local consumer head)
- Branch: `ladderfix-ee1386`
- Worktree: `~/nf-ladderfix` on aletheia-core (separate worktree; ~/nf-repo's
  working state never stomped — its HEAD is still `8474442…`)
- Diff stat: `builds/demo77/cdp_test3.mjs | 12 +++++++++---` — **1 file, +9 / −3**
- NOT pushed. No NF_SHIP_EE stamp, no awsbox staging.

## 4. Unit (hub-side)

`node test3.mjs` in `~/nf-ladderfix/builds/demo77`: **1350 passed, 0 failed**,
exit 0 — exactly the expected count for this tree (harness-only change).

## 5. E2E via Jenkins ONLY (exactly one trigger)

- Trigger: builders-token REST hub-side (token read via sudo from
  `builders_api_token:` in /root/ldap-credentials.txt on aletheia-core, never
  printed; TOKEN_LEN 34 only), POST buildWithParameters → **HTTP 201,
  queue item 655**. Queue was empty before; last build was #67; nextBuildNumber 68.
- **Build: nova-fox-e2e #68** — TREE=`../nf-ladderfix/builds/demo77`,
  HARNESS=`cdp_test3.mjs`, PORT=**9549** (verified free before trigger).
- **Result: SUCCESS, 265 passed / 0 failed, duration 396,707 ms.**
  (`E2E-SUMMARY: 265 passed, 0 failed`; console on hub at /tmp/nf1386/console-68.txt.)
- **Ladder checks — all six `ok`, including all three converted assertions:**
  - `ladder: the shop renders Beat 1 rungs and names the Christmas bands` — ok
  - `ladder: ten conversions through the panel mint ten credits` — ok
  - `ladder: buying the pip through its button charges 5, once, and records the rung` — ok
  - `ladder: an owned rung offers no second buy button` — ok
  - `ladder: a Beat 2 rung is refused through the shop's own path, purse untouched` — ok
  - `ladder: the save copy carries the ladder` — ok
- **Other failure names: none.** The console contains zero FAIL lines; the known
  flaky menu pair (`menu: a new game asks first…`, `menu: keeping playing disarms
  the gate…`, seen #42/#67) did **not** fire in this run. No second run was triggered.

## 6. MERGE REQUEST

- **Item:** Ladder harness fix — the EE 1287 fix (diagnosed EE 1385–1386): convert
  the three absolute ladder credit assertions in demo77's `cdp_test3.mjs` to delta
  form against `ladderBase` read at ladder-section entry.
- **Tree:** `builds/demo77` (in worktree `~/nf-ladderfix`, branch `ladderfix-ee1386`).
- **Feature commit:** `354a90140f6bb832adb13ef65cabbc6fd917750f`
- **Delta base:** `847444224dfc9792b8819eac5c2c950ea29e826e` (local consumer head =
  remote exo `b6550d4b5654bd8238f2515023a47e3f33a00c7d` + consumer landings bbe9034
  harness touch fix + demo77 tree commit).
- **Delta footprint:** 1 file — `builds/demo77/cdp_test3.mjs`, **+9 / −3**. Harness
  only; no game code. (The same one-file delta is tree-path portable: it applies to
  any tree whose `cdp_test3.mjs` is the pre-fix `16e9af77…` file.)
- **Test evidence:** unit `node test3.mjs` hub-side **1350 passed / 0 failed**;
  Jenkins nova-fox-e2e **#68 SUCCESS, 265 passed / 0 failed** (queue item 655,
  TREE=../nf-ladderfix/builds/demo77, PORT=9549), all six ladder checks ok, no
  other failures.
- **Queue note:** THE FLICKER MR (`e648ae6`) and the touch-harness MR (`b6a9719`,
  landed locally by the consumer as `bbe9034`) remain pending ahead/behind this
  fix for the consumer re-gate. Queue order as ruled: **this ladder fix lands on
  the demo77 stack; the consumer re-gate follows.** With the ladder trio now in
  delta form, a consumer re-gate of demo77 no longer dies on the ~1/3 daily-prize
  coin flip (EE 1385 §6). The flaky menu pair (seen #42/#67, absent #68) remains a
  separate known flake, not charged to this fix.

## Evidence (this directory)

recon.out (hub recon: heads, hashes, ladder section source), fix.out (worktree +
edit + diff + syntax), unit-commit.out (unit 1350/0 + commit record), trigger.out
(queue 655, build 68, PORT 9549), poll.out (#68 SUCCESS 265/0, ladder lines).
Hub-side console: /tmp/nf1386/console-68.txt on aletheia-core.
