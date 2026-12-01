#!/bin/bash
set +e
AUD=~/nf-ee1551-audio/builds/demo104
WT=~/nf-consumer-ee1555
echo "--- find narration-audio-joy dirs ---"
find ~/nf-ee1551-audio/builds/demo104 ~/nf-repo/builds/demo103 -type d -name '*narration*' 2>/dev/null
find ~/nf-ee1551-audio -maxdepth 3 -type d -name '*joy*' 2>/dev/null | head
echo "--- EXPECTED_BEATS diff ---"
diff ~/nf-repo/builds/demo103/build3.py $AUD/build3.py
echo "--- full diff -rq demo103 vs audio demo104 (all) count by top dir ---"
diff -rq ~/nf-repo/builds/demo103 $AUD 2>/dev/null | sed 's|.*/builds/demo10[34]/||' | cut -d/ -f1 | sort | uniq -c | sort -rn | head
echo "--- differing files mentioning wash/sand/JOY-cue in audio tree ---"
diff -rq ~/nf-repo/builds/demo103 $AUD 2>/dev/null | grep -v -E 'index.html|_built_module|lite.html' | head -40
echo "--- grep cue beat names in audio build3/game3 ---"
grep -o "JOY-[0-9]*" $AUD/build3.py | sort -u | tail -5
grep -n "EXPECTED_BEATS" $AUD/build3.py | head -3
grep -rn "wash" $AUD/build3.py | head -3
echo "--- where does build3.py read narration from? ---"
grep -n "narration" $AUD/build3.py | head -20
