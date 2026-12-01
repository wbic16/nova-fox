#!/bin/bash
set -u
ls -la /tmp/hub-fix2.sh 2>/dev/null || echo "no /tmp/hub-fix2.sh"
grep -n "const cx = px" ~/nf-build-ee1747/builds/demo171/world.js
grep -n "const cx = m.px" ~/nf-build-ee1747/builds/demo171/test3.mjs
ls -la /tmp/unit-fixed2.log 2>/dev/null && tail -2 /tmp/unit-fixed2.log || echo "no unit-fixed2 log"
ps aux | grep -c "test3.mjs" || true
