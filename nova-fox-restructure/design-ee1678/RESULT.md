# Nova Fox DESIGN investigation — Historic-variants registry regeneration for pin 1659
## Read-only hub investigation (EE 1678 tick, item chosen EE 1677)
- Host: aletheia-core (100.88.154.1, wbic16), investigated 2026-11-30T03:40-06:00 hub time via fleet-ssh.sh / direct proxy SSH. No edits, commits, builds, or pushes made.
- Item: "Historic-variants registry regeneration for pin 1659 'Every Realm Its Sun'" (engine stream, follow-on under F-GAME-113).

## 1. ~/nf-variants/manifest.json — pin 1659 entry, count, ordering
Top-level shape: object with keys `fixture` ("F-GAME-113"), `pinnedAtEE` (1649, int), `criterion`, `stageForm`, `pins` (list), `unpinnable` ([]).
- `criterion`: "pin releases with major qualitative/style deltas — every deploy with key feature deltas, not every deploy (Will, EE 1649)"
- `stageForm`: "variants/<ee>/{index.html (Lite + fullUrl slot patch), nova-fox-full.html, assets/<ee>/, assets/cover.jpg} — carried from this archive at stage time, never committed"
- **Total pins: 11. Ordering: OLDEST-FIRST** (ascending EE): 1405, 1458, 1562, 1578, 1581, 1598, 1603, 1616, 1621, 1630, **1659 (last)**.
- Archive dirs on disk match: ~/nf-variants/{1405,1458,1562,1578,1581,1598,1603,1616,1621,1630,1659}/ ; 1659/ contains `index.html`, `nova-fox-full.html`, `assets/1659/`, `assets/cover.jpg`. manifest.json mtime Nov 30 03:28 (newer than fragments.json 00:32).

Pin 1659 entry verbatim (all fields):
```json
{
  "ee": "1659",
  "name": "Every Realm Its Sun",
  "nameKind": "label",
  "delta": "Every realm gets its own sun and light, Delta Wood's river runs with water, the winds shift, the sand shows its grains — and earlier foxes wait in a drop-down.",
  "shipCommit": "2bbf88d",
  "tree": "demo154",
  "liteSha256": "34e9576361fd14ffef026bde2640f8a0a37ce3416ad9a0007b0acd58f840c765",
  "slotIndexSha256": "a4ff2a8cff01077c2c2d4028042226488d0e03b605059c69b8a19e0c14e51196",
  "fullSha256": "060ae6457a9946373716922d67fc4a188ca0c9918d9db20a0ca86c57bda2f1d1",
  "fullBytes": 6558643,
  "phextSha256": "8f090e1255c6c27494f3260075f9a15772e1d2a250c6af822d9a81db3c6cdb11",
  "phextGzSha256": "18991010f59c5b62dad46f4e49a53ca9f14bb1820aaf06fd8d14872ad799a022",
  "assetsManifestSha256": "51301f2f8756b8d290009b168241f59b99a4272f4b2a23f23b224d596dd70eba",
  "coverSha256": "4509036b850d4d94970b4838e9b61b0a8cef2417e2bc83426f5c6584ce82faeb",
  "assetsFileCount": 56,
  "loadRoute": "variants/1659/index.html"
}
```

## 2. ~/nf-variants/fragments.json — structure, 1659 absent (0)
- Size 9,562 bytes. **Contains string "1659": NO — count 0 confirmed** (parsed and raw-string check).
- Top-level shape: object with ONLY two keys: `pins` (list, **10 entries**) and `unpinnable` ([]). It is the manifest stripped of `fixture`/`pinnedAtEE`/`criterion`/`stageForm` — i.e. `{pins, unpinnable}` only.
- Pin ordering: **oldest-first**, same as manifest, truncated at 1630: 1405, 1458, 1562, 1578, 1581, 1598, 1603, 1616, 1621, 1630.
- Sample entry verbatim (first pin, field-for-field identical to the manifest's 1405 entry):
```json
{
  "ee": "1405",
  "name": "The Workshop Opens",
  "nameKind": "label",
  "delta": "Portal 168 opens the Workshop — crafting tables in a white world, with lights you can toggle.",
  "shipCommit": "f753cdc",
  "tree": "demo80",
  "liteSha256": "d9a4e23a22dbb0c2635838786676cc6c043714bf7e2762084a5b8bce394eb7ae",
  "slotIndexSha256": "3e58ed8d275c042f06f3afa5d7b4f9f17387e4d191e4e439c6ba00d60dad9dce",
  "fullSha256": "3ce145506502c7797a4af1e26e624f83eddb7ca89eea1551e17aa52f82911871",
  "fullBytes": 6186358,
  "phextSha256": "8a36c1c665da81a9f21398edafa7a7ad0792e75993bf6fae8cc5a660463f7300",
  "phextGzSha256": "5cdd6cde0647e00a046659e6e04191c32b4f3d34d8e0151f48d0cdbed0893466",
  "assetsManifestSha256": "666c423f71691b5d9a156b3c9190c16375d4b3d486e9bbcb7ebc666c942e4756",
  "coverSha256": "4509036b850d4d94970b4838e9b61b0a8cef2417e2bc83426f5c6584ce82faeb",
  "assetsFileCount": 53,
  "loadRoute": "variants/1405/index.html"
}
```
- Generator/consumer discoverability: **none found**. Grep for `fragments.json` over ~/nf-variants, ~/nf-repo, ~/nf-variants-wt, ~/nf-consumer-ee1661, ~/wikibox-repo returned ZERO hits (excluding .git internals). Nothing in the searched repos/scripts reads or writes it by name; its provenance is not discoverable from code — regeneration appears to be a manual / producer-side copy of the manifest's `{pins, unpinnable}` subset.

## 3. Current exo head and newest tree's variants-registry.json
- `git ls-remote origin exo` (from ~/nf-repo): **e28448347aebe8a37f5e6b790ada04bc7ffe8dc4** — the EE 1665 stamp head. (Caution: ~/nf-repo's own checked-out HEAD is stale/different: b3de164924ffb2a2ffdb7d52ae04f4f491a8bb38 on branch `ee1613-recoil-aggression`; `origin/exo` in that clone is e284483…, use ls-remote/origin, not local HEAD.)
- Trees present on exo (`git ls-tree origin/exo builds/`): demo142, demo148, demo153, demo154, **demo156 (newest)**. demo155 is NOT on exo (it is the producer tree in ~/nf-mobile-wt, ee1656-mobile-presentation @199063f).
- Newest tree: **demo156**, verified in both ~/nf-consumer-ee1661/builds/demo156 (land commit 901b029, pre-stamp, NF_SHIP_EE:1659 inherited from base) and ~/nf-ship-ee1665/builds/demo156 (stamped, NF_SHIP_EE:1665 in game3.js).
- demo156/variants-registry.json (10,050 bytes, identical in both worktrees):
  - Keys: `fixture` ("F-GAME-113"), `pinnedAtEE` (1649), `criterion` ("Will (EE 1649): pin releases with major qualitative/style deltas — every deploy with key feature deltas, not every deploy. A pin earns its place when a player choosing it would feel a different game."), `currentAtPin` (`{"ee":"1648","note":"the current build at pin time; the drop-down's home, not a pin"}`), `archiveDir` ("~/nf-variants/<ee>/ on aletheia-core — staged from disk at ship time, never committed (GATE-RULES rule 6 discipline)"), `pins`, `unpinnable` ([]).
  - **Pins: 10, ordering NEWEST-FIRST** (descending — the reverse of manifest/fragments): **1630, 1621, 1616, 1603, 1598, 1581, 1578, 1562, 1458, 1405**.
  - **1659 is ABSENT** — raw file contains no "1659" string at all.
  - Pin entries carry the full manifest field set (ee, name, nameKind, delta, shipCommit, tree, liteSha256, slotIndexSha256, fullSha256, fullBytes, phextSha256, phextGzSha256, assetsManifestSha256, coverSha256, assetsFileCount, loadRoute).
- Registry of record history (from ~/nf-variants-wt commit 35a8677, F-GAME-113, tree demo150): "Registry of record: builds/demo150/variants-registry.json, embedded field-for-field in the page host script. Unit 2322/0 (11 new pins)." That commit is the original 10-pin creation.

## 4. Host page embedded registry — page3.html and built index.html (demo156)
- Location/form: NOT a JSON file include and NOT a `<script id=…>` tag. It is an inline `<script>` in `<head>` (starting at byte offset 72), delimited by `/* NF-VARIANT-HOST-BEGIN */` … `/* NF-VARIANT-HOST-END */`, containing a **JS JSON literal: `var PINS = [ … ];`** inside an IIFE `(function (root) { "use strict"; var PINS = [...] … })(…)`.
- The embedded copy is a **projection, not the full registry entry**: per pin exactly 7 fields, in this order: `ee, name, delta, route, slotIndexSha256, fullSha256, phextSha256` — where `route` is the registry's `loadRoute`. It omits nameKind, shipCommit, tree, liteSha256, fullBytes, phextGzSha256, assetsManifestSha256, coverSha256, assetsFileCount.
- Embedded pin EE order (both page3.html, 82,022 bytes source / 81,775 chars read, and built index.html, 6,577,063 bytes): **1630, 1621, 1616, 1603, 1598, 1581, 1578, 1562, 1458, 1405** — newest-first, matching the registry. Host block length 8,564 chars, identical in page3.html and index.html.
- 1659 in the embedded block: **absent**. (Note: a whole-file "1659" hit in the consumer worktree's page3/index is only the `<title>Nova Fox (EE1659)</title>` stamp inherited pre-stamp; the stamped ship-ee1665 copies have no 1659 anywhere. Neither is a pin entry.)
- test3.mjs pins enforcing this (demo156/test3.mjs, F-GAME-113 block, ~lines 14190–14360). All `check("F-GAME-113: …")` names:
  1. `F-GAME-113: the registry pins the key-delta ships — ten, EE 1405..1630, newest first` — **hard-codes count 10, pins[0].ee==="1630", pins[9].ee==="1405", strictly descending. This check MUST be updated (eleven, 1405..1659) as part of regeneration, or the suite will fail on a correct registry.**
  2. `F-GAME-113: every pin carries its staged bytes' hashes (slot index, full, phext) and its stage route`
  3. `F-GAME-113: no pin is the current build itself — the drop-down lists earlier foxes only` — compares pins against `NF_SHIP_EE:(\d+)` in game3.js; adding 1659 is only legal in a tree whose stamp ≠ 1659 (demo156-as-stamped-1665 qualifies; a fresh tree copied from demo156 will stamp higher still).
  4. `F-GAME-113: the menu carries the drop-down — select, delta line, play button, in player words`
  5. `F-GAME-113: the page's embedded pins are the registry's pins, field for field` — **the embedded==registry enforcement**: parses `var PINS = ` JSON out of the page3 host block and asserts `JSON.stringify(emb) === JSON.stringify(proj)` where proj is the registry pins mapped to `{ee, name, delta, route: p.loadRoute, slotIndexSha256, fullSha256, phextSha256}`.
  6. `F-GAME-113: the host touches only the game's own keys and its nfhost: namespace — never a blanket clear`
  7. `F-GAME-113: reconciliation stands in <head> — ahead of the splash markup and of the game bundle in the built page`
  8. `F-GAME-113: the splash steps aside for the drop-down as it does for the sign-in card (mouse, keys, touch)`
  9. `F-GAME-113: entering a variant hands it its own store and sets the current store aside whole`
  10. `F-GAME-113: coming home restores the current store whole and keeps the variant's progress in its own namespace`
  11. `F-GAME-113: an unpinned EE cannot be entered, and a second entry while away is refused`
  - Also mentioning F-GAME-113: the A2 splash-keydown check at ~line 8880 ("…F-GAME-113 re-pin: keys aimed at the variants drop-down are spared…").

## 5. Existing regeneration tooling
- **None found.** No script in ~/nf-variants (only manifest.json, fragments.json, and per-EE archive dirs — no code at all), ~/nf-repo / ~/nf-variants-wt (outside builds/), ~/nf-consumer-ee1661, or ~/wikibox-repo writes `variants-registry.json` or `fragments.json`:
  - Grep `fragments.json`: zero hits in all searched repos.
  - Grep `variants-registry`: only consumers/references — demo156/test3.mjs line 14197 (`JSON.parse(readFileSync(new URL("./variants-registry.json", …)))`, a reader/test) and the nf-variants-wt COMMIT_EDITMSG note quoted in §3. build3.py in demo156 has NO variants-registry handling (its only "variant" hits are control-scheme audio variants in scheme.js assembly).
- Conclusion for design: the original F-GAME-113 producer (demo150, commit 35a8677) created registry + embedded PINS by hand/producer code that was not retained as a tool. The BUILD tick must write its own regeneration step (manifest → fragments `{pins,unpinnable}` oldest-first; manifest → registry newest-first with registry header fields preserved; registry → embedded 7-field `var PINS` projection in page3.html, then rebuild index.html via build3.py) or do the three edits deterministically in one producer script.

## 6. Demo numbering — next free tree
- Highest demoNNN in use across all hub worktrees (`~/nf*/builds`): **demo156** (~/nf-consumer-ee1661 and ~/nf-ship-ee1665). Next highest: demo155 (~/nf-mobile-wt only, producer tree, not on exo), demo154 (multiple).
- demo157: verified absent (e.g. ~/nf-ship-ee1665/builds/demo157 does not exist; global max scan = 156).
- **Next free tree for the BUILD tick: demo157** (copy from demo156 @ exo head e28448347aebe8a37f5e6b790ada04bc7ffe8dc4).

## Design implications (grounded, for the DESIGN notes)
- Three surfaces must move together, in three different orderings/forms: (a) ~/nf-variants/fragments.json — append 1659 at END (oldest-first), keep `{pins,unpinnable}` shape; (b) next tree's variants-registry.json — PREPEND 1659 at FRONT (newest-first), preserve header fields (fixture/pinnedAtEE/criterion/currentAtPin/archiveDir) — note `currentAtPin` still says ee 1648, a pin-time snapshot, not to be silently rewritten without a ruling; (c) page3.html host block — prepend the 7-field projection of 1659 (`route: "variants/1659/index.html"`, slotIndexSha256 a4ff2a8c…, fullSha256 060ae645…, phextSha256 8f090e12…) to `var PINS`, then rebuild so index.html carries it.
- One test must change with the feature, by name: "ten, EE 1405..1630" → eleven / 1405..1659 (check 1 in §4). The field-for-field check (check 5) needs no change — it derives its expectation from the registry.
- Stamp constraint: the carrying tree's NF_SHIP_EE must not be 1659 (check 3); demo157 copied from demo156 (stamped 1665 on exo) satisfies this at consumer stamp time.
- Hot files the item expects to touch: ~/nf-variants/fragments.json (hub archive, uncommitted), builds/demo157/variants-registry.json, builds/demo157/page3.html, builds/demo157/index.html (build3.py rebuild output), builds/demo157/test3.mjs (the one hard-coded count/range check).
