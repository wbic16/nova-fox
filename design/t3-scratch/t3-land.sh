set -eu
cd ~/nf-repo
git fetch origin exo
WT=/tmp/t3-land-wt
git worktree remove --force "$WT" 2>/dev/null || rm -rf "$WT"
git worktree add --detach "$WT" origin/exo >/dev/null 2>&1
mkdir -p "$WT/builds/demo57"
cp -a ~/nf-env/areas/t3lite/builds/demo57/. "$WT/builds/demo57/"
cd "$WT"
git add builds/demo57
echo "--- staged summary ---"
git status --porcelain | wc -l
git status --porcelain | grep -v "builds/demo57" || echo "(all staged paths inside builds/demo57)"
git -c user.name="Emise" -c user.email="emise@phext.io" commit -q -m "demo57: T-3 — Lite becomes a loader + a .phext.gz package (build 42 MR)

Will's direction EE 1130, as amended EE ~1131 (xz -> gz): the
monolithic lite.html is retired. Lite is now (1) a minimal loader
page in the loading surface's idiom (near-black blue, subspace
word-trail, gold bar) and (2) the game as a scroll-addressed phext,
gzip-compressed, under assets/<EE>/ with the sha256 manifest
extended to cover it.

- build3.py --lite emits nova-fox.phext + nova-fox.phext.gz
  (gzip -9, mtime 0): the Lite module stripped per part and
  carried as 27 module scrolls (join == whole-module strip,
  asserted byte-equal at build), the page shell as a scroll,
  an assets-manifest scroll, a home scroll carrying the map.
  Phext implode/explode round-trip asserted at build; the ship
  stamp appears exactly once across the package.
- loader3.html (built lite.html, 10,069 B): fetches the package
  through a byte-counting stream, opens it with the browser's
  native DecompressionStream('gzip') (no vendored decoder, no
  CDN), verifies the phext sha256 against the baked manifest
  value, parses by scroll, and hands off: shell via
  document.write, module as a blob-URL module script (Chrome's
  document.write parser rejects the inline module with a
  SyntaxError the navigation parser never raises; the blob
  keeps the module out of the HTML parser, the URL stays
  lite.html, storage/pointer-lock/fullscreen untouched).
  The bar is real work only: compressed bytes fetched, then
  decompressed bytes produced, then scrolls parsed.
- Bytes: phext 1,830,353 B -> gz 406,740 B (0.222); loader +
  package first fetch 416,809 B vs the 1,823,685 B monolith.
- test3.mjs: 9 T-3 pins (loader shape, no external origins,
  gzip magic + manifest hashes, gunzip == phext, scroll-map
  round-trip, module reassembly hash, assembled page stamp).
  Unit 794/0.
- probe-t3.mjs (new): Jenkins nova-fox-e2e-t3lite #2 SUCCESS —
  probe 13/0 (throttled fetch: bar advanced on real bytes,
  monotonic; cache-disabled refetch byte-identical; zero page
  exceptions), lite_e2e 16/0 (media-failure leg now fails media
  only, never the package), full cdp_test3 79/8, the lineage
  baseline named set, no new names. Full index.html is
  byte-identical to demo55's."
git log -1 --format="%H %s"
git push origin HEAD:exo 2>&1 | tail -2
git ls-remote origin exo
