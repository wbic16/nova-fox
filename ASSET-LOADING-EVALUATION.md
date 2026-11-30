# Nova Fox — Full / Lite Split: Implementation Spec (for demo30)

> **Definition anchor (Will, 2026-11-26 21:43 CST): "Full has all of the embedded resources, Lite is nimble."**
> **Ruling (Will, 2026-11-26 21:43 CST): "Offer two downloads for Gumroad and default fox.phext.io to the Lite version with on-demand download."**

Full = every resource embedded, one self-contained file, works offline, unchanged from today's build.
Lite = nimble — the smallest core that boots playable; everything else arrives on demand behind a
progress indicator whose progress is **real fetched bytes**. "Nimble" is the requirement, not a
target to negotiate upward: Lite's byte budget below is a hard cap, sized from measurement.

This spec is evaluation-converted-to-design. All byte counts are measured from the actual
artifacts on aletheia-core (~/nf-repo, wbic16/nova-fox@exo, builds/demo26) on 2026-11-26;
reasoned estimates are labelled as such. No code was changed and nothing was committed.

---

## 1. Measured composition of the current build (demo26, EE 995)

Staged file: 7,096,604 B; repo copy with the GTM successor commit: 7,098,474 B (Δ = GTM, 1,870 B).
Segments measured inside the built `index.html` (markers inserted by build3.py) and cross-checked
against the build inputs:

| Component | Bytes in file | Raw source bytes | Share |
|---|---:|---:|---:|
| Narration audio — 25 script beats (base64 data URIs) | 3,296,167 | 2,471,694 MP3 | 46.4% |
| Banter audio — 10 Joy takes (base64 data URIs) | 556,150 | 416,940 MP3 | 7.8% |
| Intro film + poster (base64) | 1,420,720 | 1,018,136 MP4 + 47,290 PNG | 20.0% |
| three.js r160 (vendored) | 1,273,053 | 1,273,053 | 17.9% |
| Game code — game3.js | 308,461 | 308,395 | 4.3% |
| Game code — world/economy/forms/banter/scheme/speedrun/ideas | 194,351 | ~194,000 | 2.7% |
| WASM core (base64) | 2,205 | 1,496 wasm | 0.03% |
| Page shell (page3.html) + GTM + segment scaffolding | ~45,168 | 44,993 | 0.6% |
| **Total** | **7,098,474** | | 100% |

Decisive facts:

- **Media is 5,275,236 B = 74.3% of the file.** All of it is base64: the encoding tax alone is
  ~966 KB on audio (×1.334 measured) and ~355 KB on the film. Served as plain files, those bytes
  are never paid.
- **Audio splits by need:** guide beats N-01…N-09 (incl. both N-03 scheme variants) = 1,584,684 B
  raw; event beats = 887,010 B raw; banter = 416,940 B raw. Total raw media payload = 3,954,060 B.
- **There are no per-realm asset files.** `assets/textures/` (456,242 B in the repo) is not in the
  build at all — textures are procedural (CanvasTexture). Realm identity is code, and code is cheap.
- **On the wire today:** the live site serves gzip — measured 3,838,445 B transferred for the
  7,098,474 B file (gzip of the local file: 3,641,895 B). No Cache-Control header is set; only
  ETag/Last-Modified, so repeat visits revalidate rather than reuse.

## 2. Boot dependency order — the true critical path

The built page is **one inline `<script type="module">`** containing everything above. A module
script does not execute a single line until the **entire** script text has downloaded and been
parsed. Therefore today's critical path to the first playable frame is:

1. Download all 7,098,474 B (≈3.64–3.84 MB gzipped) — including 5.28 MB of media the first frame
   does not need.
2. Parse all of it — including 3.85 MB of base64 string literals and the NARRATION_AUDIO object.
3. Only then: world generation, gateway reads, first render.

What the first playable frame actually needs: page shell, three.js, world.js, economy.js,
forms.js, scheme.js, game3.js, and the WASM core (optional — a JS fallback exists). That set is
**1,823,464 B raw, 432,118 B gzipped** (measured by concatenating exactly those inputs and
gzipping). Everything else is needed later or never on the critical path:

- **Audio decode is already lazy.** `narration.element(id)` creates `new Audio(dataURI)` per beat
  on first use and warms all elements at `unlock()` (first user gesture). Decode was never the
  bottleneck; an earlier probe measured a 200–580 ms first-play metadata stall, already mitigated
  by the unlock warm-up. The audio's cost today is **download + parse**, not decode.
- **The intro film** is used at one place (Arrival's memory screen) — pure dead weight on the
  critical path.
- **Event beats and banter** fire on game events, minutes in.

**What the loading trail covers today:** the trail lives *inside* game3.js, so it can only start
after the full download + parse has already happened. It dresses the in-game boot phase (world
generation + gateway selects, one token per 110 ms, 30 s hard cap). The longest, emptiest part of
the wait — the 7 MB arriving and parsing — has no indicator at all beyond the static page shell.
(Jenkins e2e logs record pass/fail per leg, not load milestones; the download/parse attribution
above is from the file structure, and the transfer size/time was measured live from the hub:
3,838,445 B in 2.04 s at ~1.88 MB/s on the ranch uplink.)

**Time-to-playable, stated assumption** (phone effective throughput 1.6 MB/s typical, 400 KB/s
slow; parse cost reasoned, not measured):

| | Download (gzip) @1.6 MB/s | @400 KB/s | Parse volume |
|---|---:|---:|---:|
| Today (Full as hosted) | 3.64 MB → ~2.3 s | ~9.1 s | 7.10 MB |
| Lite core | 0.43 MB → ~0.3 s | ~1.1 s | 1.82 MB |

## 3. Why this shape — the options, settled by the numbers

- **A. Status quo.** Simple, one hash, portable — but every hosted visit pays the full media
  payload before frame one, forever. Rejected by the ruling for the hosted default; retained as Full.
- **B. Single file, internally staged boot.** Cannot work as advertised: one inline module parses
  whole or not at all. Staging inside one file requires splitting the file's own script blocks —
  at which point it is a restructure with most of C's complexity and none of C's caching wins.
- **C. Hosted split only.** Real first-load win, but two divergent products to keep honest.
- **D. Hybrids of B/C.** Dominated by the ruled shape below.
- **E. Will's option — everything baked in; online, load secondarily and use baked copies only
  offline.** Priced honestly: E saves **nothing** on first hosted load (the full 7.1 MB still
  transits and parses before any code runs — the baked copies *are* the critical path), and
  nothing on decode (already lazy). What E genuinely buys is repeat-visit asset caching and
  freshness of separately-hosted assets. To save parse time, E would additionally need the file
  restructured for progressive boot (core script physically before the asset tail, assets as a
  non-executed data block) — a real restructure of build3.py's single-module output, buying a
  fraction of Lite's win at comparable effort. **E is dominated on the metric that matters
  (first-load time-to-playable) by the ruled split, and the ruling keeps E's soul**: the portable
  file with everything baked in survives intact — as Full, the Gumroad download — while the
  hosted default gets the secondary load E wanted, without paying for bytes it then ignores.

**Ruled shape:** two artifacts from one source tree. Full = A, untouched. Lite = C's split,
disciplined by EE-keyed assets (§5) so C's skew risk is designed out.

## 4. Lite — composition and byte budget

**Hard budget: ≤ 1,900,000 B raw (≈ 450 KB gzipped). Measured composition: 1,823,464 B raw /
432,118 B gzipped — inside budget with ~77 KB of headroom. Any change that pushes Lite over
1.9 MB raw is a defect against "nimble," not a negotiation.**

Baked into Lite (all of it code; code is the game):

| Baked | Bytes |
|---|---:|
| Page shell + GTM | ~45,168 |
| three.js r160 | 1,273,053 |
| WASM core (base64 — 2 KB; keep baked, it is beneath notice) | 2,205 |
| world.js + economy.js + forms.js + speedrun.js + banter.js + scheme.js + ideas.js | 194,351 |
| game3.js | 308,461 |
| Asset manifest stub (URLs, sizes, sha256 — §5) | ~2,000 (est.) |
| **Lite total** | **~1,825,000** |

On demand (raw files — the base64 tax is never paid on the hosted path):

| Asset | Raw bytes | Fetch policy |
|---|---:|---|
| Guide beats N-01…N-09 (both N-03 variants) | 1,584,684 | Prefetch during boot, behind the progress indicator |
| Event beats (16) | 887,010 | On first trigger; cached thereafter |
| Banter takes (10) | 416,940 | On first trigger; cached thereafter |
| Intro film phext-intro.mp4 | 1,018,136 | Prefetch at idle after playable, before Arrival's screen is reachable in practice; poster first |
| Intro poster | 47,290 | With the film prefetch |

Fetch policy rules:
- **Playable first.** Lite boots and becomes playable on the core alone. Prefetch never blocks
  the first frame; it runs behind the progress indicator while the player is already arriving.
- **Narration text is baked** (it is code — the script lines live in the guide data), so a beat
  whose audio has not arrived still *reads*; the voice joins when its file lands. Voice is an
  enhancement layer, never a gate.
- Only the scheme-resolved N-03 variant is prefetched; the other variant is on-trigger (saves
  ~half of one beat — small, but nimble is the requirement).

**The progress indicator** extends the loading trail, it does not replace it: the trail keeps
flowing its subspace words (shipped design), and one honest progress element rides with it —
**progress = bytes fetched ÷ bytes in the boot-prefetch set, from the manifest's real sizes.**
During boot prefetch it measures the guide beats; after playable, it retires (later on-trigger
fetches are single files and show no bar). Nothing about it is theater: every increment is a
byte that actually arrived.

## 5. Asset manifest, hosting layout, cache/version discipline

Layout on awsbox, beside the Lite file:

```
/sites/web/fox.phext.io/
  index.html                      ← Lite (the default)
/sites/web/fox.phext.io/assets/
  995/                            ← one directory per ship EE, immutable once installed
    manifest.json
    n-01.mp3 … n-09.mp3, n-03-wasd.mp3, n-03-awef.mp3
    beat-arrival.mp3 … beat-fall.mp3
    banter-01.mp3 … banter-81.mp3  (the ten hooked takes)
    phext-intro.mp4
    phext-intro-poster.png
```

- **Manifest**: `assets/<EE>/manifest.json` = `{ ee, files: { name: {bytes, sha256} } }`,
  generated by the build from the same source files Full embeds. Lite carries the manifest's
  contents (or its URL + the EE) in its baked stub.
- **EE-keying is the version discipline.** Lite of EE *N* constructs asset URLs **only** under
  `assets/N/`. A new ship mints a new directory; old directories are never mutated. Lite and its
  assets therefore **cannot skew** — there is no code path by which EE 995's core requests
  EE 996's audio. Skew is not managed; it is made structurally impossible.
- **Integrity**: Lite verifies each fetched file's sha256 (WebCrypto, async, off the critical
  path) against the manifest before first use; a mismatch is a fetch failure (§6). Byte counts
  drive the progress bar; hashes guard correctness.
- **Caching**: `assets/<EE>/…` is served `Cache-Control: public, max-age=31536000, immutable`
  (safe *because* EE dirs are immutable). `index.html` keeps revalidate-always behaviour. Repeat
  visits within one EE therefore download ~0 asset bytes; a new EE fetches only its own new dir.
- Old EE asset dirs are garbage-collected at install time at Will's discretion (keep current +
  previous = ~8 MB; they are 3.95 MB per ship).

## 6. Lite failure behaviour (it is the hosted default — this section is load-bearing)

- **A beat fetch fails or hash-mismatches**: retry once. Still failing → the beat plays silent;
  its text line carries the moment (text is baked, §4). A small "voice unavailable" state is
  recorded so the failure is visible in the console, never as a modal, never blocking play.
- **Boot prefetch fails wholesale (offline after page load, CDN hiccup)**: boot completes on the
  core alone; the progress element switches to the trail-only state with a plain note that voice
  is still arriving; prefetch retries in the background on a slow timer and on `online` events.
- **Film fetch fails**: poster stands; poster fails → the Arrival screen stands dark, exactly
  the fallback build3.py already specifies for a missing film. Gameplay is unaffected.
- **Mid-game connection loss**: nothing already fetched is lost (memory + HTTP cache); pending
  triggers degrade to silent/text as above. The game never blocks on a fetch — every fetch is
  fire-and-forget with a cache, mirroring how `backendProbe` already treats the gateway.
- **Full is the standing answer to "I want it all, offline"**: Lite's menu carries the Full
  download (the same file Gumroad sells), so a player who hits Lite's limits has the portable
  artifact one click away.

## 7. Full — and the one-build rule

Full is **not a second product**. build3.py gains a mode flag:

- `build3.py` (default, Full): exactly today's behaviour — every resource embedded as base64,
  byte-for-byte the same construction as demo26's build. The portable download; works from
  `file://`; the Gumroad deliverable; Will's offline copy.
- `build3.py --lite`: same sources, same module assembly, except (a) media segments are emitted
  as the manifest stub instead of base64 blobs, (b) the asset files are copied raw into
  `assets/<EE>/` beside the output, (c) the narration resolver in the shared runtime resolves a
  beat ID to its baked data URI when present (Full) or to its manifest URL + cache (Lite).

One source tree, one build run, both artifacts. The runtime delta is confined to the resolver
(the `narration.element()` seam that already exists at game3.js:340) plus the prefetch/progress
code — game logic is untouched. Full's fallback relationship to Lite: none needed — Full never
fetches. Lite's fallback relationship to Full: the menu link in §6.

## 8. Ship discipline for two artifacts

- **One NF_SHIP_EE per ship, stamped in both files** (same EE, exactly once each — same rule as
  today, applied twice). The asset directory is named by that EE.
- **Three hashes per ship**, all recorded in the ship report: Lite sha256, Full sha256,
  manifest.json sha256. The manifest's per-file hashes extend verification to every asset.
- **Gates unchanged in kind**: unit suite green on the tree; e2e via the Jenkins `nova-fox-e2e`
  job only, run against **Lite with its asset dir served** (the hosted truth) and a smoke leg
  against Full from `file://` (the portable truth). Both must pass; the baseline-attribution
  discipline (judge against the environment's own control set) is unchanged.
- **Staging layout** (awsbox `~/fox-phext-launch/site/`) becomes:
  - `index.html` — Lite
  - `assets/<EE>/…` — the ship's asset dir
  - `nova-fox-full.html` — Full, for Will to upload to Gumroad (both downloads) and optionally
    serve; it is not the site default.
- **Will's install step becomes two commands** (the one-step install becomes a two-line install;
  this is the honest cost of the split and it is paid by the staging layout, not by new machinery):

```
sudo install -o www-data -g www-data -m 644 ~/fox-phext-launch/site/index.html /sites/web/fox.phext.io/index.html
sudo rsync -a --mkpath ~/fox-phext-launch/site/assets/ /sites/web/fox.phext.io/assets/
```

- **Deploy-ready** (per the cadence ruling) = both artifacts + asset dir staged, all three
  hashes verified at both ends, Jenkins gates green. A Lite that fails live is a false
  deploy-ready under the same rule as any other build.

## 9. Sequencing

This packaging lands as **demo30, seeded from demo29** (the EE 995 feedback batch). The in-flight
demo28 (phone fixes) and demo29 work is not touched, re-seeded, or re-sequenced by this spec.
demo30's build inherits demo29's tree, adds the build3.py mode flag + resolver seam + prefetch/
progress, and ships under §8's two-artifact discipline from its first staging onward.

---

## Executive summary

1. Will ruled: Gumroad offers two downloads — **Full** (everything embedded, portable, offline) and **Lite** (nimble core, assets on demand) — and fox.phext.io defaults to Lite.
2. Measurement sized the split: today's 7,098,474 B file is 74.3% base64 media (3.95 MB raw: 2.89 MB audio + 1.07 MB film); the playable core is only 1,823,464 B raw / 432,118 B gzipped, so Lite is capped at 1.9 MB raw and cuts hosted time-to-playable roughly 8× on download (~2.3 s → ~0.3 s at 1.6 MB/s).
3. Lite bakes all code (three.js is 70% of it) and fetches the rest as raw files — guide beats prefetched behind a progress bar that counts real fetched bytes beside the loading trail; event beats, banter, and the film arrive on trigger or at idle; narration text is baked, so a failed fetch degrades to silent reading, never a blocked game.
4. Assets live in `assets/<ship-EE>/` beside Lite with a sha256 manifest and immutable caching — Lite can only ever request its own EE's assets, so version skew is structurally impossible; both artifacts come from one build3.py run (a `--lite` mode), carry the same single NF_SHIP_EE, and stage as Lite + asset dir + Full, making Will's install two commands.
5. This lands as demo30 seeded from demo29; demo28/demo29 in flight are untouched.
