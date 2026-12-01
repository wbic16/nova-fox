#!/bin/bash
set +e
echo "--- DIAG samples + strike-hint context from #140 console ---"
grep -a "DIAG-SAMPLE\|DIAG-SUMMARY" /tmp/e2e-ee1698-console.txt
grep -a "strike hint" /tmp/e2e-ee1698-console.txt
echo "--- build.xml #140 facts ---"
python3 - <<'PY'
import xml.etree.ElementTree as ET
t = ET.parse("/var/lib/jenkins/jobs/nova-fox-e2e/builds/140/build.xml")
r = t.getroot()
for tag in ("result","duration","timestamp"):
    e = r.find(tag)
    print(tag, e.text if e is not None else None)
for a in r.iter("hudson.model.ParametersAction"):
    for p in a.iter("hudson.model.StringParameterValue"):
        n = p.find("name"); v = p.find("value")
        print("param", n.text if n is not None else None, "=", v.text if v is not None else None)
PY
echo "--- cleanup materialized copy (consumer mechanism) ---"
rm -rf ~/nf-repo/builds/demo160; echo "cleanup_exit=$?"
cd ~/nf-repo && echo "tracked_dirty=$(git status --porcelain | grep -vc '^??')"
git fetch origin exo 2>&1 | tail -1
echo "ORIGIN_EXO=$(git rev-parse origin/exo)"
echo "LSREMOTE=$(git ls-remote origin exo | awk '{print $1}')"
echo "nextBuildNumber=$(cat /var/lib/jenkins/jobs/nova-fox-e2e/nextBuildNumber)"
echo "=== FINALIZE DONE ==="
