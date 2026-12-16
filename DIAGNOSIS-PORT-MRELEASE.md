# DIAGNOSIS: PORT-MRELEASE, the realm list releases the mouse (port-check #18, EE 4877). Producer: claude-ashfall-haven

- **Ruling (Will, playtest EE 3046, verbatim):** "bringing up the realm list with m should release the mouse."
- **Seat:** Opus 5.5 (`claude-opus-5-5`).
- **Base:** origin/exo `448a64f7fb848aeb0d98e184e67b1c2f7d0b4c91`, fetched at start; exo has not moved. Tree: `builds/demo369` (NF_SHIP_EE:4517). Branch: `ee4877-port-mrelease`.

## Finding 1: on the current tree, M does NOT release the mouse

`builds/demo369/game3.js`, `toggleRealms(force)` (exo ~27337), only showed or hid `#realms`, played its Q3 UI sound and called `renderRealms()`. It never touched pointer lock. Every route reaches it:
- the rebindable `realms` binding (default `KeyM`): `if (e.code === BIND.realms) { toggleRealms(); return; }`;
- the keydown switch, `case "KeyM": case "Tab"`;
- the F-key verb `case "realms"`;
- `#btn-realms`;
- the Esc menu's "Map of realms" row;
- the portal rows' `toggleRealms(false)`.

So under the lock, pressing M put the list up while the mouse stayed captured. The list's portal rows could not be clicked. Auto-capture was also already held off while the list was up, because `autoCaptureUiOpen()` counts `#realms`.

A second, latent defect would have hit any naive fix. The `pointerlockchange` handler's Esc-menu condition exempts the board, ideas, crafting and intro-viewer panels, but **not** the realm list. So a bare `exitPointerLock()` added in `toggleRealms` would have been answered with the Esc menu on top of the list.

## Finding 2: PR #18's game code is not recoverable, so the behavior is implemented fresh in the current code

`origin/ee3051-m-release` (`cb05be6b`, PR #18) carries only `MR-ENTRY-M-RELEASE-ee3051.md`. Its build commit `d19a52c` (demo337 at exo `2e05ec3`) is not on the branch or anywhere in this clone. The pre-rewrite root has no merge-base with exo. So there was no code to cherry-pick.

I followed the design the MR entry describes, because it still fits the current input code exactly:
- It uses the same one-shot suppression-flag pattern that `autoCap.autoUnlock` (F-GAME-123) and `intentCap.intentUnlock` (F-GAME-133) use today.
- It uses the same hand-back as `toggleBoard` (F-GAME-98).
- It re-captures through the same shipped `lockPointer()` that `menu-close` uses.

No PR #18 file is ported. Only the design carries over.

## The change (`builds/demo369/game3.js`, three edits, +28/−2)

1. **`toggleRealms`, open edge** (transition only: `show && !wasShown`):
   - If `pointerLocked`, it sets `realmsUnlock = true` first, then `realmsReleasedLock = true`, then calls `document.exitPointerLock()`.
   - A repeated open, such as `toggleRealms(true)` while the list is up, releases nothing.
2. **`toggleRealms`, close edge** (`!show && wasShown`). If that open released the lock, it calls `lockPointer()` once. This covers M again, Tab, the F-key and a portal row's `toggleRealms(false)`. A list opened with the mouse already free never captures on close.
3. **`pointerlockchange` handler:**
   - It consumes `realmsUnlock` into `realmsReleased`, beside the shipped `autoReleased` / `intentReleased`.
   - It adds `!realmsReleased` to the Esc-menu condition.
   - A genuine Esc is unaffected: the flag is only ever raised immediately before the list's own exit.

**The player path:** in play, with the mouse captured:
1. Press M. The list opens and the cursor is free, so the portal rows are clickable, and no Esc menu appears.
2. Press M again, or click a portal row. The list closes and the canvas re-takes the lock.

**Neighbors left intact:**
- **Row 126 / F-GAME-123 auto-capture** and **Row 110 / F-GAME-133 intent capture** are not edited. `autoCaptureUiOpen()` still holds both off while the list is up. After a close, motion capture works as shipped.
- The list's release passes through the shipped `wasLocked && !pointerLocked` cooldown bookkeeping unchanged.
- The re-capture carries no `m4CaptureCause`. That is the manual path, the same as `menu-close`, so it is not attributed to rows 85/107/110/126.
- No binding, BIND default, keydown line, F-key slot, world.js or page3.html changed.

**Reading named (the same one PR #18 named):** "closing re-captures" is read as the explicit `lockPointer()` on close. If Will meant motion-only return, delete the one `lockPointer()` line in the close branch; PIN-MREL-2 then inverts.

## Pins (`builds/demo369/mrelease-pins.mjs`, run from `test3.mjs`)

These execute the tree's **real** `toggleRealms` and its **real** `pointerlockchange` handler body, extracted from game3.js and run against lock mocks.

| Pin | What it shows |
|---|---|
| PIN-MREL-1 | Opening under the lock calls `exitPointerLock` once, with the flag already up at the exit; a re-open releases nothing. |
| PIN-MREL-2 | The close re-captures through `lockPointer()` exactly once, only after a releasing open; a free-mouse open/close does no lock work. |
| PIN-MREL-3 | The list's own release is not answered with the Esc menu, and the flag is consumed. |
| PIN-MREL-G (guard) | A genuine Esc unlock still opens the menu, the board still hands the pointer back, `autoCaptureUiOpen` still counts `#realms`, and the M binding and route stand. |
| PIN-MREL-B | Fail-on-baseline against demo368. |

**Fail-on-baseline:** demo368 is **unobtainable**. It is absent from this clone, and the hub is down. I ran the same runner against **pristine exo 448a64f** `builds/demo369/game3.js`, verified byte-identical to `origin/exo` with `cmp`:
- **FAIL** PIN-MREL-1 (`exit:0`)
- **FAIL** PIN-MREL-2 (`lock:0`)
- **FAIL** PIN-MREL-3 (`menu:true`)
- **PASS** PIN-MREL-G

## Test evidence (unit suite, `node test3.mjs` in builds/demo369)

| Run | Result |
|---|---|
| Pristine baseline (exo 448a64f, recorded this session) | 4571 passed, 77 failed |
| ee4877 tree, run 1 | 4575 passed, 78 failed |
| ee4877 tree, run 2 | 4575 passed, 78 failed |

- **Delta:** +4 passes (PIN-MREL-1, 2, 3, G) and +1 failure, PIN-MREL-B ("the baseline tree demo368 is present"). That pin is baseline-absent by construction.
- **Failure set:** apart from PIN-MREL-B, it is identical by ID to the pristine 77, and identical across both runs.
- The pristine 77 are the baseline-absent `-B` set (demo368 / demo363 missing) plus the guards that compare against demo368 (PIN-KF-8, PIN-R12TI-6, PIN-R14-4/5, …). They are the same set the recent rows named.
- **Baselines not obtained:** `builds/demo368`, `builds/demo363`. The consumer re-runs the full gate when the hub returns.

**Other checks:**
- `node --check`: clean on game3.js, test3.mjs and mrelease-pins.mjs.
- `NF_SHIP_EE:4517` appears exactly once and is inherited, **not stamped**.
- `build3.py --lite` regenerated `index.html`, `_built_module3.mjs` and the `lite.html` LOADER line (package size and sha). `assets/4517/` is git-ignored and not committed.

## Not done, by name

- **No play-server verification.** The pins are unit-level.
- PR #18's played CDP legs (`cdp_test3.mjs`) were not ported, because that code is lost with `d19a52c`. Jenkins e2e and stress rung 4 are the consumer's gate and were not fired.
- No staging, no stamp, no awsbox.
- **Platform permission prompts:** none encountered.
