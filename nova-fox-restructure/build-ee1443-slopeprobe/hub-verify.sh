#!/bin/bash
cd ~/nf-repo || exit 1
echo "HEAD: $(git rev-parse HEAD)"
echo "BRANCH: $(git rev-parse --abbrev-ref HEAD)"
echo "REMOTE: $(git ls-remote origin exo | awk '{print $1}')"
echo "DIRTY-TRACKED: $(git status --porcelain --untracked-files=no | wc -l)"
git show --stat --oneline HEAD | head -n 5
echo "--- diff demo86..demo88 cdp ---"
diff builds/demo86/cdp_test3.mjs builds/demo88/cdp_test3.mjs || true
echo "--- index sha ---"
sha256sum builds/demo86/index.html builds/demo88/index.html
echo "NF count demo88: $(grep -o 'NF_SHIP_EE:[0-9]*' builds/demo88/index.html | wc -l) value: $(grep -o 'NF_SHIP_EE:[0-9]*' builds/demo88/index.html | head -1)"
echo "--- negdemo ---"
cat /tmp/demo88-negdemo.out
