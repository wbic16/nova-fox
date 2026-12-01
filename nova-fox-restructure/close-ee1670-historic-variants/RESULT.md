# CLOSE EE 1670 — Historic Variants (F-GAME-113) (shipped EE 1659, demo154) — RESULT

## Verdict: ALL-MATCH

No mismatches. All five verification groups match the EE 1657–1659 consumer ship record and the EE 1654 producer MR, with the expected supersessions noted (hub exo and awsbox staging now carry EE 1665 — expected, not mismatches).

- **Verification EE (hub-side): EE 1670** — computed on aletheia-core at 2026-11-30 02:44:27 CST (unix 1796028267; EE = floor((1796028267−1795327200)/420)+1 = 1670); second pass also EE 1670 (unix 1796028304).
- Evidence: `verify.out` (main run), `verify2.out` (registry normalization + variant-host/test-pin counts), `hub-verify.sh`, `hub-verify2.sh`, `run-verify.sh`, `run-verify2.sh`. Read-only throughout: no edits to the repo, no commits, no pushes, no Jenkins triggers, no staging, no stamping, no awsbox writes.

## 1. Hub exo — MATCH
- `git fetch origin` exit 0 in ~/nf-repo on aletheia-core.
- origin/exo == ls-remote exo == **e28448347aebe8a37f5e6b790ada04bc7ffe8dc4** ("demo156: stamp NF_SHIP_EE:1665") — the expected current head (EE 1665 supersession, expected).
- EE 1659 stamp **2bbf88d1423f593cc36a27bcb2af17cf9e0e43e2** exists, **is an ancestor of origin/exo** (merge-base --is-ancestor exit 0), and its **parent is land commit c21f7aa7f3257a055a3c1736b8fd016126af8990** — exact match.
- **Commits after 2bbf88d on exo: exactly 2** (901b029 EE 1661 land, e284483 EE 1665 stamp).
- ~/nf-repo tracked-dirty: **0**.

## 2. demo154 at stamp commit 2bbf88d (via git show) — MATCH
- index.html sha256: **060ae6457a9946373716922d67fc4a188ca0c9918d9db20a0ca86c57bda2f1d1** — exact match to ship record (6,558,643 B).
- lite.html sha256: **34e9576361fd14ffef026bde2640f8a0a37ce3416ad9a0007b0acd58f840c765** — exact match to ship record.
- NF_SHIP_EE:1659 exactly **1×** in each of index.html, lite.html, game3.js; **no other NF_SHIP_EE value** in any of those three files.

## 3. Historic-variant markers at stamp commit (builds/demo154) — MATCH
variants-registry.json (10,064 B, sha256 5f9d4e928d5c7a5813ebfd2da526f32b20931b173a405e6825588beabd28c1bf):
- Exists, parses as JSON, `fixture: "F-GAME-113"`, `pins` array with **exactly 10 pins**.
- Normalized (EE, tree) pairs match the expected set exactly, stored newest-first: **1630/demo141, 1621/demo135, 1616/demo131, 1603/demo126, 1598/demo124, 1581/demo114, 1578/demo111, 1562/demo107, 1458/demo91, 1405/demo80** (EEs are strings in the file; normalized to ints for the comparison). Every pin's `loadRoute` is `variants/<ee>/index.html`.

page3.html — the drop-down and variant host:
- "Earlier Nova Foxes" **×1** — line 882, `<div class="variants-head">Earlier Nova Foxes</div>`, with `<select id="variant-pick">` at line 883; embedded `PINS` array at line 20 carrying all 10 pins with routes `variants/<ee>/index.html`.
- `variant-pick` ×3, `variant-go` ×2, `variant-delta` ×3, "play this one" ×1, `variants` ×16, `<select` ×2 (variant-pick + form-type).
- Variant-host block: `NF-VARIANT-HOST-BEGIN` ×1 (line 6), `NF-VARIANT-HOST-END` ×1 (line 102), `HOST_PREFIX = "nfhost:"` (line 21, `nfhost:` ×1), `root.NF_VARIANT_HOST` ×1 (line 62).

game3.js — carve-outs for the drop-down (the host itself lives in page3.html, above):
- `nfhost` **×0**, `variants-registry` ×0 in game3.js — as built, the namespace/host markers are in page3.html, not game3.js.
- `#variants` **×3**: line 12199 (pointer carve-out `closest("#variants")` return), line 12422 (splash keydown carve-out), line 12834 (TOUCH_UI exempt string `"#audio-panel, #ideas, #crafting, #authprompt, #variants"`). `closest("#variants")` ×2, "Earlier Nova Foxes" ×1 (comment, line 12197), `F-GAME-113` ×1 (same comment).

test3.mjs F-GAME-113 pin block (block header line 14179):
- Checks named `F-GAME-113: …`: **exactly 11** — registry-ten-pins, pin hashes/routes, no-pin-is-current, menu drop-down, embedded-pins-equal-registry, host nfhost:-namespace-only, reconciliation-in-head, splash-steps-aside, enter-variant, come-home, unpinned/second-entry refused. (Two further checks elsewhere merely mention F-GAME-113 as re-pins of the F-GAME-98/A2 splash rules; they are not part of the 11-pin block.)
- Carried gate arithmetic confirmed: **2363 = 2319 + 11 ExoSand + 6 lighting + 9 water + 7 wind + 11 historic**.

## 4. REBASE-NEEDED — MATCH
- Per-file `grep -c 'REBASE-NEEDED'` across top-level *.md in ~/nf-repo on the hub (BUILD-QUEUE.md, JOY-BANTER-DRAFT-EMISE.md, JOY-BANTER.md, MR-ENTRY.md, README.md — all 0): **REBASE_TOTAL: 0**.

## 5. Awsbox via hub route, read-only + Jenkins — MATCH (EE 1665 supersession expected)
Staging slot ~/fox-phext-launch/site/ carries EE 1665 (superseded EE 1659 — NOT a mismatch):
- Full (nova-fox-full.html) sha256: **f6286104d31f35d9dee29f78aa5e4526144d7b96f8f83fa625e774a5903a1d2a** — exact expected match.
- Slot index.html sha256 prefix **9af3c06b** (full: 9af3c06b7b24dc44e78cca3452610a69ef49cfb8f97bb09483e617785c90e5b9) — exact expected match.
- Slot index and full each carry NF_SHIP_EE:1665 ×1.
- assets/1665 present with **56 files**.
- variants/ present, **pins count: 10** (1405, 1458, 1562, 1578, 1581, 1598, 1603, 1616, 1621, 1630).
- install.sh sha256: **dffa932a0cc3b0a616d971a709b051a81bbe5fa1c86198871d617607a082d1e9** — prefix dffa932a exact expected match.

Webroot /sites/web/fox.phext.io — still installed EE 1654:
- Webroot full sha256 **aa8a6a152dbb952a073ab4eb09c17b83f160533262ffdf1826a4a6f0fa9b8fdb** — exact expected match (aa8a6a15…); index sha256 dba8cbcf0820ec9e00b519dff1a66df7520f30c6dd87b702fdec6898e642b4cc.
- Index and full each carry NF_SHIP_EE:1654 ×1; assets/1654 present, **no assets/1665, no variants/ in webroot**.

Jenkins nova-fox-e2e, read-only via hub builders token:
- Token read hub-side from /root/ldap-credentials.txt via sudo -n; length **34** only reported, token never printed.
- lastBuild **#134, result SUCCESS, building false**; lastCompletedBuild #134; lastSuccessfulBuild #134; **nextBuildNumber 135**; **queue count 0**.

## Carried gate counts (from the ship record, NOT re-run)
- Unit: **2363 passed / 0 failed**.
- Jenkins nova-fox-e2e **#133 SUCCESS, 265 passed / 0 failed** (empty failure-name set).
- Stress rung 4 gameplay **HELD**.
