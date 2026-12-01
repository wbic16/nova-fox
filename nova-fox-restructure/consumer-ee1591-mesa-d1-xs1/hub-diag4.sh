#!/bin/bash
set +e
echo "--- unit fix log: FAIL/not ok lines + summary ---"
grep -nE "FAIL|not ok|failed" /tmp/unit-fix-ee1591.log | head -40
tail -5 /tmp/unit-fix-ee1591.log
echo "--- counts ---"
grep -c "^  ok" /tmp/unit-fix-ee1591.log; grep -c "ok " /tmp/unit-fix-ee1591.log | head -1
echo "--- brace diffs per file ---"
python3 - <<'PYEOF'
for name, p in [("base116","/tmp/c1591-xs1base-test3.mjs"),("d1prod115","/tmp/c1591-d1prod/test3.mjs"),("xs1prod117","/tmp/c1591-xs1prod/test3.mjs"),("postd1","/tmp/c1591-postd1.mjs"),("resolved","/tmp/c1591-resolved.mjs")]:
    s=open(p,errors='replace').read(); print(name, "lines", s.count("\n")+1, "bracediff", s.count('{')-s.count('}'))
PYEOF
echo "=== DIAG4 DONE ==="
