# MINIMIZER.md — the publish-time minimizer pass

Will's direction (2026-12-02): "Streamline the game engine. See how far
you can minimize the shipped js — keep the editable version for daily
work — write a minimizer pass that we publish with."

`minimize.py` is that pass. It runs at publish time, after `build3.py`
has produced a built tree, and emits a minimized overlay of the shipped
artifacts. The editable sources are never touched; daily work continues
on them byte-identical.

## Run it

```
python3 minimize.py --tree builds/demoNNN --out builds/demoNNN-min
```

Inputs (read from `--tree`): `index.html` (the Full artifact, with its
inline scripts), and — when present — `assets/<EE>/nova-fox.phext(.gz)`,
`assets/<EE>/manifest.json`, and `lite.html` (the Lite phext package).

Outputs (written to `--out`): minimized `index.html`, `index.html.gz`,
`module.min.mjs` (the extracted module script, for inspection and
`node --check`), minimized `lite.html`, the re-imploded
`assets/<EE>/nova-fox.phext` + `.gz` with `manifest.json` entries
updated, and `SIZES.json` with the full before/after accounting and the
mangler's per-script statistics.

Single-file mode (used by the test harness):

```
python3 minimize.py --js world.js --js-out world.min.js [--no-mangle]
```

Stdlib-only Python. No npm, no downloaded minifier, no new dependency
chain — the tokenizer is written from the same model `build3.py`
already uses for its Lite comment stripper.

## What the pass does

1. **Tokenizer-aware JS minification.** A real lexer: strings, template
   literals (with `${}` nesting), and regex literals are single tokens
   and survive byte-identical. Comments and unnecessary whitespace are
   dropped; emission preserves a newline wherever the source had one
   between two tokens, so automatic semicolon insertion semantics are
   preserved exactly. A final space is inserted between two tokens
   only when re-lexing their concatenation would change the token
   stream. Every output is self-verified: it is re-tokenized and the
   token stream must equal the input's, except at positions a rename
   explains. Any mismatch aborts the pass.
2. **Conservative identifier shortening.** Only bindings provably local
   to a function scope are renamed (parameters, locals, inner function
   declarations, catch-less block bindings attributed to their function
   frame). Module scope is never renamed (exports, cross-module names,
   and the suite's text pins live there). A scope is left alone when it
   contains `eval`, `with`, or `arguments`, when a parameter list is
   destructured or carries defaults that reference outer names in ways
   the analyzer cannot prove, when a name is used as an object
   shorthand, or when a rename would not shrink the file. Property
   names, labels, and string contents are never renamed.
3. **HTML layer.** Inline `<script>` bodies in `index.html` are
   extracted, minified as above, and reassembled; the block count is
   asserted against `</script>` occurrences.
4. **Phext (Lite) layer.** The package is exploded with `build3.py`'s
   own `phext_explode`; the module scrolls are minified
   whitespace-only (no cross-scroll mangling — scrolls are separate
   phext addresses), rejoined and checked token-identical to the
   minified module, then re-imploded with `phext_implode`, gzipped,
   and the manifest + lite.html loader config are updated to the new
   byte counts and hash.
5. **gzip.** `index.html.gz` and `nova-fox.phext.gz` are written at
   gzip level 9. (On the demo240 measurement the server's wire number
   for the Full artifact fell from 3,411,546 to 3,087,883 bytes.)

## Measured on demo240 (EE 2229 tree)

| layer | before | after | saved |
|---|---|---|---|
| index.html (Full artifact) | 7,488,130 | 6,329,780 | 15.5% |
| index.html.gz (wire) | 3,411,546 | 3,087,883 | 9.5% |
| module script only | 6,752,277 | 5,596,258 | 17.1% |
| nova-fox.phext (Lite package) | 2,963,253 | 2,505,825 | 15.4% |
| nova-fox.phext.gz (Lite wire) | 1,017,182 | 939,887 | 7.6% |

The module is 4.6 MB of base64 narration audio wrapped around ~2.1 MB
of code; the code itself roughly halves (e.g. world.js 387,090 →
141,615; game3.js 799,136 → 435,283). Mangling contributed 123,056 of
the module's saved bytes across 5,379 renamed identifiers in 1,681 of
2,765 scopes; the rest is comment/whitespace removal. Full per-file and
per-layer numbers: the `SIZES.json` written beside the overlay, and
`~/workspace/nova-fox-restructure/minimizer-ee2250/RESULT.md`.

## Verification (what was actually run)

- `node --check` (module goal) passes on the minimized bundle module
  and on every minified source module.
- The unit suite against the editable sources: 3176 passed / 0 failed.
- The unit suite with the 19 suite-imported modules replaced by their
  mangled versions: 3143 passed / 33 failed — and all 33 failures are
  the suite's source-text pins (checks that read world.js/economy.js
  as text and pin exact spellings, comment text, and source ordering).
  Zero behavioral failures, zero crashes. The suite's contract is with
  the editable sources; this differential is the evidence the mangler
  preserves behavior.
- A DOM-free boot smoke (Node + Proxy stubs, no browser): the original
  and minimized modules produce byte-identical 492-step stub
  interaction traces and reach the same stub limit. A true in-browser
  boot check remains open — browsers are stopped by Will's 2026-12-02
  rule except wrapped screenshot tests, and the Jenkins e2e capture
  leg is a named browser-spawner; neither was used.

## Echolocation verdict

wbic16/echolocation is a probe/echo discovery and identity protocol
between programs over a shared phext medium (Rust, libphext-rs; see
its SPEC.md / SIEVES.md). It defines no compression transform and
cannot reduce shipped-JS bytes; there is no honest "echolocation
pass" to apply to a built artifact. What genuinely applies from the
phext side is the mechanism `build3.py` already ships: the
implode/explode scroll packaging plus gzip (the Lite package) — and
the pass leverages exactly that, by minifying the package's module
scrolls and re-imploding/re-gzipping it (layer 4 above).

## Fractal / self-similarity verdict

Measured with `fractal_census.py` on the minimized module
(5,596,258 B): aligned duplicate blocks total 998,688 B at L=32 and
846,592 B at L=128 (the bulk of it is the base64 audio, not code).
Replacing second-and-later occurrences of aligned 128 B blocks with
8 B markers and then gzipping yields 2,563,029 B vs 2,586,750 B for
plain gzip — a 0.9% gain, and that is before paying for a
decompression bootstrap and before giving up the shipped form (the
artifact would no longer be directly runnable JS). Deflate already
captures this self-similarity with back-references of a few bytes at
any alignment and no bootstrap. **A separate fractal layer does not
pay.** (For reference: lzma reaches 2,439,052 B, −5.7% vs gzip, but
no browser inflates lzma natively; the gzip window sweep shows the
32 KB window is worth ~300 KB over a 512 B window on this file.)

## Adoption

The consumer adopts this pass at the publish step: build the tree as
today, run the pass, stage the overlay's `index.html` (and the Lite
assets) instead of the unminified ones. Nothing in the pass touches
the staged tree or awsbox by itself.
