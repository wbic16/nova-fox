#!/bin/bash
set +e
cd ~/nf-repo/builds/demo73 || exit 1
echo "=== transitStep 7060-7140 ==="
sed -n '7060,7140p' game3.js
echo "=== line 4639 context (cuteMotion intro?) ==="
sed -n '4625,4655p' game3.js
