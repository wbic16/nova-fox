# DESIGN investigation — `classifyStroke` closing-segment seam fix (EE ~1490)

Read-only hub-side investigation on aletheia-core (100.88.154.1, user wbic16,
via fleet-ssh.sh / scp'd scripts). No edits, commits, pushes, builds, stamps,
staging, or Jenkins/e2e runs were performed. Evidence files in this directory:
`diag1.out` (recon + greps + build3.py survey), `diag2.out` (function +
callers + build3.py excerpts), `diag3.out` (asset inventory + test greps),
`diag4.out` (test counts, e2e draw code, git history), `hub-diag*.sh`,
`run-diag*.sh`. Local source: DEV-LOOP-LOG.md EE 976, EE 1487, EE 1489 entries;
EE 1487 stamp log at
`~/workspace/nova-fox-restructure/consumer-regate-ee1487-thicket/stamp.out`.

**Hub state verified:** `~/nf-repo` HEAD ==
`b658c761656a4a56e5546e9dc10b6938c31a7686` (the EE 1487 THICKET stamp),
branch `exo`, tracked-dirty 0. Current build tree: `builds/demo94`.

---

## 1. `classifyStroke` — definition, mechanism, callers, tests

### 1.1 Where it lives

There is **no separate source module**. `classifyStroke` is defined directly
in **`builds/demo94/game3.js`, lines 11151–11190**. `build3.py` inlines
`game3.js` verbatim as the final part (`build3.py:375-376`:
`"// ===== game (source: game3.js) ====="`, `music_js + read("game3.js")`;
part list `PART_NAMES` at `build3.py:423-426` ends in `"game"`). The identical
function therefore also appears in the generated `_built_module3.mjs:75107`
and `index.html:76309` (4 `classifyStroke` occurrences in each: 2 call sites,
1 definition, 1 export). `lite.html` contains 0 (it is the loader).

### 1.2 The full function (game3.js L11151–11190, quoted verbatim)

```js
function classifyStroke(pts) {
  if (!pts || pts.length < 6) return null;
  gesture._raw = pts;
  let minX = 1e9, maxX = -1e9, minY = 1e9, maxY = -1e9, len = 0;
  for (let i = 0; i < pts.length; i++) {
    const p = pts[i];
    minX = Math.min(minX, p.x); maxX = Math.max(maxX, p.x);
    minY = Math.min(minY, p.y); maxY = Math.max(maxY, p.y);
    if (i) len += Math.hypot(p.x - pts[i - 1].x, p.y - pts[i - 1].y);
  }
  const w = maxX - minX, h = maxY - minY;
  if (Math.max(w, h) < 40 || len < 120) return null; // too small to mean it
  const gap = Math.hypot(pts[0].x - pts[pts.length - 1].x, pts[0].y - pts[pts.length - 1].y);
  const closed = gap < 0.3 * Math.max(w, h) + 18;
  if (!closed) return null;
  // Corners: walk the path in strides — INCLUDING the closing
  // segment back to the start, since a closed shape's first vertex
  // is a corner too — and count sharp direction changes, with a
  // one-step refractory so a shaky vertex counts once. A circle's
  // turning is spread thin (no single stride turns sharply); a
  // triangle turns hard exactly 3 times; a diamond, 4.
  const path = [...pts, pts[0]];
  let corners = 0;
  const stride = Math.max(1, Math.floor(path.length / 28));
  let prevDir = null, refractory = 0;
  for (let i = stride; i < path.length; i += stride) {
    const a = path[i - stride], b = path[i];
    const dir = Math.atan2(b.y - a.y, b.x - a.x);
    if (prevDir !== null) {
      let d = Math.abs(dir - prevDir);
      if (d > Math.PI) d = 2 * Math.PI - d;
      if (d > 0.8 && refractory === 0) { corners++; refractory = 1; }
      else if (refractory > 0) refractory--;
    }
    prevDir = dir;
  }
  if (corners <= 2) return "circle";
  if (corners === 3) return "triangle";
  return "diamond";
}
```

### 1.3 How it samples, strides, and counts

- **Input sampling (upstream of the function):** points are collected only
  when the pointer has moved `> 5` px from the last kept point — mouse path
  at `game3.js:11102-11114` (`mousemove`; pointer-locked path accumulates
  `movementX/Y` into `gesture.acc`), touch path at `game3.js:11640-11644`
  (`touchmove`, mode `"draw"`). So `pts` is already a thinned polyline,
  typically ~40 points for a harness-drawn triangle (EE 976 probe: 43 moves
  heard).
- **Gates before counting:** `pts.length < 6` → null; bounding box
  `max(w,h) < 40` or total path length `< 120` → null; closedness:
  distance from `pts[0]` to the last point must be
  `< 0.3 * max(w,h) + 18`, else null.
- **Strided walk:** `path = [...pts, pts[0]]` (the start point appended as a
  duplicate, L11172); `stride = max(1, floor(path.length / 28))` (L11174) —
  i.e. at most ~28 sampled segments regardless of stroke length. The loop
  (L11176) visits indices `stride, 2*stride, …` while `i < path.length`,
  computing each sampled segment's direction `atan2(b.y-a.y, b.x-a.x)`
  between `path[i-stride]` and `path[i]`.
- **Corner counting:** each sampled direction is compared only to the
  **previous sampled direction** (`prevDir`, linear sequence). A turn
  `d > 0.8` rad (~45.8°, wrapped to ≤ π) counts one corner, subject to a
  one-step refractory: after a count, `refractory = 1`, and the next
  comparison cannot count (it decrements the refractory instead). Mapping:
  `corners <= 2` → `"circle"`, `=== 3` → `"triangle"`, `>= 4` → `"diamond"`.

### 1.4 The precise seam mechanism (why start-on-vertex loses a corner)

The comment at L11166–11171 claims the closing segment is included "since a
closed shape's first vertex is a corner too" — but the code only appends the
closing **segment**; it never makes the closing **comparison**:

1. The corner at the start point is the turn between two directions: the
   direction of the closing edge (last point → `pts[0]`) and the direction
   of the first edge (`pts[0]` → next point). In the loop, the closing
   edge's direction becomes the **last** `prevDir`, and the first edge's
   direction is computed in the **first** iteration, where
   `prevDir === null` so no comparison happens (L11179). The loop is a
   linear scan, not a cyclic one: **the wrap-around comparison
   (last dir vs first dir) is never performed.**
2. Every other vertex is an interior point of the `pts` array, so its turn
   is a comparison between two consecutive sampled segments inside the
   scan and is counted (subject to stride alignment, §1.5).
3. Therefore: if the stroke starts **mid-edge**, the start point is not a
   vertex, the (never-compared) seam turn is ~0 anyway, and all 3 triangle
   vertices are interior → 3 corners → `"triangle"`. If the stroke starts
   **exactly on a vertex**, that vertex sits at the seam, its turn is the
   missing wrap comparison, and only the other 2 vertices count →
   `corners <= 2` → **`"circle"`** — exactly the game's own log line from
   EE 976 ("a circle drawn" for a perfect triangle, `resolveGestureShape`
   at L11134) and the EE 976 probe result: the same heard points classify
   `"triangle"` without the press point, `"circle"` with it.
4. A perfect diamond starting on a vertex degrades the same way: 4 → 3
   corners → misread as `"triangle"`.

### 1.5 Secondary luck factors (same code, lesser)

- **Stride alignment:** sampled boundaries fall at fixed offsets from
  index 0 (`0, stride, 2*stride, …`). A vertex that falls inside a sampled
  segment has its turn split/diluted across neighbouring segment
  directions; whether any single comparison exceeds 0.8 rad depends on
  where the vertex lands relative to the grid — this is the "point-count
  luck" the EE 976 builder named. For short strokes `stride = 1` and this
  factor vanishes; it grows with stroke point count.
- **Tail truncation:** the loop stops at the largest multiple of `stride`
  `< path.length`, so when `stride > 1` the final partial segment into the
  appended `pts[0]` duplicate may not be sampled at all — the closing
  edge's direction itself can be approximated by an earlier segment.
- **Refractory at the seam:** even a wrap comparison, if naively appended,
  interacts with the refractory state left by the last interior comparison;
  the correction in §2 accounts for this.

### 1.6 Callers

Exactly two call sites, both feeding the shared `resolveGestureShape`
(L11126, so a shape means the same thing however drawn):

- **Mouse draw** — `game3.js:11115-11122`: `mouseup` with `e.button === 2`
  (right button) while `gesture.active` → `classifyStroke(gesture.pts)`
  at L11118.
- **Touch draw** — `game3.js:11661-11685`: `touchend` with
  `touch.mode === "draw"` and `gesture.active` →
  `classifyStroke(gesture.pts)` at L11668.

Also exposed for tests/tools on the game handle at `game3.js:12908`:
`isWarded, classifyStroke, boardData, scoreNow: () => totalScore(sub),`
(part of the `NOVA_FOX3` object).

### 1.7 Existing tests pinning `classifyStroke`

- **Unit (`builds/demo94/test3.mjs`): ZERO.** `grep -c classifyStroke
  test3.mjs` = **0**; there is no gesture/classification section at all
  (the only `gesture` hit is an unrelated F-GROK-11 sfx check at
  test3.mjs:7814; `classifyTap` hits are the gravity-dial tap classifier, a
  different function). No unit test pins any classifyStroke behaviour —
  triangle/circle/diamond, seam or otherwise.
- **E2E (`builds/demo94/cdp_test3.mjs`): indirect only, 1 textual mention.**
  `grep -c classifyStroke cdp_test3.mjs` = 1 — the EE 976 workaround comment
  at L752–754. Behavioural coverage is through real draws:
  - Mouse triangle, L747–772: vertices
    `[[460,420],[620,420],[460,220],[300,420],[460,420]]` drawn in 14 steps
    per edge, **deliberately starting mid-edge** (the base midpoint
    `[460,420]`) per the L752–754 comment; check L771
    `"a drawn triangle opens the bridge rift (drawn, not keyed)"`.
  - Touch triangle, L1634–1657: `tTriVerts` at L1638–1643 **starts at the
    apex vertex** (`[wp.x, wp.y]`) — i.e. the touch draw still exercises
    the seam case, which matches EE 976's observation that the touch
    triangle flipped pass (run 1) → fail (run 2); check L1655
    `"touch: a drawn triangle opens the bridge rift, and spends the arming"`.
  - No e2e check calls `NOVA_FOX3.classifyStroke` directly, and no e2e
    check draws a circle or diamond for classification.

**Design consequence:** the fix's regression pins must be created, not
extended — there is no existing unit pin to lean on. The exported
`NOVA_FOX3.classifyStroke` handle (L12908) makes direct synthetic-point
pins possible in e2e; unit-side, a BUILD must decide how test3.mjs reaches
the function (it currently does not load game3.js's gesture code).

---

## 2. Seam-correction shape (proposed, minimal, in the function's idiom)

**Recommended correction: make the direction walk cyclic — count the
wrap-around turn, and make sure the closing edge is actually sampled.**
Only the corner-walk block changes: `game3.js` **L11172–11186**
(`const path = …` through the end of the `for` loop). Threshold (0.8),
refractory discipline, gates, and the corners→shape mapping are untouched.

Concrete shape:

1. **Capture the first direction.** Add `let firstDir = null;` beside
   `prevDir` (L11175) and set it on the first loop iteration
   (`if (firstDir === null) firstDir = dir;`).
2. **Force the closing sample.** After the strided loop, if the last
   sampled index is not `path.length - 1`, compute one final direction
   from the last sampled point to `path[path.length - 1]` (the appended
   `pts[0]` duplicate) and run it through the same comparison/refractory
   logic — so the closing edge's direction is the true last-edge
   direction even when `stride > 1` (§1.5 tail truncation). Zero-length
   final segments (player ended exactly on the start point) are skipped
   (`Math.hypot(...) > 0` guard) so a duplicate point cannot inject a
   noise direction.
3. **Count the seam turn.** After the walk, perform the one missing
   comparison — last direction (`prevDir`) vs `firstDir` — with the
   identical wrap-to-≤π, `d > 0.8`, and refractory rules:
   `if (d > 0.8 && refractory === 0) corners++;`

Why this is start-position independent: the seam turn is now counted
exactly once for every stroke. If the start is mid-edge, the closing edge
and the first edge are (near-)collinear, so the seam turn is ~0 and counts
nothing — today's correct mid-edge behaviour is preserved byte-for-byte in
outcome. If the start is on a vertex, the seam turn is that vertex's true
interior turn (> 0.8 for a triangle/diamond vertex) and is counted — the
vertex is no longer special. The refractory is honoured at the seam, so a
vertex immediately before the seam cannot double-count with it.

**Lines/logic changed, exactly:** L11172 (unchanged), L11174–11175
(add `firstDir`), L11176–11186 loop body (record `firstDir`; no other
change), plus ~8–10 new lines after L11186 for the forced closing sample
and the wrap comparison. Nothing else in the function moves; no new
helpers, no new constants, no signature change — callers (L11118, L11668)
and the export (L12908) are untouched.

**Alternative considered (not recommended as primary):** re-anchoring —
rotate `pts` so the walk starts at the midpoint of the longest edge,
making every vertex interior. Also start-independent and small, but it
mutates the point order the rest of the function (and `gesture._raw`
consumers, L11141) reason about, and it leaves the stride-grid luck of
§1.5 untouched at the new anchor. The cyclic comparison fixes the named
defect directly at the seam the comment already claims to handle.

**Residual, named honestly:** the §1.5 stride-alignment luck for very
long strokes (vertex diluted inside a sampled segment when `stride > 1`)
is reduced by the forced closing sample only at the seam; a full
angle-accumulation recognizer would be a larger change than this item's
scope. The DESIGN should record this as accepted residual, not silently
claim full rotation invariance for arbitrary point counts.

**New pins a BUILD should add (acceptance shape):** synthetic strokes
through `classifyStroke` — a triangle starting at **each** of its 3
vertices and at a mid-edge point (all → `"triangle"`), a diamond starting
on a vertex (→ `"diamond"`, today → `"triangle"`), a circle starting
anywhere (→ `"circle"`), plus the existing gates (open stroke → null,
small stroke → null). E2E: the mouse-draw workaround comment at
cdp_test3.mjs:752–754 can be retired and the mouse triangle re-anchored to
start on a vertex as the live regression pin; the touch triangle already
starts on its apex (L1638–1643).

---

## 3. Rebuild precondition — is a FULL hub-side rebuild now safe?

**Verdict: YES — satisfiable now. A full hub-side `build3.py` rebuild
(in the `--lite` form every recent build uses, which emits the Full
artifact in the same run) is safe and NOT degraded. The fix does NOT need
to avoid a rebuild.** Evidence:

### 3.1 What build3.py looks for (builds/demo94/build3.py)

- **Narration:** `AUDIO_DIR = HERE.parent.parent / "audio" /
  "narration-audio-joy"` (L35) — i.e. `~/nf-repo/audio/narration-audio-joy`.
  It parses that dir's `MANIFEST.md`, embeds every mapped MP3 as base64
  `NARRATION_AUDIO`, and is **fail-closed**: L108–111 assert no manifest
  beat lacks a file and that the embedded non-banter beats equal
  `EXPECTED_BEATS` (25 beats, L82–90). (If the dir were missing entirely,
  the current build3.py would fail with an unbound `narration_js` at
  L342 rather than silently ship 0 beats — the EE 969 silent-degradation
  mode no longer exists in this build script.)
- **Music:** `MUSIC_DIR = HERE.parent.parent / "audio" / "music"` (L159),
  12 named OGG loops copied to `assets/<EE>/music/` with a sha256
  manifest; missing set prints a warning and bakes null (L195–197) — but
  the set is present (below).
- **Intro film:** `VIDEO_DIR = HERE.parent.parent / "media" / "video"`
  (L330), files `phext-intro.mp4` / `phext-intro-poster.png`. **Since
  EE 1232 the film is intentionally NOT embedded** (L321–334):
  `intro_js` is a null assignment and the build prints
  `intro film: NOT EMBEDDED — video dropped per Play 1, EE1232`. The
  EE 969 string `"intro film: NOT FOUND"` is obsolete — non-embed is the
  standing, correct state (also recorded in the EE 1482 log entry).

### 3.2 The assets exist hub-side now, git-tracked, with sizes

All in `~/nf-repo` on aletheia-core (diag3.out):

| Asset set | Path | Contents | Size | Git-tracked |
|---|---|---|---|---|
| Narration (Joy) | `audio/narration-audio-joy/` | 36 files: 35 MP3 (25 script beats incl. both N-03 variants + 10 banter) + `MANIFEST.md` (7,639 B) | 2,873,041 B (2.9 MB) | 36 files |
| Music | `audio/music/` | 12 OGG loops (`01-nova-prime.ogg` … `12-rift-traversal.ogg`) | 7,807,978 B (7.5 MB) | 12 files |
| Intro film | `media/video/` | `phext-intro.mp4` (~995 KB) + `phext-intro-poster.png` (~47 KB), plus `intro-prepass-work/` (the 64 MB dir total is mostly prepass frames) | mp4+poster ≈ 1.1 MB | 369 files under media/video |

Git history explains the change since EE 969: the narration set entered
the repo in commit `4d6e1ce` ("Nova Fox demo22: narration wiring — Joy's
final script in text and voice (EE 980)") — **after** the EE 969 degraded
build (demo20 era), which ran against a hub clone that lacked the sets.

### 3.3 Two actual full hub-side rebuilds already prove it

- **EE 1482 (THICKET BUILD, demo94):** `build3.py --lite` hub-side logged
  "narration: 35 beats embedded" — explicitly recorded in DEV-LOOP-LOG as
  NOT degraded; demo94 `index.html` 6,262,406 B.
- **EE 1487 (consumer stamp, demo94):** the stamp run
  (`consumer-regate-ee1487-thicket/stamp.out`) ran
  `python3 build3.py --lite` in a fresh hub worktree. Log lines, verbatim:
  - `ship log: 8 rows baked from SHIPLOG.md`
  - `music: 12 loops -> assets/1487/music/ (7807978 bytes, sha256 manifest)`
  - `lite: 35 voice files as raw assets under assets/1487/`
  - `narration: 35 beats embedded, 25 in manifest, 10 banter takes hooked as JOY-###, 0 unrecognized carried unhooked: []`
  - `intro film: NOT EMBEDDED — video dropped per Play 1, EE1232`
  - `index.html (Full): 6258679 bytes (module 6192505 bytes)` (pre-stamp-token sizes; final stamped tree: index.html 6,262,406 B, sha256 `bc62c63f…`, exactly 1 × NF_SHIP_EE:1487 — re-verified this tick in diag4.out)
  - unit on the stamped tree: 1683 passed, 0 failed.
  Note on `--lite`: per build3.py L27–30, `--lite` emits **in the same
  run** the Full artifact (`index.html`, exactly the normal construction)
  **and** `lite.html` + `assets/<EE>/`. The EE 1487 run was therefore a
  full rebuild of `index.html`, not a partial one.
- Contrast EE 969's degraded build: 1,656,838 B, "narration: 0 beats
  embedded", "intro film: NOT FOUND" — none of those signatures can recur
  with the present assets + fail-closed asserts.

**Caveats for the BUILD tick (operating discipline, not blockers):**
build in the next free tree (**demo95**, per EE 1489) copied from demo94 —
never edit demo94 (staged at EE 1487); use the precedent invocation
`python3 build3.py --lite`; verify the build log carries the
"narration: 35 beats embedded" line and the EE 1232 intro line, and that
index.html lands ~6.26 MB (not ~1.65 MB) before trusting the tree.

---

## 4. Hot files — exactly what a BUILD of this fix touches

In the new tree `builds/demo95/` (copied from demo94; demo94 never edited):

**Hand-edited (source):**
- `builds/demo95/game3.js` — the ONLY game-code change: `classifyStroke`,
  L11151–11190 (correction confined to the corner-walk block L11172–11186
  plus the new closing/wrap lines after it). Callers L11118/L11668 and the
  export L12908 unchanged.
- `builds/demo95/test3.mjs` — new unit pins for classifyStroke behaviour
  (none exist today, §1.7); the BUILD must first give test3.mjs a route to
  the function.
- `builds/demo95/cdp_test3.mjs` — e2e pins: retire/adjust the mid-edge
  workaround comment + anchor at L747–770 (mouse triangle may start on a
  vertex again); the touch triangle at L1634–1657 already starts on a
  vertex and stands as-is.

**Regenerated by `python3 build3.py --lite` (never hand-edited):**
- `builds/demo95/index.html`
- `builds/demo95/lite.html`
- `builds/demo95/_built_module3.mjs`
- `builds/demo95/assets/1487/` (phext package + manifest + music/voice
  assets for the tree's standing stamp EE 1487; producer does not stamp)

**Explicitly NOT touched:** `build3.py` (no change needed — §3),
`world.js` and all other source modules, `page3.html`, any scroll/registry
state, the awsbox slot (producer never stages).

---

## Summary for the coordinator's DESIGN log entry

- Item: `classifyStroke` closing-segment seam fix (engine stream).
- Defect, established from code: `builds/demo94/game3.js:11151-11190` —
  the corner walk is linear, never cyclic; the turn at `pts[0]` between
  the closing edge and the first edge is never compared, so a stroke
  starting exactly on a vertex loses that vertex's corner (triangle
  3→2 corners → `"circle"`; diamond 4→3 → `"triangle"`).
- Correction shape: cyclic walk — capture `firstDir`, force the closing
  sample, count the wrap turn under the same 0.8 rad + refractory rules;
  confined to L11172–11186 + ~8–10 lines; no threshold/signature changes.
- Tests today: 0 unit pins (grep count 0 in test3.mjs); e2e indirect only
  (mouse triangle deliberately mid-edge, cdp_test3.mjs:752–754; touch
  triangle already vertex-anchored, L1638–1643). New pins are part of BUILD.
- Rebuild precondition from EE 976: **SATISFIED.** Narration/music/film
  source assets are present and git-tracked hub-side
  (`audio/narration-audio-joy` 36 files / 2,873,041 B;
  `audio/music` 12 files / 7,807,978 B; `media/video/phext-intro.mp4`
  present, embed intentionally off since EE 1232), build3.py asserts the
  narration set fail-closed, and two full hub rebuilds (EE 1482 build,
  EE 1487 stamp) already embedded 35 beats and produced ~6.26 MB
  index.html. A full `build3.py --lite` rebuild in demo95 is safe.
- Hot files (one line for the log): `game3.js` (classifyStroke only),
  `test3.mjs` (new pins), `cdp_test3.mjs` (vertex-start draw pins);
  regenerated: `index.html`, `lite.html`, `_built_module3.mjs`,
  `assets/1487/`.
