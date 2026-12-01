# Nova Fox — Dual-Loader Build: Design + Pipeline

_Will's direction, EE ~1660 brief (Coordinator C, Worker A legs 1–2). Written EE 1622–1623 (start stamp: EE 1622, Sun 2026-11-29 21:12 CST), against `wbic16/nova-fox@exo` head `4cb8b3a` (demo135, NF_SHIP_EE 1621). Producer branch: `producer-dual-loader-ee1622`, hub worktree `~/nf-dual` on aletheia-core. Evidence: `~/workspace/nova-fox-restructure/dual-loader-ee1622/`._

---

## 0. Recon — what the build actually produces today (measured, EE 1622)

The current tree is `builds/demo135/` on exo. Its build entry is `build3.py`; the unit suite is `test3.mjs`, baseline **2205 passed / 0 failed** (re-verified on the producer worktree before any change).

One invocation of `python3 build3.py --lite` today produces, in one run:

| Output | Bytes (EE 1621 build) | What it is |
|---|---:|---|
| `index.html` | 6,500,288 | **Full**: the monolith — three.js, the wasm core (base64), all narration audio (base64), and every game module in one inline `<script type="module">`. sha256 `4bbd621c…a3` |
| `lite.html` | 10,870 | **Lite (T-3 form)**: a loader page. It fetches a gzipped phext package, opens it with `DecompressionStream("gzip")`, verifies its sha256, parses it by scroll, assembles the game page from its scrolls, and hands the document over. |
| `assets/1621/nova-fox.phext` | 2,110,007 | The Lite package: 45 scrolls — home scroll with the `NF-MAP` (shell coordinate + 42 module-scroll coordinates in compose order), the stamped page shell, an assets-manifest scroll, and the module scrolls. sha256 `ccba235c…93` (matches the loader config baked into the staged EE 1621 slot) |
| `assets/1621/nova-fox.phext.gz` | 485,373 | The same phext, gzip level 9, `mtime=0` (already deterministic) |
| `assets/1621/manifest.json` | — | Per-file bytes+sha256 for the asset set, plus a `package` section: phext bytes/sha256, gz bytes, per-scroll bytes+sha256, and `moduleSha256` of the assembled Lite module |
| `assets/1621/` (rest) | 54 files total | Narration/banter MP3s (38 voice files), 12 music OGGs + their manifest, intro film + poster — the media Full embeds (or defers) and Lite fetches on demand |
| `_built_module3.mjs` | 6,433,934 | The assembled Full module, written for inspection/testing |

The staged EE 1621 slot on awsbox (`~/fox-phext-launch/site/`, read-only recon — never edited) carries exactly this shape under site names: `index.html` = the Lite loader (11 KB, loader config `ee 1621, packageBytes 485373, phextBytes 2110007, phextSha256 ccba235c…`), `nova-fox-full.html` = the Full monolith (6.2 MiB as listed), `assets/1621/` = the asset tree above including `nova-fox.phext` / `nova-fox.phext.gz` / `manifest.json`, and `assets/cover.jpg` = the loader's cover art. So the site already serves Lite-by-default with Full one click away ("the full version, in one file" link in the loader's error panel). This design does not invent that split — it extends it.

**Source seams the build already rides** (`build3.py` `parts` / `PART_NAMES`, in compose order): `three` (vendored three.js r160), `wasm-core` (`nova_core_b64.js`), `narration` (generated data block), `intro` (generated null block — video dropped EE 1232), then one part per source file: `world` (world.js, 278,574 B), `economy` (52,635 B), `identity` (20,181 B), `solver` (23,863 B), `forms` (41,551 B), `speedrun` (10,439 B), `banter` (31,592 B), `scheme` (3,327 B), `ideas` (9,061 B), `collectibles` (13,072 B), `questgivers` (8,385 B), `xfactor` (7,155 B), `gdial` (24,125 B), `feedback` (1,100 B), `shiplog` (generated block + shiplog.js), `mp` (14,156 B), `game` (game3.js, 652,145 B). There is no separate `identity.js`/`questgivers.js` problem to solve — both already exist as seams.

**Rebuild determinism of today's build (measured):** rebuilding demo135 at the same stamp on a clean worktree reproduced every committed artifact byte-identically (clean `git status` after the build). The phext gzip already uses `mtime=0`.

---

## 1. (a) LITE LOADER — wasm bundles: the honest substrate

### What is genuinely wasm today

Exactly one thing, and it is real: **`core.rs` → `nova_core.wasm`, 1,496 bytes.** A `no_std` Rust cdylib with three kernels and no imports — `hash_bytes` (FNV-1a + xorshift scramble, the pocket-seed hash), `gen_foam` (pocket foam generation), `life_step` (one Conway B3/S23 step) — over fixed 70,000-byte in/out buffers. It is embedded base64 (`nova_core_b64.js`, 2,157 B) in both Full and Lite, instantiated at boot by world.js's kernel layer, and the game already degrades honestly: the read-out line reports "WASM core live (hash / foam / Life in nova_core.wasm)" or "JS fallback kernels (WASM did not instantiate)". Byte-identity between the `.wasm` file and the embedded base64 copy is asserted by the new pipeline (§4).

Everything else in the game is JavaScript: ~1.24 MB of game source across the seams above, three.js (1.27 MB vendored), and generated data blocks. **No other module can genuinely ship as wasm now.** world.js, game3.js and the rest are DOM/WebGL/audio-coupled JavaScript; there is no Rust or AssemblyScript port of any of them, and transpiling JS source into a `.wasm` file would be JS in a trench coat — a false demo, which the standing rule forbids. This design therefore ships the wasm leg as a **designed target with a labelled skeleton**, below, and says so in those words in the manifest and the loader state.

### The target architecture (designed, riding the modularization)

- **Per-module bundles, 1:1 with source modules.** The Lite distribution unit is the bundle: one file per source seam, fetched in the fixed compose order (§0), each with bytes+sha256 in the manifest, each verified by the loader before assembly. Today 20 of the 21 bundles are JavaScript and one (`wasm-core`'s companion, `nova_core.wasm`) is wasm. The bundle contract — name, order, hash, compose rule (join with `\n`, ride as a blob-URL module in the shell) — is deliberately format-agnostic per bundle: a bundle's `kind` field in the manifest is `js` or `wasm`, and the loader's compose step is the only place that cares.
- **When Coordinator B's modularization lands, bundle boundaries follow B's modules 1:1.** This design invents no competing structure: bundle boundaries today are build3.py's existing `PART_NAMES` seams, which are the source files B is splitting. When B's `MODULARIZATION-DESIGN.md` lands and the split moves, the bundle table is regenerated from the same parts list the build assembles — the pipeline reads the package map out of the phext manifest rather than hard-coding module names (the one hard-coded check, PART_NAMES order in `test_dual.mjs`, is a tripwire that forces a conscious update, not a silent divergence).
- **First in line for a genuine wasm port: the world-generation kernels in world.js.** `core.rs` is the proof of the pattern (deterministic, no imports, fixed buffers, JS fallback). The next honest candidate is the rest of world.js's deterministic generation mathematics (subspace/pocket generation beyond foam+Life), because it is pure, seeded, and DOM-free — the same shape as the three existing kernels. After that, solver.js's cycle mathematics. game3.js, rendering, audio, and all DOM glue are **not** candidates on any near horizon and the design does not pretend otherwise: they stay JS bundles.
- **The skeleton shipped now** (§4): the bundle-form Lite loader (`loader_dual.html` → `dual/index.html`) fetches every bundle, verifies hashes, **instantiates `nova_core.wasm` as a standalone bundle and exercises it** — it writes the probe string `nova-fox-dual-probe` into the wasm memory and checks `hash_bytes` returns the manifest's expected value (computed independently in Python from core.rs's algorithm). That is the real wasm path, end to end, for the one module that is really wasm. The game's own kernels still run from the embedded base64 copy inside the `wasm-core` JS bundle — identical bytes, asserted — until B's split gives the wasm bundle a module boundary of its own to own.

### Lite fetch/compose order and first-load weight (measured, EE 1621 tree)

Compose order is the phext package's map order: shell first, then the 21 module bundles in PART_NAMES order, then the wasm bundle (fetched last by the loader, verified and probed before hand-off). Media (voice, music, film) is **not** first load: it rides `assets/<EE>/` and is fetched on demand by the game, exactly as in today's Lite.

Measured first-load weight of the bundle-form Lite: **2,112,694 B** total fetched to boot — loader page 10,642 B + shell bundle 66,374 B + 21 JS bundles 2,034,182 B + wasm bundle 1,496 B. (Bundle bytes sum to slightly less than the phext package's 2,110,007 B plus shell, because the package also carries its home/assets scrolls and per-scroll framing; the manifest reconciles every figure per file.) For comparison, the T-3 Lite first load is loader 10,870 B + phext.gz 485,373 B on the wire (2,110,007 B decompressed), and Full first load is 6,500,288 B (2,826,043 B as one gzip, §2). The bundle form's honest advantage is not wire bytes — gzip beats it — it is **per-bundle cache granularity and the wasm-ready bundle contract**: one changed module invalidates one bundle, and a bundle can change `kind` from `js` to `wasm` without touching the loader, the manifest shape, or the selection rule.

### Capability fallbacks — what Lite cannot do

- **No `DecompressionStream`** (bundle form): nothing — the bundle loader needs no gzip stream; it is the phext loader that fails closed to Full in that case. The bundle loader's own failure modes (fetch failure, size/hash mismatch, wasm probe mismatch) fail closed to an error panel linking the phext loader and Full; it never assembles a partial module.
- **Wasm unavailable**: the bundle loader's probe is a build-verification step; if `WebAssembly` itself is absent the loader fails closed to Full rather than silently skipping the probe. In-game, the pre-existing JS fallback kernels still cover actual gameplay in both loaders (world.js's kernel layer, unchanged).
- **Offline / `file://`**: Lite in either form cannot boot from `file://` (it fetches). Full can — it is one self-contained file. That remains Full's structural advantage and a reason it stays a first-class artifact.
- **What Lite genuinely cannot do today**: ship any game module as wasm other than the core kernels. Stated plainly: **the wasm leg beyond `nova_core.wasm` is a designed target with a labelled skeleton implementation** — the bundle contract, the standalone wasm bundle, and the live probe are built and verified; the per-module wasm ports are not built, and no artifact in this pipeline claims they are.

---

## 2. (b) FULL LOADER — monolithic gzip

Full is today's build, unchanged: `index.html`, one self-contained file, **6,500,288 B** at EE 1621 (sha256 `4bbd621c…a3`), carrying **NF_SHIP_EE:1621**.

The dual pipeline adds the monolithic gzip form the brief asks for: `nova-fox-full.html.gz` — the whole monolith as one compressed artifact, produced by Python `gzip.compress(level 9, mtime=0)`, **2,827,456 B** (ratio 0.435). (The system `gzip -9 -n` of the same file measures 2,826,043 B; the pipeline's canonical form is the Python one, named here so the two are never confused — the manifest records the Python artifact's own hash.) **Byte-size budget: the Full artifact must not exceed 7,000,000 B raw / 3,000,000 B gzipped** without a design note — EE 1621 headroom is 499,712 B raw / 172,544 B gzipped. The budget is a tripwire, not a target: media is 74%+ of this file's ancestry, so growth almost always means a media embed decision, which deserves its own sentence in a ship log.

Serving note: a server may also gzip Full on the wire as today (the live site does), but the `.gz` artifact is the downloadable/portable form — one file, verifiable, decompresses byte-identically to the monolith (`test_dual.mjs` asserts exactly that).

---

## 3. (c) DETERMINISM

One invocation — `python3 build_dual.py` — produces both loaders and the manifest (§4), and the same tree produces the same bytes:

- build3.py's part is already deterministic (verified: clean-tree rebuild is byte-identical, §0); its phext gzip already uses `mtime=0`.
- The dual layer adds no wall-clock anywhere: `gzip.compress(..., mtime=0)` for Full.gz, the manifest is key-sorted JSON with **no timestamp fields** — its only time-shaped value is `NF_SHIP_EE` — bundle order is the fixed package-map order, and JSON blocks baked by build3.py come from sorted globs.
- **Verification (measured):** two consecutive `build_dual.py` runs on the producer worktree produced identical sha256 for `dual/index.html`, `dual/nova-fox-full.html`, `dual/nova-fox-full.html.gz`, `dual/manifest-dual.json`, and `dual/bundles/nova_core.wasm` (hash list in the evidence dir, `dual-hashes.txt`).
- **One manifest**: `dual/manifest-dual.json` records every artifact and bundle with `bytes` + `sha256`, the `NF_SHIP_EE`, the package's phext/gz figures, and the selection rule. **Both loaders carry the stamp**: Full as today (`NF_SHIP_EE:1621` in the game), the phext package exactly once across its scrolls (build3.py asserts this), the bundle loader exactly once (build_dual.py asserts this).

---

## 4. The pipeline (Leg 2 — implemented)

New files on `producer-dual-loader-ee1622`, all in `builds/demo135/` (no existing file modified):

- **`build_dual.py`** — the one command. Runs `build3.py --lite`, then builds `dual/` (a self-contained site slot):
  - `dual/index.html` — bundle-form Lite loader (the default page)
  - `dual/bundles/` — `shell.html`, 21 JS bundles (`00-three.js` … `20-game.js`, headers merged into their named bundle), `nova_core.wasm`
  - `dual/nova-fox-full.html` + `dual/nova-fox-full.html.gz` — Full, raw and monolithic-gzip
  - `dual/lite-phext.html` + `dual/assets/<EE>/…` — the T-3 phext loader and the **whole** asset tree copied verbatim (54+ files: package, voice, music, film), so the slot is standalone-installable like the staged slot
  - `dual/manifest-dual.json` — the one manifest (§3)
  - Fail-closed asserts: wasm magic, wasm file ≡ embedded base64 copy, shell module mark present, loader stamp exactly once, no trailing header parts.
- **`loader_dual.html`** — the bundle loader template (config injected at `/*__DUAL_CONFIG__*/`, stamp token `NF_SHIP_EE:0`).
- **`test_dual.mjs`** — the dual suite (separate from test3.mjs): manifest/artifact hash agreement, Full.gz gunzips byte-identically to Full and carries a zero gzip mtime, Full ≡ build3.py's index.html, bundle order = PART_NAMES, every JS bundle labelled `kind: "js"`, bundles joined reassemble the package's lite module (checked against `moduleSha256`), wasm magic + byte-identity + live instantiation + `hash_bytes` probe, loader stamp exactly once. **Result (EE 1623, producer worktree): 53 passed / 0 failed.**
- **`smoke_dual.mjs`** — local headless-Chromium smoke (not the Jenkins e2e gate; see §6).

Unit suite: `test3.mjs` untouched, re-run after the pipeline work — **2205 passed / 0 failed**, no count loss.

---

## 5. (d) SERVING / SELECTION

The staged/installed slot carries both loaders plus the manifest, in the dual slot's layout:

```
<site>/index.html              Lite, bundle form (default)
<site>/bundles/…               Lite bundles + shell + nova_core.wasm
<site>/lite-phext.html         Lite, phext form (retained)
<site>/assets/<EE>/…           package + media, as today
<site>/nova-fox-full.html      Full monolith
<site>/nova-fox-full.html.gz   Full, monolithic gzip (download form)
<site>/manifest-dual.json      the one manifest
<site>/assets/cover.jpg        cover art, as today
```

**Selection rule (stated, not new):** the site serves **Lite by default** (`index.html` is a Lite loader — already true at EE 1621 with the phext form; this design changes the default Lite's form to bundles at the consumer's merge window, §6), **Full as fallback and as player choice**: every loader's failure panel links Full ("the full version, in one file"), a loader that cannot verify its bundles never boots a partial game, and Full remains directly addressable at its own URL for `file://`/offline use. The phext-form Lite is retained as the middle fallback (bundle loader → phext loader → Full) because it is already proven in the staged slot.

**Open design question for Will (not built):** whether players get a visible Lite/Full toggle on the site (e.g. a "download the full version" affordance beside the loader, or a persisted preference), beyond the existing failure-panel link and direct URL. No toggle is built by this pipeline; the loaders' link structure is unchanged from today's.

---

## 6. (e) Consumer adoption at a merge window

The consumer's ship sequence changes in exactly four places; everything else (stamp, stage, install, verify) is as today:

1. **Build step**: replace `python3 build3.py --lite` with `python3 build_dual.py` (it runs build3.py itself). The stamp flow is unchanged — `NF_EE` override or the `NF_SHIP_EE` token in game3.js — and build_dual reads the same stamp.
2. **Stage step**: stage the `dual/` slot's contents instead of hand-assembling the site directory: `dual/index.html` becomes the site `index.html`, `dual/nova-fox-full.html` keeps its staged name, `dual/assets/<EE>/` merges into the site `assets/` as today's asset step does, and `bundles/`, `lite-phext.html`, `nova-fox-full.html.gz`, `manifest-dual.json` are new staged files. Cover art handling is unchanged.
3. **Verify step**: add `node test_dual.mjs` beside `node test3.mjs` (both must be fully green), and verify the staged slot against `manifest-dual.json` hashes — the manifest is the install's checklist.
4. **Rollback**: unchanged in kind — the previous slot is a complete dual slot; Full's URL and bytes are identical to today's build, so a bad Lite can be fallen back by re-pointing `index.html` at `lite-phext.html` without re-staging assets.

E2E remains via Jenkins only; the local smoke in the evidence dir is a producer-side check and is not the e2e gate.

---

## 7. Smoke evidence (producer-side, local headless Chromium)

`smoke_dual.mjs` loaded each loader in headless Chromium (CDP) on this VM (the hub has no Chromium binary; the hub-side attempt is logged in the evidence dir), waiting for the game's own boot signal — `window.NOVA_FOX3` with `state.realm === "nova"` (Nova Prime, the Arrival spawn; the same signal `lite_e2e.mjs` legs A/B use). Transport note, stated plainly: this Chromium build blocks loopback http from any page (`ERR_BLOCKED_BY_LOCAL_NETWORK_ACCESS_CHECKS` — the failed attempts and their screenshots are in the evidence dir), so the smoke fulfils the slot's requests from its exact on-disk bytes via CDP Fetch interception; URLs, bytes, and page logic are the served ones, only the transport differs from a plain http server.

**Results (EE 1623): all three loaders booted to Arrival, zero console errors.**

| Loader | Booted in | Realm | Kernel line |
|---|---:|---|---|
| Lite, bundle form (`dual/index.html`) | 8,140 ms | `nova` | WASM core live (hash / foam / Life in nova_core.wasm) |
| Lite, phext form (`dual/lite-phext.html`) | 14,396 ms (includes the loader's 5 s minimum-visibility hold) | `nova` | WASM core live |
| Full (`dual/nova-fox-full.html`) | 13,371 ms | `nova` | WASM core live |

For the bundle loader, the captured `__NF_DUAL` snapshots show all 21 JS bundles + shell fetched and hash-verified in order, then `wasmLive: true, wasmProbeOk: true` before hand-off. Screenshots and per-loader JSON verdicts are in the evidence dir (`smoke-out/`). This smoke is a producer-side check, **not** the Jenkins e2e gate.

## Gumroad update on every deploy (added EE 1626, Coordinator C Leg 3)

Every consumer ship updates the Gumroad product's download with the SAME full
artifact it stages, as part of the ship — after staging and hash verification,
before the ship entry is closed. Publishing remains Will's click, never
automated; the product stays DRAFT.

Mechanism — the file path, not `gumroad builds`: the product's download is a
rich-content file attachment (`nova-fox.html`). The builds mechanism was
rejected: it is a hosted-frame player shape (the product promises a
downloadable single-file build), its promote-on-draft behaviour is
undocumented, and it exposes no hash read-back, so byte-identity could never
be verified. The file path verifies end-to-end.

Repeatable sequence (full spec + evidence:
~/workspace/nova-fox-restructure/gumroad-update-ee1623/RESULT.md;
recon: ~/workspace/nova-fox-restructure/gumroad-recon-ee1622/RESULT.md):

1. Snapshot `gumroad products view <id> --json` + `products content get --json`
   (the rollback record); assert `published: false`.
2. Append-upload: `gumroad products update <id> --file <staged full artifact>
   --file-name "nova-fox.html"` (this appends by design; on
   `complete_state_unknown` finish via `files complete --recovery`, never a
   blind re-upload).
3. Fresh `content get`; delete every fileEmbed except the new file's; change
   nothing else (licenseKey node and all text untouched; the two stale
   "$6 once" texts are dashboard-only and never touched).
4. Dry-run `products content set`, confirm exactly one fileEmbed + intact
   licenseKey, then execute with `--yes`.
5. Verify: fresh `products view`; immediately curl the referenced file's
   signed URL (~570 s expiry; curl, not urllib) and assert size + sha256
   equal the staged artifact's ship-record hash; re-assert published:false,
   price, and summary/details byte-identical.

Known warts, named: each ship leaves the previous file as an unreferenced
orphan in files[] (the content surface never prunes it; delivery unaffected).
Gumroad auth expiry needs a human re-login — if the leg fails on auth, the
ship still stages and the Gumroad leg is recorded FAILED in the ship entry,
never silently skipped.

Proven live at EE 1623 against the staged EE 1621 build: the product now
downloads builds/demo135/index.html (6,500,288 B, sha256
4bbd621c6f0ed99d4e9b899da25730b31be1358730229513711fe4e2a9db8fa3),
byte-identical at hub, local, and Gumroad read-back; product still DRAFT.
