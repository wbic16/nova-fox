#!/bin/bash
set +e
echo "=== demo143 assets/1630 contents ==="
ls ~/nf-consumer-ee1633/builds/demo143/assets/1630/ | head -70
echo "count143=$(find ~/nf-consumer-ee1633/builds/demo143/assets/1630 -type f | wc -l)"
echo "=== demo142(F52) assets/1630 contents ==="
ls ~/nf-producer-ee1631-f52/builds/demo142/assets/1630/ | head -70
echo "count142=$(find ~/nf-producer-ee1631-f52/builds/demo142/assets/1630 -type f | wc -l)"
echo "=== test3.mjs:5150-5165 (what it reads) ==="
sed -n '5150,5165p' ~/nf-consumer-ee1633/builds/demo143/test3.mjs
echo "=== build3.py manifest writes ==="
grep -n "manifest" ~/nf-consumer-ee1633/builds/demo143/build3.py | head -20
echo "=== run --lite then check ==="
cd ~/nf-consumer-ee1633/builds/demo143 || exit 1
python3 build3.py --lite > /tmp/c1633-lite.log 2>&1; echo "lite_exit=$?"
tail -12 /tmp/c1633-lite.log
grep -i "git-guard" /tmp/c1633-lite.log
ls assets/1630/manifest.json 2>&1
echo "count143_after_lite=$(find assets/1630 -type f | wc -l)"
sha256sum index.html lite.html
echo "=== MANIFEST DONE ==="
