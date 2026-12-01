#!/bin/bash
set +e
cd ~/nf-consumer-ee1661/builds/demo156 || exit 1
python3 build3.py > /tmp/c1661-build-full.log 2>&1; echo "build_full_exit=$?"; tail -3 /tmp/c1661-build-full.log
python3 build3.py --lite > /tmp/c1661-build-lite.log 2>&1; echo "build_lite_exit=$?"; tail -3 /tmp/c1661-build-lite.log
grep -o "NF_SHIP_EE:[0-9]*" index.html | sort | uniq -c
grep -c "telemetry" index.html | head -1; sha256sum index.html lite.html
node test3.mjs > /tmp/c1661-unit.log 2>&1; echo "unit_exit=$?"; tail -4 /tmp/c1661-unit.log
echo "=== BUILD DONE ==="
