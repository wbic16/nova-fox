#!/bin/bash
set -u
cd /home/wbic16/nf-repo || { echo NO_REPO; exit 99; }
echo "=== HOST ==="; hostname; date -u +%FT%TZ
echo "=== FETCH ==="
git fetch origin 2>&1 | tail -n 5
echo "--- branch/HEAD ---"
git branch --show-current
git rev-parse HEAD
git log --oneline -6
echo "--- status porcelain (whole repo) ---"
git status --porcelain
echo "--- ahead/behind vs origin/exo ---"
git rev-list --left-right --count HEAD...origin/exo 2>&1 || true
echo "--- demo20/demo21 status ---"
git status --porcelain -- builds/demo20 builds/demo21

echo ""
echo "=== DEMO20 BASELINE ==="
ls builds/demo20 | sort
echo "--- index sha/size/ship ---"
sha256sum builds/demo20/index.html
stat -c '%s bytes' builds/demo20/index.html
grep -o 'NF_SHIP_EE:[0-9]*' builds/demo20/index.html | sort | uniq -c
echo "NF_SHIP_EE total occurrences: $(grep -o 'NF_SHIP_EE' builds/demo20/index.html | wc -l)"
echo "--- narration beats in demo20 index ---"
grep -o 'narration' builds/demo20/index.html | wc -l
grep -c 'beat' builds/demo20/index.html || true
grep -o 'intro film[^"]*' builds/demo20/index.html | head -n 3 || true
grep -o 'data:video[^,]*' builds/demo20/index.html | head -n 3 || true
grep -o 'film' builds/demo20/index.html | wc -l
echo "--- demo20 game3.js coords ---"
grep -n 'Coord' builds/demo20/game3.js | head -n 30
echo "--- demo20 build3.py: inline list ---"
grep -n 'forms.js\|ideas.js\|inline\|INLIN' builds/demo20/build3.py | head -n 40
echo "--- demo20 cdp port default ---"
grep -n 'NF_PORT\|const PORT' builds/demo20/cdp_test3.mjs | head
echo "--- demo20 cdp has viewport pin? ---"
grep -n 'setDeviceMetricsOverride' builds/demo20/cdp_test3.mjs | head
grep -n 'setDeviceMetricsOverride' builds/demo21/cdp_test3.mjs | head
echo "--- ports across builds ---"
grep -rn 'NF_PORT ||' builds/*/cdp_test3.mjs 2>/dev/null | sed 's/:.*NF_PORT/ NF_PORT/'

echo ""
echo "=== DEMO21 IDEA SOURCE ==="
ls builds/demo21 | sort
echo "--- demo21 coords ---"
grep -n 'Coord' builds/demo21/game3.js | head -n 30
echo "--- ideas.js size/sha ---"
wc -c builds/demo21/ideas.js; sha256sum builds/demo21/ideas.js
echo "--- demo21 build3.py ideas inline ---"
grep -n 'ideas' builds/demo21/build3.py
echo "--- demo21 game3 idea markers ---"
grep -n 'idea' builds/demo21/game3.js | head -n 80
echo "--- demo21 page3 idea markers ---"
grep -n 'idea\|doorline' builds/demo21/page3.html | head -n 60
echo "--- demo20 page3 markers (ideas/doorline absent expected) ---"
grep -n 'idea\|doorline' builds/demo20/page3.html | head -n 20 || echo "none"

echo ""
echo "=== DIFFS demo20 -> demo21 (saved to /tmp/d22-*.diff) ==="
for f in build3.py game3.js page3.html test3.mjs cdp_test3.mjs; do
  diff -u "builds/demo20/$f" "builds/demo21/$f" > "/tmp/d22-$f.diff" 2>&1
  echo "$f: diff lines=$(wc -l < /tmp/d22-$f.diff)  added=$(grep -c '^+[^+]' /tmp/d22-$f.diff || true) removed=$(grep -c '^-[^-]' /tmp/d22-$f.diff || true)"
done
echo "--- build3.py diff (full) ---"
cat /tmp/d22-build3.py.diff
echo "--- test3.mjs diff stat: idea lines in demo21 test ---"
grep -c 'idea:' builds/demo21/test3.mjs
grep -c 'idea:' builds/demo20/test3.mjs || true
echo "--- cdp idea section markers demo21 ---"
grep -n 'idea' builds/demo21/cdp_test3.mjs | head -n 60
echo "--- cdp 1.1.6 literals demo21 (all) ---"
grep -n '1\.1\.1/1\.1\.6/1\.1\.1' builds/demo21/cdp_test3.mjs
echo "--- cdp 1.1.6 literals demo20 (forms legit) ---"
grep -n '1\.1\.1/1\.1\.6/1\.1\.1' builds/demo20/cdp_test3.mjs | head -n 20
echo "--- demo21 uncommitted diff stat ---"
git diff --stat HEAD -- builds/demo21
echo "=== DONE ==="
