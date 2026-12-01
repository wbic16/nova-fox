#!/bin/bash
set +e
echo "=== DIAG2 NARRATION START ==="
cd ~/nf-repo || exit 1
echo "--- EXPECTED_BEATS demo103 vs demo105 build3.py ---"
grep -n "EXPECTED_BEATS\|BEAT-" builds/demo103/build3.py | head -60
echo "--- demo105 ---"
grep -n "EXPECTED_BEATS\|BEAT-" builds/demo105/build3.py | head -60
echo "--- build3.py diff 103 vs 105 ---"
diff builds/demo103/build3.py builds/demo105/build3.py | head -120
echo "--- narration check in cdp_test3.mjs ---"
grep -n "narration is embedded" builds/demo103/cdp_test3.mjs
grep -n "narration is embedded" builds/demo105/cdp_test3.mjs
grep -n -A30 "narration is embedded" builds/demo105/cdp_test3.mjs | head -60
echo "--- demo103 same context ---"
grep -n -A30 "narration is embedded" builds/demo103/cdp_test3.mjs | head -60
echo "--- manifest ---"
ls audio/narration-audio-joy/ 2>/dev/null | head -40
wc -l audio/narration-audio-joy/MANIFEST.md 2>/dev/null; cat audio/narration-audio-joy/MANIFEST.md 2>/dev/null | head -60
echo "--- embedded counts in index.html ---"
for t in demo103 demo105; do echo "$t:"; grep -o "BEAT-[a-z]*" builds/$t/index.html | sort | uniq -c | head -40; done
echo "--- build output narration lines (grep build3) ---"
grep -n "beats embedded\|in manifest" builds/demo105/build3.py | head
echo "=== DIAG2 DONE ==="
