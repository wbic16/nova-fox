#!/bin/bash
set +e
cd ~/nf-repo || exit 9
echo "=== baseline unit demo114 ==="
(cd builds/demo114 && node test3.mjs > /tmp/base114.log 2>&1; echo "base_exit=$?")
tail -5 /tmp/base114.log; grep -c "^ok" /tmp/base114.log; grep -E "passed|failed" /tmp/base114.log | tail -3
echo "=== cp demo114 -> demo116 ==="
cp -a builds/demo114 builds/demo116 && echo cp_ok
echo "=== pre-edit build3 degradation probe in demo116 ==="
(cd builds/demo116 && python3 build3.py > /tmp/build-probe.log 2>&1; echo "probe_exit=$?")
cat /tmp/build-probe.log
sha256sum builds/demo116/index.html; wc -c builds/demo116/index.html
grep -o "NF_SHIP_EE:[0-9]*" builds/demo116/index.html | sort | uniq -c
