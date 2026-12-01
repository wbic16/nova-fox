#!/bin/bash
set -u
cd /home/wbic16/nf-repo || exit 99
echo "form_source_check_stmts_demo37:"
grep -c 'check("form' builds/demo37/test3.mjs; grep -c 'check(`form' builds/demo37/test3.mjs
grep -c 'check("form' builds/demo36/test3.mjs; grep -c 'check(`form' builds/demo36/test3.mjs
echo "=== fetch ==="; git fetch origin exo 2>&1 | tail -3
echo "HEAD=$(git rev-parse HEAD)"; echo "ORIGIN_EXO=$(git rev-parse origin/exo)"
if [ "$(git rev-parse HEAD)" != "$(git rev-parse origin/exo)" ]; then
  echo "REBASE NEEDED - autostash demo21 by path"
  git stash push -- builds/demo21/cdp_test3.mjs || exit 4
  git rebase origin/exo || { echo REBASE_FAIL; git stash pop; exit 5; }
  git stash pop || echo "STASH_POP_ISSUE"
fi
git status --porcelain | head
git add builds/demo37
git status --porcelain | head
git commit -m "demo37: Item #2 BUILD (EE 1060) — G1: SVG form fit judged on rendered content bounds" -m "Fresh copy of demo36 (staged at EE 1056, never edited). Only forms.js + test3.mjs changed in source; _built_module3.mjs and index.html updated by lineage splice of the new forms.js (build3.py inline transform), NOT a hub rebuild (EE 969 caution). Narration/intro-film spans byte-identical to demo36 (prefix+suffix outside the forms span verified identical); NF_SHIP_EE:974 exactly once, no restamp (restamping is SHIP-stage work).

G1 (design EE 1059): svgNaturalSize judged an SVG frame by its declared canvas. New svgContentBounds in forms.js computes bounds from drawable elements' own geometry — rect/image (x/y/width/height), circle, ellipse, line, polygon/polyline points, path coordinate data (M L H V C S Q T Z, absolute+relative; curve bounds are the control-point hull), text as its anchor point (named approximation). HONESTY RULE: anything unreadable — an element kind outside that list (e.g. use), path arc commands, a transform attribute, a percentage/unreadable/missing geometry number, or no drawable element at all — returns null for the whole measure and parseForm falls back to the declared size exactly as before, never a silent pass. frame.bounds for an svg frame = content bounds when every element was measurable, else declared size. All other frame types unchanged; FORM_LIMITS untouched; sanitizer untouched; no game3.js or page3.html changes (no glue needed).

Unit (hub-side, demo37): 336 passed, 0 failed (333 baseline + 3 new), incl. all pre-existing form: checks and 22 idea: checks. New G1 checks: wide-canvas/small-central-drawing fits at baseline; narrow-canvas/spilling-drawing judged by its spill (refused past ceiling); unmeasurable element (use) falls back to declared size. Fixture note: the pre-existing svgFormOf fit fixture now draws a rect filling its viewBox, so the declared-size fit checks (names and intent unchanged) judge the same extent under content bounds. node --check clean on forms.js, test3.mjs, and the built module. demo37 index.html sha256 1881279b48a0a92fa205ce0495b111f000e2dac70e7bd5ab36aa6dade00c9aeb, 5,083,761 bytes.

Builder's checks only — e2e is the TEST stage's work (Jenkins only), not run here. Named for TEST: cdp_test3.mjs (unchanged, per BUILD scope) has one form e2e fixture that encodes the old declared-canvas behavior — 'an unfit form is refused at apply' uses viewBox 400x360 with a 9x9 rect, which under G1 fits by content; that fixture will need its drawing to actually spill before e2e can pass." 2>&1 | tail -3
echo "commit_exit=$?"
git log --oneline -2
echo "=== push ==="; git push origin exo 2>&1 | tail -3; echo "push_exit=$?"
echo "=== after ==="; git rev-parse HEAD; git rev-parse origin/exo; git status --porcelain | head
sha256sum builds/demo37/index.html; stat -c '%s' builds/demo37/index.html
grep -o 'NF_SHIP_EE:[0-9]*' builds/demo37/index.html | sort | uniq -c
git diff --stat -- builds/demo21/cdp_test3.mjs
