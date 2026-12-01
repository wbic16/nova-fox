#!/bin/bash
set +e
cd ~/nf-repo || exit 9
git rm -q builds/demo94/unit.log builds/demo94/build-lite.log
git commit -m "demo94: remove build/unit logs swept into the build commit (precedent trees carry no logs)" 2>&1 | tail -2
git rev-parse HEAD
git push origin exo 2>&1 | tail -2
cd builds/demo94 && node test3.mjs > /tmp/nf-thicket-unit.log 2>&1; echo "unit_exit=$?"; tail -1 /tmp/nf-thicket-unit.log
cd ~/nf-repo; git fetch origin exo 2>&1 | tail -1
echo "HEAD=$(git rev-parse HEAD)"; echo "LSREMOTE=$(git ls-remote origin exo | awk '{print $1}')"
echo "dirty_tracked=$(git status --porcelain --untracked-files=no | wc -l)"
sha256sum builds/demo94/index.html; ls -l builds/demo94/index.html; grep -c "NF_SHIP_EE:1477" builds/demo94/index.html builds/demo94/lite.html
