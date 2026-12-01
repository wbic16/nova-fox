# Historic-variant pin EE 1659 — RESULT (pinning tick EE 1676): PIN INSTALLED + VERIFIED

EE 1659 (demo154) is now pin #11 in the hub archive `~/nf-variants/` (206 MB → 227 MB),
following exactly the slot form and manifest shape of the existing 10 pins
(historic-variants-ee1649/RESULT.md). All work hub-side on aletheia-core via
fleet-ssh.sh + scp'd hub-*.sh scripts (this dir). No push to exo, no awsbox
staging/webroot touched, no Jenkins, no staged/live tree edited.

## Pin identity
- **Name (label): "Every Realm Its Sun"**
- **Delta (player words):** "Every realm gets its own sun and light, Delta Wood's river runs with water, the winds shift, the sand shows its grains — and earlier foxes wait in a drop-down."
- Tree demo154 · shipCommit `2bbf88d` · loadRoute `variants/1659/index.html`

## Source + extraction method
- Stamp commit `2bbf88d1423f593cc36a27bcb2af17cf9e0e43e2` ("demo154: stamp NF_SHIP_EE:1659"), parent land commit `c21f7aa7f3257a055a3c1736b8fd016126af8990` — both re-verified hub-side (inspect.out).
- Loaders + cover extracted from the `~/nf-repo` object store with `git show <stamp>:builds/demo154/{index.html,lite.html,assets/cover.jpg}` into scratch `/tmp/pin1659-extract` — no checkout over any tree.
- Packaged `assets/1659/` (56 files) are snapshot-discipline files, never committed (0 in the stamp tree's ls-tree): sourced from the ship worktree `~/nf-ship-ee1659/builds/demo154/assets/1659/` on disk, whose HEAD is exactly the stamp commit, tracked-dirty 0, and whose index/lite/cover sha256 are byte-identical to the git blobs. Every asset hash was then verified against the EE 1659 ship record (consumer-ee1657-window/RESULT.md §4–§5) before install.
- Slot form replicated from `~/nf-variants/1630/`: `index.html` = Lite + the one slot patch (`"fullUrl": "index.html"` → `"fullUrl": "nova-fox-full.html"`, exactly 1 occurrence), `nova-fox-full.html` = full build, `assets/1659/` (56 files), `assets/cover.jpg`. Installed slot totals 59 files.

## Verification — ALL PASS (pin2.out; values actual)
- full index sha256 `060ae6457a9946373716922d67fc4a188ca0c9918d9db20a0ca86c57bda2f1d1` (6,558,643 B) == ship record ✓
- lite sha256 `34e9576361fd14ffef026bde2640f8a0a37ce3416ad9a0007b0acd58f840c765` (10,870 B) == ship record ✓
- slot index sha256 `a4ff2a8cff01077c2c2d4028042226488d0e03b605059c69b8a19e0c14e51196` — **byte-identical to the EE 1659 staged slot index hash in the consumer record** (independent cross-check) ✓
- NF_SHIP_EE:1659 token exactly 1× in slot index and 1× in full ✓
- Lite LOADER: ee `"1659"`, packageUrl `assets/1659/nova-fox.phext.gz`, packageBytes 497985 == actual .gz size, phextBytes 2148209 == actual phext size, phextSha256 `8f090e1255c6c27494f3260075f9a15772e1d2a250c6af822d9a81db3c6cdb11` == actual phext sha256 (self-authenticating) ✓
- phext.gz sha256 `18991010f59c5b62dad46f4e49a53ca9f14bb1820aaf06fd8d14872ad799a022`, assets manifest sha256 `51301f2f8756b8d290009b168241f59b99a4272f4b2a23f23b224d596dd70eba`, cover sha256 `4509036b850d4d94970b4838e9b61b0a8cef2417e2bc83426f5c6584ce82faeb` — all == ship record ✓
- assetsFileCount 56 ✓ · installed slot re-hashed after copy: all six hashes identical ✓

## Deviation (one, named)
First verification pass (pin.out) ABORTED without installing: my checker demanded a `LOADER = {...}` object in the **full** build. Diagnosis (diag.out): the full build carries no LOADER object in any era — the existing EE 1630 pin's `nova-fox-full.html` likewise has 0 phextSha256/LOADER (its only `"ee"` is the embedded registry marker); the LOADER lives in the Lite loader only, which is what the standing standard's "where a loader carries it" clause covers. The v2 checker verified the full by token ×1, `"ee": "1659"` marker ×1, title "Nova Fox (EE1659)", and sha256 == ship record — all PASS — and the Lite LOADER checks unchanged. No pin bytes were affected; the abort cost one tick-step only.

## Manifest
`~/nf-variants/manifest.json`: backup at hub `/tmp/nf-variants-manifest-before-1659.json`; pins 10 → 11; the before/after diff is exactly the appended entry (manifest.out) in the same field shape/order as existing entries:
```json
{"ee": "1659", "name": "Every Realm Its Sun", "nameKind": "label",
 "delta": "Every realm gets its own sun and light, Delta Wood's river runs with water, the winds shift, the sand shows its grains — and earlier foxes wait in a drop-down.",
 "shipCommit": "2bbf88d", "tree": "demo154",
 "liteSha256": "34e9576361fd14ffef026bde2640f8a0a37ce3416ad9a0007b0acd58f840c765",
 "slotIndexSha256": "a4ff2a8cff01077c2c2d4028042226488d0e03b605059c69b8a19e0c14e51196",
 "fullSha256": "060ae6457a9946373716922d67fc4a188ca0c9918d9db20a0ca86c57bda2f1d1", "fullBytes": 6558643,
 "phextSha256": "8f090e1255c6c27494f3260075f9a15772e1d2a250c6af822d9a81db3c6cdb11",
 "phextGzSha256": "18991010f59c5b62dad46f4e49a53ca9f14bb1820aaf06fd8d14872ad799a022",
 "assetsManifestSha256": "51301f2f8756b8d290009b168241f59b99a4272f4b2a23f23b224d596dd70eba",
 "coverSha256": "4509036b850d4d94970b4838e9b61b0a8cef2417e2bc83426f5c6584ce82faeb",
 "assetsFileCount": 56, "loadRoute": "variants/1659/index.html"}
```
Header fields (fixture/criterion/stageForm/pinnedAtEE 1649) untouched; `fragments.json` untouched (registry-fragment regeneration is producer work for the next carrying build, same as the archive's standing shape).

## Final archive state (manifest.out)
`~/nf-variants/`: dirs 1405, 1458, 1562, 1578, 1581, 1598, 1603, 1616, 1621, 1630, **1659** + fragments.json + manifest.json (10,964 B) — 227 MB total. The next consumer ship can now stage pin 1659 from this archive alongside the other 11.

## Evidence files (this directory)
RESULT.md, runner.sh, hub-inspect.sh/inspect.out, hub-inspect2.sh/inspect2.out, hub-pin.sh/pin.out (v1 abort), hub-diag.sh/diag.out, hub-pin2.sh/pin2.out (ALL PASS + install + installed re-verify), hub-manifest.sh/manifest.out.
