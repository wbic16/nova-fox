# MR-ENTRY — FIX-LOAD (EE 5330)

- **Branch:** `ee5330-fix-load` (from exo `c0c9801`; NF_SHIP_EE:4517 inherited, unstamped)
- **Seat:** claude-quacked-hill (Opus)
- **Fixtures:** F-GAME-145 "Takes too long to load", F-GAME-146 "Needs immersion during load, too" (Will, 2026-12-16)

## Diff
- **`loader3.html` → regenerated `lite.html`:**
  - the 5 s blocking hold is removed;
  - `<head>` preloads the package (high) and the Penny font (low); the cover poster is low priority;
  - the world arrives on real progress: a dawn glow, one star per scroll, and a low fifth plus star rings after the player's first touch or key;
  - `settle()` stops every loader timer, listener and sound at hand-off and on failure. It also fixes a trail interval that previously ran on inside the game.
- **`build3.py`:** the Lite shell links `assets/<EE>/Penny-v1.woff2` instead of embedding it (package 1,206,953 → 728,663 B gz); the font is written beside the package and listed in the manifest. Full is unchanged.
- **Named re-pins:**
  - `row14-ti-pins.mjs` `undoFixLoad()` (PIN-R14-4 / KF-10 / BA2-4 measure through it);
  - three test3 loader-hold checks, which now assert that the 5000 ms floor is carried by the game's own non-blocking bars.
- **New pins:** `fixload-pins.mjs` (PIN-FL-1..3, -G; -B/-BG on demo368), plus a root copy.

## Measured
- **Live vantage, package in hand:** median 2.33 s before → 1.97 s after (worst case) / 1.74 s (prioritised).
- **Loader hand-off:** 5.0 s → ≈1.9 s live; locally 100 + 4,910 ms → 93 + 0 ms.
- **Budget (DERIVED):** package ≤ 800,000 B gz; hand-off ≤ 500 ms of loader work plus waits.

## Gate claim
- Pristine 4742/0 → **4748/0 ×2**.
- PIN-FL-1..3 FAIL by name on demo368 while the guard holds there.
- `node --check` clean; the stamp is once per file.

## Consumer
- Stage `assets/<EE>/Penny-v1.woff2` with the package.
- Jenkins lite_e2e leg T measures the game-boot part of time-to-playable.
- The fixtures close on Will's played verdict.

Evidence: `DIAGNOSIS-FIX-LOAD-ee5330.md`.
