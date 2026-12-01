#!/bin/bash
set +e
echo "--- console around failure ---"
grep -a -n -B15 "harness error" /tmp/e2e-ee1698-console.txt | head -40
echo "--- last ok lines ---"
grep -a "ok " /tmp/e2e-ee1698-console.txt | tail -5
echo "--- diag file patched regions ---"
sed -n '1140,1240p' ~/nf-repo/builds/demo160/diag-captain-reentry.mjs
echo "=== INSPECT DONE ==="
