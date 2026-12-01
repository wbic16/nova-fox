#!/bin/bash
set +e
cd ~/nf-consumer-ee1693/builds/demo160 || { echo ABORT; exit 1; }
python3 - <<'PYEOF'
import io
p = "diag-captain-reentry.mjs"
s = io.open(p, encoding="utf-8").read()
old = 'return lines.join("\\n");'
assert s.count(old) == 1, "count=%d" % s.count(old)
s = s.replace(old, "return lines.join(String.fromCharCode(10));")
io.open(p, "w", encoding="utf-8").write(s)
print("FIX_OK")
PYEOF
node --check diag-captain-reentry.mjs && echo "SYNTAX_OK"
grep -n "String.fromCharCode(10)" diag-captain-reentry.mjs
rm -rf ~/nf-repo/builds/demo160
cp -a ~/nf-consumer-ee1693/builds/demo160 ~/nf-repo/builds/demo160; echo "materialize_exit=$?"
echo "nf_repo_demo160_index_sha=$(sha256sum ~/nf-repo/builds/demo160/index.html | awk '{print $1}')"
ls ~/nf-repo/builds/demo160/diag-captain-reentry.mjs && echo "DIAG_PRESENT"
echo "=== FIX DONE ==="
