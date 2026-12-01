# T-3 Producer Report — Lite becomes a loader + a .phext.gz package

EE 1133 · producer area t3lite (CDP 9433) · tree **builds/demo57** ·
commit **787bf4d2e501eb974fd3de6b2b7ba502ee460db7** on wbic16/nova-fox@exo
(parent f462139, the consumer's demo55 composition; ls-remote verified)

## Direction of record

Will, EE 1130: *"add a loading bar to the lite version, make sure we
fetch content in a compressed and optimized format. of course it
should be a phext.xz package."* — amended by Will in the same
dispatch window (EE ~1131): *"swap out xz for gz then."* The xz
decoder evaluation (xz-decompress WASM, 20,381 B) was dropped with
the amendment: browsers decompress gzip natively via
`DecompressionStream('gzip')`, so the shipped shape carries **zero
decoder bytes** and the stream pipes fetch → decompress → parse end
to end, which keeps the loading bar's progress real in both phases.

## What shipped in the tree

- `lite.html` is now built from a new tree file, `loader3.html`: a
  minimal loader in the existing loading surface's idiom —
  near-black blue ground (#050c13), the subspace word-trail
  (flavor phrases from world.js's own TRAIL_FLAVOR, extracted at
  build; once the package lands, the trail is fed words from the
  package's home scroll), and a quiet gold bar (#cc964d → #f9dd74)
  under the trail with a phase line in real units (bytes fetched /
  bytes opened / scrolls read). Error state: bar turns rose
  (#a14a56), plain message, retry button, link to the Full version.
  The loader carries `NF_SHIP_EE:<EE>` exactly once and shows the
  EE in the splash.
- `build3.py --lite` now also emits the package into
  `assets/<EE>/`: `nova-fox.phext` (for the record) and
  `nova-fox.phext.gz` (gzip level 9, mtime 0 — reproducible bytes),
  and extends `manifest.json` with both files plus a `package`
  section (phext/gz bytes + sha256, ratio, module sha256, the full
  per-scroll table). The Full build is untouched — demo57's
  index.html is byte-identical to demo55's.
- `probe-t3.mjs` (new) and 9 new pins in `test3.mjs`;
  `lite_e2e.mjs` leg B narrowed (see Gates).

## Scroll map (31 scrolls)

| Coordinate | Content |
|---|---|
| 1.1.1/1.1.1/1.1.1 | Home: human-readable lines + the `NF-MAP ` line (JSON: shell coord, ordered module coords + names, assets coord) |
| 1.1.1/1.1.2/1.1.1 | The page shell (page3.html, stamped, module mark intact) |
| 1.1.1/1.1.3/1.1.1 | Assets manifest (the manifest's media table as JSON) |
| 1.1.2/1.1.N/1.1.1, N=1..27 | The build's module parts in build order; separator parts ride as empty `join` scrolls; content parts named: three, wasm-core, narration, intro, world, economy, solver, forms, speedrun, banter, scheme, ideas, gdial, game |

The phext encoding is the estate's own (world.js `phextImplode`
level bytes); build3.py mirrors it in Python and **asserts an
explode round-trip byte-equal to the inputs**, fail closed.

## Boot equivalence

- The Lite module is stripped **per part** with build3.py's own
  `strip_full_line_comments`; the build asserts the newline join of
  the parts byte-equals the whole-module strip (1,766,599 B) — the
  exact bytes the monolithic Lite carried, node --check clean.
  The loader reassembles with the same join; a unit pin hashes the
  reassembly against the manifest's module sha256.
- Narration TEXT stays baked (the narration scroll carries
  NARRATION_MANIFEST as before); audio + intro film/poster remain
  raw files under `assets/<EE>/`, fetched on demand as today.
- Save/localStorage behavior: the document URL stays lite.html
  (shell via document.write), so origin, storage keys, and relative
  asset resolution are unchanged.

## The hand-off defect (found by the gate, fixed in the tree)

First Jenkins run: fetch, decompression, and parse all proven —
but the game never booted. Diagnosis (segment bisect + exception
capture): **Chrome's document.write parser rejects the assembled
inline module** with `SyntaxError: Failed to execute 'write' on
'Document': Invalid or unexpected token`, reported at module line
48221 (a valid three.js regex concatenation) — a location the
navigation parser accepts without complaint, as the monolith's
whole shipped life proves. The shell alone writes cleanly; the
inline module is the trigger.

Fix: the loader writes only the shell through document.write and
delivers the module as a **blob-URL module script**
(`<script type="module" src="blob:…">`), so the module never passes
through the HTML parser. The module was verified import-free (no
`import`, no dynamic `import()`, no `import.meta`, no `export`), so
blob delivery is exact; pointer lock, fullscreen, keyboard, and
storage all keep their top-frame meaning, and no harness needed
frame targeting.

## Byte ledger

| Piece | Bytes |
|---|---|
| Loader (lite.html) | 10,069 |
| Package nova-fox.phext.gz | 406,740 |
| Phext (uncompressed, record copy) | 1,830,353 |
| Compression ratio on the text payload | 0.222 |
| **First fetch total (loader + package)** | **416,809** |
| Today's monolithic Lite (demo55 lite.html) | 1,823,685 |
| Decoder | 0 (native DecompressionStream) |

Media is not in the package: 35 voice files + intro media ride as
raw `assets/1081/` files (35 files, ~13 MB with the film), fetched
on demand exactly as today.

## Gates (all EE 1133 unless noted)

- **Unit** (nf-unit, area t3lite): **794 passed, 0 failed** — the
  consumer stack's 785 plus 9 T-3 pins (loader < 100 KB and
  referencing the package + DecompressionStream; no external
  origins anywhere in the loader; gzip magic + manifest sha256 for
  both package files; gunzip == phext byte-for-byte; home scroll
  carries the map; manifest scroll table == parsed scrolls; module
  reassembly hash; assembled page carries the stamp exactly once).
- **Jenkins nova-fox-e2e-t3lite #2: SUCCESS** (REST as builders;
  #1 was the run that caught the hand-off defect):
  - probe-t3 **13/0** — with the network throttled to ~220 KB/s:
    the bar advanced on real mid-fetch bytes (monotonic), the
    loader counted the whole 406,740 B package and the whole
    1,830,353 B phext, the server served the package exactly once,
    boot to NOVA_FOX3 with spawn realm Nova Prime, zero page
    exceptions; leg B with cache disabled refetched the package
    byte-identically and booted again, zero exceptions.
  - lite_e2e **16/0** — Lite handle in 3,368 ms vs Full 5,067 ms
    on the same local server; narration manifest carries the 25
    script beats before any fetch; prefetch + in-game progress
    element behave as before; leg B (media fetches failed) still
    boots and plays text-only. Leg B's interception was narrowed
    from `*assets/*` to media extensions only — under the package
    shape the old pattern would have failed the core itself.
  - Full cdp_test3 **79 passed / 8 failed** — the named set is the
    lineage baseline exactly (7 portal/crossing legs + the harness
    page-exception abort); **no new failure names**. (Full is
    byte-identical to demo55's, so this is also the composition's
    set, re-confirmed on this tree.)

## Consumer / ship notes

- Stack position: **last** for build 42, per the dispatch. Parent
  is f462139 (current head at landing); the delta is a whole new
  tree, so a T-1/F-1 landing first costs at most a trivial rebase
  of nothing shared.
- The consumer's `NF_EE` ship override flows through unchanged:
  loader config, package placement, and manifest all derive from
  the build EE; at ship time the package lands in
  `assets/<ship-EE>/` beside the media, as the packaging rule
  designed.
- Serving: the .gz must be served as a static file
  (Content-Type application/gzip, **no** Content-Encoding header —
  the loader decompresses explicitly); immutable caching as today.
- **Gumroad download shape under T-3** (recorded per the brief,
  nothing invented beyond it): the Lite download becomes a small
  folder/zip — lite.html (the loader) + assets/<EE>/nova-fox.phext.gz
  + the media files — not a single file. The Full single-file
  remains the download of record.
