#!/bin/bash
set -u
cd /home/wbic16/nf-repo || exit 99
echo "=== FILE-TO-FILE DELTA demo38 -> demo39 (the MR-1 feature delta) ==="
for f in ideas.js game3.js page3.html test3.mjs cdp_test3.mjs; do
  echo "##### $f #####"
  diff -u builds/demo38/$f builds/demo39/$f > /tmp/delta-$f.diff 2>&1; echo "diff_lines=$(wc -l < /tmp/delta-$f.diff) added=$(grep -c '^+[^+]' /tmp/delta-$f.diff || true) removed=$(grep -c '^-[^-]' /tmp/delta-$f.diff || true)"
done
echo "=== ideas.js delta FULL ==="
cat /tmp/delta-ideas.js.diff
echo "=== page3.html delta FULL ==="
cat /tmp/delta-page3.html.diff
echo "=== game3.js delta (roadmap-context only) ==="
grep -n 'roadmap\|Roadmap\|ROADMAP' /tmp/delta-game3.js.diff | head -60
echo "--- game3 delta hunk headers ---"
grep -n '^@@' /tmp/delta-game3.js.diff
echo "=== test3 delta hunk headers + roadmap lines ==="
grep -n '^@@' /tmp/delta-test3.mjs.diff; grep -n 'roadmap' /tmp/delta-test3.mjs.diff | head -40
echo "=== cdp delta hunk headers + roadmap/port lines ==="
grep -n '^@@' /tmp/delta-cdp_test3.mjs.diff; grep -n 'roadmap\|9439\|9353\|9361\|PORT\|NF_PORT' /tmp/delta-cdp_test3.mjs.diff | head -60
echo "=== demo40 CHECKS: Item2 forms G1 ==="
grep -n 'rendered content\|content bounds\|fit' builds/demo40/forms.js | head -20
grep -n 'form' builds/demo40/test3.mjs | grep -i 'ok\|check' | head -5
grep -c 'form:' builds/demo40/test3.mjs builds/demo39/test3.mjs builds/demo38/test3.mjs
echo "--- demo40 test counts by family (static grep) ---"
for pat in 'idea:' 'form:' 'roadmap:'; do echo "$pat demo40=$(grep -c "$pat" builds/demo40/test3.mjs) demo39=$(grep -c "$pat" builds/demo39/test3.mjs)"; done
grep -c 'idea door:' builds/demo40/cdp_test3.mjs builds/demo39/cdp_test3.mjs
echo "=== demo40 board section ==="
grep -n 'board-note\|id="board"\|renderBoard\|board-roadmap' builds/demo40/page3.html builds/demo40/game3.js | head -30
grep -n 'board' builds/demo40/game3.js | head -30
echo "=== demo40 build3.py discipline ==="
grep -n 'lite\|NF_SHIP\|assets\|1073\|stamp\|narration\|film\|intro' builds/demo40/build3.py | head -60
echo "--- demo40 build3.py head ---"; head -80 builds/demo40/build3.py
echo "=== demo39 build3.py vs demo40 ==="
diff builds/demo39/build3.py builds/demo40/build3.py | head -80; echo "builddiff_lines=$(diff builds/demo39/build3.py builds/demo40/build3.py | wc -l)"
echo "=== demo40 index vs lite ==="
ls -l builds/demo40/index.html builds/demo40/lite.html builds/demo40/_built_module3.mjs
grep -o 'NF_SHIP_EE:[0-9]*' builds/demo40/lite.html | sort | uniq -c
sha256sum builds/demo40/lite.html
echo "staged_sha_expected=b5076b8a6c0190565c3e442651736f6394b51eaf4b635c026081cd25dc799e3c"
grep -n 'NF_SHIP_EE' builds/demo40/build3.py builds/demo40/game3.js builds/demo40/page3.html 2>/dev/null | head
echo "=== demo40 assets/1073 ==="
ls builds/demo40/assets/1073 | head -30; ls builds/demo40/assets/1073 | wc -l
echo "=== how was demo40 index built? check _built_module vs sources ==="
grep -c 'roadmap' builds/demo40/_built_module3.mjs builds/demo40/index.html builds/demo40/lite.html 2>/dev/null
grep -c 'ideaCoord' builds/demo40/_built_module3.mjs builds/demo40/index.html builds/demo40/lite.html 2>/dev/null
echo "=== DONE RECON2 ==="
