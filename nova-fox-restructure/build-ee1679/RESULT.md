# Nova Fox BUILD — Historic-variants registry regeneration for pin 1659 (EE 1679 tick)

Builder's own checks (not the TEST verdict). All execution hub-side on aletheia-core
(100.88.154.1, wbic16) via fleet-ssh.sh + scp'd hub-*.sh scripts (this directory).
Nothing built on the hatch VM. No staging, no NF_SHIP_EE stamp, no push to exo,
no awsbox, no Jenkins/e2e. Evidence files: verify.out, inspect2.out, enc.out,
enc2.out, build.out, rebuild.out, rebuild2.out, test.out, faildemo.out, diag.out,
final.out, runner.sh, hub-*.sh, regen-variants.py (source of the shipped script).

## Starting state — re-verified hub-side before editing (verify.out, enc2.out)
- `git ls-remote origin exo` == `e28448347aebe8a37f5e6b790ada04bc7ffe8dc4` (EE 1665 stamp head); still unmoved at end of tick.
- Source tree: ~/nf-ship-ee1665/builds/demo156 at exactly that HEAD, dirty-count 0 — used as the copy source via a fresh worktree (below).
- demo157 absent hub-wide (`~/nf*/builds` scan + find) — free.
- manifest.json: 11 pins oldest-first ending 1659; 1659 entry field-for-field as in design-ee1678/RESULT.md §1 (name "Every Realm Its Sun", fullSha256 060ae645…, slotIndexSha256 a4ff2a8c…, phextSha256 8f090e12…, loadRoute variants/1659/index.html). sha256 751918157675731b5c2654d5f4ea340b784f3fe263829f6733f7219058fc9648.
- fragments.json stale as briefed: {pins, unpinnable} only, 10 pins ending 1630, 1659 absent. sha256 45f35286eb8f854d2a32d7d627017a4d8b164a119a057316ee86fff0549f8ad4.
- demo156 variants-registry.json: 10 pins newest-first; header fixture/pinnedAtEE 1649/criterion/currentAtPin={ee:"1648",…}/archiveDir present.
- Format facts established before writing the script (enc.out/enc2.out): fragments.json == `json.dumps(indent=1)` (ASCII-escaped) of itself; registry == `json.dumps(indent=1, ensure_ascii=False)` of itself; neither ends with a newline; the first 10 manifest pins are field-for-field identical to the fragments pins and to the reversed registry pins (no pre-existing drift — the earlier "manifest pins != fragments pins" was only the 11-vs-10 length).

## 1. Fresh tree demo157
- New hub worktree `~/nf-build-ee1679`, branch `ee1679-variants-regen`, at exo head e284483 (from ~/nf-repo; its own checked-out HEAD was not used).
- Copied with the existing snapshot tooling `~/nf-ship-ee1665/copy-tree.sh builds/demo156 builds/demo157` (rsync excluding `assets/[0-9]*/`). It reported "left behind 0 generated snapshot dirs" — correct: the fresh worktree checkout carries no snapshot dir (assets/1665 is git-ignored, present only in the ship worktree on disk). demo157/assets after copy: cover.jpg, textures, three.module.js. demo156 was never edited.

## 2. Regeneration script — placement decision
- Placed at `builds/demo157/regen-variants.py`, beside build3.py in the carrying tree. Justification: the tree is where the registry and page live and where future producers work; the archive dir ~/nf-variants holds no code at all (data only, per EE 1678 recon), and a tree-resident script travels with the feature delta so the consumer and later producers inherit it. It takes `--manifest/--fragments/--tree` arguments (defaults: ~/nf-variants/{manifest,fragments}.json and the script's own directory), so it runs against any future tree/archive location.
- Behavior: reads manifest.json; writes (a) fragments.json = {pins, unpinnable} oldest-first in fragments' established byte form; (b) variants-registry.json = manifest pins newest-first with the registry header preserved from the existing registry (fails if a header field is missing — never invents one; currentAtPin NOT bumped, still ee 1648); (c) page3.html `var PINS` = the registry's 7-field projection (ee, name, delta, route=loadRoute, slotIndexSha256, fullSha256, phextSha256), compact JSON, spliced strictly between the NF-VARIANT-HOST markers. The NF_SHIP_EE guard runs before any write. A `--verify-only` mode checks all three surfaces without writing; regen mode verifies after writing.
- Run 1 output: `verify OK — 11 pins on all three surfaces, stamp NF_SHIP_EE:1665 is not a pin`.
- Fragments diff vs pre-build backup: exactly the appended 1659 pin (diff 181a182,199, nothing else) — the other 10 pins byte-identical.
- Registry: 11 pins newest-first [1659, 1630, …, 1405], 1659 first with manifest hashes exact; fragments: 11 pins oldest-first ending 1659.
- manifest.json byte-identical after the tick (cmp vs backup; sha256 unchanged 75191815…).

## 3. Idempotency proof (build.out)
Hashes after run 1 == after run 2 for all three surfaces (`diff` of the two hash files: identical — "IDEMPOTENT: run2 changed zero bytes"):
- fragments.json d725407a73ef6d20fc39191629c3b7f8586bd17c127fff5831200afa06b01660
- variants-registry.json bc94d111aba090d7ebd7b8b5133ceba5e206f21e32cec9664111f59406fd37e4
- page3.html f2c54df05479c917868c72070e8331e1ff55d8e446c85e3a5d1f26d9b0b41452

## 4. Test pin — exactly one updated (final.out diff)
test3.mjs lines 14199–14200 only:
- name: "…ten, EE 1405..1630, newest first" → "…eleven, EE 1405..1659, newest first"
- its assertion: `length === 10 && [0]==="1630" && [9]==="1405"` → `length === 11 && [0]==="1659" && [10]==="1405"` (same intent). No other test reworded; the full test3.mjs diff vs demo156 is exactly these two lines.

## 5. Rebuild (rebuild.out, rebuild2.out, diag.out)
- First pass `python3 build3.py` (no --lite): exit 0, index.html 6,577,559 B — NOT degraded (narration: 38 beats embedded, same 38 data:audio URIs as demo156; NARRATION_AUDIO present; intro handling identical — "NOT EMBEDDED — video dropped per Play 1, EE1232" in both lineages; host block present with 11 pins; NF_SHIP_EE:1665 token exactly once, unchanged; +496 B vs demo156 = the added pin).
- BUT the unit suite then aborted at check ~910 (910 ok, 0 fail) with ENOENT on `assets/1665/manifest.json` — the Lite snapshot manifest is a `--lite`-only build output (git-ignored; demo156 carries it because the consumer's build was a full --lite build). Diagnosis in diag.out.
- Completed the tree's full build with `python3 build3.py --lite`: exit 0; index.html byte-identical to the plain build (sha256 a95ff942a9cfa9aa66127e15247d5ea4c38a3741c5aa1c91ceab12623d6a4de5 both times — the Full artifact construction is the same); assets/1665/ regenerated (54 files + manifest.json, git-ignored snapshot, "rule 6 holds" per build output); lite.html regenerated (see deviation below).

## 6. Unit suite (builder's own check) — test.out
`node test3.mjs` in demo157 hub-side, exit 0: **2387 passed, 0 failed.**
All 11 F-GAME-113 checks pass, including the updated count pin ("eleven, EE 1405..1659, newest first"), the field-for-field embedded==registry check over 11 pins, and "no pin is the current build itself".

## 7. Three loud failures, demonstrated once each on a broken COPY (faildemo.out)
Broken copy assembled in /tmp/b1679-broken (copies of manifest/fragments/registry/page3/game3/script), removed afterwards; the real archive and tree were re-hashed after the demos and are untouched. Sanity first: verify-only on the intact copy = OK.
- A (missing pin): 1659 removed from the fragments copy → `regen-variants: FAIL: manifest pin 1659 missing from fragments.json` (exit 1).
- B (field drift): one character of pins[0].fullSha256 flipped in the registry copy → `regen-variants: FAIL: variants-registry.json: pins differ from the manifest pins reversed (newest-first) by some field or order` (exit 1).
- C (pin == stamp): game3.js copy re-stamped NF_SHIP_EE:1659, run in regen mode → `regen-variants: FAIL: pin ee 1659 equals the carrying build's NF_SHIP_EE:1659 — refusing to regenerate` (exit 1, before any write).

## 8. Drop-down check on the built page (final.out)
Built demo157/index.html: `id="variant-pick"` select present, `id="variant-delta"` present, "Earlier Nova Foxes" present; embedded PINS[0] = "Every Realm Its Sun" with the manifest delta verbatim and route `variants/1659/index.html`; embedded == registry projection (JSON-equal); the archive target ~/nf-variants/1659/index.html exists.

## Delta footprint (final.out — tracked-file comparison vs demo156)
Exactly: NEW builds/demo157/regen-variants.py; CHANGED builds/demo157/{variants-registry.json, page3.html (one line: the PINS literal), test3.mjs (two lines, one pin), index.html (rebuilt)}; hub archive ~/nf-variants/fragments.json (uncommitted, by design). _built_module3.mjs byte-identical; game3.js byte-identical (sha256 4daaefb0…, == demo156); manifest.json and all pin bytes untouched.
- **Deviation (one, named): lite.html regenerated** (c8bcafa2… → 6e748895bc2dacdc70c8515341912d93d6d82bdc832b08de36ba3b3279f1c4b0, same 10,870 B) — a necessary output of the full `--lite` build that the unit suite requires (the Lite loader embeds the package hash, which changed because page3.html is a packaged scroll). No other file outside the expected footprint changed. demo157/assets/1665/ is git-ignored build output, regenerated by build3.py as in demo156, not a committed delta.

## State left for the next tick
- No commit, no push (producer practice for this tick per brief's safer default): the work sits uncommitted in hub worktree `~/nf-build-ee1679` on branch `ee1679-variants-regen` at HEAD e28448347aebe8a37f5e6b790ada04bc7ffe8dc4, `git status`: only `?? builds/demo157/` (the whole new tree untracked, as a fresh tree is). exo unmoved at e284483.
- Ready for the TEST tick: unit green (builder's own checks), Jenkins e2e not run (TEST/consumer work, per rules).
