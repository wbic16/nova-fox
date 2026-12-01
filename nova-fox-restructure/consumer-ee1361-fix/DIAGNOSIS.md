# Diagnosis — Nova Fox EE 1361 live loading failure (EE 1363)

Diagnosis leg only. Nothing was fixed, staged, installed, pushed, or
restarted. All remote access was read-only.
Evidence files in this directory: hub-diag1..6.out, aws-diag.out,
aws-diag2.out. Fixture: F-GAME-40 (OPEN, EE 1363) in
ACCEPTANCE-FIXTURES.md.

## Will's report (EE ~1363)

Fresh load of fox.phext.io (EE 1361 build, installed by Will):
title screen renders ("phext / NOVA FOX / EE 1361"), cover art
image broken (alt "Nova Fox cover art", no image), loading bar
runs, then "the world did not arrive — package fetch failed:
HTTP 404", with "try again" and "the full version, in one file"
links.

## 1. Startup URLs (byte-exact, hub stamp tree)

Stamp tree confirmed present: hub (aletheia-core)
~/nf-ship-ee1360/builds/demo73 at ebd9b62870ca8fa9e9beb96afdc8ff7fee677707
(same HEAD as ~/nf-repo). lite.html sha256
25f67c11701ea9d4a96aceaea64d16b1ccf03ef7169fd14be58d10257a3b5c76.

Source: loader3.html, stamped into lite.html by build3.py --lite.

- Cover art (lite.html line 57, verbatim):
  `<img id="nf-cover-poster" src="assets/cover.jpg" alt="Nova Fox cover art">`
  → slot-relative path `assets/cover.jpg`
  → live URL https://fox.phext.io/assets/cover.jpg
- Package fetch (lite.html line 81, LOADER config, verbatim):
  `"packageUrl": "assets/1361/nova-fox.phext.gz"`
  (also `"ee": "1361"`, `"packageBytes": 450072`,
  `"phextBytes": 1979547`,
  `"phextSha256": "ec9363bc298d1ecfa9b8f3159710974754dbdc23e554054af017893790031c7b"`,
  `"scrollCount": 41`, `"fullUrl": "index.html"`)
  Fetched at lite.html line 164: `fetch(LOADER.packageUrl)`;
  line 165 throws `package fetch failed: HTTP ${resp.status}` —
  exactly Will's error text. The `assets/<EE>/` prefix is formed
  in build3.py: `f"assets/{EE}/nova-fox.phext.gz"`.
  → slot-relative path `assets/1361/nova-fox.phext.gz`
  → live URL https://fox.phext.io/assets/1361/nova-fox.phext.gz
- Full-version link: static `href="index.html"`, overwritten at
  runtime by `$("nf-load-full").href = LOADER.fullUrl`
  (`"index.html"`). See secondary finding below.
- Downstream (after the package loads, same root cause): the game
  fetches narration/music under `assets/1361/` — e.g.
  MUSIC_MANIFEST `"base": "assets/1361/music/"` in the built
  module — so the whole `assets/1361/` tree is required live, not
  just the .gz.

## 2. Build emission (build3.py --lite)

- Emits into `assets/<EE>/` (= assets/1361/): the raw audio files
  copied from AUDIO_DIR, `music/*` entries in the manifest,
  phext-intro.mp4 + phext-intro-poster.png, then
  `nova-fox.phext`, `nova-fox.phext.gz`, and `manifest.json`.
  On disk in the stamp tree: 53 files under assets/1361/
  (41 top-level entries incl. the music/ directory of 12 tracks
  + its manifest.json). Hashes: nova-fox.phext ec9363bc…,
  .gz b983fa44… (450,072 B), manifest.json a559263c….
- Loader ↔ build agreement: YES. The loader fetches exactly the
  file the build emits, at exactly the emitted path, with the
  emitted byte count and phext sha256.
- manifest.json (assets/1361/manifest.json): "files" names all
  audio/film files plus `nova-fox.phext` and `nova-fox.phext.gz`;
  "package.moduleNames" lists 19 content parts in order —
  three, wasm-core, narration, intro, world, economy, solver,
  forms, speedrun, banter, scheme, ideas, collectibles, xfactor,
  gdial, feedback, shiplog, mp, game (join scrolls interleaved).
  This agrees exactly with PART_NAMES in build3.py (lines
  420–422, 19 names, collectibles+xfactor present — the EE 1356
  fix is in). No manifest-parts mismatch.
- cover.jpg: NOT emitted by build3.py (no "cover" reference in
  build3.py at all). It is a pre-existing tracked repo file,
  builds/demo73/assets/cover.jpg (622,811 B, sha256 4509036b…,
  tracked since commit 969e9c3), referenced directly by
  loader3.html. It must be carried to the site separately from
  the assets/<EE>/ tree — and the EE 1360 staging did carry it
  (see §3).

## 3. Staging slot (awsbox ~/fox-phext-launch/site/)

COMPLETE and hash-correct. 428 files total in the slot.
Key files, all sha256-identical to the hub stamp tree:

- site/index.html = lite.html, 10,870 B, 25f67c11…
- site/nova-fox-full.html = full index.html, 6,150,874 B, 1bafbd8b…
- site/assets/cover.jpg, 622,811 B, 4509036b…
- site/assets/1361/ — all 53 files, incl. nova-fox.phext
  ec9363bc…, nova-fox.phext.gz b983fa44…, manifest.json a559263c…

The EE 1360 consumer record's staging claim is verified true.

## 4. Webroot (/sites/web/fox.phext.io/) and install.sh

### install.sh behaviour (read in full, awsbox ~/fox-phext-launch/install.sh)

Section 1 ("Webroot + game") is the only file-install step, and
it copies exactly ONE file:

    sudo cp "$LAUNCH/site/index.html" "$WEBROOT/index.html"

followed by chown/chmod of the webroot and that one file. The
rest of the script is DNS check, nginx vhost + certbot, the
phext.tech API patch, and smoke checks (which only fetch
`https://fox.phext.io/` and the phext.tech API — they never fetch
any asset). install.sh contains NO copy of `site/assets/`,
NO copy of `assets/cover.jpg`, and NO copy of
`site/nova-fox-full.html`. It deletes/overwrites nothing else
relevant. As written, it can never install the Lite package,
the cover, or the full version.

### Webroot listing (213 files)

- /sites/web/fox.phext.io/index.html — 10,870 B, sha256
  25f67c11… = the EE 1361 Lite loader. mtime 2026-11-28
  20:53:32 UTC. The one file install.sh copies WAS installed.
- /sites/web/fox.phext.io/assets/ — directories 1037, 1198,
  1207, 1319, 1333 ONLY. There is NO assets/1361/ directory
  and NO assets/cover.jpg file (sha256sum: No such file or
  directory, for both key paths).
- /sites/web/fox.phext.io/nova-fox-full.html — 6,097,187 B,
  sha256 19a7593991412cb56ddfade68b5b976d0617b16bcaf1afa744c8876761aa2631,
  carries NF_SHIP_EE:1333, title "Nova Fox (EE1333)", mtime
  2026-11-28 19:44:51 UTC. This is NOT the slot's EE 1361 full
  build (1bafbd8b…, 6,150,874 B) — the webroot full version is
  still EE 1333.

Slot vs webroot: the slot holds assets for ten EEs (1037…1361)
plus cover.jpg; the webroot holds five (1037…1333) and no cover.
Every EE 1361 asset and the cover are in the slot and absent
from the webroot. The older webroot asset trees carry distinct
per-EE mtimes (1333: 2026-11-28 17:29 UTC) — they were put there
by some copy step outside the current install.sh (which cannot
have done it); that step was not performed for EE 1361 or for
cover.jpg. Which historical step installed the older trees is
not established from the evidence read — and does not change
the verdict: the current install path does not install assets.

## 5. Live HTTP statuses (EE 1363, from hub and from awsbox)

- https://fox.phext.io/ → 200, 10,870 B (the EE 1361 Lite loader)
- https://fox.phext.io/index.html → 200, 10,870 B
- https://fox.phext.io/assets/cover.jpg → **404**
- https://fox.phext.io/assets/1361/nova-fox.phext.gz → **404**
- https://fox.phext.io/assets/1361/nova-fox.phext → **404**
- https://fox.phext.io/assets/1361/manifest.json → **404**
- https://fox.phext.io/nova-fox-full.html → 200, 6,097,187 B
  (but it is the EE 1333 build, per §4 — not the EE 1361 full)
- Control: https://fox.phext.io/assets/1333/nova-fox.phext.gz
  → 200 (441,033 B); /assets/1333/manifest.json → 200.
  nginx serves asset files correctly when they exist in the
  webroot.

nginx config (/etc/nginx/sites-available/fox.phext.io, read
read-only): `location / { root /sites/web/fox.phext.io; index
index.html; try_files $uri $uri/ =404; }` — plain, correct
static serving of the webroot. The 404s are truthful: the files
are not there. No path prefix, case, or filename discrepancy —
the requested paths match the slot paths byte-for-byte.

## 6. Verdict — defective layer: (c) install.sh

- **(a) Build — NOT defective** for this failure. Loader paths,
  emitted files, byte counts, hashes, manifest contents, and
  PART_NAMES all agree (§1–§2).
- **(b) Staging — NOT defective.** The slot is complete and
  hash-verified hub↔awsbox (§3); the EE 1360 record holds.
- **(c) install.sh — DEFECTIVE (the defective layer).** It
  installs only site/index.html and nothing else, so running it
  for EE 1361 necessarily produced exactly Will's playtest: a
  live EE 1361 Lite loader whose package (assets/1361/
  nova-fox.phext.gz) and cover (assets/cover.jpg) were never
  installed, plus a stale EE 1333 full version. Its smoke checks
  cannot catch this — they never request an asset.
- **(d) Webroot serving — NOT defective.** nginx serves the
  webroot correctly; existing assets return 200 (§5 control).

### Secondary finding (not a 404 cause)

The Lite loader's fullUrl is `"index.html"` — correct in the
repo layout (lite.html beside the full index.html), but the
staging mapping renames the full build to nova-fox-full.html
and the Lite loader to index.html, so on the deployed site the
"the full version, in one file" link points back at the Lite
loader itself. Even with the assets installed, that link would
not reach the full version. This belongs to the same fix pass
(loader fullUrl vs staging rename — one of them must change),
but it did not cause the package-fetch or cover 404s.

### What a fix at the defective layer must do

Extend install.sh §1 (or add an install step) to copy, from
~/fox-phext-launch/site/ to /sites/web/fox.phext.io/, with the
same www-data ownership/permissions discipline: (1) the whole
assets/<current-EE>/ tree, (2) assets/cover.jpg, and
(3) nova-fox-full.html — then verify by fetching the package
URL and the cover URL live (HTTP 200) after install, not only
the index page. No build change and no staging change are
needed for the 404s.
