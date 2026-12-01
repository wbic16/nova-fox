#!/bin/bash
set -u
wc -c -l /tmp/g142.mjs /tmp/g146.mjs
tail -5 /tmp/g146.mjs
echo '--- diff summary (files differ at) ---'
diff <(cat /tmp/g142.mjs) <(cat /tmp/g146.mjs) | grep -c '^[<>]'
echo '--- last diff hunk ---'
diff /tmp/g142.mjs /tmp/g146.mjs | tail -20
