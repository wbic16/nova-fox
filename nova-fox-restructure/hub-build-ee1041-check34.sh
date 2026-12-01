#!/bin/bash
set -u
cd /home/wbic16/nf-repo
echo "=== demo34 ==="; ls -la builds/demo34 | head; git status --porcelain -- builds/demo34 | head -5
grep -o 'NF_SHIP_EE:[0-9]*' builds/demo34/index.html 2>/dev/null | sort | uniq -c
ls -ldt builds/demo34 builds/demo35 builds/demo36 2>&1
echo "=== recent commits ==="; git log --oneline -3
echo "=== demo34 mtime of cdp ==="; stat -c '%y %n' builds/demo34/cdp_test3.mjs 2>/dev/null; grep -n 'NF_PORT' builds/demo34/cdp_test3.mjs 2>/dev/null | head -2
